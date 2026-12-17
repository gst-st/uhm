import ActicaRenewal
import InquirySynchrony
set_option autoImplicit false

/-! Bounded controls. Enumerate the probe tables, try passive layouts
blind to the input bit, and compare the carrier simulation with direct
counts from supplied response tables and resource deficits. -/
namespace UHM.RenewalSweep
open OperationalNetwork.Inquiry Collision Carrier
open UHM.InquirySource.Renewal
open Port Frame

def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

def cables : List Cable :=
  [layout b c (by decide),layout c b (by decide),
   layout a c (by decide),layout c a (by decide),
   layout a b (by decide),layout b a (by decide)]

def points := [a,b,c]
def frames := [empty,full] ++ points.map mark ++ points.map hole

def collisions : IO Unit := do
  let sensors := cables.map fun p => points.map p.atPort
  check (sensors.eraseDups.length == 6) "repeated wiring"
  let mut tables := []
  let mut active := 0
  let mut fits := 0
  for p in cables do
    for q in cables do
      let gate := scatter p q
      let table := frames.map fun z => pack (pulse gate (unpack z))
      tables := table :: tables
      check (table.eraseDups.length == 8 && table.map weight == frames.map weight) "conservation"
      let split := points.any fun i => p.atPort i != q.atPort i
      let mut n := 0
      for l in cables do
        for r in cables do
          let g := pulse (fit gate l r)
          let clean := [false,true].all fun x => g (load x false) == load x x
          if clean then
            n := n+1
            check ([false,true].all fun x => play g returnPath (load x x) == load x false)
              "return path"
      check ((n > 0) == split) "single mark and hole test"
      if n > 0 then active := active+1
      fits := fits+n
  check (tables.eraseDups.length == 36) "table enumeration"
  IO.println s!"three positions: {active} active tables, {fits} calibrated layouts"

def blanks : IO Unit := do
  let mut possible := 0
  let bits := [false,true]
  for n in [:16] do
    let supports (x y : Bool) := n.testBit (2*x.toNat+y.toNat)
    let allowed := bits.all fun x => !(supports x false && supports x true)
    let works := bits.any fun a => bits.any fun b =>
      let ss := prepare fun t => if t then b else a
      bits.all fun x => bits.all fun y =>
        !supports x y || play (pulse drift) ss (load x y) == load x false
    check (works == allowed) "unknown receiver"
    if works then possible := possible + 1
  IO.println s!"preparations: {possible} of 16 support relations reset"

def schedules (n : Nat) : List (List Reserve.Event) :=
  match n with
  | 0 => [[]]
  | k+1 => [.copy,.recycle,.supply 1].flatMap fun e => (schedules k).map (e :: ·)

def stores : IO Unit := do
  let mut seen := 0
  let data := record true id 1
  for i in [:3] do
    for j in [:3] do
      for es in schedules 5 do
        let q := fill data ⟨i,j⟩
        let actual := operate (pulse drift) q es
        let permitted := Reserve.needBlanks es ≤ i && Reserve.needCopies es ≤ j
        check (actual.isSome == permitted) "debt bound"
        if let some final := actual then
          let c := j+Reserve.made es-Reserve.freed es
          let b := i+Reserve.inflow es+Reserve.freed es-Reserve.made es
          check (final == fill data ⟨b,c⟩) "carrier contents"
        seen := seen+1
  IO.println s!"resource schedules with initial stocks: {seen}"

def inheritance : IO Unit := do
  let mut yes := 0
  let mut short := 0
  for wired in [false,true] do
    for a in [:3] do
      for b in [:3] do
        for c in [:3] do
          let reply (k : Nat) := if k == 0 then a else if k == 1 then b else c
          let code := record wired reply 2
          let q := rail code
          check (consult q 6 3 == if wired then none else some b) "table boundary"
          let some (_,child) := issue (pulse drift) q (stock code.length)
            | throw (IO.userError "first transfer")
          let some (_,next) := issue (pulse drift) child (stock code.length)
            | throw (IO.userError "second transfer")
          for w in [:3] do
            let expect := reply (if wired then w else min 1 w)
            check (consult next 6 w == some expect) "grandchild command"
          check (recycle (pulse drift) child next == some (q,stock code.length)) "reclaimed block"
          check ((consult (stock code.length) 0 0).isNone) "unused carrier"
          check ((issue (pulse drift) q (stock (code.length + 1))).isNone) "size mismatch"
          check ((consult ((true,true)::q) 0 0).isNone) "rail corruption"
          for i in [:7] do
            let sites := [(0,0),(1,1),(2,2)]
            let n := (sites.filter fun z =>
              reply (min z.1 (if wired then i/2 else min 1 i)) == z.2).length
            for r in [:4] do
              let out := trial drift (fill code ⟨r,0⟩) i sites
              if r < n then
                check out.isNone "supply overrun"
                short := short + 1
              else
                check (out == some (fill code ⟨r-n,n⟩)) "transmitted program"
                yes := yes + 1
  IO.println s!"inheritance: {yes} fulfilled, {short} shortfalls"

def phase : IO Unit := do
  let mut seen := 0
  let mut aligned := 0
  let mut initial := 0
  for s in Lineage.paths (List.replicate 4 frames) do
    let start := s.map unpack
    let once := start.map (pulse drift)
    let twice := once.map (pulse drift)
    let ready (r : List Raw) := r.all fun x => x.2 == (false,true)
    let ok := [start,once,twice].any ready
    let uniform := points.any fun p => s.all fun z => z == mark c || z == hole p
    check (twice.map (pulse drift) == start && ok == uniform) "synchronous orbit"
    if ready start then initial := initial + 1
    if ok then aligned := aligned + 1
    seen := seen + 1
  let offsets := Synchrony.patterns 4
  for p in points do
    let images := offsets.map (fun os => Synchrony.align p (os,List.replicate 4 a))
    check ((images.map Prod.snd).eraseDups.length == offsets.length) "phase loss"
    check (images.all (fun o => o.1 == List.replicate 4 p)) "phase mismatch"
    check ((images.map (Synchrony.align p)).map Prod.fst == offsets) "phase recovery"
  IO.println s!"orbits: {initial} ready, {aligned} ever ready among {seen}, {offsets.length} residues per leader"

#eval phase
#eval collisions
#eval blanks
#eval stores
#eval inheritance
end UHM.RenewalSweep

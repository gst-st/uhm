import ActicaLoom
import InquiryMixing
import InquirySeed
set_option autoImplicit false

/-! Direct enumeration with no use of the logical generation formula
in the measured path. The comparator reads the four pairs of input
switches. Calls to the source use actual ρ evaluation. -/
namespace UHM.LoomSweep
open OperationalNetwork.Inquiry
open UHM.InquirySource.Loom

def ensure (ok : Bool) (what : String) : IO Unit :=
  unless ok do throw (IO.userError what)

def bits := [false,true]

def checkContact : IO Unit := do
  let mut first := []
  let mut lost := []
  for k in [:16] do
    let q := (k.testBit 0,k.testBit 1,k.testBit 2,k.testBit 3)
    let v := fresh q
    let readBoard (u : Address) := match u with
      | .pulse => none
      | .panel p => some (merge p)
    let hit := some (true,true,false,false)
    let before := readBoard (next (.panel (split q))) == hit
    let after := readBoard (next v) == hit
    ensure (before == (k % 4 == 3)) "initial board"
    if !before && after then first := q :: first
    if before && !after then lost := q :: lost
    for t in [:4] do
      ensure ((readBoard (Nat.repeat next (t+1) v) == hit) == after) "detachment"
  ensure (first == [(false,false,true,true)] && lost == [(true,true,false,false)]) "event boundary"
  IO.println "16 raw seeds, one entry and one exit"

def biases : List Product.Bias :=
  [⟨1,1,by decide,by decide⟩,⟨2,1,by decide,by decide⟩,⟨1,2,by decide,by decide⟩,
   ⟨2,2,by decide,by decide⟩,⟨5,3,by decide,by decide⟩]

def checkFlux : IO Unit := do
  let mut count := 0
  for a in biases do
    for b in biases do
      for c in biases do
        for d in biases do
          let w := Product.input a b c d
          let z := Product.output a b c d
          let same (u : Product.Bias) := a.mark * u.blank == u.mark * a.blank
          let aligned := same b && same c && same d
          ensure ((Product.detect z).isNone == aligned) "minor test"
          ensure ((Mixing.sumCov z < 0) == !aligned) "covariance sum"
          let mut net : Int := 0
          for k in [:16] do
            let q := (k.testBit 0,k.testBit 1,k.testBit 2,k.testBit 3)
            let works (v : Address) := match next v with
              | .pulse => false
              | .panel p => (p false).1 && (p true).1
            if works (fresh q) then net := net + w q
            if works (.panel (split q)) then net := net - w q
          ensure (net == Nucleation.flux w) "net working apparatus"
          count := count + 1
  IO.println s!"{count} product measures with explicit forward counts"

def checkBoards : IO Unit := do
  let indices := List.finRange 2
  let xs := Circuit.addresses 2 2
  let mut count := 0
  for k in [:256] do
    let p (a : Circuit.Address 2 2) := k.testBit (4*a.1.val+2*a.2.1.val+a.2.2.toNat)
    for r in bits do
      let panel := Rack.coded r p
      let mut u := panel
      for order in [xs,xs.reverse] do
        u := eval (wire (Circuit.layout 2 2) r order) u (Rack.coded r Descent.blank)
        for d in [:4] do
          let x (i : Fin 2) := d.testBit i.val
          for j in indices do
            let mut answer := false
            for i in indices do
              if x i && p (i,j,false) && p (i,j,true) then answer := !answer
              let stored := p (i,j,false) && p (i,j,true)
              for b in bits do
                ensure (u (i,j,b) == (stored ^^ r,!(stored ^^ r))) "both rails"
            for b in bits do
              ensure (Circuit.output r (sense r u) b x j == answer) "external response"
              count := count + 1
  IO.println s!"256 boards, {count} detached output checks"

def coldSupply : IO Unit := do
  let xs := Circuit.addresses 2 2
  let mut count := 0
  for k in [:256] do
    let fuel (i j : Fin 2) (b : Bool) := k.testBit (4*i.val + 2*j.val + b.toNat)
    let u := fun i j => fuel i j false
    let v := fun i j => fuel i j true
    let mut state := Seed.placed u v
    for i in List.finRange 2 do
      for j in List.finRange 2 do
        let a := state.source (i,j,false)
        let b := state.source (i,j,true)
        let cost := (u i j).toNat + (v i j).toNat
        ensure (a.1.toNat + a.2.toNat + b.1.toNat + b.2.toNat == cost) "lost supply"
    for order in [xs,xs.reverse] do
      let child := eval (wire (Circuit.layout 2 2) false order) state.source state.target
      state := Rack.advance (Circuit.layout 2 2) false state order
      for address in xs do
        let pair := state.source address
        ensure (pair == child address) "evaluation vs physical scan"
        let i := address.1
        let j := address.2.1
        let expect := ((u i j).toNat + (v i j).toNat == 2)
        ensure (pair == (expect,!expect)) "pair after installation"
        count := count + 1
  IO.println s!"256 cold starts, {count} detached rail pairs"

#eval checkContact
#eval checkFlux
#eval checkBoards
#eval coldSupply
end UHM.LoomSweep

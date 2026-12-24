import ActicaAccessMinimum
import ActicaAccessWitness
import ActicaAccessDecision
set_option autoImplicit false

/-! Compare the finite tests with forward exploration of every funded
configuration. No time cutoff. The two-state controls vary both transition
and flow, including losses, deposits, merging and irreversible steps. -/
namespace AccessCensus
open UHM StockPool StockReturn MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)

/-- The hidden counter strictly increases. A visible alternation can
return while a latched signal cannot. -/
def clock (sticky : Bool) : System (Nat × Bool) Unit Unit Bool :=
  ⟨fun _ x => (x.1+1,sticky || !x.2),fun _ x => x.2⟩

def clockReturn (sticky : Bool) : Bool :=
  let s := clock sticky
  let o := (0,false)
  let slots := [atWord s o [],atWord s o [()]]
  have cover : AccessProfile.Covers s o slots := by
    have same (x y : Nat × Bool) (e : x.2 = y.2) : Equivalent s x y := by
      rw [equivalent_iff_all_words]
      intro i w
      induction w generalizing x y with
      | nil => exact e
      | cons a w ih =>
        exact ih (s.step a x) (s.step a y) (congrArg (fun b => sticky || !b) e)
    intro w
    simp only [slots,List.mem_cons,List.not_mem_nil,or_false,AccessProfile.same]
    cases e : (run s w o).2 with
    | false => exact .inl (same _ _ e)
    | true => exact .inr (same _ _ (by rw [e]; cases sticky <;> rfl))
  (AccessDecision.failure s o slots cover [()] (fun _ => .head _)
    [()] (fun _ => .head _)).isNone

abbrev Machine := Trial Bool Nat 2
def alphabet := [false,true]

def index (a x : Bool) := a.toNat + 2*x.toNat

def table (t f : Nat) : Machine :=
  let kind := fun a x => f / 5 ^ index a x % 5
  { act := fun a x => t.testBit (index a x)
    send := fun a x i j =>
      match kind a x with
      | 1 => if i = 0 && j = 1 then 1 else 0
      | 2 => if i = 1 && j = 0 then 1 else 0
      | 3 => if i = 0 && j = 0 then 2 else 0
      | _ => 0
    loss := fun a x i => if kind a x = 4 && i = 1 then 1 else 0 }

def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [] :: (alphabet.flatMap fun a => (words n).map (a :: ·))

def equalRead (P : Machine) (x y : Bool) : Bool :=
  alphabet.all fun a => (List.finRange 2).all fun i =>
    (AccessLoop.panel P).read (a,i) x == (AccessLoop.panel P).read (a,i) y

def same (P : Machine) (x y : Bool) : Bool :=
  (words 3).all fun w => equalRead P (run (lab P) w x) (run (lab P) w y)

def settled (P : Machine) (x : Bool) (w : List Bool) : Bool :=
  (List.finRange 2).all fun i => spent P w x i == made P w x i

def circuits (P : Machine) : Bool :=
  (words 1).all fun u => (words (2-u.length)).all fun v =>
    let x := run (lab P) u false
    !same P x (run (lab P) v x) || settled P x v

def roots (P : Machine) : Bool :=
  (words 3).all fun w => !same P false (run (lab P) w false) || settled P false w

/-- The initial sum cannot increase. Stop only at a failed instruction
or when every affordable successor has already been explored. -/
def advance (P : Machine) (l r : Nat) : IO Bool := do
  let mut todo := [(false,l,r)]
  let mut seen : Std.HashSet (Bool × Nat × Nat) := {}
  while let (x,b,c)::rest := todo do
    todo := rest
    if seen.contains (x,b,c) then continue
    seen := seen.insert (x,b,c)
    for a in alphabet do
      let f := P.send a x
      let p := f 0 0 + f 0 1 + P.loss a x 0
      let q := f 1 0 + f 1 1 + P.loss a x 1
      if p > b || q > c then return false
      todo := (P.act a x,b-p+f 0 0+f 1 0,c-q+f 0 1+f 1 1) :: todo
  return true

def check : IO Unit := do
  let mut funded := 0
  let mut rootsChecked := 0
  let mut queries := 0
  for t in [:16] do
    for f in [:625] do
      let p := table t f
      let ret := (ReachReturn.obstruction (lab p) false alphabet alphabet).isNone
      let direct := !(alphabet.any fun a => p.act a false) || alphabet.any fun a => !p.act a true
      unless ret == direct do throw (IO.userError s!"return mismatch {t}")
      let balanced := circuits p
      if ret || same p false true then
        rootsChecked := rootsChecked + 1
        unless balanced == roots p do throw (IO.userError s!"root mismatch {t} {f}")
      let l := AccessMinimum.need p alphabet 2 false 0
      let r := AccessMinimum.need p alphabet 2 false 1
      if balanced then funded := funded + 1
      for b in [:5] do
        for c in [:5] do
          let expected := balanced && l ≤ b && r ≤ c
          let actual ← advance p b c
          unless expected == actual do throw (IO.userError s!"advance mismatch {t} {f} {b} {c}")
          queries := queries + 1
  IO.println s!"{queries} advances, {funded} fundable machines, {rootsChecked} returnable profiles"

def controls : IO Unit := do
  unless clockReturn false && !clockReturn true do
    throw (IO.userError "observable return confused with microscopic return")
  for leak in alphabet do
    let p := AccessWitness.detour leak
    unless settled p false [false,true] && !leak == settled p false [false,false,true] do
      throw (IO.userError "detour mismatch")
    for n in [:8] do
      let v := AccessMinimum.need p alphabet (n+1) false
      unless v 0 == 1 && v 1 == (if leak then n-1 else 0) do
        throw (IO.userError s!"reserve drift {leak} {n}")
  for b in [1:9] do
    let parts := List.range b
    for m in [:2^b] do
      let draws := (parts.map (·+1)).filter fun u => m.testBit u.pred
      let distinguishes := parts.all fun x => ((List.range (b-x)).map (·+1)).all fun r =>
        draws.any fun u => x / u != (x+r) / u
      unless distinguishes == draws.contains 1 do throw (IO.userError s!"probe mismatch {b} {m}")
  IO.println "detours, advance curves and 510 withdrawal menus checked"

end AccessCensus

def main : IO Unit := do
  AccessCensus.controls
  AccessCensus.check

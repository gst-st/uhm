import InternalSignal
set_option autoImplicit false

/-! The local test sees the current stage and evaluates a proposed action
only there. A failed test is a pair of successful transitions that would
make deterministic updating on the return trip impossible. -/
namespace UHM.ActionGate
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer UHM.DualNovelty
open UHM.InvariantLayer UHM.SuccessfulMemory
variable {X : Type} [DecidableEq X] {m : X → X → X} {l s : List X}

/-- A single deterministic update for every successful application in
the stage. The candidate is tested against this semantic contract. -/
def Autonomous (m : X → X → X) (f : X → Bool) (s : List X) :=
  ∃ update : X → Bool → Bool,
    ∀ u ∈ s, ∀ x ∈ s, u ≠ x → update u (f x) = f (m u x)

def testReturn (m : X → X → X) (f : X → Bool) (s : List X) (u : X) :=
  s.all fun x => s.all fun y =>
    decide (u ≠ x → u ≠ y → f (m u x) = f (m u y) → f x = f y)

theorem localSpec (f : X → Bool) (u : X) :
    testReturn m f s u = true ↔
      ∀ x ∈ s, ∀ y ∈ s, u ≠ x → u ≠ y → f (m u x) = f (m u y) → f x = f y := by
  simp only [testReturn,List.all_eq_true,decide_eq_true_iff]

variable (c : Census X) (law : Laws m) {u : X}
include c law
theorem necessary {f : X → Bool} (ss : Stage m s)
    (ok : Autonomous m f s) (allowed : u ∈ s) : testReturn m f s u = true := by
  obtain ⟨d,h,a⟩ := derive c law
  obtain ⟨step,next⟩ := ok
  have back {x : X} (hx : x ∈ s) (ne : u ≠ x) : step u (f (m u x)) = f x := by
    have cl := (closedIff c d h).mp ss.closed _ _ allowed hx
    rw [raw c d h law.self] at cl
    have no : u ≠ m u x := by
      intro eq
      exact ne (law.faithful _ _ u ((law.self u).trans (eq.trans (commute c law u x))))
    rw [next _ allowed _ cl no,reflect c law]
  apply (localSpec _ _).mpr
  intro x hx y hy ux uy eq
  exact (back hx ux).symm.trans ((congrArg (step u) eq).trans (back hy uy))

/-- The law is deterministic on the smallest new closed stage. XOR is
derived here as a witness, never imposed on the test. -/
theorem onboard (st : Stage m l) (u : X) :
    Autonomous m (indicator l) (advance c m l u) := by
  obtain ⟨d,h,a⟩ := derive c law
  let t := advance c m l u
  have cl {p x : X} (hp : p ∈ t) (hx : x ∈ t) : m p x ∈ t := by
    have hit := (closedIff c d h).mp (next c d h a st u).closed p x hp hx
    rwa [raw c d h law.self] at hit
  refine ⟨fun p b => indicator l p ^^ b,?_⟩
  intro p hp x hx ne
  by_cases old : u ∈ l
  · have both := cl hp hx
    simp only [t,advance,ite_eq_left old] at hp hx both
    simp [indicator,hp,hx,both]
  obtain ⟨f,add,off,on⟩ := (separation c d h a st u).mp old
  have same {z : X} (hz : z ∈ t) : indicator l z = f z := by
    by_cases hit : z ∈ l
    · simp [indicator,hit,off z hit]
    have path := ((layer c d h a st old z).mp hz).resolve_left hit
    have eq := (orbitInvariant c d h a add l).mp off _ _ path
    simp [indicator,hit,← eq,on]
  change (indicator l p ^^ indicator l x) = _
  rw [same hp,same hx,same (cl hp hx)]
  have rel := add p x ne
  rw [raw c d h law.self] at rel
  exact rel.symm

theorem denied (ss : Stage m s) (out : u ∉ s) (sub : l ⊆ s)
    (seed : ∃ a, a ∈ l) (extra : ∃ x ∈ s, x ∉ l) :
    testReturn m (indicator l) s u = false := by
  obtain ⟨a,ha⟩ := seed
  obtain ⟨b,hb,new⟩ := extra
  have ax := (outsideProduct c law ss out (sub ha)).1
  have bx := (outsideProduct c law ss out hb).1
  have al : m u a ∉ l := fun hit => ax (sub hit)
  have bl : m u b ∉ l := fun hit => bx (sub hit)
  apply Bool.eq_false_iff.mpr
  intro ok
  have eq := (localSpec _ _).mp ok a (sub ha) b hb
    (fun e => out (e.symm ▸ sub ha)) (fun e => out (e.symm ▸ hb))
    (by simp [indicator,al,bl])
  simp [indicator,ha,new] at eq

/-- Necessity and sufficiency without assuming that a merge-free update
also works on new inputs. Those obligations are discharged by onboard. -/
theorem exactTest (ss : Stage m s) (sub : l ⊆ s)
    (seed : ∃ a, a ∈ l) (aut : Autonomous m (indicator l) s) (u : X) :
    (testReturn m (indicator l) s u = true ↔ Autonomous m (indicator l) (advance c m s u)) ∧
    (testReturn m (indicator l) s u = true ↔ u ∈ s ∨ s ⊆ l) := by
  have classify : testReturn m (indicator l) s u = true → u ∈ s ∨ s ⊆ l := by
    intro ok
    by_cases old : u ∈ s
    · exact .inl old
    right
    intro x hx
    apply Decidable.byContradiction
    intro miss
    rw [denied c law ss old sub seed ⟨_,hx,miss⟩] at ok
    contradiction
  have extend : u ∈ s ∨ s ⊆ l → Autonomous m (indicator l) (advance c m s u) := by
    rintro (hit | same)
    · rwa [advance,ite_eq_left hit]
    have eq : indicator l = indicator s := by
      funext x
      have iff : x ∈ l ↔ x ∈ s := ⟨fun e => sub e,fun e => same e⟩
      simp [indicator,iff]
    rw [eq]
    exact onboard c law ss u
  have back : Autonomous m (indicator l) (advance c m s u) →
      testReturn m (indicator l) s u = true := by
    intro ok
    obtain ⟨d,h,a⟩ := derive c law
    obtain ⟨old,added⟩ := grows c (m := m) s u
    have all := (localSpec _ _).mp (necessary c law (next c d h a ss u) ok added)
    exact (localSpec _ _).mpr (fun x hx y hy => all x (old hx) y (old hy))
  exact ⟨⟨fun ok => extend (classify ok),back⟩,⟨classify,fun ok => back (extend ok)⟩⟩

theorem start (st : Stage m l) (seed : ∃ a, a ∈ l) (u : X) :
    testReturn m (indicator l) l u = true := by
  obtain ⟨a,old⟩ := seed
  have empty := onboard c law st a
  rw [advance,ite_eq_left old] at empty
  exact (exactTest c law st (fun _ h => h) ⟨a,old⟩ empty u).2.mpr (.inr (fun _ h => h))

theorem locked (st : Stage m l) (seed : ∃ a, a ∈ l) (out : u ∉ l) (v : X) :
    testReturn m (indicator l) (advance c m l u) v = true ↔ v ∈ advance c m l u := by
  obtain ⟨d,h,a⟩ := derive c law
  obtain ⟨old,added⟩ := grows c (m := m) l u
  have check := (exactTest c law (next c d h a st u) old seed (onboard c law st u) v).2
  exact check.trans ⟨fun h => h.resolve_right (fun sub => out (sub added)),Or.inl⟩

open Lean Elab Command in
run_cmd
  for decl in [``localSpec, ``necessary, ``onboard, ``denied, ``exactTest, ``start, ``locked] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms localSpec
#print axioms necessary
#print axioms onboard
#print axioms denied
#print axioms exactTest
#print axioms start
#print axioms locked
end UHM.ActionGate

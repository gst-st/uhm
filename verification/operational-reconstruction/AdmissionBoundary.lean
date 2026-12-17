import AdmissionThreshold
set_option autoImplicit false
namespace UHM.AdmissionBoundary
open UHM.ActionFormula UHM.ActionTuples UHM.FreeLayer UHM.FreeLayer.Layer
open UHM.LayerEmbedding UHM.EndogenousActions UHM.AdmissionThreshold
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaRealization (table)
open UHM.ActicaCountermodels (source)
open UHM.DemandModels (enrich)

variable {X Y V : Type} [DecidableEq X] [DecidableEq Y] {m : X → X → X}
    (c : Census X) (base : Laws m) {q : Y → Y → Y} {e : X → Y}

include c base in
/-- Uniform safety of every answer is stronger than availability of
one portable implementation. It is a second, independent bit. -/
theorem confined (f : Request X) :
    generic m f = false ↔
    ∀ (Z : Type) [DecidableEq Z] (p : Z → Z → Z) (j : X → Z),
      Census Z → Laws p → Embeds m p j → ∀ z, passes p j z f = true → ∃ x, j x = z := by
  constructor
  · intro no Z _ p j d law inc z hit
    by_cases old : z ∈ c.states.map j
    · obtain ⟨x,_,eq⟩ := List.mem_map.mp old
      exact ⟨x,eq⟩
    have extra : Extra j z := fun a eq => old (List.mem_map.mpr ⟨a,c.all a,eq.symm⟩)
    rw [ActionFormula.outside d law inc extra,no] at hit
    contradiction
  intro keep
  cases h : generic m f with
  | false => rfl
  | true =>
    obtain ⟨a,eq⟩ := keep (Layer X) (mul m) old (census c) (larger c base) (original m) tip h
    contradiction

omit [DecidableEq X] in
/-- A single old transition with a specified old response rules out
any outsider, even for multivalued methods of answering a request. -/
theorem exactRow (d : Census Y) (law : Laws q) (inc : Embeds m q e) (z : Y) (x y : X) :
    q z (e x) = e y ↔ z = e (m x y) := by
  rw [inc.op,commute d law z]
  constructor
  · intro eq
    rw [← eq,reflect d law]
  intro eq
  rw [eq,reflect d law]

def movesAll (p : Expr X V) : List X → Formula X V
  | [] => .eq p p
  | x :: xs => .both (.neg (.eq (.act p (.known x)) (.known x))) (movesAll p xs)

omit [DecidableEq X] in
theorem tests (v : V → Y) (p : Expr X V) (l : List X) :
    check q e v (movesAll p l) = true ↔ ∀ x ∈ l, q (run q e v p) (e x) ≠ e x := by
  induction l with
  | nil => simp [movesAll,check]
  | cons x xs ih =>
    simp [movesAll,check,run,ih]
    intro _
    by_cases eq : q (run q e v p) (e x) = e x <;> simp [eq]

def fresh (c : Census X) : Formula X (Slots 1) := movesAll (.unknown none) c.states

include base in
theorem oneMore : need c m (fresh c) = some 1 := by
  have no : solve (capacity c.states.length 0) 1 c m (fresh c) ≠ true := by
    intro ok
    obtain ⟨v,hit⟩ := (exactTest c base _ c here (fresh c)).mp ok
    have bad := (tests v (.unknown none) c.states).mp hit
    exact bad _ (c.all (v none)) (base.self _)
  have next : solve (capacity c.states.length 1) 1 c m (fresh c) = true := by
    change solve (2 * c.states.length + 1) 1 c m (fresh c) = true
    rw [← size c,exactTest (census c) (larger c base) _ c (original m)]
    exact ⟨fun _ => tip,(tests _ _ _).mpr (fun _ _ => by intro eq; contradiction)⟩
  unfold need
  rw [earliest,earliest,ite_eq_right no]
  simp only [next,ite_true]

theorem threshold (d : Census Y) (law : Laws q) (inc : Embeds m q e)
    {n : Nat} (policy : Formula X (Slots n) → Prop) :
    SatAll13Act (enrich (source (table (team q n))) policy (outcome q e n)) ↔
      ∀ f, policy f → ∃ k, need c m f = some k ∧ capacity c.states.length k ≤ d.states.length := by
  rw [allPolicies c d law inc]
  exact forall_congr' (fun f => imp_congr_right (fun _ =>
    (exactTest d law n c inc f).trans (atSize c d law inc f)))

include base in
/-- With the *same* maximal policy, the same request and the same
old table, the two Actica models give opposite admission decisions. -/
theorem split :
    let c' := census c
    let issue (n : Nat) := fun f : Formula X (Slots 1) => solve n 1 c m f = true
    SatAll13Act (enrich (source (table (team m 1))) (issue c.states.length)
      (outcome m id 1)) ∧
    SatAll13Act (enrich (source (table (team (mul m) 1))) (issue c'.states.length)
      (outcome (mul m) old 1)) ∧
    ¬ issue c.states.length (fresh c) ∧ issue c'.states.length (fresh c) := by
  refine ⟨(allPolicies c c base here _).mpr (fun _ => id),
    (allPolicies c (census c) (larger c base) (original m) _).mpr (fun _ => id),?_,?_⟩
  · intro ok
    obtain ⟨k,ans,le⟩ := (atSize c c base here _).mp ((exactTest c base _ c here _).mp ok)
    rw [oneMore c base] at ans
    cases Option.some.inj ans
    change 2 * c.states.length + 1 ≤ c.states.length at le
    omega
  exact (exactTest (census c) (larger c base) _ c (original m) _).mpr
    ((atSize c (census c) (larger c base) (original m) _).mpr
      ⟨1,oneMore c base,by rw [size]; exact Nat.le_refl _⟩)

open Lean Elab Command in
run_cmd
  for decl in [``confined, ``exactRow, ``tests, ``oneMore, ``threshold, ``split] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms confined
#print axioms exactRow
#print axioms tests
#print axioms oneMore
#print axioms threshold
#print axioms split
end UHM.AdmissionBoundary

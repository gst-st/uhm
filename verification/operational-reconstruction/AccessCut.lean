import OrderOrganization
set_option autoImplicit false

/-! Keep the whole state space, but admit only commands in the current
stage. Every command can be attempted, including at its own stop. -/
namespace UHM.AccessCut
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer
open UHM.InformationLaws UHM.OrderOrganization
open MathFoundations.Autogeny.ActionObservation

variable {X : Type} [DecidableEq X] {m : X → X → X} {s : List X} {p q x y : X}

def observe (m : X → X → X) (p q : X) (s : List X) :
    System X {u // u ∈ s} Unit Bool :=
  ⟨fun u => m u.val, fun _ => agree m p q⟩

variable (c : Census X) (law : Laws m) (st : Stage m s)
  (diff : p ≠ q) (hp : p ∈ s) (hq : q ∈ s)

omit [DecidableEq X] in
private theorem closed (law : Laws m) (st : Stage m s) (hx : x ∈ s) (hy : y ∈ s) :
    m x y ∈ s :=
  st.closed x ⟨x,hx,law.self x⟩ y hy

include c law in
private theorem send (x y : X) : m (m x y) x = y :=
  (commute c law _ _).trans (reflect c law _ _)

include c law st in
/-- Every allowed attempt preserves both sides of the stage boundary. -/
theorem runMem (p q : X) (w : List {u // u ∈ s}) (x : X) :
    run (observe m p q s) w x ∈ s ↔ x ∈ s := by
  induction w generalizing x with
  | nil => exact Iff.rfl
  | cons u w ih =>
    rw [run,ih]
    change m u.val x ∈ s ↔ x ∈ s
    refine ⟨fun h => ?_,closed law st u.property⟩
    have back := closed law st u.property h
    rwa [reflect c law] at back

include c law diff in
private theorem conflict : agree m p q p = false := by
  rw [Bool.eq_false_iff,Ne,outsideIff c law diff,line c law diff]
  simp

include law st hp hq in
omit [DecidableEq X] in
private theorem containsLine : [p,q,m p q] ⊆ s := by
  simp [hp,hq,closed law st hp hq]

include c law st diff hp hq

/-- Without an agreeing state, the stage is exactly the original line,
up to the order of its members. -/
theorem lineIff :
    (¬ ∃ z ∈ s, agree m p q z = true) ↔ (∀ z, z ∈ s ↔ z ∈ [p,q,m p q]) := by
  simp only [outsideIff c law diff,line c law diff]
  constructor
  · intro none z
    exact ⟨fun hz => Decidable.byContradiction (fun out => none ⟨z,hz,out⟩),
      fun hit => containsLine law st hp hq hit⟩
  rintro all ⟨z,hz,out⟩
  exact out ((all z).mp hz)

theorem outside (out : x ∉ s) (w : List {u // u ∈ s}) :
    agree m p q (run (observe m p q s) w x) = true := by
  rw [outsideIff c law diff,line c law diff]
  exact fun hit => out ((runMem c law st p q w x).mp (containsLine law st hp hq hit))

/-- One attempt suffices to witness membership by an order conflict. -/
theorem insideIff (x : X) :
    x ∈ s ↔ ∃ w, w.length ≤ 1 ∧ agree m p q (run (observe m p q s) w x) = false := by
  constructor
  · intro hx
    refine ⟨[⟨m x p,closed law st hx hp⟩],by simp,?_⟩
    change agree m p q (m (m x p) x) = false
    rw [send c law,conflict c law diff]
  rintro ⟨w,_,off⟩
  apply Decidable.byContradiction
  intro out
  rw [outside c law st diff hp hq out w] at off
  contradiction

theorem membership (eq : Equivalent (observe m p q s) x y) : x ∈ s ↔ y ∈ s := by
  rw [insideIff c law st diff hp hq x,insideIff c law st diff hp hq y]
  exact exists_congr fun w => and_congr Iff.rfl
    (congrArg (· = false) ((equivalent_iff_all_words _ _ _).mp eq () w) |>.to_iff)

omit hq in
/-- Shift the edge from x to y so its first endpoint reads differently
from its label. Attempting the new first endpoint fixes it and sends the
second endpoint to that label. Both commands belong to the stage. -/
theorem two (same : ∃ z ∈ s, agree m p q z = true) (hx : x ∈ s)
    (ne : x ≠ y) :
    ∃ w, w.length ≤ 2 ∧
      agree m p q (run (observe m p q s) w x) ≠ agree m p q (run (observe m p q s) w y) := by
  let b := m x y
  have target : ∃ z ∈ s, agree m p q z ≠ agree m p q b := by
    obtain ⟨z,hz,on⟩ := same
    cases agree m p q b with
    | true => exact ⟨p,hp,by rw [conflict c law diff]; decide⟩
    | false => exact ⟨z,hz,by rw [on]; decide⟩
  obtain ⟨z,hz,opp⟩ := target
  by_cases xz : x = z
  · subst z
    refine ⟨[⟨x,hx⟩],by simp,?_⟩
    change agree m p q (m x x) ≠ agree m p q (m x y)
    rw [law.self]
    exact opp
  obtain ⟨d,h,_⟩ := derive c law
  have bz : b ≠ z := fun e => opp (congrArg _ e.symm)
  have slide : m (m x z) y = m b z :=
    square d h (show Edge m (m x z) x z from ⟨send c law _ _,xz⟩)
      (edge (selfSuccess law.faithful law.self bz)) ⟨send c law _ _,ne⟩
  refine ⟨[⟨m x z,closed law st hx hz⟩,⟨z,hz⟩],by simp,?_⟩
  change agree m p q (m z (m (m x z) x)) ≠ agree m p q (m z (m (m x z) y))
  rw [send c law,law.self,slide,commute c law b z,reflect c law]
  exact opp

theorem resolved (same : ∃ z ∈ s, agree m p q z = true) (x y : X) :
    Equivalent (observe m p q s) x y ↔ x = y ∨ (x ∉ s ∧ y ∉ s) := by
  constructor
  · intro eq
    have side := membership c law st diff hp hq eq
    by_cases hx : x ∈ s
    · left
      apply Decidable.byContradiction
      intro ne
      obtain ⟨w,_,apart⟩ := two c law st diff hp same hx ne
      exact apart ((equivalent_iff_all_words _ _ _).mp eq () w)
    exact .inr ⟨hx,mt side.mpr hx⟩
  rintro (rfl | ⟨hx,hy⟩)
  · exact equivalent_refl _ _
  apply (equivalent_iff_all_words _ _ _).mpr
  exact fun _ w => (outside c law st diff hp hq hx w).trans (outside c law st diff hp hq hy w).symm

theorem unresolved (none : ¬ ∃ z ∈ s, agree m p q z = true) (x y : X) :
    Equivalent (observe m p q s) x y ↔ (x ∈ s ∧ y ∈ s) ∨ (x ∉ s ∧ y ∉ s) := by
  constructor
  · intro eq
    have side := membership c law st diff hp hq eq
    by_cases hx : x ∈ s
    · exact .inl ⟨hx,side.mp hx⟩
    exact .inr ⟨hx,mt side.mpr hx⟩
  have off {a : X} (ha : a ∈ s) (w : List {u // u ∈ s}) :
      agree m p q (run (observe m p q s) w a) = false :=
    Bool.eq_false_iff.mpr fun on => none ⟨_,(runMem c law st p q w a).mpr ha,on⟩
  rw [equivalent_iff_all_words]
  rintro (⟨hx,hy⟩ | ⟨hx,hy⟩) _ w
  · exact (off hx w).trans (off hy w).symm
  exact (outside c law st diff hp hq hx w).trans (outside c law st diff hp hq hy w).symm

open Lean Elab Command in
run_cmd
  for decl in [``runMem, ``lineIff, ``outside, ``insideIff, ``membership, ``two, ``resolved,
      ``unresolved] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms resolved
#print axioms unresolved
end UHM.AccessCut

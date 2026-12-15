import InvariantLayer
set_option autoImplicit false

/-! The old stage, when inhabited, is one orbit of its internal
commands. Every other orbit contains one more point. -/
namespace UHM.OrbitCount
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure UHM.DualNovelty
open OperationalNetwork.ChangeSpectrum (Gap.subsetLength)

variable {X : Type} {m : X → X → X} {l R : List X}

structure Representatives (m : X → X → X) (l R : List X) : Prop where
  apart : R.Pairwise (fun x z => ¬ Orbit m l x z)
  cover : ∀ z, ∃ x ∈ R, Orbit m l x z

variable [DecidableEq X] (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)

/-- List the orbit directly from the old table and one input. -/
def block (c : Census X) (m : X → X → X) (l : List X) (x : X) :=
  if x ∈ l then l else x :: l.map (act c m x)

/-- Retain the last occurrence of each orbit in the supplied list. -/
def select (c : Census X) (m : X → X → X) (l : List X) : List X → List X
  | [] => []
  | x :: w =>
    let r := select c m l w
    if ∃ y ∈ r, x ∈ block c m l y then r else x :: r

include c d h live
theorem equivalence (st : Stage m l) : Equivalence (Orbit m l) := by
  have eqv (x y : X) := (classify c d h live st x y).1
  refine ⟨fun x => (eqv x x).mpr (fun _ _ => rfl),?_,?_⟩
  · intro x y xy
    exact (eqv y x).mpr fun u hu => ((eqv x y).mp xy u hu).symm
  intro x y z xy yz
  exact (eqv x z).mpr fun u hu => ((eqv x y).mp xy u hu).trans ((eqv y z).mp yz u hu)

theorem blockSpec (st : Stage m l) (x : X) :
    (block c m l x).Nodup ∧ ∀ z, z ∈ block c m l x ↔ Orbit m l x z := by
  by_cases old : x ∈ l
  · rw [block,ite_eq_left old]
    refine ⟨st.once,?_⟩
    intro z
    rw [(classify c d h live st x z).2]
    have close := (closedIff c d h).mp st.closed
    refine ⟨fun hz => .inr (close _ _ old hz),?_⟩
    rintro (rfl | hit)
    · exact old
    have hz := close _ _ old hit
    rwa [cancel c d h] at hz
  have once := (next c d h live st x).once
  rw [advance,ite_eq_right old] at once
  rw [block,ite_eq_right old]
  refine ⟨(List.nodup_append.mp once).2.1,?_⟩
  intro z
  rw [List.mem_cons,List.mem_map,(classify c d h live st x z).2]
  refine or_congr eq_comm ?_
  constructor
  · rintro ⟨a,ha,rfl⟩
    rwa [cancel c d h]
  exact fun hz => ⟨_,hz,cancel c d h x z⟩

theorem selectSpec (st : Stage m l) (w : List X) :
    let r := select c m l w
    r.Pairwise (fun x z => ¬ Orbit m l x z) ∧ ∀ z ∈ w, ∃ x ∈ r, Orbit m l x z := by
  have eqv := equivalence c d h live st
  induction w with
  | nil => exact ⟨.nil,fun _ e => False.elim (List.not_mem_nil e)⟩
  | cons x w ih =>
    let r := select c m l w
    obtain ⟨apart,cover⟩ := ih
    simp only [select]
    by_cases hit : ∃ y ∈ r, x ∈ block c m l y
    · rw [ite_eq_left hit]
      refine ⟨apart,?_⟩
      intro z hz
      rcases List.mem_cons.mp hz with rfl | later
      · obtain ⟨y,hy,e⟩ := hit
        exact ⟨y,hy,((blockSpec c d h live st y).2 _).mp e⟩
      exact cover z later
    rw [ite_eq_right hit]
    refine ⟨List.pairwise_cons.mpr ⟨?_,apart⟩,?_⟩
    · intro y hy xy
      exact hit ⟨y,hy,((blockSpec c d h live st y).2 x).mpr (eqv.symm xy)⟩
    intro z hz
    rcases List.mem_cons.mp hz with rfl | later
    · exact ⟨_,List.mem_cons_self,eqv.refl _⟩
    obtain ⟨y,hy,e⟩ := cover z later
    exact ⟨y,List.mem_cons_of_mem _ hy,e⟩

theorem existsRepresentatives (st : Stage m l) : ∃ R, Representatives m l R := by
  obtain ⟨apart,cover⟩ := selectSpec c d h live st c.states
  exact ⟨_,apart,fun z => cover z (c.all z)⟩

/-- Expanding a transversal lists the whole census exactly once. -/
theorem partition (st : Stage m l) (reps : Representatives m l R) :
    (R.flatMap (block c m l)).length = c.states.length := by
  have eqv := equivalence c d h live st
  have once : (R.flatMap (block c m l)).Nodup := by
    refine List.pairwise_flatMap.mpr ⟨fun x _ => (blockSpec c d h live st x).1,?_⟩
    apply reps.apart.imp
    rintro x y ne a ha b hb rfl
    exact ne (eqv.trans (((blockSpec c d h live st x).2 _).mp ha)
      (eqv.symm (((blockSpec c d h live st y).2 _).mp hb)))
  refine Nat.le_antisymm (Gap.subsetLength once (fun {_} _ => c.all _))
    (Gap.subsetLength c.once ?_)
  intro z _
  obtain ⟨x,hx,e⟩ := reps.cover z
  exact List.mem_flatMap.mpr ⟨x,hx,((blockSpec c d h live st x).2 z).mpr e⟩

/-- Only the orbit of an old point needs one extra place in the count.
Pairwise separation ensures this adjustment occurs at most once. -/
theorem blockSum (st : Stage m l) (apart : R.Pairwise (fun x z => ¬ Orbit m l x z)) :
    (R.flatMap (block c m l)).length + (if ∃ x ∈ R, x ∈ l then 1 else 0) =
      (l.length + 1) * R.length := by
  induction R with
  | nil => rfl
  | cons x R ih =>
    obtain ⟨first,tail⟩ := List.pairwise_cons.mp apart
    rw [List.flatMap_cons,List.length_append,List.length_cons,Nat.mul_succ,← ih tail]
    by_cases old : x ∈ l
    · have none : ¬ ∃ y ∈ R, y ∈ l := by
        rintro ⟨y,hy,inside⟩
        exact first y hy (((blockSpec c d h live st x).2 y).mp
          (by rwa [block,ite_eq_left old]))
      rw [ite_eq_right none,ite_eq_left (show ∃ y ∈ x :: R, y ∈ l from
        ⟨x,List.mem_cons_self,old⟩),block,ite_eq_left old]
      omega
    simp only [List.mem_cons,or_and_right,exists_or,exists_eq_left,old,false_or,
      block,ite_false,List.length_cons,List.length_map]
    omega

/-- For a nonempty stage the old points form one short orbit. -/
theorem count (st : Stage m l) (ne : l ≠ []) (reps : Representatives m l R) :
    (l.length + 1) * R.length = c.states.length + 1 := by
  obtain ⟨z,hz⟩ := List.exists_mem_of_ne_nil l ne
  obtain ⟨x,hx,e⟩ := reps.cover z
  have old : x ∈ l := by
    have hit := ((blockSpec c d h live st z).2 x).mpr ((equivalence c d h live st).symm e)
    rwa [block,ite_eq_left hz] at hit
  rw [← blockSum c d h live st reps.apart,partition c d h live st reps,
    ite_eq_left (show ∃ y ∈ R, y ∈ l from ⟨x,hx,old⟩)]

/-- At the empty stage all orbits are singletons. The absent old orbit
must be included separately when counting with the extra point. -/
theorem countAll (st : Stage m l) (reps : Representatives m l R) :
    (l.length + 1) * (R.length + if l = [] then 1 else 0) = c.states.length + 1 := by
  by_cases empty : l = []
  · subst l
    have n := blockSum c d h live st reps.apart
    rw [partition c d h live st reps] at n
    simp at n
    simp [n]
  rw [ite_eq_right empty,Nat.add_zero]
  exact count c d h live st empty reps

open Lean Elab Command in
run_cmd
  for decl in [``equivalence, ``blockSpec, ``selectSpec, ``existsRepresentatives, ``partition,
      ``blockSum, ``count, ``countAll] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms existsRepresentatives
#print axioms count
#print axioms countAll
end UHM.OrbitCount

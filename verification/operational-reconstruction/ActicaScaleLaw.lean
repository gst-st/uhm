import ActicaLawInterval
import ScaleLimit
set_option autoImplicit false

/-! Take both argument positions of the object operation and the
selected update as the context alphabet. Experimental availability
of all these contexts is a separate claim. -/
namespace UHM.ActicaScale
open LawInterval ScaleTail
variable {X Y : Type} (D : Dynamics X)

abbrev step := (experiments D (fun (_ : Unit) (_ : X) => ())).step

theorem congruent : Congruent D (Tail (step D)) := by
  refine ⟨Tail.eqv _,?_,?_⟩
  · intro a b x y h e
    exact (Tail.eqv _).trans (h.step (.right x)) (e.step (.left b))
  · exact fun _ _ h => h.step .renew

abbrev reduced := (congruent D).quotient

theorem preserves : Preserves D (reduced D) (label (step D)) :=
  descends (congruent D)

def perm (f : X → X) := Function.Injective f ∧ Function.Surjective f

/-- On a nonempty carrier the first two clauses say precisely
that the binary operation is a quasigroup. No associativity. -/
def Latin (D : Dynamics X) :=
  (∀ a, perm (D.act a)) ∧ (∀ x, perm (fun a => D.act a x)) ∧ perm D.update

theorem law {xs : List X} (cover : ∀ x, x ∈ xs) :
    Common (step D) ↔ Latin (reduced D) := by
  rw [permutation cover]
  constructor
  · intro h
    refine ⟨?_,?_,h .renew⟩
    · intro a
      induction a using Quotient.ind with
      | _ x => exact h (.left x)
    · intro a
      induction a using Quotient.ind with
      | _ x => exact h (.right x)
  · rintro ⟨l,r,u⟩ m
    cases m with
    | left a => exact l (label (step D) a)
    | right x => exact r (label (step D) x)
    | renew => exact u

def menu (xs : List X) (cover : ∀ x, x ∈ xs) : Menu (Move X) where
  letters := .renew :: xs.map Move.left ++ xs.map Move.right
  cover a := by
    cases a with
    | left x => simp [cover x]
    | right x => simp [cover x]
    | renew => simp

theorem classification [DecidableEq X] {xs : List X} (cover : ∀ x, x ∈ xs) :
    (∃ n, Flat (step D) n) ↔ Latin (reduced D) := by
  rw [ScaleTail.classification (menu xs cover) .renew cover,flat .renew,
    ← (Menu.depth (menu xs cover) _ xs cover).limit, law D cover]

/-- If one context can be repeated without merging, any common
partition is discrete on the original carrier. -/
theorem obstruction (a : Move X) (h : Function.Injective (step D a))
    (same : Common (step D)) {x y : X} (someWord : Can (step D) x y) : x = y :=
  persistent a h (same someWord)

/-- Every homomorphism to a cancellable system forgets at least
the tail. If the limit exists, this is the finest such quotient. -/
theorem factor {G : Dynamics Y} {q : X → Y} (Q : Preserves D G q) (lat : Latin G) :
    ∃ h : Core (step D) → Y, Preserves (reduced D) G h ∧
      (∀ x, h (label (step D) x) = q x) ∧
      ∀ h' : Core (step D) → Y, (∀ x, h' (label (step D) x) = q x) → ∀ z, h' z = h z := by
  let g : Move X → Y → Y
    | .left a => G.act (q a)
    | .right x => fun a => G.act a (q x)
    | .renew => G.update
  have m : ∀ a x, q (step D a x) = g a (q x) := by
    intro a z
    cases a with
    | left a => exact Q.act a z
    | right x => exact Q.act z x
    | renew => exact Q.update z
  have inj : ∀ a, Function.Injective (g a) := by
    intro a
    cases a with
    | left a => exact (lat.1 (q a)).1
    | right x => exact (lat.2.1 (q x)).1
    | renew => exact lat.2.2.1
  obtain ⟨h,on,unique⟩ := universal g q m inj .renew
  refine ⟨h,⟨?_,?_⟩,on,unique⟩
  · intro a x
    induction a using Quotient.ind with
    | _ i =>
      induction x using Quotient.ind with
      | _ j =>
        change h (label (step D) (D.act i j)) = G.act (h (label (step D) i)) (h (label (step D) j))
        rw [on,on,on,Q.act]
  · intro x
    induction x using Quotient.ind with
    | _ j =>
      change h (label (step D) (D.update j)) = G.update (h (label (step D) j))
      rw [on,on,Q.update]

section Extensions
variable {H : Type} (p : Y → Y → H) (r : Y → H) (G : Dynamics Y)

/-- Vary the payload carrier and both writing rules independently. -/
def extend : Dynamics (Y × H) where
  act a x := (G.act a.1 x.1,p a.1 x.1)
  update x := (G.update x.1,r x.1)

theorem project : Preserves (extend p r G) G Prod.fst := ⟨fun _ _ => rfl,fun _ => rfl⟩

theorem family (lat : Latin G) (x y : Y × H) :
    Tail (step (extend p r G)) x y ↔ x.1 = y.1 := by
  constructor
  · obtain ⟨h,_,e,_⟩ := factor _ (project p r G) lat
    exact fun t => (e x).symm.trans ((congrArg h (label_eq.mpr t)).trans (e y))
  · intro e
    refine ⟨1,succ.mpr ?_⟩
    intro a
    apply zero.mpr
    cases a <;> simp [step,experiments,extend,e]

theorem converge (lat : Latin G) : Common (step (extend p r G)) := by
  rw [collapse_iff]
  intro a x y e
  have same := (family p r G lat _ _).mp e
  apply (family p r G lat _ _).mpr
  cases a with
  | left i => exact (lat.1 i.1).1 same
  | right j => exact (lat.2.1 j.1).1 same
  | renew => exact lat.2.2.1 same

/-- The family reaches its common partition after one step even on an
infinite carrier and with an arbitrary nonempty register. -/
theorem one_step (lat : Latin G) : Flat (step (extend p r G)) 1 := by
  apply (uniform_iff .renew).mpr
  refine ⟨converge p r G lat,?_⟩
  intro x y e
  have same := (family p r G lat x y).mp ⟨2,e⟩
  apply succ.mpr
  intro a
  apply zero.mpr
  cases a <;> simp [step,experiments,extend,same]

end Extensions
end UHM.ActicaScale

import ActicaBranchFlux
set_option autoImplicit false

/-! Sharpness of the symmetry constraint. On a returning, reflected
orbit, even for an otherwise arbitrary driver, one count is free.
The actual two-port dynamics realizes the entire rational family. -/
namespace UHM.BranchClass
open MathFoundations.Autogeny BranchDriver BranchCounts BranchLaw BranchExecution
open ActionFrequency (hits Limit)

universe u
variable {X : Type u} (D J : X → X) (emit : X → Bool)
def word (lag : Nat) (i j : Bool) (x : X) : Bool :=
  decide (emit x = i ∧ emit (Nat.repeat D lag x) = j)

theorem table (x : X) {p h : Nat} (hp : 0 < p)
    (cyc : Nat.repeat D p x = x) (comm : ∀ y, J (D y) = D (J y))
    (rev : ∀ y, emit (J y) = !(emit y)) (phase : J x = Nat.repeat D h x) (lag : Nat) :
    ∃ a b, p = a+b+(a+b) ∧
      ∀ i j, Limit D (word D emit lag i j) x (if i = j then a else b) p := by
  let C := fun i j => hits D (word D emit lag i j) x p
  have move (y : X) : J (Nat.repeat D lag y) = Nat.repeat D lag (J y) := by
    induction lag with
    | zero => rfl
    | succ n ih => exact (comm _).trans (congrArg D ih)
  have twin (i j : Bool) : C i j = C (!i) (!j) := by
    have e (y : X) : word D emit lag i j (J y) = word D emit lag (!i) (!j) y := by
      unfold word
      rw [← move,rev,rev]
      cases emit y <;> cases emit (Nat.repeat D lag y) <;> cases i <;> cases j <;> decide
    exact (ActionFrequency.mirror D _ x cyc J comm phase).symm.trans
      (ActionFrequency.same D _ x _ e p)
  have sum (y : X) (n : Nat) :
      hits D (word D emit lag true true) y n + hits D (word D emit lag true false) y n =
      hits D emit y n := by
    have dis (z : X) : word D emit lag true true z = true →
        word D emit lag true false z = false := by
      unfold word
      cases emit z <;> cases emit (Nat.repeat D lag z) <;> decide
    rw [← ActionFrequency.disjoint D _ y _ dis n]
    apply ActionFrequency.same
    intro z
    unfold word
    cases emit z <;> cases emit (Nat.repeat D lag z) <;> decide
  refine ⟨C true true,C true false,?_,?_⟩
  · have a := ActionFrequency.balanced D emit x cyc J comm phase rev
    unfold C
    rw [sum x p]
    omega
  · intro i j
    have u := ActionFrequency.frequency D (word D emit lag i j) x hp cyc
    change Limit D _ x (C i j) p at u
    cases i <;> cases j
    · rw [twin] at u; exact u
    · rw [twin] at u; exact u
    · exact u
    · exact u

/-- A physical realization of the whole table, including the
identically calibrated response law. No cycle is selected by fitting
a meter reading. This existence statement ranges over preparations
and delays. -/
theorem complete (a b : Nat) (h : 0 < a+b) (d : Scale) :
    ∃ s : Stock, s.left ≠ s.right ∧
      (∀ i j, Limit tick (pairEvent b i j) s (if i = j then a else b) (a+b+(a+b))) ∧
      Limit tick (event d b 22) s a (a+b+(a+b)) ∧
      Limit tick (event d b 24) s (b+b) (a+b+(a+b)) ∧
      Limit tick (event d b 26) s a (a+b+(a+b)) := by
  let s : Stock := ⟨a+b,0,0⟩
  have w : width s = a+b := by simp [s,width]
  have ne : s.left ≠ s.right := Nat.ne_of_gt h
  have hk : b ≤ width s := by omega
  refine ⟨s,ne,fun i j => ?_,?_⟩
  · have v := ActionFrequency.frequency tick (pairEvent b i j) s (by omega) (cycle s ne)
    rw [joint s ne hk,w,Nat.add_sub_cancel] at v
    exact v
  · have l := law d s ne hk
    dsimp only at l
    rw [w,Nat.add_sub_cancel] at l
    exact l

end UHM.BranchClass

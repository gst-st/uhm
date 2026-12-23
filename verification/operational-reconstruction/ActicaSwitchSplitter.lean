import ActicaSwitchBound
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

/- Two nonnegative channels are measured by the same double-pass
protocol. No amplitude interpretation or sampling law is used. -/

structure Split (q p n : List A → Int) (s : A → List A) : Prop where
  yes : Experiment p
  no : Experiment n
  conserve : ∀ a b, effect p [a] [b] + effect n [a] [b] = effect q [a] [b]
  reject : ∀ a, sq n ([a] ++ s a) = 0
  accept : ∀ a, separation p [a] (s a) = 0

variable {p n : List A → Int} (h : Experiment q) (f : Split q p n s)
include h f

theorem conserve (x y : List A) :
    effect p x y + effect n x y = effect q x y := by
  refine lift₂ (f := fun x y => effect p x y + effect n x y) (g := effect q)
    (by simp [effect,h.zero,f.yes.zero,f.no.zero]) (by simp [effect,h.zero,f.yes.zero,f.no.zero])
    ?_ ?_ f.conserve x y
  · intro a v w u e
    rw [consL f.yes,consL f.no,consL h]
    omega
  intro b v w u e
  rw [consR f.yes,consR f.no,consR h]
  omega

omit h f in
theorem dark (k : Experiment q) {z : List A} (e : sq q z = 0) (x : List A) :
    effect q z x = 0 := by
  have all := (k.flat z).mp e
  have m := all []
  rw [List.append_nil,k.zero] at m
  rw [effect,all,m,Int.sub_zero,Int.sub_self]

omit h in
theorem contrastLaw (x y : List A) :
    effect p (wire s x) y = effect p x y ∧ effect n (wire s x) y = -effect n x y := by
  induction x with
  | nil => simp [wire,effect,f.yes.zero,f.no.zero]
  | cons a v ih =>
    have yes := (f.yes.sameRows [a] (s a)).mpr
      ((f.yes.zeroIff [a] (s a)).mp (f.accept a)) y
    have no := dark f.no (f.reject a) y
    rw [f.no.left] at no
    rw [head f.yes,head f.no,consL f.yes,consL f.no,ih.1,ih.2]
    exact ⟨by omega,by omega⟩

/-- The two channel forms are unique, including off-diagonal tests. -/
theorem splitLaw (x y : List A) :
    2 * effect p x y = effect q x y + effect q (wire s x) y ∧
    2 * effect n x y = effect q x y - effect q (wire s x) y := by
  have a := conserve h f x y
  have b := conserve h f (wire s x) y
  rw [(contrastLaw f x y).1,(contrastLaw f x y).2] at b
  exact ⟨by omega,by omega⟩

theorem weights (x : List A) :
    sq p x + sq n x = sq q x ∧
    2 * sq p x = sq q x + observe q s x ∧
    2 * sq n x = sq q x - observe q s x :=
  ⟨conserve h f x x,splitLaw h f x x⟩

/-- The two dark tests alone with conservation already force calibration
of the switch. In particular, reciprocity is a conclusion here. -/
theorem calibration : SwitchTest q s := by
  have row (x y : List A) := conserve h f (wire s x) y
  have col (x y : List A) : effect p x (wire s y) = effect p x y ∧
      effect n x (wire s y) = -effect n x y := by
    rw [f.yes.symm,f.no.symm,(contrastLaw f y x).1,(contrastLaw f y x).2,
        f.yes.symm y,f.no.symm y]
    exact ⟨rfl,rfl⟩
  constructor <;> intro a b <;> rw [← one s a,← one s b]
  · rw [← row,← conserve h f,(contrastLaw f _ _).1,(contrastLaw f _ _).2,
        (col _ _).1,(col _ _).2,Int.neg_neg]
  rw [← row,← conserve h f,(contrastLaw f _ _).1,(contrastLaw f _ _).2,
    (col _ _).1,(col _ _).2]

theorem balancedIff :
    Independent q s t ↔ ∀ x : List A, x.length ≤ 2 →
      effect p x (wire t x) = effect n x (wire t x) := by
  have diff (x : List A) := conserve h f (wire s x) (wire t x)
  constructor
  · intro m x len
    have k := diff x
    rw [(contrastLaw f _ _).1,(contrastLaw f _ _).2,short h m x len] at k
    omega
  intro a x len
  have k := diff x
  rw [(contrastLaw f _ _).1,(contrastLaw f _ _).2,a x len] at k
  rw [h.plus]
  omega

end UHM.Switch

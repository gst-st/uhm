import ActicaSwitchBound
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

/-- A relative phase can be compared without assuming complex scalars.
The pair is the real part and the reading in quadrature. -/
def pair (q : List A → Int) (s t : A → List A) (x y : List A) :=
  (effect q x y, effect q (wire s (wire t x)) y)

variable (h : Experiment q)
include h

theorem shift (x y z : List A) :
    separation q (x ++ z) (y ++ z) = separation q x y := by
  rw [separation,separation,h.plus,h.plus,h.left,h.right,h.right,h.symm z y]
  unfold sq
  omega

theorem reflect (l : SwitchTest q s) (x y : List A) :
    separation q (wire s x) (wire s y) = separation q x y := by
  rw [separation,separation,size h l,size h l,iso h l]

/-- Every positive direction forces unbounded growth on the raw port.
This obstruction precedes any choice of switches. -/
theorem over (x : List A) (active : 0 < sq q x) (cap : Int) :
    ∃ w, cap < q w := by
  obtain ⟨floor,low⟩ := h.bounded
  let n := max 1 (cap-2*floor+1)
  have lo : 1 ≤ n := by unfold n; omega
  obtain ⟨u,row⟩ := h.signed x n
  have left : n ≤ sq q x * n := by
    simpa only [Int.one_mul] using Int.mul_le_mul_of_nonneg_right
      (show 1 ≤ sq q x by omega) (show 0 ≤ n by omega)
  have right : sq q x * n ≤ sq q x * n * n := by
    simpa only [Int.mul_one] using Int.mul_le_mul_of_nonneg_left lo
      (show 0 ≤ sq q x * n by omega)
  have e := h.normMul row
  change q (u ++ u) - q u - q u = _ at e
  have := low u
  have up : cap-2*floor+1 ≤ n := by unfold n; omega
  exact ⟨u ++ u,by omega⟩

theorem boundedIff :
    (∃ cap, ∀ w, q w ≤ cap) ↔ ∀ w, q w = 0 := by
  constructor
  · rintro ⟨cap,b⟩ w
    have e : sq q w = 0 := by
      have pos : 0 ≤ sq q w := h.positive w
      by_cases a : 0 < sq q w
      · obtain ⟨z,k⟩ := over h w a cap
        exact False.elim ((Int.not_lt.mpr (b z)) k)
      omega
    simpa only [List.append_nil,h.zero] using (h.flat w).mp e []
  exact fun z => ⟨0,fun w => Int.le_of_eq (z w)⟩

theorem finite (xs : List Int) (all : ∀ w, q w ∈ xs) (w : List A) : q w = 0 := by
  have b : ∃ cap, ∀ i ∈ xs, i ≤ cap := by
    clear all
    induction xs with
    | nil => exact ⟨0,by simp⟩
    | cons i js ih =>
      obtain ⟨m,ok⟩ := ih
      refine ⟨max i m,fun j k => ?_⟩
      rcases List.mem_cons.mp k with rfl|mem
      · omega
      have := ok j mem
      omega
  obtain ⟨c,v⟩ := b
  exact (boundedIff h).mp ⟨c,fun z => v _ (all z)⟩ w

variable (l : SwitchTest q s) (r : SwitchTest q t) (m : Independent q s t)
include l r m

theorem rotate (x y : List A) :
    pair q s t (wire s (wire t x)) y = ((pair q s t x y).2,-(pair q s t x y).1) :=
  Prod.ext rfl ((quarterIff h l r).mp ((orderIff h l r).mp m) x y)

theorem hermitian (x y : List A) :
    pair q s t y x = ((pair q s t x y).1,-(pair q s t x y).2) := by
  unfold pair
  rw [converse h l r m y x,h.symm y x,h.symm y]

/-- The very switches producing this phase reverse its orientation.
Treating them as complex-linear for that phase would erase all signal. -/
theorem reverse (x y : List A) :
    effect q (wire s (wire t (wire t x))) (wire t y) =
      -effect q (wire s (wire t x)) y := by
  rw [(orderIff h l r).mp m (wire t x),iso h r]

theorem noScalar (x : List A)
    (linear : ∀ y, effect q (wire s (wire t (wire t x))) y =
      effect q (wire t (wire s (wire t x))) y) : sq q x = 0 := by
  have z := reverse h l r m x (wire s (wire t x))
  rw [linear,iso h r,iso h l,iso h r] at z
  unfold sq
  omega

theorem gap (x : List A) :
    separation q (wire s (wire t x)) (wire t (wire s x)) = 4 * sq q x := by
  rw [separation, size h l, size h r, size h r, size h l, (orderIff h l r).mp m,
     iso h r,iso h l]
  unfold sq
  omega

theorem undoOrder (x : List A) : Undo q (wire s (wire t x)) (wire t (wire s x)) := by
  intro a b
  apply (h.sameRows _ _).mp
  intro z
  rw [h.left,h.left,(orderIff h l r).mp m]
  omega

end UHM.Switch

import InquiryCofinal
set_option autoImplicit false

/-! Compare a closed update D with an activation A. R x y says x
supports y. All estimates are in the preorder, never in elapsed time.
Equivariance is required only up to mutual support. -/
namespace OperationalNetwork.Inquiry.Carry
open Cofinal

variable {X : Type} {R : X → X → Prop} {A D : X → X} {a : X}
abbrev orbit (A : X → X) (a : X) (n : Nat) := Nat.repeat A n a
def Preserves (R : X → X → Prop) (F : X → X) :=
  ∀ ⦃x y⦄, R x y → R (F x) (F y)

structure Calibration (R : X → X → Prop) (A D : X → X) (a : X) : Prop where
  ref : Chain R (orbit A a)
  monoA : Preserves R A
  monoD : Preserves R D
  down : R (D a) a
  left : ∀ x, R (D (A x)) (A (D x))
  right : ∀ x, R (A (D x)) (D (A x))

local notation "c" => orbit A a
local notation "d" => orbit D a

theorem advance (h : Calibration R A D a) (n : Nat) : R (d (n+1)) (d n) := by
  induction n with
  | zero => exact h.down
  | succ n ih => exact h.monoD ih

/-- Transport a finite trial, of arbitrary duration, to any stage. -/
theorem slide (h : Calibration R A D a) (x : X) (p : Nat) :
    R (orbit D (A x) p) (A (orbit D x p)) := by
  induction p with
  | zero => exact h.ref.refl _
  | succ p ih => exact h.ref.trans (h.monoD ih) (h.left _)

theorem block (h : Calibration R A D a) {p : Nat} (hit : R (d p) (c 1))
    (n : Nat) : R (d (p*n)) (c n) := by
  induction n with
  | zero => rw [Nat.mul_zero]; exact h.ref.refl _
  | succ n ih =>
    have go (m : Nat) : R (d (p*n+m)) (orbit D (c n) m) := by
      induction m with
      | zero => exact ih
      | succ _ prev => exact h.monoD prev
    have trial (j : Nat) : R (orbit D (c j) p) (c (j+1)) := by
      induction j with
      | zero => exact hit
      | succ j prev => exact h.ref.trans (slide h (c j) p) (h.monoA prev)
    rw [Nat.mul_succ]
    exact h.ref.trans (go p) (trial n)

theorem cap (h : Calibration R A D a) {b : Nat} (top : R (c b) (D a))
    (n : Nat) : R (c (n*b)) (d n) := by
  have one (m : Nat) : R (c (m+b)) (D (c m)) := by
    induction m with
    | zero => rw [Nat.zero_add]; exact top
    | succ m ih =>
      rw [Nat.succ_add]
      exact h.ref.trans (h.monoA ih) (h.right _)
  induction n with
  | zero => rw [Nat.zero_mul]; exact h.ref.refl _
  | succ n ih =>
    rw [Nat.succ_mul]
    exact h.ref.trans (one _) (h.monoD ih)

theorem pilot (h : Calibration R A D a) :
    Covers R c d ↔ ∃ p, R (d p) (c 1) :=
  ⟨fun all => all 1,fun ⟨p,hit⟩ n => ⟨p*n,block h hit n⟩⟩

theorem support (h : Calibration R A D a) :
    (∀ x, Support R c x ↔ Support R d x) ↔
      (∃ p, R (d p) (c 1)) ∧ (∃ b, R (c b) (D a)) := by
  constructor
  · intro same
    exact ⟨(same (c 1)).mp ⟨1,h.ref.refl _⟩,(same (D a)).mpr ⟨1,h.ref.refl _⟩⟩
  rintro ⟨⟨p,hit⟩,⟨b,top⟩⟩ x
  exact ⟨fun ⟨n,e⟩ => ⟨p*n,h.ref.trans (block h hit n) e⟩,
    fun ⟨n,e⟩ => ⟨n*b,h.ref.trans (cap h top n) e⟩⟩

/-- A present-state question for every cut. The before/after
distinction is witnessed by arrows, with no clock in the state. -/
theorem cuts (h : Calibration R A D a) {p b : Nat}
    (hit : R (d p) (c 1)) (top : R (c b) (D a)) (i j : Nat) :
    R (d i) (d j) ↔ j ≤ i := by
  constructor
  · intro e
    apply Nat.le_of_not_gt
    intro lt
    exact no_repeat_observed (E := fun x y => R y x) (D := D) h.ref
      (fun _ => rfl) ((pilot h).mpr ⟨p,hit⟩)
      (fun n => ⟨n*b,cap h top n⟩) (fun r => h.monoD r)
      (fun r _ q => h.ref.trans r q) lt e
  intro le
  induction le with
  | refl => exact h.ref.refl _
  | step _ ih => exact h.ref.trans (advance h _) ih

theorem no_flat (h : Calibration R A D a) {p b : Nat}
    (hit : R (d p) (c 1)) (top : R (c b) (D a)) (n : Nat) :
    d (n+1) ≠ d n := by
  intro eq
  exact Nat.not_succ_le_self n ((cuts h hit top n (n+1)).mp (eq ▸ h.ref.refl _))

end OperationalNetwork.Inquiry.Carry

import ActicaTraceControls
set_option autoImplicit false

/-! How much compatibility with the action can be imposed? Equivariance
of one activation is enough for transport. Imposing it indiscriminately
on a family of surjective, distinguishable actions forces a fixed diagonal. -/
namespace UHM.Covariance
open OperationalNetwork.Inquiry
open Carry

variable {X : Type} {m : X → X → X} {A : X → X} {R : X → X → Prop} {a : X}

def Respects (m : X → X → X) (A : X → X) :=
  ∀ x y, A (m x y) = m (A x) (A y)

def SameOnImage (m : X → X → X) (x : X) :=
  ∀ y, m x (m x y) = m (m x x) (m x y)

theorem visible_iff (x : X) (onto : Function.Surjective (m x)) :
    SameOnImage m x ↔ m x = m (m x x) := by
  constructor
  · intro h
    funext z
    obtain ⟨y,rfl⟩ := onto z
    exact h y
  exact fun eq y => congrFun eq _

/-- Only the comparison at address x matters. Separation may be
restricted to the pair x and m x x. -/
theorem rest (x : X) (onto : Function.Surjective (m x))
    (separate : m x = m (m x x) → x = m x x) :
    SameOnImage m x ↔ m x x = x := by
  refine ⟨fun h => (separate ((visible_iff x onto).mp h)).symm,?_⟩
  exact fun h y => congrFun (congrArg m h.symm) _

theorem universal (onto : ∀ x, Function.Surjective (m x))
    (faithful : Function.Injective m)
    (law : ∀ x, Respects m (m x)) (x : X) : m x x = x :=
  (rest x (onto x) (fun h => faithful h)).mp (law x x)

/-- When the activation has its own internal address, the address
itself cannot be a finite stage of its strictly growing orbit. -/
theorem outside (h : Cofinal.Chain R (orbit A a))
    (u : X) (named : m u = A) (law : Respects m A)
    (onto : Function.Surjective A) (faithful : Function.Injective m) (n : Nat) :
    orbit A a n ≠ u := by
  have own : m u u = u := (rest u (named.symm ▸ onto) (fun e => faithful e)).mp
    (by rw [← named] at law; exact law u)
  have fix : A u = u := (congrFun named u).symm.trans own
  intro hit
  have cover : Cofinal.Covers R (orbit A a) (orbit A a) := fun i => ⟨i,h.refl _⟩
  have apart := Cofinal.no_repeat (D := A) h (fun _ => rfl) cover cover
    (Nat.lt_succ_self n)
  exact apart (((congrArg A hit).trans fix).trans hit.symm)

theorem calibrate (chain : Cofinal.Chain R (orbit A a)) (mono : Preserves R A)
    (joint : ∀ ⦃x y u v⦄, R x y → R u v → R (m x u) (m y v))
    (first : R (m a a) a) (law : Respects m A) :
    Calibration R A (fun x => m x x) a := by
  refine ⟨chain,mono,fun _ _ h => joint h h,first,?_,?_⟩
  · intro x
    rw [law x x]
    exact chain.refl _
  · intro x
    rw [law x x]
    exact chain.refl _

section Control
open Threshold Point FirstSource

theorem shift_respects (k : Int) : Respects (model k).act (shift 1) := by
  intro x y
  change shift 1 (law k x y) = law k (shift 1 x) (shift 1 y)
  cases x with
  | high => rfl
  | low => rfl
  | cell i =>
    cases y with
    | low => rfl
    | high => rfl
    | cell j =>
      simp only [law,applyAt,shift]
      split <;> split <;> simp_all <;> omega

theorem shift_onto : Function.Surjective (shift 1) :=
  fun x => ⟨shift (-1) x,restore 1 x⟩

theorem at_zero : ¬ SameOnImage (model 1).act (cell 0) := by
  intro same
  have bad : cell 1 = cell 2 := same (cell 0)
  exact (by decide : (1 : Int) ≠ 2) (Point.cell.inj bad)

theorem example_law :
    Respects (model 1).act ((model 1).act high) ∧
    ¬ Respects (model 1).act ((model 1).act (cell 0)) ∧
    Function.Injective (model 1).act ∧
    (∀ n, Carry.orbit (shift 1) anchor n ≠ high) :=
  ⟨shift_respects 1,fun h => at_zero (h (cell 0)),different_programs 1,
   outside TraceControls.calibrated.ref high
     (show (model 1).act high = shift 1 from rfl) (shift_respects 1)
     shift_onto (different_programs 1)⟩
end Control
end UHM.Covariance

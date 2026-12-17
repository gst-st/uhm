import InquiryThreshold
set_option autoImplicit false

/-! A history records successive opportunities, not durations. A dead end
is padded by its last state. Padding does not create an event. No fairness
or selected path is implicit in the relation. -/
namespace OperationalNetwork.Inquiry.Occurrence

variable {X : Type} (R : X → X → Prop) (x : X)

def Complete (f : Nat → X) :=
  f 0 = x ∧ ∀ i, R (f i) (f (i+1)) ∨ ((∀ y, ¬ R (f i) y) ∧ f (i+1) = f i)

def Inevitable :=
  (∃ f, Complete R x f) ∧ ∀ f, Complete R x f → ∃ n, f n ≠ x

theorem rest :
    Complete R x (fun _ => x) ↔ R x x ∨ ∀ y, ¬ R x y := by
  constructor
  · intro h
    exact (h.2 0).imp_right And.left
  · intro h
    exact ⟨rfl,fun _ => h.imp_right (fun dead => ⟨dead,rfl⟩)⟩

/-- A full state includes any timer or remaining allowance. In a
homogeneous relation one available self-loop can be repeated forever. -/
theorem criterion :
    Inevitable R x ↔ (∃ f, Complete R x f) ∧ (∃ y, R x y) ∧ ¬ R x x := by
  constructor
  · rintro ⟨⟨f,h⟩,every⟩
    have moving (p : R x x ∨ ∀ y, ¬ R x y) : False := by
      obtain ⟨_,bad⟩ := every _ ((rest R x).mpr p)
      exact bad rfl
    refine ⟨⟨f,h⟩,?_,fun loop => moving (.inl loop)⟩
    have step := h.2 0
    rw [h.1] at step
    exact ⟨f 1,step.resolve_right (fun idle => moving (.inr idle.1))⟩
  · rintro ⟨existsRun,⟨y,live⟩,noLoop⟩
    refine ⟨existsRun,fun f h => ⟨1,?_⟩⟩
    have step := h.2 0
    rw [h.1] at step
    intro same
    exact noLoop (same ▸ step.resolve_right (fun idle => idle.1 y live))

variable (D : X → X)
def execute (x y : X) := y = D x
def mayWait (x y : X) := y = x ∨ y = D x

theorem pure_run : Complete (execute D) x (fun n => Nat.repeat D n x) :=
  ⟨rfl,fun _ => .inl rfl⟩

theorem execution : Inevitable (execute D) x ↔ D x ≠ x := by
  rw [criterion]
  exact ⟨fun h eq => h.2.2 eq.symm,
    fun move => ⟨⟨_,pure_run x D⟩,⟨D x,rfl⟩,fun h => move (Eq.symm h)⟩⟩

theorem waiting :
    Complete (mayWait D) x (fun n => Nat.repeat D n x) ∧
    Complete (mayWait D) x (fun _ => x) ∧ ¬ Inevitable (mayWait D) x :=
  ⟨⟨rfl,fun _ => .inl (.inr rfl)⟩,(rest _ _).mpr (.inl (.inl rfl)),
    fun h => ((criterion _ _).mp h).2.2 (.inl rfl)⟩

/-- Every finite delay has the very same eventual response. -/
def delayed (n i : Nat) := Nat.repeat D (i-n) x

theorem arbitrary_delay (n : Nat) :
    Complete (mayWait D) x (delayed x D n) ∧ (∀ i, i ≤ n → delayed x D n i = x) ∧
    ∀ j, delayed x D n (n+j) = Nat.repeat D j x := by
  have before (i : Nat) (le : i ≤ n) : delayed x D n i = x := by
    rw [delayed,Nat.sub_eq_zero_of_le le]
    rfl
  refine ⟨⟨before 0 (Nat.zero_le _),fun i => .inl ?_⟩, before,fun j => ?_⟩
  · by_cases lt : i < n
    · exact .inl ((before _ lt).trans (before _ (Nat.le_of_lt lt)).symm)
    right
    unfold delayed
    rw [show i+1-n = (i-n)+1 by omega]
    rfl
  · rw [delayed,Nat.add_sub_cancel_left]

/-- A finite observation prefix cannot exclude permanent rest merely
because only finite delays were observed in other histories. -/
theorem indistinguishable (n : Nat) (change : D x ≠ x) :
    ∃ f g, Complete (mayWait D) x f ∧ Complete (mayWait D) x g ∧
      (∀ i, i ≤ n → f i = g i) ∧ f (n+1) ≠ g (n+1) ∧ ∀ i, g i = x := by
  obtain ⟨run,before,after⟩ := arbitrary_delay x D n
  exact ⟨_,_,run,(waiting x D).2.1,before,fun eq => change ((after 1).symm.trans eq),fun _ => rfl⟩

open Threshold Point

theorem same_machine (i : Int) :
    Inevitable (execute (closed 1)) (cell i) ∧ ¬ Inevitable (mayWait (closed 1)) (cell i) :=
  ⟨(execution _ _).mpr (by rw [active]; simp [shift]; omega),(waiting _ _).2.2⟩

end OperationalNetwork.Inquiry.Occurrence

import MathFoundations.Autogeny.ActionObservation
set_option autoImplicit false

/-! Directional comparison by the declared positive answers. Both states
receive the very same continuation and the very same final question.
The only initial comparison is on present readings. -/
namespace UHM.YardstickOrder
open MathFoundations.Autogeny.ActionObservation

universe s a i
variable {X : Type s} {A : Type a} {I : Type i} (S : System X A I Bool)

def Keeps (u v : X) := ∀ w i, S.read i (run S w v) = true → S.read i (run S w u) = true

def Loss (u v : X) (w : List A) (i : I) :=
  S.read i (run S w v) = true ∧ S.read i (run S w u) = false

def Now (u v : X) := ∀ i, S.read i v = true → S.read i u = true

def revise (R : X → X → Prop) (u v : X) :=
  R u v ∧ ∀ b, R (S.step b u) (S.step b v)

def Stage : Nat → X → X → Prop
  | 0 => Now S
  | n+1 => revise S (Stage n)

/-- No closure beyond the generated probes has to be postulated. -/
theorem generated (u v : X) :
    Keeps S u v ↔ ∀ f, Closure S f → f v = true → f u = true := by
  constructor
  · intro h f hf
    obtain ⟨j,w,rfl⟩ := closure_has_word S hf
    exact h w j
  exact fun h w j => h _ (closure_word S j w)

theorem noLoss (u v : X) :
    Keeps S u v ↔ ¬ ∃ w i, Loss S u v w i := by
  constructor
  · rintro h ⟨w,j,yes,no⟩
    exact Bool.false_ne_true (no.symm.trans (h w j yes))
  intro none w j yes
  cases e : S.read j (run S w u) with
  | false => exact False.elim (none ⟨w,j,yes,e⟩)
  | true => rfl

theorem equivalent (u v : X) :
    Equivalent S u v ↔ Keeps S u v ∧ Keeps S v u := by
  rw [equivalent_iff_all_words]
  constructor
  · intro h
    exact ⟨fun w j e => (h j w).trans e,fun w j e => (h j w).symm.trans e⟩
  rintro ⟨l,r⟩ j w
  exact Bool.eq_iff_iff.mpr ⟨r w j,l w j⟩

/-- The direction of a positive answer is fixed. No exchange rate or
ordering of the questions is supplied. -/
theorem bounded (n : Nat) (u v : X) :
    Stage S n u v ↔ ∀ w : List A, w.length ≤ n → ∀ j,
      S.read j (run S w v) = true → S.read j (run S w u) = true := by
  induction n generalizing u v with
  | zero =>
    constructor
    · intro h w le
      rw [List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero le)]
      exact h
    exact fun h => h [] (Nat.le_refl 0)
  | succ n ih =>
    rw [Stage,revise]
    constructor
    · rintro ⟨now,future⟩ (_|⟨b,w⟩) le
      · exact (ih _ _).mp now [] (Nat.zero_le _)
      exact (ih _ _).mp (future b) w (Nat.le_of_succ_le_succ le)
    intro all
    exact ⟨(ih _ _).mpr (fun w le => all w (Nat.le_succ_of_le le)),
      fun b => (ih _ _).mpr (fun w le => all (b::w) (Nat.succ_le_succ le))⟩

theorem limit (u v : X) : (∀ n, Stage S n u v) ↔ Keeps S u v :=
  ⟨fun h w => (bounded S _ _ _).mp (h w.length) w (Nat.le_refl _),
   fun h n => (bounded S n _ _).mpr (fun w _ => h w)⟩

variable {S} {u v z : X} {n k : Nat}

theorem Keeps.refl (S : System X A I Bool) (u : X) : Keeps S u u := fun _ _ => id
theorem Keeps.trans (h : Keeps S u v) (g : Keeps S v z) : Keeps S u z :=
  fun w j ok => h w j (g w j ok)

theorem Keeps.step (h : Keeps S u v) (b : A) : Keeps S (S.step b u) (S.step b v) :=
  fun w j => h (b::w) j

theorem Keeps.after (h : Keeps S u v) (w : List A) : Keeps S (run S w u) (run S w v) := by
  induction w generalizing u v with
  | nil => exact h
  | cons b w ih => exact ih (h.step b)

theorem Keeps.stage (h : Keeps S u v) (n : Nat) : Stage S n u v :=
  (limit S u v).mpr h n

theorem Stage.reduce (h : Stage S n u v) (le : k ≤ n) : Stage S k u v :=
  (bounded S k u v).mpr fun w m => (bounded S n u v).mp h w (Nat.le_trans m le)

theorem Stage.refl (S : System X A I Bool) (n : Nat) (u : X) : Stage S n u u :=
  (Keeps.refl S u).stage n

theorem Stage.trans (h : Stage S n u v) (g : Stage S n v z) : Stage S n u z :=
  (bounded S _ _ _).mpr fun w le j ok =>
    (bounded S _ _ _).mp h w le j ((bounded S _ _ _).mp g w le j ok)

theorem Loss.refutes {w : List A} {j : I} (h : Loss S u v w j) : ¬ Keeps S u v :=
  fun k => (noLoss S u v).mp k ⟨w,j,h⟩

variable (S)

theorem fixed (u v : X) : revise S (Keeps S) u v ↔ Keeps S u v :=
  ⟨And.left,fun h => ⟨h,h.step⟩⟩

/-- Greatest action-stable relation contained in the initial relation. -/
theorem greatest (R : X → X → Prop)
    (present : ∀ u v, R u v → Now S u v)
    (closed : ∀ u v, R u v → revise S R u v) :
    ∀ u v, R u v → Keeps S u v := by
  intro u v h w
  induction w generalizing u v with
  | nil => exact present u v h
  | cons b w ih => exact ih _ _ ((closed u v h).2 b)

/-- The fixed point check must hold for *all* pairs. Unchanged status
of an individual pair at one step does not certify its later status. -/
theorem stable (n : Nat) :
    (∀ u v, Stage S n u v → Stage S (n+1) u v) ↔
      (∀ u v, Stage S n u v ↔ Keeps S u v) := by
  constructor
  · intro h u v
    refine ⟨greatest S (Stage S n) ?_ h u v,fun k => k.stage n⟩
    exact fun _ _ e => e.reduce (Nat.zero_le _)
  exact fun h u v e => ((h u v).mp e).stage _

end UHM.YardstickOrder

import ActicaProduction
set_option autoImplicit false

/-! Finite closure uses the same generated states as ActicaProduction.
No constants, external commands, tree balance or associativity. -/
namespace UHM.Development
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Inquiry.Iteration
open ActicaProduction

variable {X O V : Type} {P : System X X O V} {R : X → X → Prop}
  {a x y z : X} {i j : Nat}

structure OrderLaw (P : System X X O V) (R : X → X → Prop) : Prop where
  refl : ∀ x, R x x
  trans : ∀ {u v w}, R u v → R v w → R u w
  both : ∀ {u v s t}, R u v → R s t → R (P.step u s) (P.step v t)

/-- At least one contact. The two subexpressions may reuse results. -/
def Made (P : System X X O V) (x y : X) :=
  ∃ b s, Generated P x b ∧ Generated P x s ∧ P.step b s = y

def Trap (P : System X X O V) (R : X → X → Prop) (a : X) :=
  ∃ z, Generated P a z ∧ R z a ∧ R z (P.step z z)

local notation "d" => name P.step a
variable (L : OrderLaw P R)
include L

theorem confines (base : R z x) (stop : R z (P.step z z)) (h : Generated P x y) :
    R z y := by
  induction h with
  | root => exact base
  | join _ _ u v => exact L.trans stop (L.both u v)

theorem preserves (base : R x z) (up : R (P.step z z) z) (h : Generated P x y) :
    R y z := by
  induction h with
  | root => exact base
  | join _ _ u v => exact L.trans (L.both u v) up

theorem pushes (base : R x z) (up : R (P.step z z) z) (h : Made P x y) :
    R y (P.step z z) := by
  obtain ⟨_,_,b,s,rfl⟩ := h
  exact L.both (preserves L base up b) (preserves L base up s)

variable (up : R (P.step a a) a)
include up

theorem rising (n : Nat) : R (d (n+1)) (d n) := by
  induction n with
  | zero => exact up
  | succ n ih => exact L.both ih ih

theorem later (ij : i ≤ j) : R (d j) (d i) := by
  induction ij with
  | refl => exact L.refl _
  | step _ ih => exact L.trans (rising L up _) ih

theorem ceiling (h : Generated P a x) : ∃ n, R (d n) x := by
  induction h with
  | root => exact ⟨0,L.refl _⟩
  | join _ _ u v =>
    obtain ⟨i,hi⟩ := u
    obtain ⟨j,hj⟩ := v
    exact ⟨max i j + 1,L.both (L.trans (later L up (Nat.le_max_left i j)) hi)
      (L.trans (later L up (Nat.le_max_right i j)) hj)⟩

omit L up in
theorem born (P : System X X O V) (a : X) (n : Nat) :
    Generated P a (name P.step a n) := by
  induction n with
  | zero => exact .root
  | succ n ih => exact .join ih ih

theorem criterion : ¬ Trap P R a ↔ ∀ i j, R (d i) (d j) ↔ j ≤ i := by
  constructor
  · intro clear i j
    refine ⟨fun h => ?_,later L up⟩
    apply Nat.le_of_not_gt
    intro lt
    exact clear ⟨d i,born P a i,later L up (Nat.zero_le i),
      L.trans h (later L up (Nat.succ_le_of_lt lt))⟩
  rintro strict ⟨z,h,base,stop⟩
  obtain ⟨k,hk⟩ := ceiling L up h
  exact Nat.not_succ_le_self k ((strict k (k+1)).mp
    (L.trans hk (confines L base stop (born P a (k+1)))))

/-- Any finite nonempty construction, even chosen anew at each step,
advances every diagonal test already reached. -/
theorem advances {f : Nat → X} (run : ∀ n, Made P (f n) (f (n+1)))
    (lt : i < j) {k : Nat} (hit : R (f i) (d k)) :
    R (f j) (d (k+1)) := by
  induction lt with
  | refl => exact pushes L hit (rising L up k) (run i)
  | @step n _ ih =>
    obtain ⟨_,_,b,s,eq⟩ := run n
    rw [← eq]
    exact preserves L ih (rising L up (k+1)) (.join b s)

/-- No finite generated state can be revisited from above. -/
theorem fresh (clear : ¬ Trap P R a) {f : Nat → X} (start : f 0 = a)
    (run : ∀ n, Made P (f n) (f (n+1))) (lt : i < j) : ¬ R (f i) (f j) := by
  have gen (n) : Generated P a (f n) := by
    induction n with
    | zero => rw [start]; exact .root
    | succ n ih =>
      have graft {w} (t : Generated P (f n) w) : Generated P a w := by
        induction t with
        | root => exact ih
        | join _ _ u v => exact .join u v
      obtain ⟨_,_,b,s,eq⟩ := run n
      rw [← eq]
      exact .join (graft b) (graft s)
  intro back
  have base := preserves L (L.refl a) up (gen i)
  have all (k) : R (f i) (d k) := by
    induction k with
    | zero => exact base
    | succ k ih => exact L.trans back (advances L up run lt ih)
  obtain ⟨k,hk⟩ := ceiling L up (gen i)
  exact Nat.not_succ_le_self k (((criterion L up).mp clear k (k+1)).mp
    (L.trans hk (all (k+1))))

end UHM.Development

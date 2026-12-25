import ActicaYardstickGrowth
import ActicaYardstickOrder
set_option autoImplicit false

/-! Reuse of the observed pre-pulse phase. The correcting wire reads
only the trace and current phase. Test success on the actual write,
including trials that start away from the calibration trajectory. -/
namespace UHM.Yardstick
open OwnGoal IndividuationBus YardstickOrder
open MathFoundations.Autogeny.ActionObservation

def useTrace (a : Cell) (x mark z n : Nat) :=
  attempt a x (iterate (correct a mark) z n)

theorem agreement (a : Cell) (x z n : Nat) (hx : x < a.period) (hz : z < a.period) :
    iterate (correct a (back a x)) z n = iterate (seek a x) z n ∧
    iterate (correct a (back a x)) z n < a.period := by
  induction n with
  | zero => exact ⟨rfl,hz⟩
  | succ n ih =>
    let t := iterate (correct a (back a x)) z n
    rw [iterate,iterate,← ih.1]
    change correct a (back a x) t = seek a x t ∧ correct a (back a x) t < a.period
    have ok := preimage a x t hx ih.2
    by_cases h : t = back a x
    · rw [seek,pursue,ite_eq_left (ok.mpr h),h,rest a _ (below a x (Nat.zero_lt_of_lt hx))]
      exact ⟨rfl,below a x (Nat.zero_lt_of_lt hx)⟩
    rw [seek,pursue,ite_eq_right (mt ok.mp h),correct,request,ite_eq_right h]
    exact ⟨rfl,Nat.mod_lt _ (Nat.zero_lt_of_lt hx)⟩

theorem useIff (a : Cell) (x z n : Nat) (hx : x < a.period) (hz : z < a.period) :
    (useTrace a x (back a x) z n).isSome = true ↔ budgets a x z n := by
  rw [useTrace,(agreement a x z n hx hz).1]
  exact attain (pulse a) (ready a x) z n

/-- An old marker on a changed nontrivial cell fails a test with
exactly one preparation tick. No horizon search is necessary. -/
theorem stale (a : Cell) (x y : Nat) (hx : x < a.period)
    (active : ¬ a.period ∣ a.gain) (wrong : back a x ≠ y) :
    budgets a x (back a x) 1 ∧ (useTrace a x y (back a x) 1).isSome = false := by
  have top := (preimage a x _ hx (below a x (Nat.zero_lt_of_lt hx))).mpr rfl
  refine ⟨⟨0,Nat.zero_le _,top⟩,Bool.eq_false_iff.mpr ?_⟩
  intro h
  change ready a x (correct a y (back a x)) at h
  rw [correct,request,ite_eq_right wrong] at h
  change ready a x (pulse a (back a x)) at h
  rw [(writes _ _ _).mp top] at h
  exact active ((fixed a x hx).mp ((preimage a x _ hx hx).mp h).symm)

theorem faithful (a : Cell) (x y : Nat) (hx : x < a.period) :
    (∀ z, z < a.period → ∀ n,
      (useTrace a x y z n).isSome = true ↔ budgets a x z n) ↔
    back a x = y ∨ a.period ∣ a.gain := by
  constructor
  · intro good
    by_cases w : back a x = y
    · exact .inl w
    right
    by_cases d : a.period ∣ a.gain
    · exact d
    have h := stale a x y hx d w
    exact False.elim (Bool.false_ne_true
      (h.2.symm.trans ((good _ (below a x (Nat.zero_lt_of_lt hx)) 1).mpr h.1)))
  rintro (rfl|⟨k,e⟩) z hz n
  · exact useIff a x z n hx hz
  have still (v : Nat) : iterate (correct a v) z n = z := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [iterate,ih,correct,response,hear,e,Nat.mul_assoc,
          Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt hz]
  rw [← useIff a x z n hx hz,useTrace,useTrace,still,still]

/-- The observation is the receipt, not the numerical phase or the
distance to a target. A unit continuation supplies a preparation tick. -/
def lab (a : Cell) (x mark : Nat) : System Nat Unit Unit Bool where
  step _ := correct a mark
  read _ z := (attempt a x z).isSome

theorem reading (a : Cell) (x mark z : Nat) (w : List Unit) :
    run (lab a x mark) w z = iterate (correct a mark) z w.length := by
  induction w generalizing z with
  | nil => rfl
  | cons _ w ih =>
    rw [run,ih,List.length_cons,later]
    rfl

theorem standard (a : Cell) (x u v : Nat) (hx : x < a.period)
    (hu : u < a.period) (hv : v < a.period) :
    Keeps (lab a x (back a x)) u v ↔ ∀ n, budgets a x v n → budgets a x u n := by
  have obs (z : Nat) (hz : z < a.period) (w : List Unit) (i : Unit) :
      (lab a x (back a x)).read i (run (lab a x (back a x)) w z) = true ↔
        budgets a x z w.length := by
    rw [reading]
    exact useIff a x z _ hx hz
  unfold Keeps
  simp only [obs _ hu,obs _ hv]
  constructor
  · intro h n
    have all := h (List.replicate n ()) ()
    rw [List.length_replicate] at all
    exact all
  exact fun h w _ => h w.length

end UHM.Yardstick

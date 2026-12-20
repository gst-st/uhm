import ActicaCausalContact
set_option autoImplicit false

/-! Count offspring in an arbitrary common stream of weighted partners.
The stream will itself be generated from the previous population. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood
open Stream

abbrev Room := List (Rule × Nat)
abbrev World := Nat → Room

def total (xs : Room) (f : Rule → Nat) := (xs.map fun x => x.2 * f x.1).sum

def rate (w : World) (s : Nat) (r : Rule) (b : Bool) (t : Nat) :=
  total (w t) (fun q => births r q s b t)

def base (w : World) (s t : Nat) :=
  total (w t) (fun q => 1 + slot q (s+t) (s+t+1))

def denial (w : World) (s t : Nat) :=
  total (w t) (fun q => 1 - slot q (s+t) (s+t+1))

abbrev peak (w : World) (s : Nat) := plus (base w s) (denial w s)
abbrev ceiling (w : World) (s : Nat) := count (peak w s) 0
abbrev floorCount (w : World) (s : Nat) := count (base w s) 0
abbrev copies (w : World) (s : Nat) (r : Rule) (b : Bool) := count (rate w s r b) 0

def stock (w : World) (s : Nat) (r : Rule) (t : Nat) :=
  copies w s r false t + copies w s r true t

variable {w : World} {r q : Rule} {s t u : Nat} {b : Bool}

theorem sum_peak (w : World) (s t : Nat) : peak w s t = total (w t) (fun _ => 2) := by
  unfold peak plus base denial total
  induction w t with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons,List.sum_cons]
    rw [Nat.add_add_add_comm,← Nat.mul_add,ih]
    have := slot_le x.1 (s+t) (s+t+1)
    rw [show 1+slot x.1 (s+t) (s+t+1)+(1-slot x.1 (s+t) (s+t+1)) = 2 by omega]

theorem high_rate (ok : Apart r s b t) :
    rate w s r b t = peak w s t := by
  rw [rate,sum_peak]
  exact congrArg (total (w t)) (funext fun q => split_birth _ q _ _ _ ok)

theorem low_rate (hit : ¬ Apart r s b t) :
    rate w s r b t = base w s t := by
  exact congrArg (total (w t)) (funext fun q => fused_birth _ q _ _ _ hit)

theorem rate_bounds (w : World) (s : Nat) (r : Rule) (b : Bool) (t : Nat) :
    base w s t ≤ rate w s r b t ∧ rate w s r b t ≤ peak w s t := by
  have e : base w s t ≤ peak w s t := Nat.le_add_right _ _
  by_cases ok : Apart r s b t
  · rw [high_rate ok];exact ⟨e,Nat.le_refl _⟩
  rw [low_rate ok];exact ⟨Nat.le_refl _,e⟩

theorem bounds (w : World) (s : Nat) (r : Rule) (b : Bool) (t : Nat) :
    floorCount w s t ≤ copies w s r b t ∧ copies w s r b t ≤ ceiling w s t := by
  induction t with
  | zero => exact ⟨Nat.le_refl _,Nat.le_refl _⟩
  | succ t ih =>
    simp only [floorCount,copies,ceiling,count,Nat.zero_add]
    have e := rate_bounds w s r b t
    exact ⟨Nat.mul_le_mul ih.1 e.1,Nat.mul_le_mul ih.2 e.2⟩

theorem stock_bounds (w : World) (s : Nat) (r : Rule) (t : Nat) :
    floorCount w s t ≤ stock w s r t ∧ stock w s r t ≤ 2 * ceiling w s t := by
  unfold stock
  have l := bounds w s r false t
  have u := bounds w s r true t
  rw [Nat.two_mul]
  exact ⟨Nat.le_trans l.1 (Nat.le_add_right _ _),Nat.add_le_add l.2 u.2⟩

theorem at_peak (ok : Apart r s b t) :
    copies w s r b t = ceiling w s t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    have past := earlier _ _ _ (Nat.le_succ _) ok
    change copies w s r b t * rate w s r b (0+t) = ceiling w s t * peak w s (0+t)
    rw [Nat.zero_add,ih past,high_rate past]

theorem leads (w : World) (ok : Survives r.act s t) :
    ceiling w s t ≤ stock w s r t := by
  unfold stock
  rcases (apart _ _ _).mp ok with l|l
  · rw [at_peak l];exact Nat.le_add_left _ _
  rw [at_peak l];exact Nat.le_add_right _ _

theorem after_loss (hit : ¬ Survives r.act s t) :
    stock w s r (t+1) = stock w s r t * base w s t := by
  have l : ¬ Apart r s false t := fun e => hit ((apart _ _ _).mpr (.inr e))
  have h : ¬ Apart r s true t := fun e => hit ((apart _ _ _).mpr (.inl e))
  simp only [stock,copies,count,Nat.zero_add,low_rate l,low_rate h,Nat.add_mul]

theorem bounded_loss (live : ∀ i, 0 < base w s i)
    (hit : ¬ Survives r.act s t) (late : t ≤ u) :
    stock w s r u ≤ stock w s r t * floorCount w s u := by
  induction late with
  | refl => exact Nat.le_mul_of_pos_right _ (positive _ 0 t live)
  | @step k le ih =>
    rw [after_loss (later le hit)]
    change _ ≤ _ * (floorCount w s k * base w s (0+k))
    rw [Nat.zero_add,← Nat.mul_assoc]
    exact Nat.mul_le_mul_right _ ih

/-- Necessary and sufficient, even for sparse, nonperiodic and growing
rooms. Sustained is the integer form of an unbounded sum of relative
missed opportunities. The competing rules are evaluated in one world. -/
theorem selection (live : ∀ i, 0 < base w s i) :
    Prevails (stock w s r) (stock w s q) ↔
    Persists r s ∧ Lost q s ∧ Sustained (base w s) (denial w s) := by
  constructor
  · intro win
    refine ⟨fun t => ?_,?_,(Stream.criterion _ _ live).mp ?_⟩
    · unfold Survives
      apply Decidable.byContradiction
      intro ok
      change ¬ Survives r.act s t at ok
      obtain ⟨u,e⟩ := win (stock w s r t)
      have a := bounded_loss live ok (show t ≤ u+t by omega)
      have l := (stock_bounds w s q (u+t)).1
      exact False.elim (Nat.not_lt_of_ge (Nat.le_trans a (Nat.mul_le_mul_left _ l))
        (e (u+t) (by omega)))
    · obtain ⟨t,e⟩ := win 2
      refine ⟨t,fun ok => ?_⟩
      exact Nat.not_lt_of_ge (Nat.le_trans (stock_bounds w s r t).2
        (Nat.mul_le_mul_left 2 (leads w ok))) (e t (Nat.le_refl _))
    intro k
    obtain ⟨t,e⟩ := win (2*k)
    refine ⟨t,fun u le => ?_⟩
    have a := Nat.lt_of_le_of_lt (Nat.mul_le_mul_left (2*k) (stock_bounds w s q u).1)
      (Nat.lt_of_lt_of_le (e u le) (stock_bounds w s r u).2)
    rw [Nat.mul_assoc] at a
    exact Nat.lt_of_not_ge fun le => Nat.not_lt_of_ge (Nat.mul_le_mul_left 2 le) a
  rintro ⟨keep,⟨t,hit⟩,pressure⟩ k
  obtain ⟨a,mul⟩ := (Stream.criterion _ _ live).mpr pressure (k * stock w s q t)
  refine ⟨a+t,fun u le => ?_⟩
  have v := Nat.mul_le_mul_left k (bounded_loss live hit (show t ≤ u by omega))
  rw [← Nat.mul_assoc] at v
  exact Nat.lt_of_le_of_lt v (Nat.lt_of_lt_of_le (mul u (by omega)) (leads w (keep u)))

end UHM.Source.Feedback.Pool

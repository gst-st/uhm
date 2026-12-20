import ActicaCausalHorizon
set_option autoImplicit false

/-! Selection within the surviving class. Normalize by the size of one
lineage that fills every opportunity, not by either candidate's score. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood
open Stream

variable {r q : Rule} {s t N : Nat} {xs : List Rule}

private theorem factor {B D L : Nat} (h : B + D ≤ L * D) :
    L * B ≤ (L - 1) * (B + D) := by
  rw [Nat.sub_mul,Nat.one_mul,Nat.mul_add]
  exact Nat.le_sub_of_add_le (Nat.add_le_add_left h _)

/-- A finite observation suffices for the whole window. There is no
assumption on the responses after t+u, or on their number of modes. -/
theorem attenuation (member : r ∈ xs) (loss : ¬ Survives q.act s t) (u : Nat)
    (live : Survives r.act s (t+u)) :
    (4*xs.length)^u * census xs s q (t+u) ≤
      (4*xs.length-1)^u * (2 * census xs s r (t+u)) := by
  rw [accounting,accounting]
  let w := closed xs s
  suffices h : (4*xs.length)^u * stock w s q (t+u) ≤
      (4*xs.length-1)^u * (2 * ceiling w s (t+u)) from
    Nat.le_trans h (Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (leads w live)))
  induction u with
  | zero => simpa using (stock_bounds w s q t).2
  | succ u ih =>
    have prev : Survives r.act s (t+u) := by
      rw [apart] at live ⊢
      exact live.imp (earlier _ _ _ (Nat.le_succ _)) (earlier _ _ _ (Nat.le_succ _))
    have step : 4*xs.length * base w s (t+u) ≤ (4*xs.length-1) * peak w s (t+u) :=
      factor (exposure member live)
    rw [Nat.add_succ t u,after_loss (later (Nat.le_add_right t u) loss),Nat.pow_succ,Nat.pow_succ]
    change _ ≤ _ * (2 * (ceiling w s (t+u) * peak w s (0+(t+u))))
    rw [Nat.zero_add,← Nat.mul_assoc 2,Nat.mul_mul_mul_comm _ (4*xs.length),
      Nat.mul_mul_mul_comm _ (4*xs.length-1)]
    exact Nat.mul_le_mul (ih prev) step

def routes (r : Rule) (s N : Nat) :=
  (if Apart r s false N then 1 else 0) + (if Apart r s true N then 1 else 0)

theorem lane (d : Modes r.act N) (b : Bool) (ok : Apart r s b N) (t : Nat) :
    Apart r s b t := by
  cases b
  · change play r.act s s N ≠ play r.act (s+1) s N at ok
    change play r.act s s t ≠ play r.act (s+1) s t
    rw [r.law.self] at ok ⊢
    have f := pump d ((r.law.neighbors (Or.inr rfl) N).mp (Ne.symm ok))
    exact Ne.symm ((r.law.neighbors (Or.inr rfl) t).mpr (fun a _ => f a))
  change play r.act s (s+1) N ≠ play r.act (s+1) (s+1) N at ok
  change play r.act s (s+1) t ≠ play r.act (s+1) (s+1) t
  rw [r.law.self] at ok ⊢
  have f := pump d ((r.law.neighbors (Or.inl rfl) N).mp ok)
  exact (r.law.neighbors (Or.inl rfl) t).mpr (fun a _ => f a)

theorem remainder {w : World} (d : Modes r.act N) (live : ∀ i, 0 < base w s i)
    (late : N ≤ t) :
    routes r s N * ceiling w s t ≤ stock w s r t ∧
    stock w s r t - routes r s N * ceiling w s t ≤ stock w s r N * floorCount w s t := by
  have band (b : Bool) :
      let h := (if Apart r s b N then 1 else 0) * ceiling w s t
      h ≤ copies w s r b t ∧ copies w s r b t ≤ h + copies w s r b N * floorCount w s t := by
    by_cases ok : Apart r s b N
    · simp only [ite_eq_left ok,Nat.one_mul,at_peak (lane d b ok t)]
      exact ⟨Nat.le_refl _,Nat.le_add_right _ _⟩
    simp only [ite_eq_right ok,Nat.zero_mul,Nat.zero_add]
    refine ⟨Nat.zero_le _,?_⟩
    induction late with
    | refl => exact Nat.le_mul_of_pos_right _ (positive _ 0 N live)
    | @step k le ih =>
      have miss : ¬ Apart r s b k := fun hit => ok (earlier _ _ _ le hit)
      change copies w s r b k * rate w s r b (0+k) ≤
        copies w s r b N * (floorCount w s k * base w s (0+k))
      rw [Nat.zero_add,low_rate miss,← Nat.mul_assoc]
      exact Nat.mul_le_mul_right _ ih
  obtain ⟨l,x⟩ := band false
  obtain ⟨u,y⟩ := band true
  unfold routes stock
  rw [Nat.add_mul,Nat.add_mul]
  refine ⟨Nat.add_le_add l u,Nat.sub_le_iff_le_add.mpr ?_⟩
  have cap := Nat.add_le_add x y
  rw [Nat.add_add_add_comm] at cap
  exact Nat.le_trans cap (Nat.le_of_eq (Nat.add_comm _ _))

/-- Integer version of stock/ceiling → number of permanent orientations.
The incumbent providing pressure need not be the lineage under study. -/
theorem asymptotic (member : q ∈ xs) (keep : Persists q s)
    (d : Modes r.act N) (k : Nat) :
    ∃ u, ∀ t ≥ u,
      let h := ceiling (closed xs s) s t
      routes r s N * h ≤ census xs s r t ∧
      k * (census xs s r t - routes r s N * h) < h := by
  let w := closed xs s
  have live : ∀ i, 0 < base w s i := nonempty member s
  have sustained : Sustained (base w s) (denial w s) :=
    Stream.frequent _ _ (4*xs.length)
      (fun t => ⟨t,Nat.le_refl _,pressure member (keep (t+1))⟩)
  obtain ⟨a,e⟩ := (Stream.criterion _ _ live).mpr sustained (k * stock w s r N)
  refine ⟨a+N,fun t le => ?_⟩
  rw [accounting]
  obtain ⟨low,high⟩ := remainder d live (by omega : N ≤ t)
  have h := Nat.mul_le_mul_left k high
  rw [← Nat.mul_assoc] at h
  exact ⟨low,Nat.lt_of_le_of_lt h (e t (by omega))⟩

end UHM.Source.Feedback.Pool

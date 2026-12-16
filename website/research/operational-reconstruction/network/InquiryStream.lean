import InquiryInheritance
set_option autoImplicit false

/-! Non-periodic contacts. The two inherited responses give b and b+d
children per parent. Both counts can change at every generation. We sum
local *relative* differences exactly by clearing denominators. -/
namespace OperationalNetwork.Inquiry.Brood.Stream
open Lineage

def count (f : Nat → Nat) (i : Nat) : Nat → Nat
  | 0 => 1
  | n+1 => count f i n * f (i+n)

def extra (b d : Nat → Nat) (i : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => extra b d i n * b (i+n) + count b i n * d (i+n)

def plus (b d : Nat → Nat) := fun j => b j + d j

variable (b d : Nat → Nat) (i n : Nat)

/-- Actual lengths of descendant address lists, with no assumption
of optimal action choice. -/
theorem addresses {A : Type} (s : Nat → List A) :
    count (fun j => (s j).length) 0 n = size 1 ((List.range n).map s) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [count,Nat.zero_add,ih,List.range_succ,List.map_append,size_append]
    simp [gain]

theorem join (m : Nat) :
    count b i (n+m) = count b i n * count b (i+n) m := by
  induction m with
  | zero => simp [count]
  | succ m ih =>
    rw [← Nat.add_assoc,count,ih,count,Nat.mul_assoc,Nat.add_assoc i]

theorem positive (h : ∀ j, 0 < b j) : 0 < count b i n := by
  induction n with
  | zero => exact Nat.zero_lt_one
  | succ n ih => exact Nat.mul_pos ih (h _)

private theorem extend {A B S : Nat} (h : A * B ≤ B * B + A * S) (c e : Nat) :
    A * (c+e) * (B*c) ≤ B*c * (B*c) + A*(c+e) * (S*c + B*e) := by
  calc
    _ = A*B*(c*c) + A*c*(B*e) := by rw [Nat.mul_add,Nat.add_mul]; congr 1 <;> ac_rfl
    _ ≤ (B*B + A*S)*(c*c) + A*c*(B*e) :=
      Nat.add_le_add_right (Nat.mul_le_mul_right _ h) _
    _ = B*c * (B*c) + A*c * (S*c + B*e) := by
      rw [Nat.add_mul,Nat.mul_add (A*c),← Nat.add_assoc]
      congr 2 <;> ac_rfl
    _ ≤ _ := Nat.add_le_add (Nat.le_refl _) (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.le_add_right _ _)))

/-- For a window with totals A,B and S/B = sum of d/b, one has
S ≤ A−B and (A−B)/A ≤ S/B. No logarithm or infinite sum is needed. -/
theorem sandwich :
    count b i n + extra b d i n ≤ count (plus b d) i n ∧
    count (plus b d) i n * count b i n ≤
      count b i n * count b i n + count (plus b d) i n * extra b d i n := by
  induction n with
  | zero => simp [count,extra]
  | succ n ih =>
    simp only [count,extra,plus]
    refine ⟨?_,extend ih.2 _ _⟩
    rw [← Nat.add_assoc,← Nat.add_mul,Nat.mul_add]
    exact Nat.add_le_add (Nat.mul_le_mul_right _ ih.1)
      (Nat.mul_le_mul_right _ (Nat.le_trans (Nat.le_add_right _ _) ih.1))

/-- The threshold is expressed on measured, single-generation counts.
In every tail some finite window has relative gains summing to at least 1/2. -/
def Sustained := ∀ t, ∃ m, count b t m ≤ 2 * extra b d t m

private theorem cancel {a x y : Nat} (pos : 0 < a) (h : a*x ≤ a*y) : x ≤ y :=
  Nat.le_of_not_gt fun gt => Nat.not_le_of_gt (Nat.mul_lt_mul_of_pos_left gt pos) h

private theorem half {A B S : Nat} (pos : 0 < A) (h : A * B ≤ B * B + A * S)
    (big : 2 * B ≤ A) : B ≤ 2 * S := by
  apply cancel pos
  have h' := Nat.mul_le_mul_right B big
  rw [Nat.mul_assoc] at h'
  rw [Nat.mul_left_comm A]
  omega

theorem necessary (h : ∀ j, 0 < b j)
    (win : Prevails (count (plus b d) 0) (count b 0)) : Sustained b d := by
  have live := positive (plus b d) 0
  intro t
  obtain ⟨r,g⟩ := win (2 * count (plus b d) 0 t)
  have e := g (t+r) (Nat.le_add_left _ _)
  rw [join,join,Nat.zero_add] at e
  refine ⟨r,half (positive _ t r (fun j =>
    Nat.lt_of_lt_of_le (h j) (Nat.le_add_right _ _))) (sandwich b d t r).2 ?_⟩
  apply cancel (live t (fun j => Nat.lt_of_lt_of_le (h j) (Nat.le_add_right _ _)))
  rw [Nat.mul_left_comm,← Nat.mul_assoc]
  exact Nat.le_trans (Nat.mul_le_mul_left _ (Nat.le_mul_of_pos_left _ (positive b 0 t h)))
    (Nat.le_of_lt e)

theorem step (s : Sustained b d) (k : Nat) :
    ∃ t, k * count b 0 t ≤ 2 * count (plus b d) 0 t := by
  induction k with
  | zero => exact ⟨0,by simp⟩
  | succ k ih =>
    obtain ⟨t,lt⟩ := ih
    obtain ⟨m,g⟩ := s t
    have h := (sandwich b d t m).1
    have u := (sandwich b d 0 t).1
    have h' : 2 * count b t m + count b t m ≤ 2 * count (plus b d) t m := by omega
    refine ⟨t+m,?_⟩
    rw [join,join,Nat.zero_add,Nat.succ_mul,← Nat.mul_assoc k]
    calc
      _ ≤ (2 * count (plus b d) 0 t) * count b t m +
          count (plus b d) 0 t * count b t m :=
        Nat.add_le_add (Nat.mul_le_mul_right _ lt)
          (Nat.mul_le_mul_right _ (Nat.le_trans (Nat.le_add_right _ _) u))
      _ = count (plus b d) 0 t * (2 * count b t m + count b t m) := by
        rw [Nat.mul_add,Nat.mul_left_comm _ 2,Nat.mul_assoc]
      _ ≤ _ := by rw [Nat.mul_left_comm 2]; exact Nat.mul_le_mul_left _ h'

theorem criterion (h : ∀ j, 0 < b j) :
    Prevails (count (plus b d) 0) (count b 0) ↔ Sustained b d := by
  refine ⟨necessary b d h,?_⟩
  intro s k
  obtain ⟨t,e⟩ := step b d s (2*(k+1))
  rw [Nat.mul_assoc] at e
  have bigger := cancel (by decide : 0 < 2) e
  rw [Nat.succ_mul] at bigger
  have p := positive b 0 t h
  have strict : k * count b 0 t < count (plus b d) 0 t := by omega
  refine ⟨t,fun n l => ?_⟩
  obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le l
  rw [join,join,Nat.zero_add,← Nat.mul_assoc]
  exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right strict (positive b t m h))
    (Nat.mul_le_mul_left _ (Nat.le_trans (Nat.le_add_right _ _) (sandwich b d t m).1))

theorem recurring (h : ∀ j, 0 < b j) (s : Sustained b d) :
    ∀ i, ∃ j ≥ i, 0 < d j := by
  intro t
  obtain ⟨m,e⟩ := s t
  have g := positive b t m h
  have u : 0 < extra b d t m := by omega
  clear e g
  induction m with
  | zero => simp [extra] at u
  | succ j ih =>
    by_cases hit : 0 < d (t+j)
    · exact ⟨t+j,Nat.le_add_right _ _,hit⟩
    simp only [extra,Nat.eq_zero_of_not_pos hit,Nat.mul_zero,Nat.add_zero] at u
    exact ih (Nat.pos_of_mul_pos_right u)

/-- A recurrence of gains of at least 1/L suffices even if the
intervening lulls have no bound and the brood sizes grow. -/
theorem frequent (L : Nat) (hits : ∀ t, ∃ j ≥ t, b j ≤ L*d j) : Sustained b d := by
  intro i
  have reach (k : Nat) : ∃ n, k * count b i n ≤ L * extra b d i n := by
    induction k with
    | zero => exact ⟨0,by simp⟩
    | succ k ih =>
      obtain ⟨n,h⟩ := ih
      obtain ⟨j,l,w⟩ := hits (i+n)
      obtain ⟨r,rfl⟩ := Nat.exists_eq_add_of_le l
      rw [Nat.add_assoc] at w
      have keep (m : Nat) (hm : n ≤ m) : k * count b i m ≤ L * extra b d i m := by
        obtain ⟨v,rfl⟩ := Nat.exists_eq_add_of_le hm
        clear hm
        induction v with
        | zero => exact h
        | succ v ih =>
          rw [← Nat.add_assoc n v,count,extra,← Nat.mul_assoc,Nat.mul_add L,← Nat.mul_assoc]
          exact Nat.le_trans (Nat.mul_le_mul_right _ ih) (Nat.le_add_right _ _)
      refine ⟨n+r+1,?_⟩
      rw [count,extra,Nat.succ_mul,← Nat.mul_assoc k,Nat.mul_add L,← Nat.mul_assoc L]
      exact Nat.add_le_add (Nat.mul_le_mul_right _ (keep _ (Nat.le_add_right _ _)))
        (by rw [Nat.mul_left_comm L]; exact Nat.mul_le_mul_left _ w)
  obtain ⟨m,e⟩ := reach L
  cases L with
  | zero =>
    obtain ⟨j,l,w⟩ := hits i
    obtain ⟨r,rfl⟩ := Nat.exists_eq_add_of_le l
    exact ⟨r+1,by rw [count]; simp [show b (i+r) = 0 by simpa using w]⟩
  | succ L =>
    exact ⟨m,Nat.le_trans (cancel (Nat.succ_pos _) e) (by omega)⟩

/-- One extra child at every generation can still leave a positive
share for the other type. The ratio is exactly 2(n+1)/(n+2). -/
def growing (j : Nat) := (j+1)*(j+3)

theorem telescope :
    count (plus growing (fun _ => 1)) 0 n * (n+2) = 2*(n+1)*count growing 0 n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have e : plus growing (fun _ => 1) n = (n+2)*(n+2) := by
      simp only [plus,growing,Nat.add_mul,Nat.mul_add]; omega
    rw [count,count,Nat.zero_add,e,← Nat.mul_assoc,ih]
    rw [show n+1+2 = n+3 by rfl,show n+1+1 = n+2 by rfl]
    unfold growing
    ac_rfl

theorem dilution :
    ¬ Prevails (count (plus growing (fun _ => 1)) 0) (count growing 0) := by
  intro win
  obtain ⟨t,e⟩ := win 2
  have lt := Nat.mul_lt_mul_of_pos_right (e t (Nat.le_refl _)) (Nat.succ_pos (t+1))
  rw [telescope,Nat.mul_right_comm 2] at lt
  exact Nat.not_lt_of_ge (Nat.mul_le_mul_right _
    (Nat.mul_le_mul_left 2 (Nat.le_succ _))) lt

/-- A bounded number of children in the reference type suffices.
Only the actual two responses on the encountered sites enter the test. -/
theorem bounded {f : Nat → Nat} (h : ∀ j, 0 < b j) (le : ∀ j, b j ≤ f j)
    (L : Nat) (cap : ∀ j, b j ≤ L) :
    Prevails (count f 0) (count b 0) ↔ ∀ i, ∃ j ≥ i, b j < f j := by
  let gap := fun j => f j - b j
  have eq : plus b gap = f := funext fun j => Nat.add_sub_of_le (le j)
  have e := criterion b gap h
  rw [eq] at e
  rw [e]
  constructor
  · intro s i
    obtain ⟨j,l,w⟩ := recurring b gap h s i
    exact ⟨j,l,Nat.lt_of_sub_pos w⟩
  intro hits
  apply frequent b gap L
  intro i
  obtain ⟨j,l,w⟩ := hits i
  exact ⟨j,l,Nat.le_trans (cap j) (Nat.le_mul_of_pos_right _ (Nat.sub_pos_of_lt w))⟩

#print axioms bounded
#print axioms addresses
#print axioms criterion
#print axioms recurring
#print axioms frequent
#print axioms dilution
end OperationalNetwork.Inquiry.Brood.Stream

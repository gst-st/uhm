import BellLocal
set_option autoImplicit false

/-! A falsifiable length test. An exact return switch at every depth
has a cost in distinguishable reports. The two deficits can be measured
separately, even when neither of the laws holds. -/
namespace OperationalNetwork.Bell.Capacity
open WordResponse Drift
variable {A : Type} (q : List A → Int) (x u : List A)

def series (i : Nat) := q (train x i)

/-- Index i refers to the preparation with i+1 copies of x. -/
def extra (i : Nat) := q (train x (i+1) ++ u) - series q x i
def missing (i : Nat) :=
  2*series q x (i+1) + q x + q u - (series q x (i+1+1) + q (train x (i+1) ++ u))
def loss (i : Nat) := extra q x u i + missing q x u i

def total (f : Nat → Int) : Nat → Int
  | 0 => 0
  | n+1 => total f n + f n

def area (f : Nat → Int) := total (total f)
def pairs := total (fun i => (i:Int))

theorem triangular (n : Nat) : 2*pairs n = (n:Int)*((n:Int)-1) := by
  induction n with
  | zero => decide
  | succ n ih =>
    unfold pairs at *
    rw [total,Int.natCast_succ]
    simp only [Int.mul_sub,Int.mul_one,Int.add_mul,Int.one_mul,Int.mul_add] at *
    omega

variable {q} (silent : q [] = 0)
include silent in
theorem slope (n : Nat) :
    series q x (n+1) - series q x n + total (loss q x u) n =
      q x + (n:Int) * (q x + q u) := by
  induction n with
  | zero => simp [series,train,total,silent]
  | succ n ih =>
    rw [total,loss,missing,extra,Int.natCast_succ,Int.add_mul,Int.one_mul]
    omega

include silent in
theorem accounting (n : Nat) :
    series q x n + area (loss q x u) n = (n:Int)*q x + pairs n*(q x + q u) := by
  induction n with
  | zero => simp [series,train,area,total,pairs,silent]
  | succ n ih =>
    have e := slope x u silent n
    unfold area pairs at *
    rw [total,total,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_mul]
    omega

private theorem sumBound (f : Nat → Int) (d : Int) (n : Nat) (h : ∀ i < n, f i ≤ d) :
    total f n ≤ (n:Int)*d := by
  induction n with
  | zero => exact Int.le_of_eq (Int.zero_mul d).symm
  | succ n ih =>
    rw [total,Int.natCast_succ,Int.add_mul,Int.one_mul]
    exact Int.add_le_add (ih fun i t => h i (by omega)) (h n (by omega))

private theorem areaBound (f : Nat → Int) (d : Int) (n : Nat) (h : ∀ i, i+1 < n → f i ≤ d) :
    area f n ≤ pairs n*d := by
  induction n with
  | zero => exact Int.le_of_eq (Int.zero_mul d).symm
  | succ n ih =>
    have e := ih fun i t => h i (by omega)
    unfold area pairs at *
    rw [total,total,Int.add_mul]
    exact Int.add_le_add e (sumBound f d n fun i t => h i (by omega))

private theorem pick (f : Nat → Int) (d : Int) (n : Nat) :
    (∀ i, i+1 < n → f i ≤ d) ∨ ∃ i, i+1 < n ∧ d < f i := by
  induction n with
  | zero => exact .inl fun _ t => by omega
  | succ n ih =>
    rcases ih with e | ⟨i,h,g⟩
    · cases n with
      | zero => exact .inl fun _ t => by omega
      | succ n =>
        by_cases l : d < f n
        · exact .inr ⟨n,by omega,l⟩
        refine .inl fun i h => ?_
        by_cases a : i = n
        · subst i; omega
        exact e i (by omega)
    exact .inr ⟨i,by omega,g⟩

/- No response law assumed. If the meter clips too early, at least
one shorter test has a deficit strictly above the specified tolerance. -/
include silent in
theorem witness (n : Nat) (d : Int)
    (clip : series q x n < (n:Int)*q x + pairs n*(q x + q u - d)) :
    ∃ i, i+1 < n ∧ d < extra q x u i + missing q x u i := by
  rcases pick (loss q x u) d n with h|h
  · have t := areaBound _ _ _ h
    have p := accounting x u silent n
    rw [Int.mul_sub] at clip
    exfalso
    omega
  exact h

theorem exactPort (h : Routing q) (back : Undo q x u) (switch : Hidden q x u) (i : Nat) :
    extra q x u i = 0 ∧ missing q x u i = 0 := by
  have b := back (train x i) []
  have s := switch (train x (i+1)) []
  simp only [List.append_nil,h.blank] at b s
  unfold extra missing series
  simp only [train,List.append_assoc] at b s ⊢
  exact ⟨by omega,by omega⟩

theorem prediction (h : Routing q) (back : Undo q x u) (switch : Hidden q x u)
    (n : Nat) : series q x n = (n:Int)*q x + pairs n*(q x + q u) := by
  have z (i : Nat) : total (loss q x u) i = 0 := by
    induction i with
    | zero => rfl
    | succ i ih =>
      obtain ⟨a,b⟩ := exactPort x u h back switch i
      rw [total,ih,loss,a,b]; rfl
  have e : area (loss q x u) n = 0 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      unfold area at *
      rw [total,z,Int.add_zero]
      exact ih
  have p := accounting x u h.blank n
  rw [e,Int.add_zero] at p
  exact p

theorem bounded (h : Routing q) (cap : Int) (finite : ∀ w, q w ≤ cap) (w : List A) :
    q w = 0 := by
  have z := h.count w
  by_cases t : q w = 0
  · exact t
  obtain ⟨v,b,s⟩ := h.port w
  let n := cap.toNat + 1
  have g := Int.mul_le_mul_of_nonneg_left (show 1 ≤ q w by omega) (Int.natCast_nonneg n)
  rw [Int.mul_one] at g
  obtain ⟨i,_,bad⟩ := witness w v h.blank n (q w + q v) (by
    rw [Int.sub_self,Int.mul_zero,Int.add_zero]
    have f : series q w n ≤ cap := finite _
    unfold n at *
    omega)
  obtain ⟨a,c⟩ := exactPort w v h b s i
  have := h.count v
  omega

#print axioms prediction
#print axioms accounting
#print axioms witness
#print axioms bounded
end OperationalNetwork.Bell.Capacity

import ActicaRenewalTape
set_option autoImplicit false

/-! Count every contact in the full return interval. There is no
random phase hypothesis, approximation or assumption of mixing. -/
namespace UHM.RenewalFrequency
open RenewalTape PairRenewal CorrelationAge

def bit (x : Bool) : Nat := if x then 0 else 1
def zeros (l : List Bool) := (l.map bit).sum

def sum {X : Type} (f : X → X) (g : X → Nat) : Nat → X → Nat
  | 0,_ => 0
  | n+1,x => g x + sum f g n (f x)

variable {X : Type} (f : X → X) (g : X → Nat)

theorem split (n m : Nat) (x : X) :
    sum f g (n+m) x = sum f g n x + sum f g m (Nat.repeat f n x) := by
  induction n generalizing x with
  | zero => simp [sum,Nat.repeat]
  | succ n ih =>
    rw [Nat.succ_add,sum,ih,sum,Nat.add_assoc]
    rw [show Nat.repeat f (n+1) x = Nat.repeat f n (f x) by rw [Nat.add_comm,join]; rfl]

theorem strides (m k : Nat) (x : X) :
    sum f g (m*k) x = sum f (sum (Nat.repeat f m) g k) m x := by
  induction k generalizing x with
  | zero =>
    rw [Nat.mul_zero,sum]
    induction m generalizing x with
    | zero => rfl
    | succ m ih =>
      rw [sum,sum,Nat.zero_add]
      exact ih _
  | succ k ih =>
    rw [Nat.mul_succ,Nat.add_comm,split,ih]
    -- Separate the first lap while retaining the original stride.
    suffices h : ∀ n x, sum f g n x + sum f (sum (Nat.repeat f m) g k) n (Nat.repeat f m x) =
        sum f (sum (Nat.repeat f m) g (k+1)) n x by exact h _ _
    intro r
    induction r with
    | zero => intro y; rfl
    | succ r h =>
      intro y
      rw [sum,sum,sum,sum]
      have commute : f (Nat.repeat f m y) = Nat.repeat f m (f y) := by
        change Nat.repeat f (m+1) y = _
        rw [Nat.add_comm,join]; rfl
      rw [commute,← h]
      ac_rfl

def agrees (x : Tape) := bit x.1
def top : List Bool → Nat
  | [] => 0
  | x::_ => bit x

theorem traversal (l tail : List Bool) : sum rotate top l.length (l ++ tail) = zeros l := by
  induction l generalizing tail with
  | nil => rfl
  | cons x l ih =>
    change bit x + sum rotate top l.length ((l ++ tail) ++ [x]) = _
    rw [List.append_assoc,ih]
    rfl

theorem reverseCount (s : Tape) (k : Nat) :
    sum lap agrees k s = sum rotate top k (code (Nat.repeat lap k s)) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [split lap,ih]
    let z := Nat.repeat lap k s
    change _ + sum lap agrees 1 z = sum rotate top (k+1) (code (lap z))
    conv => rhs; rw [sum,lap,(rotation z.1 z.2).2]
    rw [Nat.add_comm]
    exact congrArg (· + _) (Nat.add_zero _)

theorem onePhase (s : Tape) :
    sum lap agrees (code s).length s = zeros (code s) := by
  rw [reverseCount,exactReturn]
  simpa using traversal (code s) []

theorem conserved (s : Tape) : (code (tick s)).length = (code s).length ∧
    zeros (code (tick s)) = zeros (code s) := by
  have append (l r : List Pair) : slots (l++r) = slots l ++ slots r := by
    induction l with
    | nil => rfl
    | cons h l ih =>
      rw [List.cons_append,slots,slots,ih]
      split <;> rfl
  rcases s with ⟨x,_|⟨⟨a,b⟩,l⟩⟩
  · exact ⟨rfl,rfl⟩
  cases x <;> cases a <;> cases b <;>
    simp [tick,code,append,zeros,gate,FibreCost.exchange,slots,bit,Nat.add_comm] <;>
    simp only [← Nat.add_assoc] <;> constructor <;> first | rfl | trivial

theorem lift (s : Tape) (n : Nat) :
    sum (Nat.repeat tick (width s)) agrees n s = sum lap agrees n s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    have same : width (lap s) = width s := by
      rw [← lap_eq]
      generalize s.2.length = k
      induction k with
      | zero => rfl
      | succ k h => exact (stable _).trans h
    conv => rhs; rw [sum]
    rw [sum,show Nat.repeat tick (width s) s = lap s from lap_eq s]
    exact congrArg (_ + ·) (by simpa only [same] using ih (lap s))

theorem frequency (s : Tape) :
    sum tick agrees (width s * (code s).length) s = width s * zeros (code s) := by
  rw [strides]
  suffices h : ∀ n x, sum tick (sum (Nat.repeat tick (width x)) agrees (code x).length) n x =
      n * zeros (code x) from h _ _
  intro n
  induction n with
  | zero => intro x; simp [sum]
  | succ n ih =>
    intro x
    have h := ih (tick x)
    rw [stable,(conserved x).1,(conserved x).2] at h
    rw [sum,h,lift,onePhase,Nat.succ_mul,Nat.add_comm]

end UHM.RenewalFrequency

import ActicaContactRack
set_option autoImplicit false

/-! Online comparison. The tally and the list occur only in the
specification. The monitor carries a probe, three flags and a stop bit.
A budget exhausted before the marker returns gives no verdict. -/
namespace UHM.ContactTrace.Panel
variable {X : Type} {a : X} {P : X → X} {lamp : X → Bool} {n : Nat}

structure Flags where
  seen : Bool
  many : Bool
  lost : Bool

def note (f : Flags) (old fresh : Bool) : Flags :=
  if fresh then f else ⟨true, f.many || f.seen, f.lost || old⟩

def accept (f : Flags) := !(f.many && f.lost)

structure Cursor (X : Type) where
  probe : X
  flags : Flags
  done : Bool

def tick (P : X → X) (lamp old fresh : X → Bool) (s : Cursor X) : Cursor X :=
  if s.done then s else
    let z := P s.probe
    ⟨z,note s.flags (old s.probe) (fresh s.probe),lamp z⟩

def initial (a : X) : Cursor X := ⟨a,⟨false,false,false⟩,false⟩

def judge (P : X → X) (a : X) (lamp old fresh : X → Bool) (fuel : Nat) : Option Bool :=
  let s := Nat.repeat (tick P lamp old fresh) fuel (initial a)
  if s.done then some (accept s.flags) else none

def summary (d l : Nat) : Flags := ⟨decide (0 < d),decide (1 < d),decide (0 < l)⟩

theorem update (d l : Nat) (old fresh : Bool) :
    note (summary d l) old fresh =
      summary (d + if fresh then 0 else 1) (l + if old && !fresh then 1 else 0) := by
  cases fresh
  · cases old <;> cases d <;> cases l <;> simp [summary,note]
  · simp [summary,note]

theorem snoc (f : X → Bool) (xs : List X) (z : X) :
    tally f (xs ++ [z]) = tally f xs + if f z then 1 else 0 := by
  induction xs with
  | nil => simp only [List.nil_append,tally,Nat.zero_add,Nat.add_zero]
  | cons x xs ih => rw [List.cons_append,tally,tally,ih,Nat.add_assoc]

def census (old fresh : X → Bool) (xs : List X) :=
  summary (tally (fun x => !fresh x) xs) (tally (fun x => old x && !fresh x) xs)

theorem countNext (old fresh : X → Bool) (xs : List X) (x : X) :
    note (census old fresh xs) (old x) (fresh x) = census old fresh (xs ++ [x]) := by
  unfold census
  rw [update,snoc,snoc]
  cases fresh x <;> rfl

variable (old fresh : X → Bool) (h : Tour P a n) (single : Single lamp) (on : lamp a = true)
include h single on

theorem partialSurvey (i : Nat) (le : i ≤ n) :
    Nat.repeat (tick P lamp old fresh) i (initial a) =
      ⟨Nat.repeat P i a,census old fresh (walk P a i),decide (i=n)⟩ := by
  induction i with
  | zero =>
    rw [decide_eq_false (Nat.ne_of_lt h.positive)]
    rfl
  | succ i ih =>
    rw [Nat.repeat,ih (by omega),decide_eq_false (by omega : i ≠ n)]
    have next : walk P a (i+1) = walk P a i ++ [Nat.repeat P i a] := by
      rw [walk,walk,List.range_succ,List.map_append]
      rfl
    change tick _ _ _ _ _ = _
    have step : P (Nat.repeat P i a) = Nat.repeat P (i+1) a := rfl
    simp only [tick,Bool.false_eq_true,ite_false,step,countNext,next,h.marker single on _ (Nat.zero_lt_succ _) le]

theorem stops (fuel : Nat) :
    judge P a lamp old fresh fuel =
      if n ≤ fuel then some (accept (census old fresh (walk P a n))) else none := by
  unfold judge
  by_cases le : n ≤ fuel
  · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le le
    have steady (i : Nat) : Nat.repeat (tick P lamp old fresh) (n+i) (initial a) =
        ⟨a,census old fresh (walk P a n),true⟩ := by
      induction i with
      | zero => rw [Nat.add_zero,partialSurvey old fresh h single on n (Nat.le_refl _),h.home,decide_eq_true rfl]
      | succ i ih => rw [Nat.add_succ,Nat.repeat,ih]; rfl
    rw [steady,ite_eq_left le]
    rfl
  · rw [partialSurvey old fresh h single on fuel (by omega),decide_eq_false (by omega : fuel ≠ n),
      ite_eq_right le]
    rfl

end UHM.ContactTrace.Panel

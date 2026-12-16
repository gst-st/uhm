import BellClock
import BellNormalize
set_option autoImplicit false

/-! Sampling is an actual sequence of marked reports. Distinguish a
uniform tour of the named reports from counting every tick of a device
with a time cost for displaying a report. -/
namespace OperationalNetwork.Bell.Exposure
open Clock
variable {R : Type}

def rotate : List R → List R
  | [] => []
  | x :: xs => xs ++ [x]

def scan (l : List R) (empty : R) (i : Nat) :=
  (orbit rotate i l).headD empty

theorem order (l : List R) (i : Nat) : (orbit rotate i l).Perm l := by
  induction i with
  | zero => exact .refl _
  | succ i ih =>
    rw [orbit]
    apply List.Perm.trans _ ih
    cases orbit rotate i l with
    | nil => exact .refl _
    | cons x xs => exact List.perm_append_comm (l₁ := xs) (l₂ := [x])

theorem sweep (l : List R) (empty : R) : Exact l (scan l empty) := by
  have initial (p : List R) (t : List R) (i : Nat) (h : orbit rotate i l = p ++ t) :
      block (scan l empty) i p.length = p := by
    induction p generalizing t i with
    | nil => rfl
    | cons x p ih =>
      have next : orbit rotate (i+1) l = p ++ (t ++ [x]) := by
        rw [orbit,h,List.cons_append,rotate,List.append_assoc]
      rw [List.length_cons,block,ih _ _ next,scan,h]
      rfl
  intro i
  have p := order l i
  rw [← p.length_eq,initial _ [] i (List.append_nil _).symm]
  exact p

abbrev Sign := Bool × Bool
abbrev Tag := Sign × Nat

/-- A run of visible slots. A slot keeps its sign and index while
the display holds it for the specified number of ticks. -/
def line (s : Sign) (ticks : Nat) : Nat → List Tag
  | 0 => []
  | n+1 => List.replicate ticks (s,n) ++ line s ticks n

def pick (s : Sign) (t : Tag) : Bool := t.1 == s

private theorem group (p : R → Bool) (x : R) (m : Nat) :
    (List.replicate m x).countP p = if p x then m else 0 := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [List.replicate_succ,List.countP_cons,ih]
    cases p x <;> simp

theorem count (s t : Sign) (k n : Nat) :
    (line s k n).countP (pick t) = if s == t then k*n else 0 := by
  induction n with
  | zero => simp [line]
  | succ n ih =>
    rw [line,List.countP_append,group,ih]
    unfold pick
    cases s == t <;> simp [Nat.mul_succ,Nat.add_comm]

def lane (s : Sign) (k : Nat) (n : Int) := line s (n.toNat^k) n.toNat

def schedule (c : Counts) (k : Nat) :=
  lane (true,true) k c.pp ++ lane (true,false) k c.pm ++
  lane (false,true) k c.mp ++ lane (false,false) k c.mm

def collect (l : List Tag) : Counts :=
  ⟨l.countP (pick (true,true)),l.countP (pick (true,false)),
    l.countP (pick (false,true)),l.countP (pick (false,false)),
    Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _⟩

def scale (c : Counts) (k : Nat) : Counts :=
  ⟨c.pp^(k+1),c.pm^(k+1),c.mp^(k+1),c.mm^(k+1),
    Int.pow_nonneg c.nonneg.1,Int.pow_nonneg c.nonneg.2.1,
    Int.pow_nonneg c.nonneg.2.2.1,Int.pow_nonneg c.nonneg.2.2.2⟩

theorem reading {c : Counts} {k : Nat} {s : Nat → Tag}
    (h : Exact (schedule c k) s) (i : Nat) :
    collect (block s i (schedule c k).length) = scale c k := by
  simp only [collect,readout h]
  simp only [schedule,lane,List.countP_append,count]
  simp [scale,Int.natCast_mul,Int.natCast_pow,Int.toNat_of_nonneg c.nonneg.1,
    Int.toNat_of_nonneg c.nonneg.2.1,Int.toNat_of_nonneg c.nonneg.2.2.1,
    Int.toNat_of_nonneg c.nonneg.2.2.2,Int.pow_succ]

def cycle (c : Counts) (k i : Nat) :=
  let l := schedule c k
  collect (block (scan l ((false,false),0)) i l.length)

theorem measured (c : Counts) (k i : Nat) : cycle c k i = scale c k :=
  reading (sweep _ _) i

private theorem before (s : Sign) (n : Nat) (x : Tag) (m : x ∈ line s 1 n) :
    x.1 = s ∧ x.2 < n := by
  induction n with
  | zero => exact False.elim (List.not_mem_nil m)
  | succ n ih =>
    change x ∈ (s,n) :: line s 1 n at m
    rcases List.mem_cons.mp m with rfl|hit
    · exact ⟨rfl,Nat.lt_succ_self _⟩
    exact ⟨(ih hit).1,Nat.lt_succ_of_lt (ih hit).2⟩

private theorem fresh (s : Sign) (n : Nat) (l : List Tag) (tail : l.Nodup)
    (other : ∀ x ∈ l, x.1 ≠ s) : (line s 1 n ++ l).Nodup := by
  induction n with
  | zero => exact tail
  | succ n ih =>
    apply List.nodup_cons.mpr
    refine ⟨fun h => ?_,ih⟩
    rcases List.mem_append.mp h with hit|hit
    · exact Nat.lt_irrefl n (before _ _ _ hit).2
    exact other _ hit rfl

theorem slots (c : Counts) : (schedule c 0).Nodup := by
  simp only [schedule,lane,Nat.pow_zero,List.append_assoc]
  have key (s : Sign) (n : Nat) (x : Tag) (h : x ∈ line s 1 n) := (before s n x h).1
  apply fresh
  · apply fresh
    · apply fresh
      · simpa only [List.append_nil] using fresh (false,false) c.mm.toNat [] .nil
          (fun _ m => False.elim (List.not_mem_nil m))
      intro x m
      rw [key _ _ _ m]; decide
    intro x m
    rcases List.mem_append.mp m with a|a <;> rw [key _ _ _ a] <;> decide
  intro x m
  rcases List.mem_append.mp m with a|m
  · rw [key _ _ _ a]; decide
  rcases List.mem_append.mp m with a|a <;> rw [key _ _ _ a] <;> decide

structure Live (c : Counts) (s : Nat → Tag) : Prop where
  emits : ∀ i, s i ∈ schedule c 0
  step : Predictable s
  access : Available (schedule c 0) s

theorem faithful {c : Counts} {s : Nat → Tag} (h : Live c s) (i : Nat) :
    collect (block s i (schedule c 0).length) = c := by
  rw [reading (exactOfAccess (slots c) h.emits h.step h.access)]
  simp only [scale,Int.pow_succ,Int.pow_zero,Int.one_mul]

#print axioms measured
#print axioms faithful
end OperationalNetwork.Bell.Exposure

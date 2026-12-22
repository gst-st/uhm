import ActicaTraceShield
set_option autoImplicit false

/-! Fixed controls, one public bit, no uniform profile bound.
The natural register is explicit. No free store or energy is inferred. -/
namespace UHM.TraceWheel
open ActicaEffectSource TraceShield SelfTrace

def op : Nat → Nat → Nat
  | 0, x => x
  | 1, x => x / 2
  | 2, x => 2*x
  | _+3, x => 2*x+1

def bit (x : Nat) := decide (x % 2 = 1)
def cell : Cell Nat Bool where
  table := ⟨0,op,fun _ => rfl⟩
  move := id
  org := bit
  keeps _ := rfl

abbrev Key := Fin 4
def pulse (a : Key) : Input cell.plant := ((0,false,a.val),1)
def exec (w : List Key) (x : Nat) := w.foldl (fun z a => op a.val z) x

theorem paid (w : List Key) (x : Nat) :
    Paid cell.plant (cell.seed x) (w.map pulse) (cell.seed (exec w x)) := by
  induction w generalizing x with
  | nil => exact .nil _
  | cons a w ih =>
    exact .cons (Nat.zero_lt_succ 0) (cell.paid (0,false,a.val) (cell.seed x)).1
      (ih (op a.val x))

/-- Every register value of n bits can be prepared from the same blank. -/
theorem prepare (n x : Nat) (lt : x < 2^n) :
    ∃ w : List Key, w.length = n ∧ exec w 0 = x := by
  induction n generalizing x with
  | zero =>
    rw [Nat.pow_zero] at lt
    exact ⟨[],rfl,show 0 = x by omega⟩
  | succ n ih =>
    rw [Nat.pow_succ] at lt
    obtain ⟨w,len,e⟩ := ih (x/2) (by omega)
    have add (i : Key) : exec (w ++ [i]) 0 = op i.val (x/2) := by
      unfold exec at *
      rw [List.foldl_append,e]
      rfl
    by_cases p : x%2 = 0
    · refine ⟨w ++ [2],by simp [len],(add 2).trans ?_⟩
      change 2*(x/2) = x
      omega
    · refine ⟨w ++ [3],by simp [len],(add 3).trans ?_⟩
      change 2*(x/2)+1 = x
      omega

def low : Nat → Nat → Nat
  | 0, _ => 0
  | n+1, x => 2 * low n (x/2) + x%2

theorem bound (n x : Nat) : low n x < 2^n := by
  induction n generalizing x with
  | zero => exact Nat.zero_lt_succ 0
  | succ n ih =>
    rw [low,Nat.pow_succ]
    have := ih (x/2)
    omega

theorem fill (n x : Nat) (h : x < 2^n) : low n x = x := by
  induction n generalizing x with
  | zero => rw [Nat.pow_zero] at h; rw [low]; omega
  | succ n ih =>
    rw [Nat.pow_succ] at h
    rw [low,ih _ (by omega)]
    omega

theorem split (n x y : Nat) : low (n+1) x = low (n+1) y ↔
    bit x = bit y ∧ low n (x/2) = low n (y/2) := by
  rw [low,low]
  constructor
  · intro h
    have e : x%2 = y%2 := by omega
    exact ⟨by simp only [bit,e],by omega⟩
  · rintro ⟨h,e⟩
    rw [e]
    have same : x%2 = 1 ↔ y%2 = 1 := decide_eq_decide.mp h
    by_cases a : x%2 = 1
    · rw [a,same.mp a]
    · have b := mt same.mpr a
      omega

theorem weaken (n x y : Nat) (e : low (n+1) x = low (n+1) y) :
    low n x = low n y := by
  induction n generalizing x y with
  | zero => rfl
  | succ n ih =>
    obtain ⟨a,b⟩ := (split _ _ _).mp e
    exact (split _ _ _).mpr ⟨a,ih _ _ b⟩

theorem move (a : Key) (n x y : Nat) (e : low (n+2) x = low (n+2) y) :
    low (n+1) (op a.val x) = low (n+1) (op a.val y) := by
  rcases a with ⟨_|⟨_|⟨_|i⟩⟩,hi⟩
  · exact weaken _ _ _ e
  · exact ((split _ _ _).mp e).2
  · change low _ (2*x) = low _ (2*y)
    apply (split _ _ _).mpr
    exact ⟨by simp [bit],by simpa using weaken n x y (weaken _ _ _ e)⟩
  · change low _ (2*x+1) = low _ (2*y+1)
    rw [split,show (2*x+1)/2=x by omega,show (2*y+1)/2=y by omega]
    exact ⟨by simp [bit],weaken _ _ _ (weaken _ _ _ e)⟩

def Same (n x y : Nat) := ∀ w : List Key, w.length ≤ n →
  org (M := cell.plant) (cell.seed (exec w x)) = org (M := cell.plant) (cell.seed (exec w y))

theorem horizon (n x y : Nat) : Same n x y ↔ low (n+1) x = low (n+1) y := by
  induction n generalizing x y with
  | zero =>
    constructor
    · exact fun h => (split _ _ _).mpr ⟨h [] (by decide),rfl⟩
    · intro e w len
      have z := List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero len)
      subst w
      exact ((split _ _ _).mp e).1
  | succ n ih =>
    constructor
    · intro h
      exact (split _ _ _).mpr ⟨h [] (Nat.zero_le _),(ih _ _).mp
        (fun w le => h (1::w) (Nat.succ_le_succ le))⟩
    · intro e w len
      cases w with
      | nil => exact ((split _ _ _).mp e).1
      | cons a w => exact (ih _ _).mpr (move a n x y e) w (Nat.le_of_succ_le_succ len)

theorem exactCount (n : Nat) :
    (∀ x, ∃ i : Fin (2^(n+1)), Same n x i.val) ∧
    (∀ i j : Fin (2^(n+1)), Same n i.val j.val → i = j) := by
  constructor
  · intro x
    exact ⟨⟨_,bound (n+1) x⟩,(horizon _ _ _).mpr (fill _ _ (bound _ _)).symm⟩
  · intro i j e
    exact Fin.ext (((fill _ _ i.isLt).symm.trans ((horizon _ _ _).mp e)).trans (fill _ _ j.isLt))

end UHM.TraceWheel

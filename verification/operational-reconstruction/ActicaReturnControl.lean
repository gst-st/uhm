import Std
set_option autoImplicit false

/-! A cyclic source, a finite observation and a single corrective action.
The error is a bound per observation window. There is no probabilistic
assumption on the starting phase or the locations of wrong readings. -/
namespace UHM.ReturnControl

def tail (x : Nat → Bool) (i : Nat) := x (i+1)

def dist : Nat → (Nat → Bool) → (Nat → Bool) → Nat
  | 0, _, _ => 0
  | n+1, x, y => (if x 0 = y 0 then 0 else 1) + dist n (tail x) (tail y)

theorem triangle (n : Nat) (x z y : Nat → Bool) :
    dist n x y ≤ dist n x z + dist n z y := by
  induction n generalizing x z y with
  | zero => exact Nat.le_refl 0
  | succ n ih =>
    have h := ih (tail x) (tail z) (tail y)
    simp only [dist]
    by_cases a : x 0 = z 0
    · simp only [a, ite_true, Nat.zero_add]
      omega
    by_cases b : z 0 = y 0
    · rw [← b, ite_eq_right a, ite_eq_left rfl]
      omega
    rw [ite_eq_right a,ite_eq_right b]
    split <;> omega

/-- Construct the ambiguous report, including for unequal error allowances. -/
theorem split_error (n a b : Nat) (x y : Nat → Bool) :
    dist n x y ≤ a+b ↔ ∃ z, dist n x z ≤ a ∧ dist n z y ≤ b := by
  refine ⟨?_, fun ⟨z,h,k⟩ => Nat.le_trans (triangle n x z y) (Nat.add_le_add h k)⟩
  induction n generalizing x y a b with
  | zero => exact fun _ => ⟨x,Nat.zero_le _,Nat.zero_le _⟩
  | succ n ih =>
    intro h
    rw [dist] at h
    by_cases eq : x 0 = y 0
    · rw [ite_eq_left eq] at h
      obtain ⟨z,p,q⟩ := ih a b (tail x) (tail y) (by omega)
      exact ⟨fun | 0 => x 0 | i+1 => z i, by
        simp only [dist,eq,ite_true,Nat.zero_add]
        exact ⟨p,q⟩⟩
    rw [ite_eq_right eq] at h
    by_cases ha : a = 0
    · obtain ⟨z,p,q⟩ := ih a (b-1) (tail x) (tail y) (by omega)
      refine ⟨fun | 0 => x 0 | i+1 => z i, ?_, ?_⟩
      · change (if x 0 = x 0 then 0 else 1) + dist n (tail x) z ≤ a
        simpa using p
      · change (if x 0 = y 0 then 0 else 1) + dist n z (tail y) ≤ b
        rw [ite_eq_right eq]
        omega
    · obtain ⟨z,p,q⟩ := ih (a-1) b (tail x) (tail y) (by omega)
      refine ⟨fun | 0 => y 0 | i+1 => z i, ?_, ?_⟩
      · change (if x 0 = y 0 then 0 else 1) + dist n (tail x) z ≤ a
        rw [ite_eq_right eq]
        omega
      · change (if y 0 = y 0 then 0 else 1) + dist n z (tail y) ≤ b
        simpa using q

theorem flip (m : Nat) (x y : Nat → Bool) : dist m x y = dist m y x := by
  induction m generalizing x y with
  | zero => rfl
  | succ m ih => simp only [dist, ih (tail x) (tail y), eq_comm (a := x 0)]

theorem mono (m n : Nat) (le : m ≤ n) (x y : Nat → Bool) :
    dist m x y ≤ dist n x y := by
  induction m generalizing n x y with
  | zero => exact Nat.zero_le _
  | succ m ih =>
    cases n with
    | zero => omega
    | succ n => exact Nat.add_le_add_left (ih n (by omega) (tail x) (tail y)) _

def signal (wide : Bool) (i : Fin 4) (t : Nat) : Bool :=
  decide ((i.val+t)%4 < if wide then 2 else 1)

theorem cycle (w : Bool) (i : Fin 4) :
    tail (tail (tail (tail (signal w i)))) = signal w i := by
  funext t
  unfold tail signal
  rw [show i.val+(t+1+1+1+1) = i.val+t+4 by omega, Nat.add_mod_right]

theorem block (n : Nat) (w : Bool) (i j : Fin 4) :
    dist (n+4) (signal w i) (signal w j) =
      dist 4 (signal w i) (signal w j) + dist n (signal w i) (signal w j) := by
  simp only [dist,cycle,Nat.add_zero,Nat.add_assoc]

def width (w : Bool) := if w then 2 else 3

/-- A fixed pair realizes the last ambiguity for all budgets. -/
def witness (w : Bool) : Fin 4 := if w then 2 else 1

theorem last_tie (e : Nat) (w : Bool) :
    dist (4*e+(width w-1)) (signal w (witness w)) (signal w (witness w+1)) = 2*e := by
  induction e with
  | zero => cases w <;> decide
  | succ e ih =>
    have h : dist 4 (signal w (witness w)) (signal w (witness w+1)) = 2 := by
      cases w <;> decide
    rw [show 4*(e+1)+(width w-1) = 4*e+(width w-1)+4 by omega,block,h,ih]
    omega

theorem separated (w : Bool) (e : Nat) (i j : Fin 4) (ne : i ≠ j) :
    2*e < dist (4*e+width w) (signal w i) (signal w j) := by
  induction e with
  | zero =>
    have h : ∀ b : Bool, ∀ u v : Fin 4, u ≠ v →
        0 < dist (width b) (signal b u) (signal b v) := by decide
    simpa using h w i j ne
  | succ e ih =>
    have h : ∀ b : Bool, ∀ u v : Fin 4, u ≠ v →
        2 ≤ dist 4 (signal b u) (signal b v) := by decide
    have q := h w i j ne
    rw [show 4*(e+1)+width w = 4*e+width w+4 by omega,block]
    omega

variable {X A : Type}

/-- Reject both unsupported reports and conflicts. Several possible
starts are harmless if all their requested commands agree. -/
def consensus [DecidableEq A] (need : X → A) : List X → Option A
  | [] => none
  | x :: xs => if xs.all (fun y => decide (need y = need x)) then some (need x) else none

theorem consensus_iff [DecidableEq A] (need : X → A) (ys : List X) (a : A) :
    consensus need ys = some a ↔ (∃ x, x ∈ ys) ∧ ∀ y ∈ ys, need y = a := by
  cases ys with
  | nil => simp [consensus]
  | cons x xs =>
    rw [consensus]
    constructor
    · intro h
      split at h
      · rename_i all
        have eq := Option.some.inj h
        refine ⟨⟨x, List.mem_cons_self⟩, ?_⟩
        intro y hy
        rcases List.mem_cons.mp hy with rfl|mem
        · exact eq
        · exact Eq.trans (of_decide_eq_true (List.all_eq_true.mp all y mem)) eq
      · contradiction
    · rintro ⟨_,ok⟩
      have eq := ok x List.mem_cons_self
      have h : xs.all (fun y => decide (need y = need x)) = true := by
        apply List.all_eq_true.mpr
        intro y hy
        exact decide_eq_true ((ok y (List.mem_cons_of_mem x hy)).trans eq.symm)
      rw [ite_eq_left h,eq]

def readCommand [DecidableEq A] (f : X → Nat → Bool) (need : X → A) (e n : Nat)
    (z : Nat → Bool) (xs : List X) : Option A :=
  consensus need (xs.filter (fun x => decide (dist n (f x) z ≤ e)))

theorem exact_command [DecidableEq A] (f : X → Nat → Bool) (need : X → A)
    (e n : Nat) (z : Nat → Bool) (xs : List X) (cover : ∀ x, x ∈ xs) (a : A) :
    readCommand f need e n z xs = some a ↔
      (∃ x, dist n (f x) z ≤ e) ∧ ∀ y, dist n (f y) z ≤ e → need y = a := by
  simp only [readCommand, consensus_iff, List.mem_filter, cover, true_and, decide_eq_true_eq]

theorem same_prefix (n : Nat) (z z' : Nat → Bool) (agree : ∀ t < n, z t = z' t)
    (x : Nat → Bool) : dist n x z = dist n x z' := by
  induction n generalizing x z z' with
  | zero => rfl
  | succ n ih =>
    have h := ih (tail z) (tail z') (fun t ht => agree (t+1) (by omega)) (tail x)
    rw [dist,dist,agree 0 (by omega),h]

theorem finite_reader [DecidableEq A] (f : X → Nat → Bool) (need : X → A) (e n : Nat)
    (z z' : Nat → Bool) (agree : ∀ t < n, z t = z' t) (xs : List X) :
    readCommand f need e n z xs = readCommand f need e n z' xs := by
  have h : (fun x => decide (dist n (f x) z ≤ e)) =
      (fun x => decide (dist n (f x) z' ≤ e)) := by
    funext x
    rw [same_prefix n z z' agree (f x)]
  unfold readCommand
  rw [h]

def Solves (f : X → Nat → Bool) (need : X → A) (e n : Nat)
    (k : (Nat → Bool) → Option A) :=
  ∀ x z, dist n (f x) z ≤ e → k z = some (need x)

theorem criterion [DecidableEq A] (f : X → Nat → Bool) (need : X → A) (e n : Nat)
    (xs : List X) (cover : ∀ x, x ∈ xs) :
    (∃ k, Solves f need e n k) ↔
      ∀ x y, need x ≠ need y → 2*e < dist n (f x) (f y) := by
  constructor
  · rintro ⟨k,ok⟩ x y ne
    apply Nat.lt_of_not_ge
    intro h
    obtain ⟨z,p,q⟩ := (split_error n e e (f x) (f y)).mp (by omega)
    have l := ok x z p
    have r := ok y z (by rw [flip]; exact q)
    exact ne (Option.some.inj (l.symm.trans r))
  · intro sep
    refine ⟨fun z => readCommand f need e n z xs, ?_⟩
    intro x z p
    have unique : ∀ y, dist n (f y) z ≤ e → need y = need x := by
      intro y q
      have t := triangle n (f y) z (f x)
      rw [flip n z] at t
      apply Decidable.byContradiction
      intro h
      have s := sep y x h
      omega
    exact (exact_command f need e n z xs cover (need x)).mpr ⟨⟨x,p⟩,unique⟩

/-- The final command is unique for the goal of returning to zero. -/
def command (n : Nat) (i : Fin 4) : Fin 4 := ⟨(8-i.val-n%4)%4, by omega⟩

theorem correct (n : Nat) (i k : Fin 4) :
    k = command n i ↔ (i.val+n+k.val)%4 = 0 := by
  rw [Fin.ext_iff]
  change k.val = (8-i.val-n%4)%4 ↔ _
  constructor <;> intro h <;> omega

theorem different (n : Nat) (i j : Fin 4) :
    command n i ≠ command n j ↔ i ≠ j := by
  have a := (correct n i _).mp rfl
  have b := (correct n j _).mp rfl
  constructor
  · exact fun h eq => h (congrArg (command n) eq)
  · intro h eq
    rw [eq] at a
    omega

theorem threshold (w : Bool) (e n : Nat) :
    (∃ k, Solves (signal w) (command n) e n k) ↔ 4*e+width w ≤ n := by
  rw [criterion _ _ _ _ (List.finRange 4) List.mem_finRange]
  constructor
  · intro sep
    have ne : witness w ≠ witness w+1 := by cases w <;> decide
    have t := sep _ _ ((different n _ _).mpr ne)
    apply Nat.le_of_not_gt
    intro tooShort
    have hw : 0 < width w := by cases w <;> decide
    have h := mono n (4*e+(width w-1)) (by omega) (signal w (witness w)) (signal w (witness w+1))
    rw [last_tie] at h
    omega
  · intro h i j ne
    exact Nat.lt_of_lt_of_le (separated w e i j ((different n i j).mp ne))
      (mono _ _ h _ _)

end UHM.ReturnControl

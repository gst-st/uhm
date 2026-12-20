import ActicaReturnCases
set_option autoImplicit false

/-! The medium need not be periodic by assumption or independent of
the source in the first theorem. The finite reduction uses autonomy. -/
namespace UHM.Powered
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Inquiry.Iteration
open Development

variable {X O V Y : Type} {P : System X X O V} {R : X → X → Prop}
  {work : Work X} {x : Nat → X} {p : Nat → Bool}

def Continues (R : X → X → Prop) (x : Nat → X) :=
  ∀ i, ∃ j, i < j ∧ ¬ R (x i) (x j)

def issued (p : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n+1 => issued p n + (p n).toNat

private theorem after {i j : Nat} (h : i ≤ j) : issued p i ≤ issued p j := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (Nat.le_add_right _ _)

private theorem locate {i j : Nat} (lt : issued p i < issued p j) :
    ∃ k, i ≤ k ∧ p k = true := by
  induction j with
  | zero => exact False.elim (Nat.not_lt_zero _ lt)
  | succ j ih =>
    cases e : p j with
    | false =>
      rw [issued,e,Bool.toNat_false,Nat.add_zero] at lt
      exact ih lt
    | true =>
      exact ⟨j,Nat.le_of_not_gt fun h => Nat.not_lt_of_ge (after h) lt,e⟩

theorem stream (W : Wired work P) (L : OrderLaw P R) (up : R (P.step (x 0) (x 0)) (x 0))
    (move : ∀ n, x (n+1) = (work (x n) (p n).toNat).getD (x n)) :
    Continues R x ↔ ¬ Trap P R (x 0) ∧ ∀ i, ∃ j, i ≤ j ∧ p j = true := by
  have names (n) : x n = name P.step (x 0) (issued p n) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [move,issued,ih]
      cases p n <;> simp only [Bool.toNat_false,Bool.toNat_true,(W _).1,(W _).2] <;> rfl
  constructor
  · intro growing
    have progress (i) : ∃ j, issued p i < issued p j := by
      obtain ⟨j,_,bad⟩ := growing i
      rw [names i,names j] at bad
      exact ⟨j,Nat.lt_of_not_ge fun h => bad (later L up h)⟩
    refine ⟨?_,fun i => (progress i).elim fun _ lt => locate lt⟩
    rintro ⟨z,h,base,stop⟩
    obtain ⟨k,hk⟩ := ceiling L up h
    have many (n : Nat) : ∃ i, n ≤ issued p i := by
      induction n with
      | zero => exact ⟨0,Nat.zero_le _⟩
      | succ n ih =>
        obtain ⟨i,hi⟩ := ih
        obtain ⟨j,hj⟩ := progress i
        exact ⟨j,Nat.lt_of_le_of_lt hi hj⟩
    obtain ⟨i,hi⟩ := many k
    obtain ⟨j,_,bad⟩ := growing i
    rw [names i,names j] at bad
    exact bad (L.trans (later L up hi) (L.trans hk (confines L base stop (born P (x 0) _))))
  rintro ⟨clear,recur⟩ i
  obtain ⟨j,hj,ok⟩ := recur i
  refine ⟨j+1,Nat.lt_succ_of_le hj,?_⟩
  rw [names i,names (j+1),(criterion L up).mp clear,issued,ok]
  exact Nat.not_le_of_lt (Nat.lt_succ_of_le (after hj))

private theorem search (test : Nat → Prop) [DecidablePred test] (n : Nat) :
    (∃ i, i < n ∧ test i) ∨ (∀ i, i < n → ¬ test i) := by
  induction n with
  | zero => exact .inr fun _ h => (Nat.not_lt_zero _ h).elim
  | succ n ih =>
    rcases ih with ⟨i,hi,h⟩ | none
    · exact .inl ⟨i,Nat.lt_succ_of_lt hi,h⟩
    by_cases yes : test n
    · exact .inl ⟨n,Nat.lt_succ_self _,yes⟩
    right
    intro i hi
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt|rfl
    · exact none i lt
    exact yes

private theorem collision [DecidableEq Y] (n : Nat) (s : Nat → Y) (slots : List Y)
    (size : slots.length ≤ n) (inside : ∀ i, i ≤ n → s i ∈ slots) :
    ∃ i j, i < j ∧ j ≤ n ∧ s i = s j := by
  have mem := inside 0 (Nat.zero_le _)
  induction n generalizing s slots with
  | zero =>
    have empty := List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero size)
    rw [empty] at mem
    contradiction
  | succ n ih =>
    rcases search (fun i => s (i+1) = s 0) (n+1) with ⟨i,hi,eq⟩|none
    · exact ⟨0,i+1,Nat.zero_lt_succ _,hi,eq.symm⟩
    obtain ⟨l,r,rfl⟩ := List.append_of_mem mem
    have rest (i) (le : i ≤ n) : s (i+1) ∈ l ++ r := by
      apply List.mem_append.mpr
      rcases List.mem_append.mp (inside _ (Nat.succ_le_succ le)) with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with eq|h
      · exact (none i (Nat.lt_succ_of_le le) eq).elim
      exact .inr h
    obtain ⟨i,j,lt,le,eq⟩ := ih (fun i => s (i+1)) (l ++ r)
      (by simp only [List.length_append,List.length_cons] at size ⊢; omega)
      rest (rest 0 (Nat.zero_le _))
    exact ⟨i+1,j+1,Nat.succ_lt_succ lt,Nat.succ_le_succ le,eq⟩

/-- A single observed delivery suffices on a finite reversible orbit.
Without injectivity one receipt after the transient is sufficient. -/
theorem finite [DecidableEq Y] (slots : List Y) (s : Nat → Y) (f : Y → Y)
    (inside : ∀ i, s i ∈ slots) (step : ∀ i, s (i+1) = f (s i)) (emit : Y → Bool) :
    (∀ i, ∃ j, i ≤ j ∧ emit (s j) = true) ↔
      ∃ t, (slots.length ≤ t ∨ Function.Injective f) ∧ emit (s t) = true := by
  constructor
  · intro h
    obtain ⟨t,le,ok⟩ := h slots.length
    exact ⟨t,.inl le,ok⟩
  rintro ⟨t,gate,hit⟩ n
  obtain ⟨i,j,lt,le,eq⟩ := collision slots.length s slots (Nat.le_refl _) (fun k _ => inside k)
  let k := j-i
  have pos : 0 < k := Nat.sub_pos_of_lt lt
  have forward (a b) (h : a ≤ b) (e : s a = s (a+k)) : s b = s (b+k) := by
    induction h with
    | refl => exact e
    | step _ ih => rw [Nat.succ_add,step,step,ih]
  have start : s i = s (i+k) := by rw [show i+k = j from Nat.add_sub_of_le (Nat.le_of_lt lt)]; exact eq
  have loop : s t = s (t+k) := by
    rcases gate with late|inj
    · exact forward i t (Nat.le_trans (Nat.le_of_lt lt) (Nat.le_trans le late)) start
    have cancel (a) (e : s a = s (a+k)) : s 0 = s k := by
      induction a with
      | zero => rwa [Nat.zero_add] at e
      | succ a ih =>
        rw [Nat.succ_add,step,step] at e
        exact ih (inj e)
    exact forward 0 t (Nat.zero_le _) (by rw [Nat.zero_add]; exact cancel i start)
  have again (m) : s (t+m*k) = s t := by
    induction m with
    | zero => rw [Nat.zero_mul,Nat.add_zero]
    | succ m ih => rw [Nat.succ_mul,← Nat.add_assoc,← forward t _ (Nat.le_add_right _ _) loop,ih]
  exact ⟨t+n*k,Nat.le_trans (Nat.le_mul_of_pos_right n pos) (Nat.le_add_left _ _),
    (congrArg emit (again n)).trans hit⟩

theorem autonomous [DecidableEq Y] (W : Wired work P) (L : OrderLaw P R)
    (up : R (P.step (x 0) (x 0)) (x 0)) (slots : List Y) (s : Nat → Y)
    (f : Y → Y) (inside : ∀ i, s i ∈ slots) (step : ∀ i, s (i+1) = f (s i))
    (emit : Y → Bool)
    (move : ∀ n, x (n+1) = (work (x n) (emit (s n)).toNat).getD (x n)) :
    Continues R x ↔ ¬ Trap P R (x 0) ∧
      ∃ t, (slots.length ≤ t ∨ Function.Injective f) ∧ emit (s t) = true := by
  exact (stream (p := fun n => emit (s n)) W L up move).trans
    (and_congr_right fun _ => finite slots s f inside step emit)

/-- A pulse on a transient is insufficient. Even reversibility ceases
to suffice if the medium can escape every finite catalogue. -/
theorem boundary :
    (∃ f : Bool → Bool, ∃ s : Nat → Bool, (∀ i, s (i+1) = f (s i)) ∧
      s 0 = true ∧ ∀ i, s (i+1) = false) ∧
    (∃ f : Int → Int, Function.Injective f ∧ (∀ y, ∃ x, f x = y) ∧ ∃ s : Nat → Int,
      (∀ i, s (i+1) = f (s i)) ∧ s 0 = 0 ∧ ∀ i, s (i+1) ≠ 0) := by
  refine ⟨⟨fun _ => false,fun i => decide (i = 0),fun i => by simp,rfl,fun i => by simp⟩,
    fun j => j+1,fun {_ _} e => by dsimp at e; omega,fun j => ⟨j-1,by dsimp; omega⟩,
    fun i => i,fun i => by simp,rfl,fun i => by dsimp; omega⟩

/-- Strict progress in states need not enlarge the command repertoire. -/
def counter : System Nat Nat Unit Nat := ⟨fun _ x => x+1,fun _ x => x⟩

theorem same_command :
    Continues (fun i j => j ≤ i) (name counter.step 0) ∧
    ∀ n, Old counter (fun i j => j ≤ i) 0 (name counter.step 0 n) := by
  have count (i : Nat) : name counter.step 0 i = i := by
    induction i with
    | zero => rfl
    | succ i ih => rw [name,ih]; rfl
  constructor
  · intro i
    refine ⟨i+1,Nat.lt_succ_self _,?_⟩
    rw [count,count]
    exact Nat.not_succ_le_self _
  intro n
  rw [count]
  induction n with
  | zero => exact .seed (Nat.le_refl _)
  | succ n ih => exact .call (k := 0) (Nat.le_refl _) ih

end UHM.Powered

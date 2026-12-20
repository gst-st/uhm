import ActicaLawInterval
import SourceSurvey
set_option autoImplicit false

/-! A controller only sees the physical port. Its finite report must
survive reuse in both slots and prescribe an actual resource. -/
namespace UHM.Source
open LawInterval

def dyn (m : Table) : Dynamics Nat := ⟨m,Nat.succ⟩
def Forward (m : Table) := ∀ i j, j ≤ m i j
def kernel {X : Type} (q : Nat → X) : Rel Nat := fun x y => q x = q y

variable {m : Table} {X R Y : Type} {code : Nat → Y} {n k : Nat}

theorem Candidate.stall (h : Candidate 0 m) (forward : Forward m) {x y : Nat} (lt : x < y) :
    m x y = y := by
  obtain ⟨_,_,s⟩ := h.tested
  have rate := h.rate
  have no : ¬ m y y ≤ m x y := fun e => Nat.not_le_of_gt lt ((s.pass (by omega) h.brake x y).mp e)
  rw [s.diagonal] at no
  have := forward x y
  omega

/-- A single collision forces a permanent tail. There is no
assumption that the report itself is monotone. -/
theorem freeze (h : Candidate 0 m) (forward : Forward m)
    (ok : Congruent (dyn m) (kernel code)) {x y : Nat} (lt : x < y)
    (eq : code x = code y) : code x = code (x+1) := by
  obtain ⟨_,_,s⟩ := h.tested
  have a : code (m x x) = code (m x y) := ok.act (ok.eqv.refl x) eq
  rw [s.diagonal,h.rate,h.stall forward lt] at a
  exact eq.trans a.symm

theorem noInjection (n : Nat) (f : Nat → Nat) (range : ∀ i, f i < n)
    (inj : ∀ i j, i ≤ n → j ≤ n → f i = f j → i = j) : False := by
  induction n generalizing f with
  | zero => exact Nat.not_lt_zero _ (range 0)
  | succ n ih =>
    let g := fun i => if f (i+1) = n then f 0 else f (i+1)
    -- Only the first n+1 indices are used in the induction.
    have spare : ∀ i, i ≤ n → f (i+1) ≠ f 0 := by
      intro i le e
      have := inj _ _ (by omega) (by omega) e
      omega
    by_cases z : n = 0
    · have := spare 0 (by omega)
      have := range 0
      have := range (0+1)
      omega
    apply ih (fun i => if i ≤ n then g i else 0)
    · intro i
      by_cases le : i ≤ n
      · rw [ite_eq_left le]
        have := spare i le
        have := range 0
        have := range (i+1)
        unfold g
        split <;> omega
      rw [ite_eq_right le];omega
    intro i j li lj e
    rw [ite_eq_left li,ite_eq_left lj] at e
    have ai := spare i li
    have aj := spare j lj
    suffices f (i+1) = f (j+1) from Nat.succ.inj (inj _ _ (by omega) (by omega) this)
    unfold g at e
    split at e <;> split at e <;> omega

private theorem runTail (ok : Congruent (dyn m) (kernel code)) (e : code k = code (k+1))
    (i : Nat) (le : k ≤ i) : code i = code k := by
  induction le with
  | refl => rfl
  | step _ ih => exact (show code _ = code (k+1) from ok.update ih).trans e.symm

private theorem cap (h : Candidate 0 m) (forward : Forward m)
    (f : Nat → Fin (n+1)) (ok : Congruent (dyn m) (kernel f)) :
    f n = f (n+1) := by
  by_cases e : f n = f (n+1)
  · exact e
  exfalso
  apply noInjection (n+1) (fun i => (f i).val) (fun i => (f i).isLt)
  have ordered (i j : Nat) (lt : i < j) (le : j ≤ n+1) (eq : f i = f j) : False := by
    have stop := freeze h forward ok lt eq
    exact e ((runTail ok stop n (by omega)).trans (runTail ok stop (n+1) (by omega)).symm)
  intro i j li lj eq
  have same := Fin.ext (show (f i).val = (f j).val from eq)
  by_cases lo : i < j
  · exact False.elim (ordered i j lo lj same)
  by_cases hi : j < i
  · exact False.elim (ordered j i hi li same.symm)
  omega

private theorem firstMerge [DecidableEq Y] (f : Nat → Y) (bound : f n = f (n+1)) :
    ∃ k, k ≤ n ∧ f k = f (k+1) ∧ ∀ i, i < k → f i ≠ f (i+1) := by
  suffices ∀ a, a ≤ n+1 →
      (∃ k, k < a ∧ f k = f (k+1) ∧ ∀ i, i < k → f i ≠ f (i+1)) ∨
      (∀ i, i < a → f i ≠ f (i+1)) by
    rcases this (n+1) (Nat.le_refl _) with ⟨k,l,p⟩|no
    · exact ⟨k,by omega,p⟩
    exact False.elim (no n (by omega) bound)
  intro a
  induction a with
  | zero => exact fun _ => .inr (by intro i lt;omega)
  | succ a ih =>
    intro le
    rcases ih (by omega) with ⟨k,l,p⟩|no
    · exact .inl ⟨k,by omega,p⟩
    by_cases e : f a = f (a+1)
    · exact .inl ⟨a,by omega,e,no⟩
    right
    intro i lt
    by_cases eq : i=a
    · subst i;exact e
    exact no i (by omega)

theorem finite_shape (h : Candidate 0 m) (forward : Forward m)
    (f : Nat → Fin (n+1)) (ok : Congruent (dyn m) (kernel f)) :
    ∃ k, k ≤ n ∧ ∀ i j, f i = f j ↔ min i k = min j k := by
  obtain ⟨l,le,e,prior⟩ := firstMerge f (cap h forward f ok)
  have cut {i j} (lt : i < j) (a : f i = f j) : l ≤ i := by
    have ne : ¬ i < l := fun z => prior i z (freeze h forward ok lt a)
    omega
  refine ⟨l,le,fun i j => ?_⟩
  constructor
  · intro a
    by_cases lt : i < j
    · have := cut lt a;omega
    by_cases gt : j < i
    · have := cut gt a.symm;omega
    omega
  intro v
  by_cases eq : i=j
  · rw [eq]
  exact (runTail ok e i (by omega)).trans (runTail ok e j (by omega)).symm

/-- A distant command cannot have a delayed second increase in strength.
This is where the gap theorem is needed even for nonminimal sources. -/
theorem Candidate.far (h : Candidate 0 m) {k i x : Nat} (early : x ≤ k) (le : k ≤ i)
    (short : m k x < k) : m k x = m i x := by
  obtain ⟨_,_,s⟩ := h.tested
  have rate := h.rate
  have a := s.translate (k-x) 0 x
  have u := s.translate (i-x) 0 x
  rw [Nat.sub_add_cancel early,Nat.zero_add] at a
  rw [Nat.sub_add_cancel (by omega),Nat.zero_add] at u
  have g := s.command (by omega)
  have e := g.ray (n := k-x) (by unfold lag;omega) (i-x) (by omega)
  unfold lag at e
  omega

theorem capped (h : Candidate 0 m) (forward : Forward m) (k : Nat) :
    Congruent (dyn m) (kernel (fun x => min x k)) := by
  have command (a x : Nat) : min (m a x) k = min (m (min a k) (min x k)) k := by
    by_cases late : k ≤ x
    · have := forward a x
      have := forward (min a k) (min x k)
      omega
    rw [Nat.min_eq_left (show x ≤ k by omega)]
    by_cases small : a ≤ k
    · rw [Nat.min_eq_left small]
    rw [Nat.min_eq_right (show k ≤ a by omega)]
    by_cases short : m k x < k
    · rw [h.far (i := a) (by omega) (by omega) short]
    obtain ⟨_,_,s⟩ := h.tested
    have := s.left (show k ≤ a by omega) x
    omega
  refine ⟨⟨fun _ => rfl, fun e => Eq.symm e, fun e d => Eq.trans e d⟩,?_,?_⟩
  · intro a b x y eq same
    change min a k = min b k at eq
    change min x k = min y k at same
    change min (m a x) k = min (m b y) k
    rw [command a x,command b y,eq,same]
  intro x y e
  change min x k = min y k at e
  change min (x+1) k = min (y+1) k
  omega

def Visible (port : Nat → X) (k : Nat) :=
  ∀ i j, port i = port j → min i k = min j k

def Serves (ok : Nat → R → Prop) (k : Nat) :=
  ∃ r, ∀ i, k ≤ i → ok i r

structure Instrument (m : Table) (port : Nat → X) (ok : Nat → R → Prop) (n : Nat) where
  read : X → Fin (n+1)
  supply : Fin (n+1) → R
  compose : Congruent (dyn m) (kernel (read ∘ port))
  works : ∀ i, ok i (supply (read (port i)))

variable {port : Nat → X} {ok : Nat → R → Prop}

theorem Instrument.necessary (s : Instrument m port ok n) (h : Candidate 0 m)
    (fw : Forward m) :
    ∃ k, k ≤ n ∧ Visible port k ∧ Serves ok k ∧
      ∀ i j, s.read (port i) = s.read (port j) ↔ min i k = min j k := by
  obtain ⟨l,le,eq⟩ := finite_shape h fw (s.read ∘ port) s.compose
  refine ⟨l,le,fun i j e => (eq i j).mp (congrArg s.read e),?_,eq⟩
  refine ⟨s.supply (s.read (port l)),fun i hi => ?_⟩
  have same : s.read (port l) = s.read (port i) := (eq l i).mpr (by omega)
  rw [same]
  exact s.works i

/-- Only compare a raw reading with the finitely many readings before
the cutoff. No equality test on hidden states or resources is used. -/
def decode [DecidableEq X] (port : Nat → X) (x : X) : Nat → Nat
  | 0 => 0
  | n+1 =>
    let prev := decode port x n
    if prev < n then prev else if port n = x then n else n+1

theorem decode_bound [DecidableEq X] (port : Nat → X) (x : X) (k : Nat) :
    decode port x k ≤ k := by
  cases k with
  | zero => exact Nat.le_refl _
  | succ n => rw [decode];split <;> first | omega | split <;> omega

theorem decode_reads [DecidableEq X] (seen : Visible port k) (i : Nat) :
    decode port (port i) k = min i k := by
  induction k with
  | zero => rw [decode];omega
  | succ k ih =>
    have prev : Visible port k := by
      intro x y eq;have := seen x y eq; omega
    rw [decode,ih prev]
    split
    · omega
    split
    · rename_i same
      have := seen k i same;omega
    rename_i diff
    have ne : k ≠ i := fun e => diff (congrArg port e)
    omega

def build [DecidableEq X] (h : Candidate 0 m) (fw : Forward m)
    (base : Nat → R) (success : ∀ i, ok i (base i)) (le : k ≤ n) (seen : Visible port k)
    (r : R) (tail : ∀ i, k ≤ i → ok i r) : Instrument m port ok n where
  read x := ⟨decode port x k,by have := decode_bound port x k;omega⟩
  supply v := if v.val < k then base v.val else r
  compose := by
    have same : (kernel ((fun x => (⟨decode port x k,
          by have := decode_bound port x k;omega⟩ : Fin (n+1))) ∘ port)) =
        kernel (fun i => min i k) := by
      funext i j
      apply propext
      exact Fin.val_inj.symm.trans (by simp only [Function.comp_apply,decode_reads seen,kernel])
    rw [same]
    exact capped h fw k
  works := by
    intro i
    simp only [decode_reads seen]
    split
    · rw [Nat.min_eq_left (by omega)]
      exact success i
    exact tail i (by omega)

/-- An exact criterion at every alphabet size, including constant ports.
Visibility, resource supply and closure under composition are separate. -/
theorem instrument_iff [DecidableEq X] (h : Candidate 0 m) (fw : Forward m)
    (base : Nat → R) (success : ∀ i, ok i (base i)) :
    Nonempty (Instrument m port ok n) ↔
      ∃ k, k ≤ n ∧ Visible port k ∧ Serves ok k := by
  constructor
  · rintro ⟨s⟩
    obtain ⟨a,l,v,r,_⟩ := s.necessary h fw
    exact ⟨a,l,v,r⟩
  rintro ⟨a,l,v,r,t⟩
  exact ⟨build h fw base success l v r t⟩

theorem full_port [DecidableEq X] (h : Candidate 0 m) (fw : Forward m)
    (rich : Function.Injective port) (base : Nat → R) (success : ∀ i, ok i (base i)) :
    Nonempty (Instrument m port ok n) ↔ Serves ok n := by
  rw [instrument_iff h fw base success]
  constructor
  · rintro ⟨_,le,_,r,w⟩
    exact ⟨r,fun i hi => w i (Nat.le_trans le hi)⟩
  exact fun w => ⟨n,Nat.le_refl _,fun _ _ e => congrArg (fun i => min i n) (rich e),w⟩

end UHM.Source

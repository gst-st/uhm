import ActicaPending
set_option autoImplicit false

/-! No erasure postulate. Compare three implementations on the
same input alphabet, prior to service and without reset. -/
namespace UHM.RequestCost
open Readiness Pending ContactTest OperationalNetwork.Bell.Recovery
variable {X : Type} (M : Gate X) (sound : M.Sound) (live : M.Reliable)

theorem follows {x : X} (hx : Reached M x) (b : Bool) : Reached M (M.next x b) := by
  obtain ⟨u,n,rfl⟩ := hx
  let v : Stream := fun i => if i < n then u i else b
  have prev : M.memory v n = M.memory u n := same M n (fun _ h => ite_eq_left h)
  have now : v n = b := ite_eq_right (Nat.lt_irrefl _)
  exact ⟨v,n+1,by rw [Gate.memory,prev,now]⟩

include sound live in
theorem persists {x : X} (hx : Reached M x) (h : Due M x) (w : List Bool) :
    Due M (w.foldl M.next x) := by
  induction w generalizing x with
  | nil => exact h
  | cons b w ih => exact ih (follows M hx b) ((factor M sound live hx b).mpr (.inl h))

include sound live in
theorem noReset (w : List Bool) : w.foldl M.next (M.next M.start true) ≠ M.start := by
  have hx : Reached M M.start := ⟨fun _ => false,0,rfl⟩
  have h := persists M sound live (follows M hx true)
    ((factor M sound live hx true).mpr (.inr rfl)) w
  exact fun e => initial M sound (e ▸ h)

def writes (n : Nat) := M.memory (fun _ => true) n

include sound live in
theorem noReturn (n : Nat) : writes M (n+1) ≠ M.start := by
  have h : Due M (writes M (n+1)) :=
    (recovers M sound live _ _).mpr ⟨0,Nat.zero_lt_succ _,rfl⟩
  exact fun e => initial M sound (e ▸ h)

private theorem peel [DecidableEq X] (never : ∀ n, writes M (n+1) ≠ M.start)
    {i j : Nat} (lt : i < j) (eq : writes M i = writes M j) :
    ∃ k l, k < l ∧ l < j ∧ writes M k ≠ writes M l ∧ writes M (k+1) = writes M (l+1) := by
  induction i generalizing j with
  | zero =>
    cases j with
    | zero => exact False.elim (Nat.lt_irrefl _ lt)
    | succ j => exact False.elim (never _ eq.symm)
  | succ i ih =>
    cases j with
    | zero => exact False.elim (Nat.not_lt_zero _ lt)
    | succ j =>
      have less := Nat.lt_of_succ_lt_succ lt
      by_cases e : writes M i = writes M j
      · obtain ⟨k,l,a,b,c,d⟩ := ih less e
        exact ⟨k,l,a,Nat.lt_succ_of_lt b,c,d⟩
      exact ⟨i,j,less,Nat.lt_succ_self _,e,eq⟩

include sound live in
/-- A reachable collision with the *same* input. Only the all-on
orbit has to fit in the given list. No finiteness of X is needed. -/
theorem merger [DecidableEq X] (xs : List X) (cover : ∀ n, writes M n ∈ xs) :
    ∃ i j, i < j ∧ j < xs.length ∧ writes M i ≠ writes M j ∧
      M.next (writes M i) true = M.next (writes M j) true := by
  obtain ⟨a,b,lt,le,eq⟩ := collision Eq ⟨fun _ => rfl,Eq.symm,Eq.trans⟩ xs
    (writes M) (fun n => ⟨_,cover n,rfl⟩)
  obtain ⟨i,j,h,g,d,e⟩ := peel M (noReturn M sound live) lt eq
  exact ⟨i,j,h,Nat.lt_of_lt_of_le g le,d,e⟩

/-- Covering only the first n+1 states is enough for the finite
lower bound. Extend that segment by its last state for pigeonhole. -/
theorem capacity (n : Nat) (xs : List X)
    (cover : ∀ i ≤ n, writes M i ∈ xs)
    (fresh : ∀ i < n, writes M (i+1) ≠ M.start)
    (inj : Function.Injective (fun x => M.next x true)) : n < xs.length := by
  have apart {i j : Nat} (lt : i < j) (le : j ≤ n) (e : writes M i = writes M j) :
      False := by
    induction i generalizing j with
    | zero =>
      cases j with
      | zero => exact Nat.lt_irrefl _ lt
      | succ j => exact fresh j (by omega) e.symm
    | succ i ih =>
      cases j with
      | zero => exact Nat.not_lt_zero _ lt
      | succ j =>
        apply ih (Nat.lt_of_succ_lt_succ lt) (by omega)
        apply inj
        exact e
  obtain ⟨a,b,lt,le,eq⟩ := collision Eq ⟨fun _ => rfl,Eq.symm,Eq.trans⟩ xs
    (fun k => writes M (min k n)) (fun k => ⟨_,cover _ (Nat.min_le_right _ _),rfl⟩)
  rcases Nat.lt_or_ge n xs.length with large|small
  · exact large
  rw [Nat.min_eq_left (by omega),Nat.min_eq_left (by omega)] at eq
  exact False.elim (apart lt (by omega) eq)

def pulses (u : Stream) : Nat → Nat
  | 0 => 0
  | n+1 => if u n then pulses u n + 1 else pulses u n

theorem positive (u : Stream) (n : Nat) : 0 < pulses u n ↔ Asked u n := by
  induction n with
  | zero => exact iff_of_false (Nat.lt_irrefl _) (fun ⟨_,lt,_⟩ => Nat.not_lt_zero _ lt)
  | succ n ih =>
    rw [pulses]
    cases e : u n with
    | true => exact iff_of_true (Nat.zero_lt_succ _) ⟨n,Nat.lt_succ_self _,e⟩
    | false =>
      refine ⟨fun h => ?_,fun ⟨i,lt,on⟩ => ih.mpr ⟨i,?_,on⟩⟩
      · obtain ⟨i,lt,on⟩ := ih.mp h
        exact ⟨i,Nat.lt_succ_of_lt lt,on⟩
      have ne : i ≠ n := fun w => Bool.false_ne_true (e.symm.trans (w ▸ on))
      omega

theorem readout (x : Bool) (u : Stream) (n : Nat)
    (seen : x = true ↔ 0 < pulses u n) :
    (x || u n) = Gate.hold.out u n := by
  apply Bool.eq_iff_iff.mpr
  rw [Bool.or_eq_true_iff,seen,positive,Gate.history]
  constructor
  · rintro (⟨i,lt,on⟩|on)
    · exact ⟨i,Nat.le_of_lt lt,on⟩
    exact ⟨n,Nat.le_refl _,on⟩
  rintro ⟨i,le,on⟩
  rcases Nat.lt_or_eq_of_le le with lt|rfl
  · exact .inl ⟨i,lt,on⟩
  exact .inr on

def tally : Gate Int where
  start := 0
  next x b := if b then x+1 else x
  offer x b := decide (0 < x) || b

theorem total (u : Stream) (n : Nat) : tally.memory u n = (pulses u n : Int) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [Gate.memory,pulses,ih]; cases u n <;> simp [tally]

theorem sameOffers (u : Stream) (n : Nat) : tally.out u n = Gate.hold.out u n := by
  apply readout (decide (0 < tally.memory u n))
  rw [decide_eq_true_eq,total]
  exact Int.ofNat_lt (n := 0)

theorem ready : tally.Sound ∧ tally.Reliable := by
  refine ⟨fun u n h => Gate.bit.1 u n ((sameOffers u n).symm.trans h),?_⟩
  intro u on b often
  obtain ⟨i,h,t⟩ := Gate.bit.2 u on b often
  exact ⟨i,(sameOffers u i).trans h,t⟩

def undo (z : Int) (b : Bool) := if b then z-1 else z
theorem inverse (z : Int) (b : Bool) :
    undo (tally.next z b) b = z ∧ tally.next (undo z b) b = z := by
  cases b <;> simp [undo,tally]

def advance {n : Nat} (x : Fin (n+1)) : Fin (n+1) :=
  if h : x.val < n then ⟨x.val+1,by omega⟩ else 0

def rewind {n : Nat} (x : Fin (n+1)) : Fin (n+1) :=
  if x.val = 0 then ⟨n,Nat.lt_succ_self _⟩ else ⟨x.val-1,by omega⟩

theorem cycle {n : Nat} (x : Fin (n+1)) :
    rewind (advance x) = x ∧ advance (rewind x) = x := by
  constructor
  · by_cases h : x.val < n
    · rw [advance,dite_eq_left h,rewind,ite_eq_right (Nat.succ_ne_zero x.val)]
      rfl
    rw [advance,dite_eq_right h,rewind,ite_eq_left (Fin.val_zero _)]
    exact Fin.ext (show n = x.val by omega)
  by_cases z : x.val = 0
  · rw [rewind,ite_eq_left z,advance,dite_eq_right (Nat.lt_irrefl n)]
    exact Fin.ext z.symm
  rw [rewind,ite_eq_right z,advance,dite_eq_left (show x.val - 1 < n by omega)]
  exact Fin.ext (show x.val - 1 + 1 = x.val by omega)

def ring (n : Nat) : Gate (Fin (n+1)) where
  start := 0
  next x b := if b then advance x else x
  offer x b := decide (0 < x.val) || b

theorem within (n : Nat) (u : Stream) (k : Nat) (valid : pulses u k ≤ n) :
    ((ring n).memory u k).val = pulses u k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Gate.memory,pulses]
    rw [pulses] at valid
    cases e : u k <;> rw [e] at valid
    · exact ih valid
    have prev := ih (Nat.le_of_succ_le valid)
    have lt : ((ring n).memory u k).val < n := prev.symm ▸ (show pulses u k < n from valid)
    change (advance ((ring n).memory u k)).val = pulses u k + 1
    rw [advance,dite_eq_left lt,← prev]

theorem boundedOffers (n : Nat) (u : Stream) (k : Nat) (valid : pulses u k ≤ n) :
    (ring n).out u k = Gate.hold.out u k := by
  apply readout (decide (0 < ((ring n).memory u k).val))
  rw [decide_eq_true_eq,within n u k valid]

theorem sharp (n : Nat) :
    Function.Injective (fun x => (ring n).next x true) ∧
    (∀ i < n, writes (ring n) (i+1) ≠ (ring n).start) ∧
    writes (ring n) (n+1) = (ring n).start := by
  have all (k) : pulses (fun _ => true) k = k := by
    induction k with
    | zero => rfl
    | succ k ih => exact congrArg Nat.succ ih
  have val (k) (le : k ≤ n) : (writes (ring n) k).val = k :=
    (within n _ k ((all k).symm ▸ le)).trans (all k)
  refine ⟨fun x y h => (cycle x).1.symm.trans ((congrArg rewind h).trans (cycle y).1),?_,?_⟩
  · intro i lt e
    exact Nat.succ_ne_zero _ ((val _ lt).symm.trans (congrArg Fin.val e))
  change advance (writes (ring n) n) = 0
  rw [advance,dite_eq_right (by rw [val _ (Nat.le_refl _)]; exact Nat.lt_irrefl _)]

end UHM.RequestCost

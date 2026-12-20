import ActicaRendezvous
import BellRecovery
set_option autoImplicit false

/-! The disconnected dynamics must be fixed independently. Influence
means a difference of full successor states under that intervention.
Only the first discrepancy may be inferred on the disconnected run. -/
namespace UHM.ContactTest
open Rendezvous
variable {X Y : Type}

def run (f : X → X) (x : X) (n : Nat) := Nat.repeat f n x

def First (P : Nat → Prop) (n : Nat) := P n ∧ ∀ k, k < n → ¬ P k

theorem least {P : Nat → Prop} [DecidablePred P] {n : Nat} (hit : P n) :
    ∃ k ≤ n, First P k := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    rcases Decidable.em (∃ i ∈ List.range n, P i) with found|absent
    · obtain ⟨i,mem,h⟩ := found
      obtain ⟨k,le,minimal⟩ := ih i (List.mem_range.mp mem) h
      exact ⟨k,Nat.le_trans le (Nat.le_of_lt (List.mem_range.mp mem)),minimal⟩
    exact ⟨n,Nat.le_refl _,hit,fun k lt h => absent ⟨k,List.mem_range.mpr lt,h⟩⟩

variable (D B : X → X) (z : X)

def differs (D B : X → X) (z : X) (n : Nat) := D (run B z n) ≠ B (run B z n)
def apart (D B : X → X) (z : X) (n : Nat) := run D z (n+1) ≠ run B z (n+1)

theorem prior_eq [DecidableEq X] (n : Nat) :
    (∀ k, k < n → ¬ differs D B z k) ↔ ∀ k, k ≤ n → run D z k = run B z k := by
  constructor
  · intro quiet k le
    induction k with
    | zero => rfl
    | succ k ih =>
      change D (run D z k) = B (run B z k)
      rw [ih (by omega)]
      exact Decidable.byContradiction (quiet k le)
  intro same k lt bad
  apply bad
  rw [← same k (Nat.le_of_lt lt)]
  have step : D (run D z k) = B (run B z k) := same _ lt
  exact step.trans (congrArg B (same k (Nat.le_of_lt lt)).symm)

theorem first [DecidableEq X] (n : Nat) :
    First (apart D B z) n ↔ First (differs D B z) n := by
  constructor
  · rintro ⟨hit,quiet⟩
    have prior : ∀ k, k ≤ n → run D z k = run B z k := by
      rintro (_|k) le
      · rfl
      exact Decidable.byContradiction (quiet k le)
    refine ⟨fun eq => hit ?_,(prior_eq D B z n).mpr prior⟩
    exact (congrArg D (prior n (Nat.le_refl _))).trans eq
  rintro ⟨hit,quiet⟩
  have same := (prior_eq D B z n).mp quiet
  exact ⟨fun eq => hit ((congrArg D (same _ (Nat.le_refl _)).symm).trans eq),
    fun k lt bad => bad (same _ lt)⟩

theorem starts [DecidableEq X] :
    (∃ n, First (apart D B z) n) ↔ ∃ n, differs D B z n := by
  constructor
  · exact fun ⟨n,h⟩ => ⟨n,((first D B z n).mp h).1⟩
  rintro ⟨n,h⟩
  letI : DecidablePred (differs D B z) := fun i => by unfold differs; infer_instance
  obtain ⟨m,_,p⟩ := least h
  exact ⟨m,(first D B z m).mpr p⟩

/-- A repeated local state makes every later tail periodic. -/
theorem return_law (s p : Nat) (eq : run D z (s+p) = run D z s) :
    Period (fun n => run D z (s+n)) p := by
  intro n
  induction n with
  | zero => simpa using eq
  | succ n ih =>
    change run D z (s + (n+1+p)) = run D z (s+(n+1))
    rw [show s+(n+1+p) = s+(n+p)+1 by omega,← Nat.add_assoc s n 1]
    exact congrArg D ih

theorem recurrence (xs : List X) (cover : ∀ i, run D z i ∈ xs) :
    ∃ s p, 0 < p ∧ s + p ≤ xs.length ∧
      ∀ t, s ≤ t → Period (fun n => run D z (t+n)) p := by
  obtain ⟨i,j,lt,le,eq⟩ := OperationalNetwork.Bell.Recovery.collision Eq
    ⟨fun _ => rfl,Eq.symm,Eq.trans⟩ xs (run D z) (fun n => ⟨_,cover n,rfl⟩)
  have per := return_law D z i (j-i) (by rw [show i+(j-i)=j by omega]; exact eq.symm)
  refine ⟨i,j-i,by omega,by omega,?_⟩
  intro t ge
  apply return_law
  have later := per (t-i)
  dsimp only at later
  rwa [show i+(t-i+(j-i))=t+(j-i) by omega,show i+(t-i)=t by omega] at later

def free (f : X → X) (g : Y → Y) (p : X × Y) := (f p.1,g p.2)
def site (D : X × Y → X × Y) (f : X → X) (g : Y → Y) (x : X) (y : Y) :=
  D (x,y) ≠ (f x,g y)

variable (A : X × Y → X × Y) (f : X → X) (g : Y → Y) (x : X) (y : Y)

theorem product (n : Nat) :
    run (free f g) (x,y) n = (run f x n,run g y n) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg (free f g) ih

theorem row (n : Nat) :
    differs A (free f g) (x,y) n ↔ site A f g (run f x n) (run g y n) := by
  unfold differs
  rw [product]
  exact Iff.rfl

variable [DecidableEq X] [DecidableEq Y] {s p q : Nat}
    (pos : 0 < p) (pos' : 0 < q)
    (hp : Period (fun n => run f x (s+n)) p)
    (hq : Period (fun n => run g y (s+n)) q)

include pos pos' hp hq in
/-- Check the transient, then a congruence on the *separate* orbits.
The coupled orbit is not assumed periodic, reversible or finite. -/
theorem exact_test :
    (∃ n, First (apart A (free f g) (x,y)) n) ↔
    (∃ n < s, site A f g (run f x n) (run g y n)) ∨
    ∃ i < p, ∃ j < q, i % Nat.gcd p q = j % Nat.gcd p q ∧
      site A f g (run f x (s+i)) (run g y (s+j)) := by
  rw [starts,← criterion (site A f g) hp hq pos pos']
  constructor
  · rintro ⟨n,h⟩
    have good := (row A f g x y n).mp h
    rcases Nat.lt_or_ge n s with early|later
    · exact .inl ⟨n,early,good⟩
    exact .inr ⟨n-s,by rwa [show s+(n-s)=n by omega]⟩
  rintro (⟨n,_,h⟩|⟨n,h⟩)
  · exact ⟨n,(row A f g x y n).mpr h⟩
  exact ⟨s+n,(row A f g x y _).mpr h⟩

include pos pos' hp hq in
theorem deadline {n : Nat} (hit : First (apart A (free f g) (x,y)) n) :
    n < s + Nat.lcm p q := by
  have w := (first A (free f g) (x,y) n).mp hit
  rcases Nat.lt_or_ge n s with early|later
  · omega
  have atN := (row A f g x y n).mp w.1
  obtain ⟨m,small,found⟩ := (window (site A f g) hp hq pos pos').mp
    ⟨n-s,by rwa [show s+(n-s)=n by omega]⟩
  exact Nat.lt_of_le_of_lt (Nat.le_of_not_gt
    (fun lt => w.2 (s+m) lt ((row A f g x y _).mpr found))) (by omega)

end UHM.ContactTest

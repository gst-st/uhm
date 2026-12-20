import ActicaContactTest
import ActicaRooted
set_option autoImplicit false

/-! A resource witness and a supply history are different data.
We state the holding convention on refusal explicitly and keep the
refusal available as an Option, distinct from a successful self-loop.
The index counts attempted calls and is not a physical clock. -/
namespace UHM.IssuedContact
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace ContactTest Rendezvous

variable {X Y O : Type}
def paid (r : Nat → Nat) : Nat → Nat
  | 0 => 0
  | t+1 => if r t = 0 then paid r t else paid r t + 1

theorem intermediate (r : Nat → Nat) (t n : Nat) (h : n ≤ paid r t) :
    ∃ k ≤ t, paid r k = n := by
  induction t with
  | zero => exact ⟨0,Nat.le_refl _,(Nat.eq_zero_of_le_zero h).symm⟩
  | succ t ih =>
    rcases Nat.lt_or_ge (paid r t) n with lt|le
    · refine ⟨t+1,Nat.le_refl _,?_⟩
      rw [paid] at h ⊢
      split <;> split at h <;> first | contradiction | omega
    obtain ⟨k,atK,hit⟩ := ih le
    exact ⟨k,Nat.le_succ_of_le atK,hit⟩

variable [DecidableEq X] (D B : X → X) (tag : X → O) (z : X) (r : Nat → Nat)

def reply (x : X) (grant : Nat) :=
  (Rooted.realization D tag).prod x ((Rooted.realization D tag).desc x) grant

def trace : Nat → X
  | 0 => z
  | t+1 =>
    let x := trace t
    match reply D tag x (r t) with
    | none => x
    | some y => y

theorem responds (x : X) (grant : Nat) :
    reply D tag x grant = if grant = 0 then none else some (D x) := by
  unfold reply
  change (if grant = 0 then none else some (Loom.eval (Start.direct D) x x)) = _
  rw [show Loom.eval (Start.direct D) x x = D x from Start.direct_step D x]

theorem count (t : Nat) : trace D tag z r t = run D z (paid r t) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [trace,paid]
    dsimp only
    rw [responds,ih]
    by_cases h : r t = 0
    · rw [ite_eq_left h,ite_eq_left h]
    rw [ite_eq_right h,ite_eq_right h]; rfl

theorem bridge (inv : ∀ x, tag (D x) = tag x) (t : Nat) :
    let R := Rooted.rooted D z
    let M := Rooted.realization D tag
    let C := Rooted.certificate D tag inv
    let state := trace D tag z r t
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc z) ∧
    (Nat.repeat (update C) (paid r t) (⟨z,trivial⟩ : State M)).val = state ∧
    Nat.repeat (fun a => R.act a a) (paid r t) (Loom.loc z) = Loom.loc state ∧
    M.sem state = M.sem z := by
  have same := Rooted.same D z tag inv (paid r t)
  have sem (n : Nat) : tag (run D z n) = tag z := by
    induction n with
    | zero => rfl
    | succ n ih => exact (inv _).trans ih
  have via := same.1.trans (count D tag z r t).symm
  have laws := Rooted.axioms D z
  exact ⟨laws.1,laws.2.1,laws.2.2,via,same.2.trans (congrArg Loom.loc via),
    (congrArg tag (count D tag z r t)).trans (sem _)⟩

/-- Observability of the first discrepancy is an exact conjunction:
a distinguishing row on the open run and enough completed calls to
reach it. A later merger cannot erase evidence in a full log. -/
theorem recorded :
    (∃ t, trace D tag z r t ≠ trace B tag z r t) ↔
    ∃ n, First (differs D B z) n ∧ ∃ t, n < paid r t := by
  constructor
  · rintro ⟨t,bad⟩
    rw [count,count] at bad
    cases h : paid r t with
    | zero =>
      rw [h] at bad
      exact False.elim (bad rfl)
    | succ k =>
      rw [h] at bad
      letI : DecidablePred (apart D B z) := fun _ => by unfold apart; infer_instance
      obtain ⟨n,le,hit⟩ := least (P := apart D B z) (n := k) bad
      exact ⟨n,(first D B z n).mp hit,t,by omega⟩
  rintro ⟨n,hit,t,enough⟩
  obtain ⟨k,_,atK⟩ := intermediate r t (n+1) enough
  refine ⟨k,?_⟩
  rw [count,count,atK]
  exact ((first D B z n).mpr hit).1

theorem withheld (t : Nat) :
    trace D tag z (fun _ => 0) t = z ∧ reply D tag z 0 = none := by
  refine ⟨?_,(responds D tag z 0).trans rfl⟩
  rw [count]
  have no (k) : paid (fun _ => 0) k = 0 := by
    induction k with
    | zero => rfl
    | succ k ih => simpa only [paid,ite_true] using ih
  rw [no]
  rfl

/-- The operational criterion for a finite test. The tested plant
may have transient states and an arbitrary post-contact evolution. -/
theorem funded [DecidableEq Y] (A : X × Y → X × Y) (f : X → X) (g : Y → Y)
    (label : X × Y → O) (x : X) (y : Y) {s p q : Nat} (hp : 0 < p) (hq : 0 < q)
    (left : Period (fun n => run f x (s+n)) p)
    (right : Period (fun n => run g y (s+n)) q)
    (grant : ∃ t, s + Nat.lcm p q ≤ paid r t) :
    (∃ t, trace A label (x,y) r t ≠ trace (free f g) label (x,y) r t) ↔
    (∃ n < s, site A f g (run f x n) (run g y n)) ∨
    ∃ i < p, ∃ j < q, i % Nat.gcd p q = j % Nat.gcd p q ∧
      site A f g (run f x (s+i)) (run g y (s+j)) := by
  rw [recorded,← exact_test A f g x y hp hq left right]
  constructor
  · exact fun ⟨n,h,_⟩ => ⟨n,(first _ _ _ n).mpr h⟩
  rintro ⟨n,h⟩
  obtain ⟨t,limit⟩ := grant
  exact ⟨n,(first _ _ _ n).mp h,t,Nat.lt_of_lt_of_le
    (deadline A f g x y hp hq left right h) limit⟩

end UHM.IssuedContact

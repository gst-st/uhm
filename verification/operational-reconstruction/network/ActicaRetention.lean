import ActicaAutonomy
import ActicaTail
set_option autoImplicit false

/-! A positive word turns a pair of inputs into the motion of a third
object. The circuit has repeated access to its inputs and can feed an
intermediate product into both slots. It has no reversal, idle symbol,
table of names or equality gate. A stage number is a depth budget.
Finiteness will certify how far to go, independently of all inputs. -/
namespace OperationalNetwork.Actica.Retention
open Autonomy ReturnLoop
variable {A : Type}

/-- Stage zero supplies one copy. Each new level reuses its predecessor. -/
def wind (m : A → A → A) (x : A) : Nat → A
  | 0 => x
  | n+1 =>
    let u := wind m x n
    run (m (m u x)) (n+2) u

def collide (m : A → A → A) (n : Nat) (x y z : A) :=
  m x (m (wind m y n) z)

theorem returns (states : List A) (full : ∀ x, x ∈ states)
    (f : A → A) (inj : Function.Injective f) (n : Nat) (size : states.length ≤ n)
    (z : A) : run f (lengthBound n) z = z := by
  obtain ⟨i,j,lt,le,eq⟩ := Tail.repeatVisit states full (fun k => run f k z)
  have cancel (k : Nat) : Function.Injective (run f k) := by
    induction k with
    | zero => exact fun _ _ h => h
    | succ k ih => exact fun _ _ h => inj (ih h)
  have gap : run f (j-i) z = z := by
    apply cancel i
    rw [← append,Nat.sub_add_cancel (Nat.le_of_lt lt)]
    exact eq.symm
  have multiple (k : Nat) (enough : j-i ≤ k) : j-i ∣ lengthBound k := by
    induction k with
    | zero => omega
    | succ k ih =>
      rw [lengthBound]
      rcases Nat.lt_or_eq_of_le enough with h|h
      · exact Nat.dvd_trans (ih (Nat.le_of_lt_succ h)) (Nat.dvd_mul_left _ _)
      rw [h]
      exact Nat.dvd_mul_right _ _
  obtain ⟨q,hq⟩ := multiple n (by omega)
  rw [hq]
  clear hq
  induction q with
  | zero => rfl
  | succ q ih => rw [Nat.mul_succ,append,ih,gap]

section
variable (m : A → A → A) (assoc : ∀ a b c, m (m a b) c = m a (m b c))
  (states : List A) (full : ∀ x, x ∈ states)
  (left : ∀ a, Function.Injective (m a))

include assoc in
/-- Composing with one more copy makes the exponent (n+2)!.
The circuit itself uses only n+3 products to add level n+1. -/
theorem winding (n : Nat) (x z : A) :
    m (wind m x n) (m x z) = run (m x) (lengthBound (n+2)) z := by
  induction n generalizing z with
  | zero => rfl
  | succ n ih =>
    let u := wind m x n
    let f := m (m u x)
    have act (w : A) : f w = run (m x) (lengthBound (n+2)) w :=
      (assoc _ _ _).trans (ih w)
    have power (k : Nat) (v : A) :
        m (run f k v) (m x z) = run (m x) (k * lengthBound (n+2)) (m v (m x z)) := by
      induction k generalizing v with
      | zero => rw [Nat.zero_mul]; rfl
      | succ k hk =>
        rw [run,hk,Nat.succ_mul,Nat.add_comm (k * _),append,← act]
        exact congrArg _ (assoc _ _ _)
    change m (run f (n+2) u) (m x z) = run (m x) (lengthBound ((n+2)+1)) z
    rw [power,show m u (m x z) = _ from ih z,← append,
      show lengthBound ((n+2)+1) = ((n+2)+1) * lengthBound (n+2) from rfl,
      Nat.succ_mul (n+2),Nat.add_comm (lengthBound _)]

include assoc full left in
theorem reversal (n : Nat) (size : states.length ≤ n+2) (x z : A) :
    m (wind m x n) (m x z) = z ∧ m x (m (wind m x n) z) = z := by
  have back (v : A) := (winding m assoc n x v).trans
    (returns states full (m x) (left x) (n+2) size v)
  exact ⟨back z,left _ (back _)⟩

include assoc full left in
/-- With left cancellation alone, test the actual effect at the
reversed preparation. No cancellation in the command slot is presumed. -/
theorem effect (n : Nat) (size : states.length ≤ n+2) (x y z : A) :
    collide m n x y z = z ↔ m x (m (wind m y n) z) = m y (m (wind m y n) z) := by
  rw [(reversal m assoc states full left n size y z).2]
  rfl

include assoc full left in
theorem fixed (right : ∀ z, Function.Injective (fun x => m x z))
    (n : Nat) (size : states.length ≤ n+2) (x y z : A) :
    collide m n x y z = z ↔ x = y := by
  rw [effect m assoc states full left n size]
  exact ⟨fun eq => right _ eq,fun eq => by rw [eq]⟩

include assoc full left in
/-- Exact boundary for comparing commands on an arbitrary single
object. For example, m x z = z has left cancellation but no contrast. -/
theorem singleIff (n : Nat) (size : states.length ≤ n+2) :
    (∀ x y z, collide m n x y z = z ↔ x = y) ↔
    ∀ z, Function.Injective (fun x => m x z) := by
  refine ⟨?_,fun h => fixed m assoc states full left h n size⟩
  intro all z x y h
  apply (all x y (m y z)).mp
  rw [collide,(reversal m assoc states full left n size y z).1]
  exact h

end

variable (G : Arena A)
local infixl:70 " ◇ " => G.mul

def depth := G.names.length - 2
def reverse (x : A) := wind G.mul x (depth G)
def probe := collide G.mul (depth G)

private theorem left (a : A) : Function.Injective (G.mul a) := by
  intro x y h
  obtain ⟨b,undo⟩ := G.access a
  have e := congrArg (G.mul b) h
  rwa [← G.assoc,← G.assoc,undo,G.left,G.left] at e

theorem undo (x z : A) : reverse G x ◇ (x ◇ z) = z :=
  (reversal G.mul G.assoc G.names G.full (left G) (depth G)
    (by unfold depth; omega) x z).1

theorem redo (x z : A) : x ◇ (reverse G x ◇ z) = z :=
  left G (reverse G x) (undo G _ _)

theorem cancelRight (z : A) : Function.Injective (fun x => x ◇ z) := by
  intro x y h
  have e : z ◇ reverse G z = G.e := by simpa only [G.right] using redo G z G.e
  have t := congrArg (fun a => a ◇ reverse G z) h
  dsimp only at t
  rwa [G.assoc,G.assoc,e,G.right,G.right] at t

theorem probeIff (x y z : A) : probe G x y z = z ↔ x = y :=
  fixed G.mul G.assoc G.names G.full (left G) (cancelRight G) (depth G)
    (by unfold depth; omega) x y z

theorem restore (x y z : A) : probe G y x (probe G x y z) = z := by
  change y ◇ (reverse G x ◇ (x ◇ (reverse G y ◇ z))) = _
  rw [undo,redo]

/-- The response is forced by covariance in the first slot and
insensitivity to a shared preparation on the right. The value at
two empty inputs fixes the probe. Neither law mentions a match. -/
theorem responseIff (Q : A → A → A) :
    ((∀ a x y, Q (a ◇ x) y = a ◇ Q x y) ∧
      ∀ a x y, Q (x ◇ a) (y ◇ a) = Q x y) ↔
      ∀ x y, Q x y = probe G x y (Q G.e G.e) := by
  constructor
  · rintro ⟨cov,common⟩ x y
    have form (a : A) : Q a G.e = a ◇ Q G.e G.e := by
      simpa only [G.right] using cov a G.e G.e
    have e : y ◇ reverse G y = G.e := by simpa only [G.right] using redo G y G.e
    calc
      Q x y = Q (x ◇ reverse G y) (y ◇ reverse G y) := (common _ _ _).symm
      _ = _ := by rw [e,form,G.assoc]; rfl
  intro h
  constructor
  · intro a x y
    rw [h (a ◇ x) y,h x y]
    exact G.assoc _ _ _
  intro a x y
  rw [h (x ◇ a) (y ◇ a),h x y]
  change x ◇ a ◇ (reverse G (y ◇ a) ◇ _) = x ◇ (reverse G y ◇ _)
  rw [G.assoc]
  apply congrArg (G.mul x)
  apply left G y
  rw [← G.assoc,redo,redo]

#print axioms returns
#print axioms winding
#print axioms reversal
#print axioms effect
#print axioms fixed
#print axioms singleIff
#print axioms probeIff
#print axioms restore
#print axioms responseIff
end OperationalNetwork.Actica.Retention

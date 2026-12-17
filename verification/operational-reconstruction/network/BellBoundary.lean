import BellSharp
set_option autoImplicit false

/-! Sharpness as an exact statement about the rational cut. No
integer table at positive mass attains equality. -/
namespace OperationalNetwork.Bell
open Plane WordResponse

private theorem descend (s d : Int) (h : s*s = 8*d*d) :
    (3*s-8*d)*(3*s-8*d) = 8*(3*d-s)*(3*d-s) := by
  simp only [Int.mul_sub,Int.sub_mul,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  rw [Int.mul_assoc] at h
  omega

private theorem noSquare (n : Nat) (s d : Int) (pos : 0 < d) (cap : d ≤ n)
    (eq : s*s = 8*d*d) : False := by
  induction n generalizing s d with
  | zero => omega
  | succ n ih =>
    obtain ⟨x,z,p⟩ : ∃ x : Int, 0 ≤ x ∧ x*x = 8*d*d := by
      by_cases a : 0 ≤ s
      · exact ⟨s,a,eq⟩
      exact ⟨-s,by omega,by rw [Int.neg_mul_neg,eq]⟩
    have d2 := Int.mul_pos pos pos
    have small : 2*d < x := by
      apply Decidable.byContradiction
      intro bad
      have t := Int.mul_self_le_mul_self z (show x ≤ 2*d by omega)
      simp only [Int.mul_comm,Int.mul_left_comm] at t p
      simp only [← Int.mul_assoc] at t p
      omega
    have big : x < 3*d := by
      apply Decidable.byContradiction
      intro bad
      have t := Int.mul_self_le_mul_self (show 0 ≤ 3*d by omega) (show 3*d ≤ x by omega)
      simp only [Int.mul_comm,Int.mul_left_comm] at t p
      simp only [← Int.mul_assoc] at t p
      omega
    exact ih (3*x-8*d) (3*d-x) (by omega) (by omega) (descend _ _ p)

theorem strict {A B : Type} {l : Row A} {r : Row B} {C : Box} {D : Int} (h : Fair C D)
    (p : Experiment l.q) (q : Experiment r.q) (a : l.Match (C false)) (b : r.Match (C true))
    (shared : l.overlap = r.overlap) : score C * score C < 8*D*D :=
  by
    have t := tsirelson h p q a b shared
    have impossible := noSquare D.toNat (score C) D h.1 (by omega)
    exact (Int.lt_or_eq_of_le t).resolve_right impossible

/-- Certify the upper endpoint for all precision requests. The
right-only programs in the approaching examples are literally shared. -/
theorem supremum (n : Nat) :
    ∃ (C : Box) (D : Int) (a b : Bool → List V),
      Fair C D ∧ NoSignal C ∧ Experiment reading ∧ (∀ p, Check reading p a b C) ∧
      score C * score C < 8*D*D ∧
      (n : Int)*(8*D*D - score C * score C) < D*D := by
  let x := Triangle.series n
  obtain ⟨f,g,c⟩ := x.admissible
  have rows := (checked experiment.toPairLaw).mp (c (fun _ => []))
  exact ⟨x.table,x.D,_,_,f,g,experiment,c,
    strict f experiment experiment (rows false) (rows true) rfl,Triangle.sharp n⟩

#print axioms strict
#print axioms supremum
end OperationalNetwork.Bell

import InquiryWheel
set_option autoImplicit false

/-! Lower bound for the calibrated interface, independent of the contact
library and of reversibility. Only the zero input and its first output
are used in the obstruction. -/
namespace OperationalNetwork.Inquiry.Wheel
open CarrierLoop

def total {A : Type} (cost : A → Nat) (z : Row × A) := mass z.1 + cost z.2

structure Protocol {A : Type} (cost : A → Nat) (r : Bool) (u : A)
    (F : Row × A → Row × A) : Prop where
  save : ∀ z, total cost (F z) = total cost z
  port : ∀ x y, (F (encode r x y,u)).1 = encode r (x ^^ y) x
  prepare : ∀ z, total cost z = total cost (emptyRight r,u) →
    ∃ n, (Nat.repeat F n z).1 = emptyRight r

theorem distinct_phase {A : Type} {cost : A → Nat} {r : Bool} {u : A}
    {F : Row × A → Row × A} (h : Protocol cost r u F) :
    ∃ v, cost v = cost u ∧ v ≠ u := by
  let z := (encode r false false,u)
  have port : (F z).1 = z.1 := h.port false false
  refine ⟨(F z).2,?_,?_⟩
  · have eq := h.save z
    unfold total at eq
    rw [port] at eq
    exact Nat.add_left_cancel eq
  · intro eq
    have fixed : F z = z := Prod.ext port eq
    have stay (n : Nat) : Nat.repeat F n z = z := by
      induction n with
      | zero => rfl
      | succ n ih => rw [Nat.repeat.eq_2,ih,fixed]
    obtain ⟨n,hit⟩ := h.prepare z (by cases r <;> rfl)
    rw [stay] at hit
    have bad : encode r false false ≠ emptyRight r := by cases r <;> decide
    exact bad hit

theorem auxiliary_minimum {n : Nat} {r : Bool} {u : Branching.State n}
    {F : Row × Branching.State n → Row × Branching.State n}
    (h : Protocol Branching.weight r u F) : 2 ≤ n := by
  obtain ⟨v,eq,diff⟩ := distinct_phase h
  cases n with
  | zero => exact False.elim (diff (funext fun i => Fin.elim0 i))
  | succ n =>
    cases n with
    | zero =>
      have same : v 0 = u 0 := by
        simp [Branching.weight,Branching.support,List.finRange_succ] at eq
        cases e : v 0 <;> cases f : u 0 <;> simp_all
      exact False.elim (diff (funext fun i => (show i = 0 by omega) ▸ same))
    | succ => omega

def pairCost (p : Bool × Bool) := p.1.toNat + p.2.toNat

theorem attained (r : Bool) : Protocol pairCost r (r,!r) tick := by
  have eq (z : Body) : total pairCost z = load z := by
    simp [total,pairCost,load,Nat.add_assoc]
  constructor
  · intro z
    rw [eq,eq,conserve]
  · exact fun x y => congrArg Prod.fst (transfer r x y)
  · intro z h
    rw [eq,eq] at h
    obtain ⟨i,_,hi⟩ := (start r z).mp (h.trans (calibrated r))
    exact ⟨i,congrArg Prod.fst (hi 0)⟩

end OperationalNetwork.Inquiry.Wheel

import InquiryDuality
set_option autoImplicit false

/-! The contacts send the same two preparations in either order.
The sensor sees only the preparation, never the socket. Each founder's
response is inherited for the entire schedule. -/
namespace OperationalNetwork.Inquiry.Brood.Contact.Reversal
open Lineage

def leaves (r p : Bool → Bool) (s : List Bool) :=
  size 1 (s.map fun j => pair.children (display r j (!j)) p)

def population (r : Bool → Bool) (s : List Bool) :=
  ((stock false).map fun p => leaves r p s).sum

variable (x y j : Bool) (s : List Bool)

theorem next (r p : Bool → Bool) :
    leaves r p (j::s) = pair.count (display r j (!j)) p * leaves r p s := by
  simp only [leaves,size_eq,Nat.one_mul,List.map_cons,gain_cons,Bed.count]

theorem merged (p : Bool → Bool) : leaves (fun _ => false) p s = 1 := by
  induction s with
  | nil => rfl
  | cons q qs ih => rw [next,blind (fun _ : Bool => false) q (!q) rfl,ih]

theorem assigned :
    leaves id (rule false x y) s =
      if x = y then 1 else if s.all (· == x) then 2^s.length else 0 := by
  induction s with
  | nil => simp [leaves,size_eq,gain]
  | cons q qs ih =>
    rw [next,ih]
    cases x <;> cases y <;> cases q <;>
      simp [pair,Bed.count,Bed.children,display,rule,Nat.pow_succ',List.all_cons]
    all_goals split <;> simp

/-- Each constant founder keeps a single descendant. A specialist
can supply both sites only through one fixed orientation. -/
theorem census (r : List Bool) :
    population (fun _ => false) r = 4 ∧
    population id r = 2 + (if r.all (· == false) then 2^r.length else 0) +
      (if r.all (· == true) then 2^r.length else 0) := by
  simp only [population,stock,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,
    merged,assigned]
  simp only [↓reduceIte,Bool.false_eq_true,Bool.true_eq_false]
  exact ⟨rfl,by omega⟩

theorem single :
    population id (j :: s) =
      if s.all (· == j) then 2 + 2^(s.length+1) else 2 := by
  rw [(census _).2]
  cases j <;> simp [List.all_cons] <;> split <;> simp

theorem reversal (a c : List Bool) :
    population (fun _ => false) (a ++ [j] ++ s ++ [!j] ++ c) = 4 ∧
    population id (a ++ [j] ++ s ++ [!j] ++ c) = 2 := by
  rw [(census _).1,(census _).2]
  cases j <;> simp [List.all_append]

#print axioms next
#print axioms assigned
#print axioms merged
#print axioms census
#print axioms single
#print axioms reversal
end OperationalNetwork.Inquiry.Brood.Contact.Reversal

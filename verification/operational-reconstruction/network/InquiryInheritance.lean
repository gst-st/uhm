import InquiryContact
import InquiryLineage
set_option autoImplicit false

/-! Count *every* founder, not just the one that will dominate.
Every child inherits its founder's response rule and encounters the
same complete bed on each round. Each slot is addressed by its position
in that parent's list. Different occurrences may carry the same data. -/
namespace OperationalNetwork.Inquiry.Brood
open Lineage
variable {W A D R S : Type}

namespace Bed
variable (b : Bed W A D) (r : W → R)

/-- Count births without materializing an exponentially large list. -/
def total (stock : List (R → A)) (n : Nat) :=
  (stock.map fun p => b.count r p ^ n).sum

/-- Same census as explicit enumeration of every descendant address. -/
theorem addresses (stock : List (R → A)) (n : Nat) :
    b.total r stock n =
      (stock.map fun p => size 1 (List.replicate n (List.range (b.count r p)))).sum := by
  simp only [total,size_replicate,List.length_range,Nat.one_mul]

theorem cons (p : R → A) (stock : List (R → A)) (n : Nat) :
    b.total r (p :: stock) n = b.count r p ^ n + b.total r stock n := by
  simp only [total,List.map_cons,List.sum_cons]

theorem start (stock : List (R → A)) : b.total r stock 0 = stock.length := by
  induction stock with
  | nil => rfl
  | cons p ps ih => simp only [cons,ih,Nat.pow_zero,List.length_cons,Nat.add_comm]

theorem lower {stock : List (R → A)} {p : R → A} (present : p ∈ stock) (n : Nat) :
    b.count r p ^ n ≤ b.total r stock n := by
  induction stock with
  | nil => cases present
  | cons u us ih =>
    rw [cons]
    rcases List.mem_cons.mp present with rfl|tail
    · exact Nat.le_add_right _ _
    exact Nat.le_trans (ih tail) (Nat.le_add_left _ _)

theorem upper (stock : List (R → A)) (a : Nat)
    (cap : ∀ p ∈ stock, b.count r p ≤ a) (n : Nat) :
    b.total r stock n ≤ stock.length * a ^ n := by
  induction stock with
  | nil => exact Nat.zero_le _
  | cons p ps ih =>
    rw [cons,List.length_cons,Nat.succ_mul,Nat.add_comm (b.count r p ^ n)]
    exact Nat.add_le_add (ih fun q h => cap q (List.mem_cons_of_mem _ h))
      (Nat.pow_le_pow_left (cap _ List.mem_cons_self) _)

end Bed

def Prevails (first second : Nat → Nat) :=
  ∀ k : Nat, ∃ t : Nat, ∀ n ≥ t, k * second n < first n

/-- No assumption of optimal action choice or even of a shared bed.
This permits different measured setup costs, expressed by lost slots.
A zero population on both sides never counts as a victory. -/
theorem criterion {U B E : Type} (old : Bed W A D) (new : Bed U B E)
    (r : W → R) (s : U → S) (xs : List (R → A)) (ys : List (S → B))
    {p : R → A} {q : S → B} (px : p ∈ xs) (qy : q ∈ ys)
    (lo : ∀ v ∈ xs, old.count r v ≤ old.count r p)
    (hi : ∀ v ∈ ys, new.count s v ≤ new.count s q) :
    Prevails (new.total s ys) (old.total r xs) ↔ old.count r p < new.count s q := by
  constructor
  · intro win
    obtain ⟨t,h⟩ := win ys.length
    apply Nat.lt_of_not_ge
    intro le
    have e := Nat.le_trans (Nat.pow_le_pow_left le t) (old.lower r px t)
    exact Nat.not_lt_of_ge (Nat.le_trans (new.upper s ys _ hi t)
      (Nat.mul_le_mul_left _ e)) (h _ (Nat.le_refl _))
  intro better k
  obtain ⟨t,h⟩ := outgrows better (k * xs.length)
  refine ⟨t,fun n hn => Nat.lt_of_le_of_lt
    (Nat.mul_le_mul_left _ (old.upper r xs _ lo n)) ?_⟩
  rw [← Nat.mul_assoc]
  exact Nat.lt_of_lt_of_le (h _ hn) (new.lower s qy n)

/-- With complete heritable variation on the occupied sites, a strictly
finer report displaces the coarse stock exactly at an action conflict.
Initial multiplicities can be unequal, provided the stocks are finite. -/
theorem selection [DecidableEq R] [DecidableEq S] (b : Bed W A D)
    (r : W → R) (s : W → S) (seed : A) (ref : b.Refines r s)
    {xs : List (R → A)} {ys : List (S → A)}
    (hx : b.Covers r xs) (hy : b.Covers s ys) :
    Prevails (b.total s ys) (b.total r xs) ↔ ¬ b.Compatible r s := by
  obtain ⟨p,px,opt⟩ := b.strongest r seed hx
  obtain ⟨q,qy,best⟩ := b.strongest s seed hy
  exact (criterion b b r s xs ys px qy (fun u _ => opt u) (fun u _ => best u)).trans
    (b.strictIff r s seed ref opt best)

namespace Contact
variable {r s : W → R} {x y : W}

/-- On a previously unresolved pair, dominance is equivalent to
separation, without choosing a particular controller for either stock. -/
theorem conflict [DecidableEq R] (tie : r x = r y)
    {xs ys : List (R → Bool)}
    (hx : pair.Covers (display r x y) xs) (hy : pair.Covers (display s x y) ys) :
    Prevails (pair.total (display s x y) ys) (pair.total (display r x y) xs) ↔
      s x ≠ s y := by
  obtain ⟨p,px,opt⟩ := pair.strongest _ false hx
  obtain ⟨q,qy,best⟩ := pair.strongest _ false hy
  rw [criterion pair pair _ _ xs ys px qy (fun u _ => opt u) (fun u _ => best u),
    blind _ _ _ tie]
  constructor
  · intro lt e
    rw [blind _ _ _ e] at lt
    exact Nat.lt_irrefl _ lt
  intro diff
  obtain ⟨v,k⟩ := (bothIff _ _ _).mpr diff
  exact Nat.lt_of_lt_of_le (show 1 < pair.count (display s x y) v by rw [k]; decide) (best v)

end Contact
#print axioms criterion
#print axioms selection
#print axioms Contact.conflict
end OperationalNetwork.Inquiry.Brood

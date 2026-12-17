import SymmetryAction

/-! First escape in a protocol with arbitrary finite arities. A command
label is fixed under a renaming. Every parameter from the sector that
may move must be carried as an input. Partial and multivalued relations
are allowed. Reach means possible in a finite derivation. -/
set_option autoImplicit false
namespace UHM.Innovation
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure UHM.SymmetryAction
open OperationalNetwork.Refusal

variable {X P : Type}

abbrev Rules (P X : Type) := P → (n : Nat) → (Fin n → X) → X → Prop

inductive Reach (op : X → X → X) (R : Rules P X) (w : List X) : X → Prop
  | seed {x} : x ∈ w → Reach op R w x
  | both {x y} : Reach op R w x → Reach op R w y → Reach op R w (op x y)
  | call {p n a y} : (∀ i, Reach op R w (a i)) → R p n a y → Reach op R w y

def Boundary (R : Rules P X) (l : List X) :=
  ∃ p n a y, (∀ i, a i ∈ l) ∧ R p n a y ∧ y ∉ l

def Natural (op : X → X → X) (R : Rules P X) :=
  ∀ g, Renaming op g → ∀ p n a y, R p n a y → R p n (g ∘ a) (g y)

def Functional (R : Rules P X) :=
  ∀ p n a y z, R p n a y → R p n a z → y = z

variable [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {l w : List X} {x y : X} {R : Rules P X}

local notation "op" => act c m

include d h live
theorem reachable (R : Rules P X) (w : List X) :
    ∀ z ∈ history c m w, Reach op R w z := by
  apply (generated c d h live w).2.2
  · exact (closedIff c d h).mpr (fun _ _ => Reach.both)
  · exact fun _ => Reach.seed

/-- Extract a call on old arguments even when later calls and both
slots of a compound action have obscured the first escape. -/
theorem first (r : Reach op R w x) :
    x ∈ history c m w ∨ Boundary R (history c m w) := by
  have G := generated c d h live w
  induction r with
  | seed e => exact .inl (G.2.1 e)
  | both _ _ a b =>
    exact a.elim (fun i => b.imp_left ((closedIff c d h).mp G.1.closed _ _ i)) Or.inr
  | @call p n a y _ rule ih =>
    by_cases e : y ∈ history c m w
    · exact .inl e
    right
    by_cases old : ∀ i, a i ∈ history c m w
    · exact ⟨p,n,a,y,old,rule,e⟩
    have witness : (List.finRange n).any (fun i => decide (a i ∉ history c m w)) = true := by
      apply Decidable.byContradiction
      intro no
      apply old
      intro i
      exact Decidable.byContradiction (fun out =>
        no (List.any_eq_true.mpr ⟨_,List.mem_finRange i,decide_eq_true out⟩))
    obtain ⟨i,_,out⟩ := List.any_eq_true.mp witness
    exact (ih i).resolve_left (of_decide_eq_true out)

theorem escape :
    (∃ z, Reach op R w z ∧ z ∉ history c m w) ↔ Boundary R (history c m w) := by
  constructor
  · rintro ⟨_,r,out⟩
    exact (first c d h live r).resolve_left out
  rintro ⟨p,n,a,y,old,rule,out⟩
  exact ⟨_,.call (fun i => reachable c d h live R w _ (old i)) rule,out⟩

/-- One feasible external answer makes every outsider feasible for
the identical call. This is a statement about support, not probability. -/
theorem sameCall (st : Stage m l) (nat : Natural op R) {p : P} {n : Nat} {a : Fin n → X}
    (old : ∀ i, a i ∈ l) (hit : R p n a x) (out : x ∉ l) (other : y ∉ l) :
    R p n a y := by
  obtain ⟨g,ren,fix,send⟩ := transit c d h live st out other
  have b := nat g ren p n a x hit
  have eq : g ∘ a = a := funext (fun i => fix _ (old i))
  rwa [eq,send] at b

theorem exhaustive (nat : Natural op R) (exit : Boundary R (history c m w)) :
    ∀ y, Reach op R w y := by
  obtain ⟨p,n,a,x,old,hit,out⟩ := exit
  intro y
  by_cases e : y ∈ history c m w
  · exact reachable c d h live R w y e
  exact .call (fun i => reachable c d h live R w _ (old i))
    (sameCall c d h live (generated c d h live w).1 nat old hit out e)

/-- No new names through a natural, single-valued protocol, even if
it takes arbitrarily many steps and rearranges the whole history. -/
theorem deterministic (nat : Natural op R) (fn : Functional R)
    (seed : ∃ z, z ∈ w) (u : X) :
    Reach op R w u ↔ u ∈ history c m w := by
  refine ⟨fun r => ?_,reachable c d h live R w u⟩
  rcases first c d h live r with old | ⟨p,n,a,y,inside,hit,out⟩
  · exact old
  obtain ⟨z,hz⟩ := seed
  have G := generated c d h live w
  obtain ⟨g,ren,fix,moved⟩ := displaced c d h live G.1 ⟨_,G.2.1 hz⟩ out
  have b := nat g ren p n a y hit
  have eq : g ∘ a = a := funext (fun i => fix _ (inside i))
  rw [eq] at b
  exact False.elim (moved (fn _ _ _ _ _ b hit))

open Lean Elab Command in
run_cmd
  for decl in [``reachable, ``first, ``escape, ``sameCall, ``exhaustive, ``deterministic] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms reachable
#print axioms first
#print axioms escape
#print axioms sameCall
#print axioms exhaustive
#print axioms deterministic
end UHM.Innovation

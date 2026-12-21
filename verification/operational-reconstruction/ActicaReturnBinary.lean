import ActicaReturnTest
set_option autoImplicit false

/-! At two symbols the criterion reduces to two local tests. The
alphabet, seed and order are universally quantified. -/
namespace UHM.ReturnBinary
open ReturnTest ReturnQueue ReachableMemory

def Changes {X : Type} (l r : X → X) (s : X) := l s ≠ s ∨ r s ≠ s

def Recovers {X : Type} (l r : X → X) := Function.Injective (fun x => (l x,r x))

theorem pair (l r : Bool → Bool) :
    Recovers l r ↔ (l false,r false) ≠ (l true,r true) := by
  constructor
  · exact fun h e => Bool.noConfusion (h e)
  intro ne a b eq
  cases a <;> cases b
  · rfl
  · exact False.elim (ne eq)
  · exact False.elim (ne eq.symm)
  rfl

def bits := [false,true]

theorem full (x : Bool) : x ∈ bits := by cases x <;> decide

private def byBit (a b x : Bool) := if x then b else a

private theorem finite_check (a b c d s : Bool) :
    closes (byBit a b) (byBit c d) s bits = false ↔
    (a,c) ≠ (b,d) ∧ (byBit a b s ≠ s ∨ byBit c d s ≠ s) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases s <;> decide

theorem local_test (l r : Bool → Bool) (s : Bool) :
    closes l r s bits = false ↔ Recovers l r ∧ Changes l r s := by
  have eta (f : Bool → Bool) : byBit (f false) (f true) = f := by
    funext x; cases x <;> rfl
  have h := finite_check (l false) (l true) (r false) (r true) s
  rw [eta,eta] at h
  rw [pair,Changes]
  exact h

theorem classification (l r : Bool → Bool) (s : Bool) :
    (∀ n, Growth (plant l r s) n) ↔ Recovers l r ∧ Changes l r s :=
  (grows l r s bits full).symm.trans (local_test l r s)

theorem polarity (l r : Bool → Bool) (s : Bool)
    (symL : ∀ x, l (!x) = !(l x)) :
    (∀ n, Growth (plant l r s) n) ↔ Changes l r s := by
  rw [classification,pair]
  refine ⟨And.right,fun h => ⟨?_,h⟩⟩
  have ne (x : Bool) : ¬(x = !x) := by cases x <;> decide
  intro eq
  exact ne _ ((congrArg Prod.fst eq).trans (symL false))

/-- Three symbols admit a cyclic counterexample despite recoverable
parents, two distinct children at every step and access to every symbol. -/
def first (x : Fin 3) : Fin 3 := if x = 0 then 0 else if x = 1 then 2 else 1
def second (x : Fin 3) : Fin 3 := if x = 0 then 1 else if x = 1 then 0 else 2

theorem triangle :
    Recovers first second ∧ Changes first second 1 ∧
    (∀ x, first x ≠ second x) ∧ (∀ x, ∃ i < 3, q first second 1 i = x) ∧
    FiniteExact (plant first second 1) := by
  have all : ∀ x : Fin 3, x ∈ [0,1,2] := by
    intro x
    simp only [List.mem_cons,List.not_mem_nil,or_false]
    omega
  refine ⟨?_,by unfold Changes; decide,?_,?_,(decision _ _ _ _ all).mp (by decide)⟩
  · have inj : ∀ a b, first a = first b → a = b := by
      intro a b
      have i := all a
      have j := all b
      simp only [List.mem_cons,List.not_mem_nil,or_false] at i j
      rcases i with rfl|rfl|rfl <;> rcases j with rfl|rfl|rfl <;> decide
    exact fun {a b} e => inj a b (congrArg Prod.fst e)
  · intro x
    have i := all x
    simp only [List.mem_cons,List.not_mem_nil,or_false] at i
    rcases i with rfl|rfl|rfl <;> decide
  intro x
  rcases List.mem_cons.mp (all x) with rfl | h
  · exact ⟨2,by decide,by decide⟩
  rcases List.mem_cons.mp h with rfl | h
  · exact ⟨0,by decide,rfl⟩
  rw [List.mem_singleton.mp h]
  exact ⟨1,by decide,by decide⟩

end UHM.ReturnBinary

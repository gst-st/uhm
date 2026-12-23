import ActicaRuleLimits
set_option autoImplicit false

/-! Finite lists are unnormalised integer laws modulo permutation.
Multiplicity matters. There is no indexing of runs across experiments. -/
namespace UHM.RuleMass
open Uniform FreeLaw
variable {I X Y : Type}

abbrev Batch (I : Type) := (X : Type) → Op X → (I → X) → List X

def Inside (b : Batch I) :=
  ∀ (X : Type) (m : Op X) (p : I → X) x, x ∈ b X m p → GeneratedHere m p x

def Margins (b : Batch I) :=
  ∀ (X Y : Type) (m : Op X) (n : Op Y) (p : I → X) (q : I → Y),
    let pairs := b (X × Y) (parallel m n) (zip p q)
    (pairs.map Prod.fst).Perm (b X m p) ∧ (pairs.map Prod.snd).Perm (b Y n q)

def freeBatch (b : Batch I) := b (Tree I) Tree.app Tree.var

def Represents (b : Batch I) (ts : List (Tree I)) :=
  ∀ (X : Type) (m : Op X) (p : I → X), (b X m p).Perm (ts.map (eval m p))

/-- Each product may initially couple its marginals in its own way.
Products with a freely marked sector suffice to recover one common law. -/
theorem classification (b : Batch I) :
    Inside b ∧ Margins b ↔ Represents b (freeBatch b) := by
  constructor
  · rintro ⟨inside,margin⟩ X m p
    let pairs := b _ (parallel Tree.app m) (zip Tree.var p)
    have h := margin _ _ Tree.app m Tree.var p
    have e : pairs.map Prod.snd = (pairs.map Prod.fst).map (eval m p) := by
      rw [List.map_map]
      apply List.map_congr_left
      rintro ⟨t,x⟩ hx
      exact ((graph m p t x).mp (inside _ _ _ _ hx)).symm
    exact h.2.symm.trans (e.symm ▸ h.1.map (eval m p) :
      (pairs.map Prod.snd).Perm ((freeBatch b).map (eval m p)))
  · intro rep
    constructor
    · intro X m p x hx
      exact List.mem_map.mp ((rep X m p).mem_iff.mp hx) |>.elim
        fun t e => ⟨t,e.2⟩
    intro X Y m n p q
    have h := rep _ (parallel m n) (zip p q)
    constructor
    · apply List.Perm.trans (h.map Prod.fst)
      rw [List.map_map,show Prod.fst ∘ eval (parallel m n) (zip p q) = eval m p by
        funext t; rw [Function.comp_apply,split]]
      exact (rep X m p).symm
    · apply List.Perm.trans (h.map Prod.snd)
      rw [List.map_map,show Prod.snd ∘ eval (parallel m n) (zip p q) = eval n q by
        funext t; rw [Function.comp_apply,split]]
      exact (rep Y n q).symm

theorem unique {b : Batch I} {ts : List (Tree I)} (rep : Represents b ts) :
    (freeBatch b).Perm ts := by
  have e : eval (Tree.app (I := I)) Tree.var = id := funext free
  have h := rep _ Tree.app Tree.var
  rw [e,List.map_id] at h
  exact h

def run (ts : List (Tree I)) : Batch I := fun _ m p => ts.map (eval m p)

theorem every (ts : List (Tree I)) : Inside (run ts) ∧ Margins (run ts) := by
  have h : Represents (run ts) ts := fun _ _ _ => List.Perm.refl _
  exact (classification _).mpr fun X m p =>
    (h X m p).trans ((unique h).symm.map (eval m p))

/-- A zero-error coupling on a product follows even though only the
marginals were constrained. -/
theorem coupling {b : Batch I} (ok : Inside b ∧ Margins b)
    (m : Op X) (n : Op Y) (p : I → X) (q : I → Y) :
    (b _ (parallel m n) (zip p q)).Perm
      ((freeBatch b).map fun t => (eval m p t,eval n q t)) := by
  have h := (classification _).mp ok _ (parallel m n) (zip p q)
  rw [show eval (parallel m n) (zip p q) = fun t => (eval m p t,eval n q t) by
      funext t; exact split _ _ _ _ _] at h
  exact h

end UHM.RuleMass

import ActicaValueSign
set_option autoImplicit false

namespace UHM.Criterion
open LearningLoop Recontact InternalValue

abbrev Book := List (Nat × Nat)

/-- A contact on a copy of the challenge sets the mode. The test pair
itself starts with the two equal loads, including on refusal. -/
def gate (i t : Nat) : Pair := ⟨t,t,!(refused i t)⟩

def trial (g : Nat → Nat) (r : Book) (p q n : Nat) :=
  ∃ e ∈ r, Future g (gate e.1 p) n ∧ Future g (gate e.2 q) n

def can (r : Book) (p q : Nat) :=
  ∃ e ∈ r, p ≤ e.1 ∧ q ≤ e.2

theorem one_gate {g : Nat → Nat} (low : ∀ i, g i ≤ i) (i t : Nat) :
    Future g (gate i t) 2 ↔ t ≤ i := by
  unfold gate
  cases h : refused i t
  · have le := Nat.le_of_not_gt (fun l => Bool.false_ne_true (h.symm.trans ((bit i t).mpr l)))
    exact ⟨fun _ => le,fun _ => (polarity low t t).1.mpr rfl⟩
  exact ⟨fun e => False.elim (Nat.lt_irrefl t ((polarity low t t).2.mp e)),
    fun le => False.elim (Nat.not_le_of_gt ((bit i t).mp h) le)⟩

theorem witness {g : Nat → Nat} (low : ∀ i, g i ≤ i) (r : Book) (p q : Nat) :
    (trial g r p q 2 ↔ can r p q) ∧
    (can r p q ↔ ∃ e ∈ r, ∀ n, Future g (gate e.1 p) n ∧ Future g (gate e.2 q) n) := by
  have once : trial g r p q 2 ↔ can r p q := by
    constructor
    · rintro ⟨e,h,a,b⟩
      exact ⟨e,h,(one_gate low _ _).mp a,(one_gate low _ _).mp b⟩
    rintro ⟨e,h,a,b⟩
    exact ⟨e,h,(one_gate low _ _).mpr a,(one_gate low _ _).mpr b⟩
  refine ⟨once,?_⟩
  constructor
  · intro h
    obtain ⟨e,mem,a,b⟩ := once.mpr h
    exact ⟨e,mem,fun n => ⟨horizon low (short a) n,horizon low (short b) n⟩⟩
  rintro ⟨e,h,f⟩
  exact once.mp ⟨e,h,f 2⟩

/-- The largest relation on requirements that preserves availability
and is closed under adding a common further requirement. -/
def atLeast (r : Book) (u v : Nat × Nat) :=
  ∀ p q, can r (v.1+p) (v.2+q) → can r (u.1+p) (u.2+q)

theorem maximal (r : Book) (R : Nat × Nat → Nat × Nat → Prop)
    (keep : ∀ u v, R u v → can r v.1 v.2 → can r u.1 u.2)
    (add : ∀ u v, R u v → ∀ p q, R (u.1+p,u.2+q) (v.1+p,v.2+q)) :
    ∀ u v, R u v → atLeast r u v :=
  fun u v h p q => keep _ _ (add u v h p q)

theorem adequate (r : Book) (u v : Nat × Nat) (h : atLeast r u v) :
    (can r v.1 v.2 → can r u.1 u.2) ∧
    ∀ p q, atLeast r (u.1+p,u.2+q) (v.1+p,v.2+q) := by
  refine ⟨h 0 0,?_⟩
  intro p q a b
  simp only [Nat.add_assoc]
  exact h (p+a) (q+b)

theorem rows (r : Book) (u v : Nat × Nat) :
    atLeast r u v ↔ ∀ e ∈ r, v.1 ≤ e.1 → v.2 ≤ e.2 →
      can r (u.1+(e.1-v.1)) (u.2+(e.2-v.2)) := by
  constructor
  · intro h e mem a b
    exact h _ _ ⟨e,mem,by omega,by omega⟩
  rintro test p q ⟨e,mem,a,b⟩
  obtain ⟨k,inR,l,t⟩ := test e mem (by omega) (by omega)
  exact ⟨k,inR,by omega,by omega⟩

theorem mono {r : Book} {x y a b : Nat} (h : can r x y) (p : a ≤ x) (q : b ≤ y) :
    can r a b := by
  obtain ⟨e,m,l,t⟩ := h
  exact ⟨e,m,Nat.le_trans p l,Nat.le_trans q t⟩

end UHM.Criterion

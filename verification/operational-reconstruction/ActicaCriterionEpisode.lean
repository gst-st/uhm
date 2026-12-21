import ActicaCriterionOrder
set_option autoImplicit false

namespace UHM.Criterion
open LearningLoop Recontact

/-- Start a fresh receiver at zero. It self-acts on each successful
shift that still leaves the pair dormant. Keep the initial remainder
on a separate line. -/
def listen (s : Pair × Nat) : Pair × Nat :=
  let z := rearm s.1
  (z, if z.awake || refused s.1.main s.1.peer then s.2 else hit s.2 s.2)

def beginAt (m a : Nat) := tick (fun _ => a) (ready m)

def observe (m a n : Nat) := Nat.repeat listen n (beginAt m a,0)

theorem before {m a j : Nat} (h : a+j ≤ m) :
    observe m a j = (spent m (a+j),j) := by
  induction j with
  | zero =>
    have e : beginAt m a = spent m a := engage (fun _ => a) m
    exact congrArg (fun z => (z,0)) e
  | succ j ih =>
    change listen (observe m a j) = _
    rw [ih (by omega)]
    have off : refused (m+1) (a+j) = false :=
      Bool.eq_false_iff.mpr (fun bad => by have := (bit _ _).mp bad; omega)
    have wait : reciprocal (m+1) (a+j+1) = false :=
      Bool.eq_false_iff.mpr (fun eq => by have := (same_level _ _).mp eq; omega)
    simp only [listen,spent,reach _ _ (show a+j ≤ m+1 by omega),
      off,wait,Bool.false_or,Bool.false_eq_true,ite_false]
    rw [show hit j j = j+1 from ite_eq_left (Nat.le_refl _)]
    rfl

theorem first_return {m a : Nat} (h : a ≤ m) :
    observe m a (m-a+1) = (ready (m+1),m-a) ∧
    ∀ j < m-a+1, (observe m a j).1.awake = false := by
  constructor
  · change listen (observe m a (m-a)) = _
    rw [before (by omega),Nat.add_sub_of_le h]
    simp only [listen,spent,reach _ _ (Nat.le_succ m),(same_level _ _).mpr rfl,
      Bool.true_or,ite_true,ready]
  intro j lt
  rw [before (by omega)]
  rfl

/-- m-a+1 names the first wake-up in the proof. Neither input to
listen is supplied with a horizon. -/
def record (m a : Nat) := ((observe m a (m-a+1)).2,(beginAt m a).peer)

theorem measured {m a : Nat} (h : a ≤ m) : record m a = (m-a,a) := by
  rw [record,(first_return h).1,show beginAt m a = spent m a from engage (fun _ => a) m]
  rfl

theorem admissible (m : Nat) (e : Nat × Nat) :
    (∃ a ≤ m, record m a = e) ↔ e.1+e.2 = m := by
  constructor
  · rintro ⟨a,le,rfl⟩
    rw [measured le]
    exact Nat.sub_add_cancel le
  intro eq
  have le : e.2 ≤ m := by omega
  exact ⟨e.2,le,(measured le).trans (Prod.ext (show m-e.2 = e.1 by omega) rfl)⟩

theorem novel {r : Book} (h : valid r) {a : Nat} (le : a ≤ r.length) :
    let e := record r.length a
    valid (e::r) ∧ can (e::r) e.1 e.2 ∧ ¬ can r e.1 e.2 ∧
      ∀ p q, can r p q → can (e::r) p q := by
  intro e
  have sum : e.1+e.2 = r.length := (admissible _ _).mp ⟨a,le,rfl⟩
  refine ⟨⟨sum,h⟩,⟨e,List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩,?_,?_⟩
  · rintro ⟨z,inside,l,k⟩
    have := earlier h z inside
    omega
  rintro p q ⟨z,inside,l,k⟩
  exact ⟨z,List.mem_cons_of_mem _ inside,l,k⟩

end UHM.Criterion

import ActicaPrincipleScan
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- A review writes one new context or allows one contact episode.
The controller has neither a target table nor a stopping horizon. -/
abbrev State := Book × Book

def tick (s : State) : State :=
  match inspect s.2 s.1 with
  | some z => (s.1,z::s.2)
  | none => (step s.1,s.2)

def initial : State := ([],[(0,0)])
def run (i : Nat) := Nat.repeat tick i initial

/-- The complement is a termination measure, not stored by the source. -/
def pending (w r : Book) := (offers r).filter fun e => decide (e ∉ w)

theorem consumes {w r : Book} (zero : (0,0) ∈ w) {z : Nat × Nat}
    (h : inspect w r = some z) :
    (pending (z::w) r).length < (pending w r).length := by
  obtain ⟨_,mem,fresh,_⟩ := caught zero h
  have sub : (pending (z::w) r).Sublist (pending w r) := by
    have e : pending (z::w) r = (pending w r).filter fun b => decide (b ≠ z) := by
      rw [pending,pending,List.filter_filter]
      apply List.filter_congr
      intro b _
      by_cases e : b = z <;> simp [e]
    rw [e]
    exact List.filter_sublist
  apply Nat.lt_of_le_of_ne sub.length_le
  intro eq
  have x : z ∈ pending w r := List.mem_filter.mpr ⟨mem,decide_eq_true fresh⟩
  rw [← sub.eq_of_length eq] at x
  exact of_decide_eq_true (List.mem_filter.mp x).2 List.mem_cons_self

theorem faithful (i : Nat) :
    (0,0) ∈ (run i).2 ∧ (run i).2.Nodup ∧
    (run i).1 = orbit (run i).1.length ∧
    (run i).1.length + (run i).2.length = i+1 := by
  induction i with
  | zero => exact ⟨List.mem_cons_self,by simp [run,initial,Nat.repeat],rfl,rfl⟩
  | succ i ih =>
    obtain ⟨zero,unique,real,clock⟩ := ih
    change (0,0) ∈ (tick (run i)).2 ∧ (tick (run i)).2.Nodup ∧
      (tick (run i)).1 = orbit (tick (run i)).1.length ∧
      (tick (run i)).1.length + (tick (run i)).2.length = i+1+1
    rw [tick]
    cases hit : inspect (run i).2 (run i).1 with
    | some z =>
      exact ⟨List.mem_cons_of_mem _ zero,List.nodup_cons.mpr ⟨(caught zero hit).2.2.1,unique⟩,
        real,congrArg Nat.succ clock⟩
    | none =>
      have eq : step (run i).1 = orbit ((run i).1.length+1) := congrArg step real
      have length := congrArg List.length eq
      rw [(alive _).2] at length
      exact ⟨zero,unique,eq.trans (congrArg orbit length.symm),
        (congrArg (· + (run i).2.length) length).trans (by omega)⟩

theorem resumed (i : Nat) :
    ∃ j ≥ i, j ≤ i + (pending (run i).2 (run i).1).length ∧
      (run j).1 = (run i).1 ∧ inspect (run j).2 (run j).1 = none := by
  cases h : inspect (run i).2 (run i).1 with
  | none => exact ⟨i,Nat.le_refl _,Nat.le_add_right _ _,rfl,h⟩
  | some z =>
    have eq : run (i+1) = ((run i).1,z::(run i).2) := by
      change tick (run i) = _
      rw [tick,h]
    have drop : (pending (run (i+1)).2 (run (i+1)).1).length <
        (pending (run i).2 (run i).1).length := by
      rw [eq]
      exact consumes (faithful i).1 h
    obtain ⟨j,l,k,e,g⟩ := resumed (i+1)
    exact ⟨j,by omega,by omega,e.trans (by rw [eq]),g⟩
termination_by (pending (run i).2 (run i).1).length
decreasing_by exact drop

theorem release (n : Nat) : ∃ j, (run j).1 = orbit n ∧
    ExactOn (run j).2 (run j).1 ∧ (run (j+1)).1 = orbit (n+1) := by
  have atRank (k : Nat) : ∃ i, (run i).1 = orbit k := by
    induction k with
    | zero => exact ⟨0,rfl⟩
    | succ k ih =>
      obtain ⟨i,h⟩ := ih
      obtain ⟨j,_,_,e,g⟩ := resumed i
      refine ⟨j+1,?_⟩
      change (tick (run j)).1 = _
      rw [tick,g]
      exact congrArg step (e.trans h)
  obtain ⟨i,h⟩ := atRank n
  obtain ⟨j,_,_,e,g⟩ := resumed i
  refine ⟨j,e.trans h,(silent (faithful j).1).mp g,?_⟩
  change (tick (run j)).1 = _
  rw [tick,g]
  exact congrArg step (e.trans h)

theorem no_loss {i j p q : Nat} (le : i ≤ j) (ok : can (run i).1 p q) :
    can (run j).1 p q := by
  induction le with
  | refl => exact ok
  | @step n _ ih =>
    change can (tick (run n)).1 p q
    rw [tick]
    cases inspect (run n).2 (run n).1 with
    | some => exact ih
    | none =>
      have cur := (faithful n).2.2.1
      change can (step (run n).1) p q
      rw [cur]
      exact (progress _).2 _ _ (cur ▸ ih)

theorem developing (p q : Nat) : ∃ i, ∀ j ≥ i, can (run j).1 p q := by
  obtain ⟨n,h⟩ := growth p q
  obtain ⟨i,e,_⟩ := release n
  exact ⟨i,fun _ le => no_loss le (by rw [e]; exact h _ (Nat.le_refl _))⟩

end UHM.Principle

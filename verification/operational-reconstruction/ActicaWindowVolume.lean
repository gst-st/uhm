import ActicaFibreCost
import ActicaFluctuation
set_option autoImplicit false

/-! A finite, closed reversible wait. Every prepared state must be
outside the prepared region at each of the first n completed steps.
No independence of successive states, randomness or reset. -/
namespace UHM.WindowVolume
open FibreCost Fluctuation
variable {X O : Type} {a b xs : List X} {n : Nat} {p : Shuffle X}

def Holds (a b : List X) (f : X → X) (n : Nat) :=
  ∀ x ∈ a, ∀ k, 0 < k → k ≤ n → Nat.repeat f k x ∈ b

abbrev Index (a : List X) (n : Nat) := Fin a.length × Fin n

def slots (a : List X) (n : Nat) : List (Index a n) := grid (List.finRange a.length) n

theorem length (a : List X) (n : Nat) : (slots a n).length = a.length * n := by
  have row (l : List (Fin a.length)) : (grid l n).length = l.length * n := by
    induction l with
    | nil => simp [grid]
    | cons x xs ih =>
      change (((List.finRange n).map (Prod.mk x)) ++ grid xs n).length = _
      rw [List.length_append,List.length_map,List.length_finRange,ih,List.length_cons,
          Nat.succ_mul,Nat.add_comm]
  exact (row _).trans (by rw [List.length_finRange])

theorem allSlots (i : Index a n) : i ∈ slots a n :=
  (grid_mem _).mpr (List.mem_finRange _)

def sample (a : List X) (f : X → X) (i : Index a n) :=
  Nat.repeat f (i.2.val+1) (a.get i.1)

variable (once : a.Nodup) (apart : ∀ x ∈ a, x ∉ b)
    (ok : Holds a b p.run n)
include once apart ok

/-- Having the same visible outcome is allowed. Actually coinciding
would send a prepared state back into the preparation too soon. -/
theorem disjointWaves : Function.Injective (sample (n := n) a p.run) := by
  have order (i j : Index a n) (le : i.2.val ≤ j.2.val)
      (hit : sample a p.run i = sample a p.run j) : i = j := by
    have e := congrArg (Nat.repeat p.undo (i.2.val+1)) hit
    unfold sample at e
    rw [retrace p.left _ _ (Nat.le_refl _),Nat.sub_self,
        retrace p.left _ _ (Nat.succ_le_succ le),Nat.succ_sub_succ_eq_sub] at e
    change a.get i.1 = Nat.repeat p.run (j.2.val-i.2.val) (a.get j.1) at e
    rcases Nat.lt_or_eq_of_le le with earlier|same
    · exact False.elim (apart _ (a.get_mem i.1)
        (e.symm ▸ ok _ (a.get_mem j.1) _ (Nat.sub_pos_of_lt earlier) (by omega)))
    rw [same,Nat.sub_self] at e
    exact Prod.ext (Fin.ext (once.eq_of_getElem_eq i.1.isLt j.1.isLt e)) (Fin.ext same)
  intro i j hit
  rcases Nat.le_total i.2.val j.2.val with l|r
  · exact order i j l hit
  exact (order j i r hit.symm).symm

theorem packing : a.length * n ≤ b.length := by
  have nd : ((slots a n).map (sample a p.run)).Nodup :=
    List.Pairwise.map _ (fun _ _ ne eq => ne (disjointWaves once apart ok eq))
      (grid_nodup (List.nodup_finRange _) n)
  have sub : (slots a n).map (sample a p.run) ⊆ b := by
    intro v hv
    obtain ⟨i,_,rfl⟩ := List.mem_map.mp hv
    exact ok _ (a.get_mem i.1) _ (Nat.zero_lt_succ _) i.2.isLt
  simpa only [List.length_map,length] using fit nd sub

/-- Uniformly sample the starting state and one delay from 1..n.
Every fine observation cell can catch at most its own volume of pairs.
Any fixed catalogue of d small cells therefore catches at most d*q. -/
theorem fineBound [DecidableEq O] (full : ∀ x, x ∈ xs) (o : X → O) (targets : List O)
    (q : Nat) (small : ∀ v ∈ targets, volume xs o v ≤ q) :
    (slots a n).countP (fun i => targets.contains (o (sample a p.run i))) ≤
      targets.length * q := by
  let good := (slots a n).filter (fun i => targets.contains (o (sample a p.run i)))
  have distinct : good.Nodup := List.Pairwise.filter _ (grid_nodup (List.nodup_finRange _) _)
  have nd : (good.map (sample a p.run)).Nodup :=
    List.Pairwise.map _ (fun _ _ ne eq => ne (disjointWaves once apart ok eq)) distinct
  have sub : good.map (sample a p.run) ⊆ targets.flatMap (cell xs o) := by
    intro x hx
    obtain ⟨i,h,rfl⟩ := List.mem_map.mp hx
    exact List.mem_flatMap.mpr ⟨_,List.contains_iff_mem.mp (List.mem_filter.mp h).2,
      List.mem_filter.mpr ⟨full _,decide_eq_true rfl⟩⟩
  have cap (l : List O) (h : ∀ v ∈ l, volume xs o v ≤ q) :
      (l.flatMap (cell xs o)).length ≤ l.length * q := by
    induction l with
    | nil => simp
    | cons u l ih =>
      rw [List.flatMap_cons,List.length_append,List.length_cons,Nat.succ_mul,Nat.add_comm _ q]
      exact Nat.add_le_add (h u List.mem_cons_self) (ih (fun v hv => h v (List.mem_cons_of_mem _ hv)))
  have h := Nat.le_trans (fit nd sub) (cap targets small)
  rw [List.length_map] at h
  rw [List.countP_eq_length_filter]
  exact h

omit once apart ok

private theorem assign {I : Type} [DecidableEq I] (l : List I) (all : ∀ i, i ∈ l)
    (unique : b.Nodup) (room : l.length ≤ b.length) :
    ∃ e : I → X, Function.Injective e ∧ ∀ i, e i ∈ b := by
  let v (i : I) := (⟨l.idxOf i,Nat.lt_of_lt_of_le (index_lt (all i)) room⟩ : Fin b.length)
  refine ⟨fun i => b.get (v i),?_,fun _ => b.get_mem _⟩
  intro i j eq
  have same : l.idxOf i = l.idxOf j := unique.eq_of_getElem_eq (v i).isLt (v j).isLt eq
  have h := congrArg (fun k => l[k]?) same
  rw [List.getElem?_eq_getElem (index_lt (all i)),List.getElem_idxOf (index_lt (all i)),
      List.getElem?_eq_getElem (index_lt (all j)),List.getElem_idxOf (index_lt (all j))] at h
  exact Option.some.inj h

def prior (a : List X) (e : Index a n → X) (i : Index a n) :=
  if i.2.val = 0 then a.get i.1 else e (i.1,⟨i.2.val-1,by omega⟩)

include once apart in
theorem exactCapacity [DecidableEq X] (unique : b.Nodup) (n : Nat) :
    (∃ q : Shuffle X, Holds a b q.run n) ↔ a.length * n ≤ b.length := by
  constructor
  · rintro ⟨q,h⟩
    exact packing once apart h
  intro room
  obtain ⟨e,inj,mem⟩ := assign (slots a n) allSlots unique (by rwa [length])
  have starts : Function.Injective (prior a e) := by
    intro i j eq
    unfold prior at eq
    split at eq <;> split at eq
    · exact Prod.ext (Fin.ext (once.eq_of_getElem_eq i.1.isLt j.1.isLt eq)) (Fin.ext (by omega))
    · exact False.elim (apart _ (a.get_mem _) (eq.symm ▸ mem _))
    · exact False.elim (apart _ (a.get_mem _) (eq ▸ mem _))
    have d := inj eq
    have l : i.2.val - 1 = j.2.val - 1 := congrArg (fun t => t.2.val) d
    exact Prod.ext (Prod.mk.inj d).1 (Fin.ext (by omega))
  let q := complete (prior a e) e (slots a n)
  have step (i : Index a n) : q.run (prior a e i) = e i :=
    completed _ _ starts inj (grid_nodup (List.nodup_finRange _) _) i (allSlots i)
  have path (u : Fin a.length) (k : Nat) (lt : k < n) :
      Nat.repeat q.run (k+1) (a.get u) = e (u,⟨k,lt⟩) := by
    induction k with
    | zero => exact step (u,⟨0,lt⟩)
    | succ k ih =>
      have row := step (u,⟨k+1,lt⟩)
      rw [prior,ite_eq_right (Nat.succ_ne_zero k)] at row
      exact (congrArg q.run (ih (by omega))).trans row
  refine ⟨q,?_⟩
  intro x hx k pos le
  obtain ⟨u,rfl⟩ := List.get_of_mem hx
  cases k with
  | zero => exact False.elim (Nat.lt_irrefl _ pos)
  | succ k => rw [path _ _ le]; exact mem _

end UHM.WindowVolume

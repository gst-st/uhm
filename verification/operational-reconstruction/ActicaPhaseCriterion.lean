import ActicaPhaseRequests
import ActicaTraceCount
set_option autoImplicit false

/-! Exact boundary for a full window of offsets in a periodic history.
The count argument does not need minimal period or distinct rotations. -/
namespace UHM.PhaseCriterion
open BondTree DirectDemand SingleContact PhaseRequests ControlBit ControlNetwork
variable {n : Nat} {s : Nat → Bool}

abbrev weight (n : Nat) (s : Nat → Bool) := size (sites n) (row s 0)

private theorem balance (x : Samples n) :
    size (sites n) x + size (sites n) (vacant x) = n := by
  suffices ∀ vs : List (Fin n), size vs x + size vs (vacant x) = vs.length by
    simpa [sites] using this (sites n)
  intro vs
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    have r (y : Samples n) : size (i::vs) y = (y i).toNat + size vs y := by simp [size,mass]
    rw [r,r,List.length_cons]
    change _ + _ + ((!x i).toNat + _) = _
    cases x i <;> simp only [Bool.not_false,Bool.not_true,Bool.toNat_false,Bool.toNat_true] <;> omega

private theorem present {x : Samples n} (h : 0 < size (sites n) x) :
    ∃ i, x i = true := by
  rw [count] at h
  obtain ⟨i,_,a⟩ := List.countP_pos_iff.mp h
  exact ⟨i,a⟩

private theorem absent {x : Samples n} (h : size (sites n) x = 0) (i : Fin n) :
    x i ≠ true := by
  intro on
  have pos : 0 < (sites n).countP x := List.countP_pos_iff.mpr ⟨i,List.mem_finRange i,on⟩
  rw [← count,h] at pos
  exact Nat.lt_irrefl _ pos

private theorem lone {x : Samples n} (h : size (sites n) x ≤ 1) {i j : Fin n}
    (a : x i = true) (b : x j = true) : i = j := by
  rw [count,List.countP_eq_length_filter] at h
  have on (k : Fin n) (p : x k = true) : k ∈ (sites n).filter x :=
    List.mem_filter.mpr ⟨List.mem_finRange k,p⟩
  have u := on i a
  have v := on j b
  cases e : (sites n).filter x with
  | nil => rw [e] at u; contradiction
  | cons z zs =>
    rw [e,List.length_cons] at h
    have emp : zs = [] := List.length_eq_zero_iff.mp (by omega)
    rw [e,emp,List.mem_singleton] at u v
    exact u.trans v.symm

theorem bound (pos : 0 < n) (per : Period n s) {x : Samples n} (h : allowed s x = true) :
    size (sites n) x ≤ weight n s := by
  obtain ⟨t,_,ok⟩ := (admission s x).mp h
  unfold weight
  rw [← rotation pos per t,count,count]
  exact List.countP_mono_left (fun i _ => ok i)

private theorem light (pos : 0 < n) (per : Period n s) (x : Samples n)
    (h : size (sites n) x ≤ weight n s) (small : size (sites n) x ≤ 1) :
    allowed s x = true := by
  cases Nat.eq_zero_or_pos (size (sites n) x) with
  | inl zero =>
    exact (admission _ _).mpr ⟨0,pos,fun i a => False.elim (absent zero i a)⟩
  | inr on =>
    obtain ⟨i,a⟩ := present on
    exact down s x (atom i) (fun j b => decide_eq_true (lone small b a))
      (single per (Nat.lt_of_lt_of_le on h) i)

private theorem dense (pos : 0 < n) (per : Period n s) (x : Samples n)
    (h : size (sites n) x ≤ weight n s) (large : n ≤ weight n s + 1) :
    allowed s x = true := by
  have total := balance (n:=n) (row s 0)
  unfold weight at h large
  cases Nat.eq_zero_or_pos (size (sites n) (vacant (row s 0))) with
  | inl full =>
    refine (admission s x).mpr ⟨0,pos,fun i _ => ?_⟩
    simpa [vacant] using absent full i
  | inr gap =>
    obtain ⟨j,a⟩ := present gap
    have j0 : row s 0 j = false := by simpa [vacant] using a
    have hx := balance x
    obtain ⟨i,b⟩ := present (x := vacant x) (by omega)
    obtain ⟨t,lt,e⟩ := align per i j
    have off : vacant (row s t) i = true := by simp [vacant,e,j0]
    have g := balance (n:=n) (row s t)
    rw [rotation pos per t] at g
    refine (admission s x).mpr ⟨t,lt,fun k on => ?_⟩
    cases t' : row s t k with
    | true => rfl
    | false =>
      have eq := lone (by omega) off (j:=k) (by simp [vacant,t'])
      have p : x i = false := by simpa [vacant] using b
      rw [eq,on] at p
      contradiction

theorem uniform (pos : 0 < n) (per : Period n s)
    (outer : weight n s ≤ 1 ∨ n ≤ weight n s + 1) (x : Samples n) :
    allowed s x = true ↔ size (sites n) x ≤ weight n s := by
  refine ⟨bound pos per,fun h => ?_⟩
  rcases outer with low|high
  · exact light pos per x h (Nat.le_trans h low)
  exact dense pos per x h high

theorem criterion (pos : 0 < n) (per : Period n s) :
    Unequal (sites n) (allowed s) ↔ 2 ≤ weight n s ∧ weight n s + 2 ≤ n := by
  constructor
  · rintro ⟨x,y,eq,ok,no⟩
    have contra (u : weight n s ≤ 1 ∨ n ≤ weight n s + 1) : False := by
      have yes := (uniform pos per u y).mpr (eq ▸ bound pos per ok)
      rw [no] at yes
      contradiction
    exact ⟨Nat.le_of_not_gt (fun l => contra (.inl (by omega))),
           Nat.le_of_not_gt (fun l => contra (.inr (by omega)))⟩
  rintro ⟨lo,hi⟩
  apply TraceCount.scarcity (rows := table n s) (List.nodup_finRange n)
    List.mem_finRange (row s 0) _ _ _ lo _ (semantics s)
  · exact List.mem_map.mpr ⟨0,List.mem_range.mpr pos,rfl⟩
  · intro y member
    obtain ⟨t,_,rfl⟩ := List.mem_map.mp member
    exact rotation pos per t
  · simp [table]
  · simpa [sites,weight] using hi

/-- The network of reallocations need not contain a preferred link. -/
theorem force (pos : 0 < n) (per : Period n s) {es : List (Edge (Fin n))}
    (conn : Connected es) (lo : 2 ≤ weight n s) (hi : weight n s + 2 ≤ n)
    (F : Edge (Fin n) → Samples n → Samples n)
    (rule : ∀ e ∈ es, Local e (F e) ∧ Safe (allowed s) (F e) ∧ Starts e (F e)) :
    ∃ e ∈ es, ∃ x k, Switch (allowed s) e (F e) x k :=
  force_any (List.nodup_finRange n) List.mem_finRange conn (down s) F rule
    ((criterion pos per).mpr ⟨lo,hi⟩)

theorem retained (pos : 0 < n) (per : Period n s) {es : List (Edge (Fin n))}
    (conn : Connected es) (on : 0 < weight n s) :
    ControlCopy.CanCopy (allowed s) es ↔ 2 ≤ weight n s ∧ weight n s + 2 ≤ n :=
  (ControlCopy.criterion (List.nodup_finRange n) List.mem_finRange conn
    (down s) (single per on)).symm.trans (criterion pos per)

end UHM.PhaseCriterion

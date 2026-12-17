import ActicaTail
import BellCycles
set_option autoImplicit false

/-! A clock emits a named slot at every tick. No assumption about
initial phase, stationary flow, or a path chosen with equal weights.
Times in the trace are successive clock ticks, including all repeats. -/
namespace OperationalNetwork.Bell.Clock
variable {R : Type} {slots : List R} {s : Nat → R}

/-- The next report is determined by the current report on this
execution. Hidden degrees of freedom may still change. -/
def Predictable (s : Nat → R) := ∀ i j, s i = s j → s (i+1) = s (j+1)
def Available (slots : List R) (s : Nat → R) :=
  ∀ i r, r ∈ slots → ∃ n, s (i+n) = r

def block (s : Nat → R) (i : Nat) : Nat → List R
  | 0 => []
  | n+1 => s i :: block s (i+1) n

def Exact (slots : List R) (s : Nat → R) :=
  ∀ i, (block s i slots.length).Perm slots

theorem length (s : Nat → R) (i n : Nat) : (block s i n).length = n := by
  induction n generalizing i with
  | zero => rfl
  | succ n ih => rw [block,List.length_cons,ih]

theorem mem (s : Nat → R) (i n : Nat) (r : R) :
    r ∈ block s i n ↔ ∃ k < n, s (i+k) = r := by
  induction n generalizing i with
  | zero => simp [block]
  | succ n ih =>
    rw [block,List.mem_cons,ih]
    constructor
    · rintro (rfl|⟨k,lt,e⟩)
      · exact ⟨0,Nat.zero_lt_succ _,rfl⟩
      exact ⟨k+1,by omega,by rwa [show i+(k+1) = i+1+k by omega]⟩
    rintro ⟨_|k,lt,e⟩
    · exact .inl e.symm
    exact .inr ⟨k,by omega,by rwa [show i+1+k = i+(k+1) by omega]⟩

private theorem exhaust {l t : List R} (one : l.Nodup) (hit : ∀ x ∈ l, x ∈ t)
    (le : t.length ≤ l.length) : t.Perm l := by
  induction l generalizing t with
  | nil =>
    have z := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero le)
    rw [z]
  | cons x l ih =>
    obtain ⟨v,w,rfl⟩ := List.append_of_mem (hit x (.head _))
    obtain ⟨out,tail⟩ := List.nodup_cons.mp one
    apply List.perm_middle.trans
    apply List.Perm.cons
    apply ih tail
    · intro y hy
      rcases List.mem_append.mp (hit y (.tail _ hy)) with a|b
      · exact List.mem_append_left _ a
      rcases List.mem_cons.mp b with rfl|e
      · exact False.elim (out hy)
      exact List.mem_append_right _ e
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

theorem advance (h : Predictable s) {i j : Nat} (e : s i = s j) (n) :
    s (i+n) = s (j+n) := by
  induction n with
  | zero => exact e
  | succ _ ih => exact h _ _ ih

theorem shorten (full : ∀ i, s i ∈ slots) (h : Predictable s) (i n : Nat) :
    ∃ k < slots.length, s (i+k) = s (i+n) := by
  obtain ⟨a,b,lt,le,eq⟩ := Actica.Tail.repeatVisit slots.attach
    (List.mem_attach _) (fun k => ⟨s (i+k),full _⟩)
  rw [List.length_attach] at le
  have same : s (i+a) = s (i+b) := congrArg Subtype.val eq
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases early : n < slots.length
    · exact ⟨n,early,rfl⟩
    obtain ⟨k,u,v⟩ := ih (a+(n-b)) (by omega)
    have step := advance h same (n-b)
    rw [show i+a+(n-b) = i+(a+(n-b)) by omega,show i+b+(n-b) = i+n by omega] at step
    exact ⟨k,u,v.trans step⟩

theorem exactOfAccess (one : slots.Nodup) (full : ∀ i, s i ∈ slots)
    (h : Predictable s) (access : Available slots s) : Exact slots s := by
  intro i
  refine exhaust one (fun r hr => ?_) (Nat.le_of_eq (length ..))
  obtain ⟨n,e⟩ := access i r hr
  obtain ⟨k,t,same⟩ := shorten full h i n
  exact (mem ..).mpr ⟨k,t,same.trans e⟩

theorem split (s : Nat → R) (i n m : Nat) :
    block s i (n+m) = block s i n ++ block s (i+n) m := by
  induction n generalizing i with
  | zero => simp [block]
  | succ n ih =>
    rw [Nat.succ_add,block,block,List.cons_append,ih,show i+1+n = i+n.succ by omega]

theorem periodic (h : Exact slots s) (i : Nat) : s (i+slots.length) = s i := by
  have k := ((h i).append_right [s (i+slots.length)])
  have t : block s i slots.length ++ [s (i+slots.length)] = s i :: block s (i+1) slots.length :=
    (split s i slots.length 1).symm
  rw [t] at k
  have p : (s i :: slots).Perm (s (i+slots.length) :: slots) :=
    ((List.Perm.cons _ (h (i+1)).symm).trans k).trans
      (List.perm_middle (l₂ := [] ) |>.trans (by rw [List.append_nil]))
  have aux {v : List R} {x y : R} (same : (x :: v).Perm (y :: v)) : y = x := by
    induction v with
    | nil => exact (List.mem_singleton.mp (same.symm.mem_iff.mp (.head _)))
    | cons z v ih =>
      exact ih (List.Perm.cons_inv ((List.Perm.swap _ _ _).trans
        (same.trans (List.Perm.swap _ _ _))))
  exact aux p

theorem access (h : Exact slots s) : Available slots s := by
  intro i r mr
  obtain ⟨k,_,e⟩ := (mem ..).mp ((h i).mem_iff.mpr mr)
  exact ⟨k,e⟩

theorem domain (h : Exact slots s) (pos : 0 < slots.length) (i : Nat) : s i ∈ slots :=
  (h i).mem_iff.mp ((mem ..).mpr ⟨0,pos,rfl⟩)

theorem uniqueNext (one : slots.Nodup) (pos : 0 < slots.length)
    (h : Exact slots s) : Predictable s := by
  have aux (k : Nat) (i : Nat) (same : s i = s (i+k)) : s (i+1) = s (i+k+1) := by
    induction k using Nat.strongRecOn with
    | ind k ih =>
      by_cases le : slots.length ≤ k
      · have t := periodic h (i + (k-slots.length))
        rw [show i + (k-slots.length) + slots.length = i+k by omega] at t
        have u := periodic h (i + (k-slots.length)+1)
        rw [show i+(k-slots.length)+1+slots.length = i+k+1 by omega] at u
        exact (ih _ (by omega : k-slots.length < k) (same.trans t)).trans u.symm
      cases k with
      | zero => rfl
      | succ n =>
        have nodup := (h i).symm.nodup one
        rw [show slots.length = (slots.length-1)+1 by omega,block] at nodup
        exact False.elim ((List.nodup_cons.mp nodup).1
          ((mem ..).mpr ⟨n,by omega,by rw [show i+1+n = i+n.succ by omega,same]⟩))
  intro i j eq
  by_cases le : i ≤ j
  · have e := aux (j-i) i
    rw [show i+(j-i) = j by omega] at e
    exact e eq
  have e := aux (i-j) j
  rw [show j+(i-j) = i by omega] at e
  exact (e eq.symm).symm

theorem criterion (one : slots.Nodup) (pos : 0 < slots.length) :
    Exact slots s ↔ (∀ i, s i ∈ slots) ∧ Predictable s ∧ Available slots s :=
  ⟨fun h => ⟨domain h pos,uniqueNext one pos h,access h⟩,
    fun h => exactOfAccess one h.1 h.2.1 h.2.2⟩

/-- A detector can discard distinctions. A full cycle counts each
preimage, not one vote per surviving label. In a partial run only
the final incomplete turn contributes a remainder. -/
theorem tally (h : Exact slots s) (p : R → Bool) (i k r : Nat) :
    (block s i (k*slots.length+r)).countP p =
      k * slots.countP p + (block s (i+k*slots.length) r).countP p := by
  induction k generalizing i with
  | zero => simp
  | succ k ih =>
    rw [Nat.succ_mul, Nat.add_comm (k*slots.length),Nat.add_assoc,split,
      List.countP_append, (h i).countP_eq,ih,Nat.succ_mul]
    rw [← Nat.add_assoc i]
    omega

/-- Every consecutive block with one occurrence of each fine slot
has exactly the same aggregate masses, independently of start time. -/
theorem readout (h : Exact slots s) (p : R → Bool) (i : Nat) :
    (block s i slots.length).countP p = slots.countP p := (h i).countP_eq _

#print axioms criterion
#print axioms periodic
#print axioms tally
end OperationalNetwork.Bell.Clock

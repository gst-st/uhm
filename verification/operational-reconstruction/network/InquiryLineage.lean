import Std
set_option autoImplicit false

/-! Each generation replaces the preceding one. All parents of one
inherited type realize the same list of simultaneous births at that
generation. Different parents use separate resources. Local addresses
must distinguish siblings. Slots carrying repeated observations can
use their list positions as addresses. -/
namespace OperationalNetwork.Inquiry.Lineage
variable {A B C : Type}

private def branch (f : A → B → C) (xs : List A) (ys : List B) :=
  xs.flatMap fun x => ys.map (f x)

private theorem branch_length (f : A → B → C) (xs : List A) (ys : List B) :
    (branch f xs ys).length = xs.length * ys.length := by
  induction xs with
  | nil => simp [branch]
  | cons x xs ih =>
    rw [List.length_cons,Nat.succ_mul,Nat.add_comm,← ih]
    simp only [branch,List.flatMap_cons,List.length_append,List.length_map]

private theorem branch_nodup {f : A → B → C} {xs : List A} {ys : List B}
    (inj : ∀ {x y u v}, f x u = f y v → x = y ∧ u = v)
    (hx : xs.Nodup) (hy : ys.Nodup) : (branch f xs ys).Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp hx
    rw [branch,List.flatMap_cons,List.nodup_append]
    refine ⟨List.pairwise_map.mpr (List.Pairwise.imp (fun h eq => h (inj eq).2) hy),
      ih tail,?_⟩
    intro a ha b hb
    obtain ⟨u,_,rfl⟩ := List.mem_map.mp ha
    obtain ⟨y,mem,h⟩ := List.mem_flatMap.mp hb
    obtain ⟨v,_,rfl⟩ := List.mem_map.mp h
    exact fun eq => fresh ((inj eq).1.symm ▸ mem)

/-- Leaves are chronological paths of local addresses. No stages gives
one empty path. A stage with no births gives no leaves. -/
def paths : List (List A) → List (List A)
  | [] => [[]]
  | u :: s => branch List.cons u (paths s)

theorem mem_paths (a : A) (p u : List A) (s : List (List A)) :
    a :: p ∈ paths (u :: s) ↔ a ∈ u ∧ p ∈ paths s := by
  simp [paths,branch]

def gain (s : List (List A)) := (s.map List.length).prod

theorem gain_nil : gain ([] : List (List A)) = 1 := rfl

theorem gain_cons (u : List A) (s : List (List A)) :
    gain (u :: s) = u.length * gain s := by
  rw [gain,List.map_cons,List.prod_cons]
  rfl

theorem gain_append (s u : List (List A)) :
    gain (s ++ u) = gain s * gain u := by
  rw [gain,List.map_append,List.prod_append]
  rfl

theorem paths_length (s : List (List A)) : (paths s).length = gain s := by
  induction s with
  | nil => rfl
  | cons u s ih => rw [paths,branch_length,ih,gain_cons]

theorem paths_nodup {s : List (List A)} (h : ∀ u ∈ s, u.Nodup) :
    (paths s).Nodup := by
  induction s with
  | nil => exact List.nodup_cons.mpr ⟨List.not_mem_nil,List.nodup_nil⟩
  | cons u s ih =>
    rw [paths]
    exact branch_nodup List.cons.inj (h u List.mem_cons_self)
      (ih fun v hv => h v (List.mem_cons_of_mem _ hv))

/-- Distinguish founders even if their descendants have identical local
addresses. Count a type by enumerating its living leaves. -/
def descendants (m : Nat) (s : List (List A)) :=
  branch Prod.mk (List.range m) (paths s)

theorem mem_descendants (m i : Nat) (p : List A) (s : List (List A)) :
    (i,p) ∈ descendants m s ↔ i < m ∧ p ∈ paths s := by
  simp [descendants,branch]

def size (m : Nat) (s : List (List A)) := (descendants m s).length

theorem size_eq (m : Nat) (s : List (List A)) : size m s = m * gain s := by
  rw [size,descendants,branch_length,List.length_range,paths_length]

theorem size_append (m : Nat) (s u : List (List A)) :
    size m (s ++ u) = size m s * gain u := by
  rw [size_eq,size_eq,gain_append,Nat.mul_assoc]

theorem size_replicate (m n : Nat) (u : List A) :
    size m (List.replicate n u) = m * u.length ^ n := by
  rw [size_eq]
  congr 1
  induction n with
  | zero => rfl
  | succ n ih => rw [List.replicate_succ,gain_cons,ih,Nat.pow_succ']

theorem extinct (m : Nat) (s : List (List A)) :
    size m s = 0 ↔ m = 0 ∨ [] ∈ s := by
  rw [size_eq,Nat.mul_eq_zero]
  have zero : gain s = 0 ↔ [] ∈ s := by
    induction s with
    | nil => simp [gain]
    | cons u s ih =>
      rw [gain_cons,Nat.mul_eq_zero,List.length_eq_zero_iff,ih,List.mem_cons,eq_comm]
  rw [zero]

/-- Disjoint union is the inheritance assumption. Every path is tagged
by its founder's type, including when the two address alphabets agree. -/
def together (m n : Nat) (s : List (List A)) (t : List (List B)) :
    List (Sum (Nat × List A) (Nat × List B)) :=
  (descendants m s).map Sum.inl ++ (descendants n t).map Sum.inr

variable {m n : Nat} {s : List (List A)} {t : List (List B)}

private theorem indices (m : Nat) : (List.range m).Nodup := by
  induction m with
  | zero => exact List.nodup_nil
  | succ m ih =>
    rw [List.range_succ,List.nodup_append]
    refine ⟨ih,List.nodup_cons.mpr ⟨List.not_mem_nil,List.nodup_nil⟩,?_⟩
    intro i hi j hj
    rw [List.mem_singleton] at hj
    rw [hj]
    exact Nat.ne_of_lt (List.mem_range.mp hi)

theorem descendants_nodup (m : Nat) (hs : ∀ u ∈ s, u.Nodup) :
    (descendants m s).Nodup :=
  branch_nodup Prod.mk.inj (indices m) (paths_nodup hs)

theorem indexed_nodup (m n k : Nat) :
    (descendants m (List.replicate n (List.range k))).Nodup := by
  apply descendants_nodup
  intro u hu
  rw [(List.mem_replicate.mp hu).2]
  exact indices k

theorem together_nodup (m n : Nat) (hs : ∀ u ∈ s, u.Nodup) (ht : ∀ u ∈ t, u.Nodup) :
    (together m n s t).Nodup := by
  have a := descendants_nodup m hs
  have b := descendants_nodup n ht
  rw [together,List.nodup_append]
  refine ⟨List.pairwise_map.mpr (List.Pairwise.imp (fun h eq => h (Sum.inl.inj eq)) a),
    List.pairwise_map.mpr (List.Pairwise.imp (fun h eq => h (Sum.inr.inj eq)) b),?_⟩
  intro x hx y hy
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp hx
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp hy
  intro eq
  cases eq

theorem together_census (m n : Nat) (s : List (List A)) (t : List (List B)) :
    (together m n s t).filterMap Sum.getLeft? = descendants m s ∧
    (together m n s t).filterMap Sum.getRight? = descendants n t := by
  simp [together,List.filterMap_map,Function.comp_def,Sum.getLeft?,Sum.getRight?]

theorem together_length (m n : Nat) (s : List (List A)) (t : List (List B)) :
    (together m n s t).length = size m s + size n t := by
  rw [together,List.length_append,List.length_map,List.length_map]
  rfl

private theorem cancel {a b c : Nat} (h : a * b < a * c) : b < c :=
  Nat.lt_of_not_ge fun le => Nat.not_le_of_gt h (Nat.mul_le_mul_left a le)

/-- Compare the first type's final and initial shares by strict cross
multiplication. Missing founders or joint extinction never count as gains.
For simultaneous censuses the schedules have equal length. -/
theorem share_increases (m n : Nat) (s : List (List A)) (t : List (List B)) :
    m * (together m n s t).length < size m s * (m+n) ↔
      0 < m ∧ 0 < n ∧ gain t < gain s := by
  rw [together_length,Nat.mul_add,Nat.mul_add,Nat.mul_comm (size m s) m,
    Nat.add_lt_add_iff_left,size_eq,size_eq,Nat.mul_right_comm m (gain s) n,← Nat.mul_assoc]
  rcases Nat.eq_zero_or_pos m with rfl|hm
  · simp
  rcases Nat.eq_zero_or_pos n with rfl|hn
  · simp
  exact ⟨fun h => ⟨hm,hn,cancel h⟩,fun h => Nat.mul_lt_mul_of_pos_left h.2.2 (Nat.mul_pos hm hn)⟩

/-- Compare two censuses along the same histories. The advantage on
the new segment only matters when both types survived to its start. -/
theorem share_append (m n : Nat) (s u : List (List A)) (t v : List (List B)) :
    size m s * (together m n (s ++ u) (t ++ v)).length <
      size m (s ++ u) * (together m n s t).length ↔
    0 < size m s ∧ 0 < size n t ∧ gain v < gain u := by
  have step := share_increases (size m s) (size n t) u v
  rw [together_length,together_length,size_append,size_append]
  rw [together_length,size_eq (size m s) u,size_eq (size n t) v] at step
  exact step

/-- A strict integer gap pays for an extra copy of the smaller
power at each step. This estimate also covers a zero base. -/
private theorem power_bound {a b : Nat} (h : a < b) (n : Nat) :
    n * a ^ n < b ^ (n+1) := by
  induction n with
  | zero =>
    rw [Nat.zero_mul]
    exact Nat.pow_pos (Nat.zero_lt_of_lt h)
  | succ n ih =>
    calc
      (n+1) * a ^ (n+1) = n * a ^ n * a + a ^ (n+1) := by
        rw [Nat.succ_mul,Nat.mul_assoc,Nat.pow_succ a]
      _ < b ^ (n+1) * a + b ^ (n+1) :=
        Nat.add_lt_add_of_le_of_lt (Nat.mul_le_mul_right _ (Nat.le_of_lt ih))
          (Nat.pow_lt_pow_left h (Nat.succ_ne_zero _))
      _ ≤ b ^ (n+1+1) := by
        rw [← Nat.mul_succ,Nat.pow_succ b (n+1)]
        exact Nat.mul_le_mul_left _ h

theorem outgrows_at {a b : Nat} (h : a < b) (k n : Nat) (late : k * b ≤ n) :
    k * a ^ n < b ^ n := by
  apply cancel (a := b)
  rw [← Nat.mul_assoc,Nat.mul_comm b k,← Nat.pow_succ']
  exact Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ late) (power_bound h n)

theorem outgrows {a b : Nat} (h : a < b) (k : Nat) :
    ∃ t : Nat, ∀ n ≥ t, k * a ^ n < b ^ n :=
  ⟨k*b,outgrows_at h k⟩

/-- Entire periods followed by their actual initial segment. An empty
period means no generations are executed, so founders remain unchanged. -/
def through (s : List (List A)) (i : Nat) :=
  (List.replicate (i / s.length) s).flatten ++ s.take (i % s.length)

theorem through_length (hs : 0 < s.length) (i : Nat) :
    (through s i).length = i := by
  have blocks (r : Nat) : (List.replicate r s).flatten.length = s.length * r := by
    induction r with
    | zero => rfl
    | succ r ih =>
      rw [List.replicate_succ,List.flatten_cons,List.length_append,ih,Nat.add_comm,Nat.mul_succ]
  rw [through,List.length_append,blocks,
    List.length_take_of_le (Nat.le_of_lt (Nat.mod_lt i hs)),Nat.div_add_mod]

theorem through_distinct (hs : ∀ u ∈ s, u.Nodup) (i : Nat) :
    ∀ u ∈ through s i, u.Nodup := by
  intro u h
  apply hs
  rcases List.mem_append.mp h with full|part
  · obtain ⟨v,hv,mem⟩ := List.mem_flatten.mp full
    exact (List.mem_replicate.mp hv).2 ▸ mem
  exact List.mem_of_mem_take part

theorem size_through (m : Nat) (s : List (List A)) (i : Nat) :
    size m (through s i) = m * gain (s.take (i % s.length)) * gain s ^ (i / s.length) := by
  have blocks (r : Nat) : gain (List.replicate r s).flatten = gain s ^ r := by
    induction r with
    | zero => rfl
    | succ r ih => rw [List.replicate_succ,List.flatten_cons,gain_append,ih,Nat.pow_succ']
  rw [through,size_append,size_eq,blocks,Nat.mul_right_comm]

theorem size_cycles (m r : Nat) (s : List (List A)) :
    size m (through s (r*s.length)) = m * gain s ^ r := by
  rw [size_through,Nat.mul_mod_left,List.take_zero,gain_nil,Nat.mul_one]
  rcases Nat.eq_zero_or_pos s.length with z|p
  · rw [List.length_eq_zero_iff.mp z,gain_nil,Nat.one_pow,Nat.one_pow]
  rw [Nat.mul_div_left r p]

private theorem gain_take (hs : 0 < gain s) (k : Nat) :
    0 < gain (s.take k) ∧ gain (s.take k) ≤ gain s := by
  have eq := gain_append (s.take k) (s.drop k)
  rw [List.take_append_drop] at eq
  rw [eq] at hs ⊢
  exact ⟨Nat.pos_of_mul_pos_right hs,Nat.le_mul_of_pos_right _ (Nat.pos_of_mul_pos_left hs)⟩

/-- The second type's share eventually falls below every 1/(q+1).
Strict comparison with the census rules out a zero denominator. -/
def Vanishes (m n : Nat) (s : List (List A)) (t : List (List B)) :=
  ∀ q : Nat, ∃ k, ∀ i ≥ k,
    (q+1) * size n (through t i) < (together m n (through s i) (through t i)).length

/-- One extra period handles a zero factor in the second type. Otherwise
any partial period can multiply its size by at most one full period's
gain, while the first type cannot shrink within the period. -/
theorem vanish_bound (hm : 0 < m) (sync : s.length = t.length) (h : gain t < gain s)
    (q i : Nat) (late : (q * n * gain t * gain s + 1) * s.length ≤ i) :
    q * size n (through t i) < size m (through s i) := by
  have live : 0 < s.length := by
    rcases Nat.eq_zero_or_pos s.length with z|p
    · rw [List.length_eq_zero_iff.mp z,List.length_eq_zero_iff.mp (sync.symm.trans z)] at h
      exact False.elim (Nat.lt_irrefl 1 h)
    exact p
  have periods := (Nat.le_div_iff_mul_le live).mpr late
  have upper : q * size n (through t i) ≤ (q*n*gain t) * gain t ^ (i/s.length) := by
    rw [size_through,← sync,← Nat.mul_assoc,← Nat.mul_assoc]
    rcases Nat.eq_zero_or_pos (gain t) with z|p
    · rw [z,Nat.zero_pow (Nat.zero_lt_of_lt periods),Nat.mul_zero,Nat.mul_zero]
      exact Nat.le_refl _
    exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (gain_take p _).2)
  have lower : gain s ^ (i/s.length) ≤ size m (through s i) := by
    rw [size_through]
    exact Nat.le_mul_of_pos_left _ (Nat.mul_pos hm (gain_take (Nat.zero_lt_of_lt h) _).1)
  exact Nat.lt_of_le_of_lt upper
    (Nat.lt_of_lt_of_le (outgrows_at h _ _ (Nat.le_of_lt periods)) lower)

/-- With both founder populations present, a strict product advantage
is necessary and sufficient, even if a stage prevents all births. -/
theorem vanishes_iff (hm : 0 < m) (hn : 0 < n) (sync : s.length = t.length) :
    Vanishes m n s t ↔ gain t < gain s := by
  constructor
  · intro small
    obtain ⟨k,bound⟩ := small m
    have ends : ∃ i ≥ k, s.take (i % s.length) = [] ∧ t.take (i % t.length) = [] := by
      rcases Nat.eq_zero_or_pos s.length with z|p
      · rw [List.length_eq_zero_iff.mp z,List.length_eq_zero_iff.mp (sync.symm.trans z)]
        exact ⟨k,Nat.le_refl _,List.take_nil,List.take_nil⟩
      refine ⟨k*s.length,Nat.le_mul_of_pos_right k p,?_,?_⟩
      · rw [Nat.mul_mod_left,List.take_zero]
      rw [sync,Nat.mul_mod_left,List.take_zero]
    obtain ⟨i,late,hs,ht⟩ := ends
    have atEnd := bound i late
    rw [together_length,Nat.succ_mul,Nat.add_lt_add_iff_right,size_through,size_through,
      hs,ht,sync,gain_nil,gain_nil,Nat.mul_one,Nat.mul_one] at atEnd
    exact Nat.lt_of_not_ge fun le => Nat.not_le_of_gt (cancel atEnd)
      (Nat.le_trans (Nat.pow_le_pow_left le _) (Nat.le_mul_of_pos_left _ hn))
  intro h q
  refine ⟨(q * n * gain t * gain s + 1) * s.length,fun i late => ?_⟩
  rw [together_length,Nat.succ_mul,Nat.add_lt_add_iff_right]
  exact vanish_bound hm sync h q i late

#print axioms branch_length
#print axioms branch_nodup
#print axioms mem_paths
#print axioms gain_nil
#print axioms gain_cons
#print axioms gain_append
#print axioms paths_length
#print axioms paths_nodup
#print axioms mem_descendants
#print axioms size_eq
#print axioms size_append
#print axioms size_replicate
#print axioms extinct
#print axioms indices
#print axioms descendants_nodup
#print axioms indexed_nodup
#print axioms together_nodup
#print axioms together_census
#print axioms together_length
#print axioms cancel
#print axioms share_increases
#print axioms share_append
#print axioms power_bound
#print axioms outgrows_at
#print axioms outgrows
#print axioms through_length
#print axioms through_distinct
#print axioms size_through
#print axioms size_cycles
#print axioms gain_take
#print axioms vanish_bound
#print axioms vanishes_iff
end OperationalNetwork.Inquiry.Lineage

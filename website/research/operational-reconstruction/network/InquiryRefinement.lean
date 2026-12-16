import SevenGap
set_option autoImplicit false

/-! Count distinctions by alternatives with pairwise different answers.
The same alternatives can be followed across changes in the answer code.
Neither the world nor the repertoire has to be finite for forward growth. -/
namespace OperationalNetwork.Inquiry.Refinement
variable {W R : Type} {f g : W → R} {s : Nat → W → R}

def Retains (f g : W → R) := ∀ x y, g x = g y → f x = f y

def Splits (f g : W → R) := ∃ x y, f x = f y ∧ g x ≠ g y

def AtLeast (f : W → R) (k : Nat) :=
  ∃ l : List W, l.length = k ∧ (l.map f).Nodup

def FiniteAnswers (f : W → R) := ∃ a : List R, ∀ x, f x ∈ a

def Preserves (s : Nat → W → R) := ∀ i, Retains (s i) (s (i+1))

def Expands (s : Nat → W → R) := ∀ i, ∃ j, i ≤ j ∧ Splits (s j) (s (j+1))

def Unbounded (s : Nat → W → R) := ∀ k, ∃ i, AtLeast (s i) k

theorem Preserves.later (keep : Preserves s) {i j : Nat} (le : i ≤ j) :
    Retains (s i) (s j) := by
  induction le with
  | refl => exact fun _ _ h => h
  | step _ ih => exact fun x y h => ih x y (keep _ x y h)

theorem Retains.transport (keep : Retains f g) {l : List W} (old : (l.map f).Nodup) :
    (l.map g).Nodup := by
  rw [List.Nodup,List.pairwise_map] at old ⊢
  exact old.imp fun neq eq => neq (keep _ _ eq)

/-- A catalogue may contain repeats and even answers that never occur. -/
theorem bound {a : List R} (full : ∀ x, f x ∈ a) :
    ¬ AtLeast f (a.length+1) := by
  rintro ⟨l,num,nd⟩
  have sub : l.map f ⊆ a := by
    intro y hy
    obtain ⟨x,_,rfl⟩ := List.mem_map.mp hy
    exact full x
  have le := ChangeSpectrum.Gap.subsetLength nd sub
  rw [List.length_map,num] at le
  exact Nat.not_succ_le_self _ le

private theorem unique {l : List W} (nd : (l.map f).Nodup) {x y : W}
    (hx : x ∈ l) (hy : y ∈ l) (eq : f x = f y) : x = y := by
  induction l with
  | nil => cases hx
  | cons a l ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    rcases List.mem_cons.mp hx with rfl|tx <;> rcases List.mem_cons.mp hy with rfl|ty
    · rfl
    · exact False.elim (miss (List.mem_map.mpr ⟨_,ty,eq.symm⟩))
    · exact False.elim (miss (List.mem_map.mpr ⟨_,tx,eq⟩))
    · exact ih tail tx ty

variable [DecidableEq R]

/-- At most one side of a newly split pair can have its new answer
represented already. Keep every old representative and add the other side. -/
theorem extend (keep : Retains f g) (split : Splits f g) {l : List W}
    (old : (l.map f).Nodup) : ∃ x, ((x :: l).map g).Nodup := by
  obtain ⟨x,y,same,diff⟩ := split
  have nd := keep.transport old
  by_cases hit : g x ∈ l.map g
  · refine ⟨y,List.nodup_cons.mpr ⟨?_,nd⟩⟩
    intro hit'
    obtain ⟨u,hu,ux⟩ := List.mem_map.mp hit
    obtain ⟨v,hv,vy⟩ := List.mem_map.mp hit'
    have eq := unique old hu hv ((keep _ _ ux).trans (same.trans (keep _ _ vy).symm))
    exact diff (ux.symm.trans ((congrArg g eq).trans vy))
  exact ⟨x,List.nodup_cons.mpr ⟨hit,nd⟩⟩

/-- After any start and for every finite target, one fixed list of
alternatives eventually stays distinguishable at every later stage. -/
theorem persistent (keep : Preserves s) (grow : Expands s) (i k : Nat) :
    ∃ j, i ≤ j ∧ ∃ l : List W, l.length = k ∧ ∀ t, j ≤ t → (l.map (s t)).Nodup := by
  induction k with
  | zero => exact ⟨i,Nat.le_refl _,[],rfl,fun _ _ => .nil⟩
  | succ k ih =>
    obtain ⟨j,ij,l,num,sep⟩ := ih
    obtain ⟨m,jm,split⟩ := grow j
    obtain ⟨x,nd⟩ := extend (keep m) split (sep m jm)
    exact ⟨m+1,Nat.le.step (Nat.le_trans ij jm),x::l,congrArg Nat.succ num,
      fun _ mt => (keep.later mt).transport nd⟩

theorem unbounded (keep : Preserves s) (grow : Expands s) : Unbounded s := by
  intro k
  obtain ⟨j,_,l,num,sep⟩ := persistent keep grow 0 k
  exact ⟨j,l,num,sep j (Nat.le_refl _)⟩

/-- Search only the finitely many representatives. A failed comparison
supplies an actual pair, even if equality on W is unavailable. -/
private theorem compare {l : List W} (sep : (l.map g).Nodup) :
    (l.map f).Nodup ∨ Splits f g := by
  induction l with
  | nil => exact .inl .nil
  | cons x l ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp sep
    by_cases hit : f x ∈ l.map f
    · obtain ⟨y,hy,eq⟩ := List.mem_map.mp hit
      exact .inr ⟨x,y,eq.symm,fun e => miss (List.mem_map.mpr ⟨y,hy,e.symm⟩)⟩
    exact (ih tail).imp_left fun nd => List.nodup_cons.mpr ⟨hit,nd⟩

/-- Walk back from a separating stage to a transition where the chosen
list becomes separated. Only comparisons on this finite list are needed. -/
private theorem crossing {l : List W} {i j : Nat} (le : i ≤ j)
    (old : ¬ (l.map (s i)).Nodup) (now : (l.map (s j)).Nodup) :
    ∃ t, i ≤ t ∧ Splits (s t) (s (t+1)) := by
  induction le with
  | refl => exact False.elim (old now)
  | @step t it ih =>
    rcases compare (f := s t) now with nd|split
    · exact ih nd
    exact ⟨t,it,split⟩

theorem expands_iff_unbounded (keep : Preserves s) (finite : ∀ i, FiniteAnswers (s i)) :
    Expands s ↔ Unbounded s := by
  refine ⟨unbounded keep,?_⟩
  intro many i
  obtain ⟨a,full⟩ := finite i
  obtain ⟨j,l,num,nd⟩ := many (a.length+1)
  have old : ¬ (l.map (s i)).Nodup := fun h => bound full ⟨l,num,h⟩
  rcases Nat.le_total i j with le|le
  · exact crossing le old nd
  exact False.elim (old ((keep.later le).transport nd))

theorem no_finite_world (world : List W) (full : ∀ x, x ∈ world) (keep : Preserves s) :
    ¬ Expands s := by
  intro grow
  obtain ⟨i,many⟩ := unbounded keep grow (world.length+1)
  apply bound (f := s i) (a := world.map (s i)) (fun x => List.mem_map_of_mem (full x))
  rwa [List.length_map]

theorem no_finite_answers (answers : List R) (full : ∀ r, r ∈ answers) (keep : Preserves s) :
    ¬ Expands s := by
  intro grow
  obtain ⟨i,many⟩ := unbounded keep grow (answers.length+1)
  exact bound (fun x => full (s i x)) many

theorem rangeOnce (k : Nat) : (List.range k).Nodup := by
  apply List.pairwise_iff_getElem.mpr
  intro i j hi hj lt
  rw [List.getElem_range,List.getElem_range]
  exact Nat.ne_of_lt lt

/-- A moving window distinguishes k adjacent steps and collapses both tails. -/
def window (i k x : Nat) := min (x-i) k

theorem window_size (i k : Nat) :
    AtLeast (window i k) (k+1) ∧ ¬ AtLeast (window i k) (k+2) := by
  constructor
  · refine ⟨(List.range (k+1)).map (i+·),by simp,?_⟩
    have eq : ((List.range (k+1)).map (i+·)).map (window i k) =
        (List.range (k+1)).map id := by
      rw [List.map_map]
      apply List.map_congr_left
      intro x hx
      have le := Nat.lt_succ_iff.mp (List.mem_range.mp hx)
      simp [window,Nat.min_eq_left le]
    rw [eq,List.map_id]
    exact rangeOnce _
  have full (x : Nat) : window i k x ∈ List.range (k+1) :=
    List.mem_range.mpr (Nat.lt_succ_of_le (Nat.min_le_right _ _))
  simpa only [List.length_range] using bound full

/-- For any equal or larger count, provided the old count is at least two,
the right edge can split a pair while the left edge forgets another. -/
theorem count_can_forget (i k n : Nat) (pos : 0 < k) (more : k ≤ n) :
    Splits (window i k) (window (i+1) n) ∧ ¬ Retains (window i k) (window (i+1) n) := by
  constructor
  · refine ⟨i+k,i+k+1,?_,?_⟩ <;> unfold window <;> omega
  intro keep
  have eq := keep i (i+1) (by unfold window; omega)
  unfold window at eq
  omega

def jump (i x : Nat) := if i = 0 then 0 else x

/-- A finite starting catalogue alone allows a single jump to complete
discrimination, after which no further split occurs. -/
theorem finite_start_insufficient :
    FiniteAnswers (jump 0) ∧ Preserves jump ∧ Unbounded jump ∧ ¬ Expands jump := by
  refine ⟨⟨[0],fun _ => List.mem_cons_self⟩,?_,?_,?_⟩
  · intro i x y eq
    exact congrArg (jump i) (show x = y from eq)
  · intro k
    refine ⟨1,List.range k,List.length_range,?_⟩
    change ((List.range k).map id).Nodup
    rw [List.map_id]
    exact rangeOnce _
  intro grow
  obtain ⟨j,le,x,y,same,diff⟩ := grow 1
  exact diff (by simpa [jump,Nat.ne_of_gt le] using same)

#print axioms persistent
#print axioms expands_iff_unbounded
#print axioms no_finite_world
#print axioms count_can_forget
#print axioms finite_start_insufficient
end OperationalNetwork.Inquiry.Refinement

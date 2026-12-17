import Std
set_option autoImplicit false

/-! Branching on the full Boolean cube. A copy is tested on two inputs
with all other bits fixed. The outputs are distinct physical positions.
The gate conserves Hamming weight at every input. -/
namespace OperationalNetwork.Inquiry.Branching
abbrev State (n : Nat) := Fin n → Bool
variable {n : Nat} {F G : State n → State n} {x y : State n} {i : Fin n}

def support (x : State n) := (List.finRange n).filter x
def weight (x : State n) := (support x).length
def unit (i : Fin n) : State n := fun j => decide (j = i)

def Conserves (F : State n → State n) := ∀ x, weight (F x) = weight x

def Permutes {A : Type} (p : A → A) :=
  (∀ i j, p i = p j → i = j) ∧ ∀ j, ∃ i, p i = j

abbrev Reversible (F : State n → State n) := Permutes F

def Wires (F : State n → State n) :=
  ∃ p : Fin n → Fin n, Permutes p ∧ ∀ x i, F x (p i) = x i

def Rise (x y : State n) (i : Fin n) := x i = false ∧ y i = true

def Edge (x y : State n) (i : Fin n) :=
  Rise x y i ∧ ∀ j, j ≠ i → x j = y j

def Branches (F : State n → State n) :=
  ∃ x y i a b c, Edge x y i ∧ a ≠ b ∧ a ≠ c ∧ b ≠ c ∧
    Rise (F x) (F y) a ∧ Rise (F x) (F y) b ∧ Rise (F y) (F x) c

private theorem mem : i ∈ support x ↔ x i = true := by
  simp [support,List.mem_finRange]

private theorem once (x : State n) : (support x).Nodup :=
  List.Pairwise.filter x (List.nodup_finRange n)

private theorem unit_weight (i : Fin n) : weight (unit i) = 1 := by
  have hit : i ∈ support (unit i) := mem.mpr (by simp [unit])
  have nd := once (unit i)
  have all (j : Fin n) (h : j ∈ support (unit i)) : j = i := of_decide_eq_true (mem.mp h)
  unfold weight
  generalize support (unit i) = l at hit nd all ⊢
  cases l with
  | nil => cases hit
  | cons a l =>
    cases l with
    | nil => rfl
    | cons b l =>
      have eq := (all a List.mem_cons_self).trans
        (all b (List.mem_cons_of_mem _ List.mem_cons_self)).symm
      exact False.elim ((List.nodup_cons.mp nd).1 (List.mem_cons.mpr (.inl eq)))

private theorem singleton (one : weight x = 1) : ∃ i, x = unit i := by
  unfold weight at one
  cases eq : support x with
  | nil => simp [eq] at one
  | cons i l =>
    rw [eq,List.length_cons] at one
    have nil := List.length_eq_zero_iff.mp (Nat.succ.inj one)
    refine ⟨i,funext fun j => Bool.eq_iff_iff.mpr ?_⟩
    simp [← mem,eq,nil,unit]

private theorem unique {j : Fin n} (eq : unit i = unit j) : i = j := by
  have hit := congrFun eq i
  simpa [unit] using hit

/-- Finite selection by recursion over the input positions. -/
private theorem collect {A : Type} {P : Fin n → A → Prop} (all : ∀ i, ∃ j, P i j) :
    ∃ p : Fin n → A, ∀ i, P i (p i) := by
  induction n with
  | zero => exact ⟨Fin.elim0,fun i => Fin.elim0 i⟩
  | succ n ih =>
    obtain ⟨j,h⟩ := all 0
    obtain ⟨p,hp⟩ := ih (P := fun i => P i.succ) (fun i => all i.succ)
    refine ⟨Fin.cases j p,?_⟩
    intro i
    cases i using Fin.cases with
    | zero => exact h
    | succ k => exact hp k

/-- The permutation is read from single occupied probes. Surjectivity on
the unit layer follows by taking a preimage and comparing weights. -/
theorem calibration (rev : Reversible F) (mass : Conserves F) :
    ∃ p : Fin n → Fin n, Permutes p ∧ ∀ i, F (unit i) = unit (p i) := by
  obtain ⟨p,hp⟩ := collect (P := fun i j => F (unit i) = unit j)
    (fun i => singleton ((mass _).trans (unit_weight i)))
  refine ⟨p,⟨?_,?_⟩,hp⟩
  · intro i j eq
    exact unique (rev.1 _ _ (by rw [hp,hp,eq]))
  intro j
  obtain ⟨x,hx⟩ := rev.2 (unit j)
  obtain ⟨i,rfl⟩ := singleton (x := x) (by rw [← mass x,hx,unit_weight])
  exact ⟨i,unique ((hp i).symm.trans hx)⟩

/-- Read outputs in the order determined by the single occupied probes. -/
theorem normalize (rev : Reversible F) (mass : Conserves F) :
    ∃ p : Fin n → Fin n, Permutes p ∧ ∀ i, (fun j => F (unit i) (p j)) = unit i := by
  obtain ⟨p,perm,probe⟩ := calibration rev mass
  refine ⟨p,perm,fun i => funext fun j => ?_⟩
  rw [probe]
  exact Bool.eq_iff_iff.mpr (by
    simp only [unit,decide_eq_true_iff]
    exact ⟨perm.1 j i,congrArg p⟩)

def gains (x y : State n) : State n := fun i => !x i && y i

private theorem gained : i ∈ support (gains x y) ↔ Rise x y i := by
  rw [mem]
  simp [gains,Rise]

/-- Counting the union of two supports in both orders. -/
theorem balance (x y : State n) :
    weight x + weight (gains x y) = weight y + weight (gains y x) := by
  unfold weight support
  induction List.finRange n with
  | nil => rfl
  | cons i l ih =>
    cases hx : x i <;> cases hy : y i <;>
      simp only [List.filter_cons,gains,hx,hy,Bool.not_false,Bool.not_true,
        Bool.false_and,Bool.true_and,Bool.false_eq_true,ite_false,ite_true,List.length_cons] <;>
      omega

private theorem empty {l : List (Fin n)} (miss : ∀ j, j ∉ l) : l = [] := by
  cases l with
  | nil => rfl
  | cons j _ => exact False.elim (miss j List.mem_cons_self)

theorem Edge.step (e : Edge x y i) : weight y = weight x + 1 := by
  have add : gains x y = unit i := by
    funext j
    by_cases eq : j = i
    · simp [eq,gains,e.1.1,e.1.2,unit]
    simp [gains,e.2 j eq,unit,eq]
  have none : support (gains y x) = [] := by
    apply empty
    intro j hj
    obtain ⟨off,on⟩ := gained.mp hj
    by_cases eq : j = i
    · simp [eq,e.1.2] at off
    simp [e.2 j eq,off] at on
  have bal := balance x y
  rw [add,unit_weight,show weight (gains y x) = 0 by rw [weight,none]; rfl] at bal
  exact bal.symm

private theorem two {z : State n} (many : 2 ≤ weight z) :
    ∃ a b, a ≠ b ∧ a ∈ support z ∧ b ∈ support z := by
  have nd := once z
  unfold weight at many
  generalize support z = l at many nd ⊢
  cases l with
  | nil => simp at many
  | cons a l =>
    cases l with
    | nil => simp at many
    | cons b l =>
      exact ⟨a,b,fun eq => (List.nodup_cons.mp nd).1 (List.mem_cons.mpr (.inl eq)),
        List.mem_cons_self,List.mem_cons_of_mem _ List.mem_cons_self⟩

/-- A falling output on an increasing input edge costs two rising outputs. -/
theorem fall_forces_branch (mass : Conserves F) (e : Edge x y i)
    {c : Fin n} (fall : Rise (F y) (F x) c) : Branches F := by
  have loss : 0 < weight (gains (F y) (F x)) :=
    List.length_pos_iff.mpr (List.ne_nil_of_mem (gained.mpr fall))
  have bal := balance (F x) (F y)
  rw [mass,mass,e.step] at bal
  obtain ⟨a,b,ne,ha,hb⟩ := two (z := gains (F x) (F y)) (by omega)
  have diff (j : Fin n) (rise : Rise (F x) (F y) j) : j ≠ c := by
    rintro rfl
    exact Bool.false_ne_true (rise.1.symm.trans fall.2)
  exact ⟨x,y,i,a,b,c,e,ne,diff a (gained.mp ha),diff b (gained.mp hb),
    gained.mp ha,gained.mp hb,fall⟩

/-- Follow an occupied probe from its unit input to any input containing
it, adjoining one bit at a time. A lost probe gives an actual edge. -/
private theorem follow (mass : Conserves F) {p : Fin n → Fin n}
    (probe : ∀ j, F (unit j) = unit (p j)) {x : State n} (on : x i = true) :
    F x (p i) = true ∨ Branches F := by
  by_cases extra : ∃ j, j ≠ i ∧ x j = true
  · obtain ⟨j,ne,yes⟩ := extra
    let z : State n := fun k => if k = j then false else x k
    have e : Edge z x j := ⟨⟨by simp [z],yes⟩,fun k h => by simp [z,h]⟩
    have lt : weight z < weight x := by rw [e.step]; exact Nat.lt_succ_self _
    have atI : z i = true := by simp [z,Ne.symm ne,on]
    rcases follow mass probe atI with lit|done
    · cases hx : F x (p i) with
      | true => exact .inl rfl
      | false => exact .inr (fall_forces_branch mass e (c := p i) ⟨hx,lit⟩)
    exact .inr done
  have eq : x = unit i := by
    funext j
    by_cases same : j = i
    · simp [unit,same,on]
    have off := Bool.eq_false_iff.mpr (fun h => extra ⟨j,same,h⟩)
    simp [unit,same,off]
  exact .inl (by rw [eq,probe]; simp [unit])
termination_by weight x
decreasing_by exact lt

/-- Disjoint occupied positions exhaust any containing list of the same
length. Remove one matched occurrence at each step. -/
private theorem exhaust {s t : List (Fin n)} (nd : s.Nodup)
    (sub : s ⊆ t) (size : s.length = t.length) : t ⊆ s := by
  induction s generalizing t with
  | nil =>
    have eq := List.length_eq_zero_iff.mp size.symm
    rw [eq]
    exact List.nil_subset _
  | cons a s ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    have rest : s ⊆ l ++ r := by
      intro b hb
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem a hb)) with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with rfl|h
      · exact False.elim (miss hb)
      exact .inr h
    have len : s.length = (l ++ r).length := by
      simp only [List.length_append,List.length_cons] at size ⊢
      omega
    intro b hb
    apply List.mem_cons.mpr
    rcases List.mem_append.mp hb with h|h
    · exact .inr (ih tail rest len (List.mem_append.mpr (.inl h)))
    rcases List.mem_cons.mp h with h|h
    · exact .inl h
    exact .inr (ih tail rest len (List.mem_append.mpr (.inr h)))

private theorem point (mass : Conserves F) {p : Fin n → Fin n} (perm : Permutes p)
    (probe : ∀ j, F (unit j) = unit (p j)) (x : State n) :
    (∀ i, F x (p i) = x i) ∨ Branches F := by
  by_cases bad : ∃ i, x i = true ∧ F x (p i) = false
  · obtain ⟨i,on,off⟩ := bad
    rcases follow mass probe on with lit|done
    · exact False.elim (Bool.false_ne_true (off.symm.trans lit))
    exact .inr done
  have kept (i : Fin n) (on : x i = true) : F x (p i) = true := by
    cases eq : F x (p i) with
    | true => rfl
    | false => exact False.elim (bad ⟨i,on,eq⟩)
  have sub : (support x).map p ⊆ support (F x) := by
    intro j hj
    obtain ⟨i,hi,rfl⟩ := List.mem_map.mp hj
    exact mem.mpr (kept i (mem.mp hi))
  have nd : ((support x).map p).Nodup := by
    rw [List.Nodup,List.pairwise_map]
    exact List.Pairwise.imp (fun h eq => h (perm.1 _ _ eq)) (once x)
  have back := exhaust nd sub ((List.length_map p).trans (mass x).symm)
  refine .inl fun i => Bool.eq_iff_iff.mpr ⟨?_,kept i⟩
  intro h
  obtain ⟨j,hj,eq⟩ := List.mem_map.mp (back (mem.mpr h))
  exact perm.1 _ _ eq ▸ mem.mp hj

/-- Exhaust the Boolean cube by its two faces, including dimension zero. -/
private theorem sweep {P : State n → Prop} {Q : Prop} (test : ∀ x, P x ∨ Q) :
    (∀ x, P x) ∨ Q := by
  induction n with
  | zero =>
    rcases test (fun _ => false) with h|q
    · left
      intro x
      have eq : x = fun _ => false := funext fun i => Fin.elim0 i
      exact eq.symm ▸ h
    exact .inr q
  | succ n ih =>
    have face (b : Bool) : (∀ x : State n, P (Fin.cases b x)) ∨ Q :=
      ih (P := fun x => P (Fin.cases b x)) fun x => test _
    rcases face false with lo|q
    · rcases face true with hi|q
      · left
        intro x
        have eq : x = Fin.cases (x 0) (fun i => x i.succ) := by
          funext i
          cases i using Fin.cases <;> rfl
        rw [eq]
        cases x 0
        · exact lo _
        exact hi _
      exact .inr q
    exact .inr q

theorem normalized (mass : Conserves F) (fixed : ∀ i, F (unit i) = unit i) :
    F = id ∨ Branches F := by
  have perm : Permutes (id : Fin n → Fin n) := ⟨fun _ _ e => e,fun i => ⟨i,rfl⟩⟩
  exact (sweep (point mass perm fixed)).imp_left fun h => funext fun x => funext (h x)

theorem classify (rev : Reversible F) (mass : Conserves F) : Wires F ∨ Branches F := by
  obtain ⟨p,perm,probe⟩ := calibration rev mass
  exact (sweep (point mass perm probe)).imp_left fun h => ⟨p,perm,h⟩

/-- A weaker test asks only for the two direct copies. -/
def Copies (F : State n → State n) :=
  ∃ x y i a b, Edge x y i ∧ a ≠ b ∧ Rise (F x) (F y) a ∧ Rise (F x) (F y) b

theorem Branches.copies (h : Branches F) : Copies F := by
  obtain ⟨x,y,i,a,b,_,edge,ne,_,_,ha,hb,_⟩ := h
  exact ⟨x,y,i,a,b,edge,ne,ha,hb⟩

theorem Wires.no_copy (w : Wires F) : ¬ Copies F := by
  obtain ⟨p,perm,link⟩ := w
  rintro ⟨x,y,i,a,b,edge,ne,ha,hb⟩
  have only (j : Fin n) (rise : Rise (F x) (F y) j) : j = p i := by
    obtain ⟨k,rfl⟩ := perm.2 j
    by_cases eq : k = i
    · exact congrArg p eq
    have same := (link x k).trans ((edge.2 k eq).trans (link y k).symm)
    exact False.elim (Bool.false_ne_true (rise.1.symm.trans (same.trans rise.2)))
  exact ne ((only a ha).trans (only b hb).symm)

theorem Wires.no_branch (w : Wires F) : ¬ Branches F := fun h => w.no_copy h.copies

theorem branching_iff (rev : Reversible F) (mass : Conserves F) :
    Branches F ↔ ¬ Wires F :=
  ⟨fun h w => w.no_branch h,fun h => (classify rev mass).resolve_left h⟩

theorem copies_iff (rev : Reversible F) (mass : Conserves F) :
    Copies F ↔ ¬ Wires F :=
  ⟨fun h w => w.no_copy h,fun h => ((branching_iff rev mass).mpr h).copies⟩

theorem wiring_iff (rev : Reversible F) (mass : Conserves F) :
    Wires F ↔ ¬ Branches F :=
  ⟨Wires.no_branch,fun h => (classify rev mass).resolve_right h⟩

theorem Wires.comp (g : Wires G) (f : Wires F) : Wires (G ∘ F) := by
  obtain ⟨p,hp,a⟩ := f
  obtain ⟨q,hq,b⟩ := g
  refine ⟨q ∘ p,⟨fun i j eq => hp.1 i j (hq.1 _ _ eq),?_⟩,?_⟩
  · intro j
    obtain ⟨k,rfl⟩ := hq.2 j
    obtain ⟨i,rfl⟩ := hp.2 k
    exact ⟨i,rfl⟩
  exact fun x i => (b (F x) (p i)).trans (a x i)

def run : List (State n → State n) → State n → State n
  | [] => id
  | f :: rest => run rest ∘ f

theorem run_wires {fs : List (State n → State n)} (all : ∀ f ∈ fs, Wires f) :
    Wires (run fs) := by
  induction fs with
  | nil => exact ⟨id,⟨fun _ _ eq => eq,fun i => ⟨i,rfl⟩⟩,fun _ _ => rfl⟩
  | cons f rest ih =>
    have tail := ih (fun g hg => all g (List.mem_cons_of_mem _ hg))
    exact tail.comp (all f List.mem_cons_self)

theorem no_copy_circuit {fs : List (State n → State n)} (all : ∀ f ∈ fs, Wires f) :
    ¬ Copies (run fs) := (run_wires all).no_copy

#print axioms calibration
#print axioms normalize
#print axioms fall_forces_branch
#print axioms normalized
#print axioms classify
#print axioms branching_iff
#print axioms copies_iff
#print axioms wiring_iff
#print axioms no_copy_circuit
end OperationalNetwork.Inquiry.Branching

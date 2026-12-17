import InquiryBranching
set_option autoImplicit false

/-! Permutation symmetry on the full Boolean cube. No prior inverse or
choice of distinguished positions is part of the classification. -/
namespace OperationalNetwork.Inquiry.Branching
variable {n : Nat} {F : State n → State n} {x y : State n}

def Isotropic (F : State n → State n) :=
  ∀ p : Fin n → Fin n, Permutes p → ∀ x, F (x ∘ p) = F x ∘ p

def invert (x : State n) : State n := fun i => !x i

def middle (x : State n) : State n := if 2 * weight x = n then invert x else x

private theorem twice {A : Type} {f : A → A} (h : ∀ x, f (f x) = x) : Permutes f :=
  ⟨fun i j eq => (h i).symm.trans ((congrArg f eq).trans (h j)),fun i => ⟨f i,h i⟩⟩

/-- A list containing all the required distinct entries and no spare
slots is just a reordering. Remove one matched occurrence at each step. -/
private theorem reorder {s t : List (Fin n)} (nd : s.Nodup) (sub : s ⊆ t)
    (size : s.length = t.length) : s.Perm t := by
  induction s generalizing t with
  | nil =>
    rw [List.length_eq_zero_iff.mp size.symm]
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
    exact (List.Perm.cons a (ih tail rest len)).trans List.perm_middle.symm

theorem weight_reindex {p : Fin n → Fin n} (perm : Permutes p) (x : State n) :
    weight (x ∘ p) = weight x := by
  have nd : ((List.finRange n).map p).Nodup := by
    rw [List.Nodup,List.pairwise_map]
    exact List.Pairwise.imp (fun h eq => h (perm.1 _ _ eq)) (List.nodup_finRange n)
  have order := reorder (t := List.finRange n) nd
    (fun {_} _ => List.mem_finRange _) (List.length_map p)
  have eq := (order.filter x).length_eq
  rw [List.filter_map,List.length_map] at eq
  exact eq

theorem weight_invert (x : State n) : weight x + weight (invert x) = n := by
  suffices ∀ l : List (Fin n), (l.filter x).length + (l.filter (invert x)).length =
      l.length by
    exact (this _).trans (List.length_finRange (n := n))
  intro l
  induction l with
  | nil => rfl
  | cons a l ih =>
    cases h : x a <;> simp only [List.filter_cons,invert,h,Bool.not_false,Bool.not_true,
      Bool.false_eq_true,ite_false,ite_true,List.length_cons] <;> omega

theorem middle_conserves : Conserves (@middle n) := by
  intro x
  unfold middle
  split
  · have := weight_invert x
    omega
  rfl

theorem middle_isotropic : Isotropic (@middle n) := by
  intro p perm x
  unfold middle
  rw [weight_reindex perm]
  split <;> rfl

theorem middle_twice (x : State n) : middle (middle x) = x := by
  rw [middle,middle_conserves]
  by_cases eq : 2 * weight x = n
  · rw [ite_eq_left eq,middle,ite_eq_left eq]
    funext i
    simp [invert]
  rw [ite_eq_right eq,middle,ite_eq_right eq]

theorem middle_reversible : Reversible (@middle n) := twice middle_twice

private def exchange (a b i : Fin n) := if i = a then b else if i = b then a else i

private theorem exchanged (a b : Fin n) : Permutes (exchange a b) := by
  apply twice
  intro i
  by_cases same : a = b
  · subst b
    by_cases h : i = a <;> simp [exchange,h]
  by_cases ha : i = a
  · simp [ha,exchange,Ne.symm same]
  by_cases hb : i = b <;> simp [exchange,ha,hb,Ne.symm same]

/-- A transposition that leaves the input unchanged must leave the
output unchanged as well. -/
theorem Isotropic.same (iso : Isotropic F) {i j : Fin n} (eq : x i = x j) :
    F x i = F x j := by
  have fixed : x ∘ exchange i j = x := by
    funext k
    by_cases a : k = i
    · simp [exchange,a,eq]
    by_cases b : k = j
    · subst k
      simp [exchange,a,eq]
    simp [exchange,a,b]
  have h := iso _ (exchanged i j) x
  rw [fixed] at h
  simpa [exchange] using congrFun h i

private theorem mismatch {i : Fin n} : i ∈ support (gains x y) ↔ Rise x y i := by
  simp [support,List.mem_finRange,gains,Rise]

private theorem rises (positive : 0 < weight (gains x y)) : ∃ i, Rise x y i := by
  obtain ⟨i,l,hit⟩ := List.exists_cons_of_ne_nil (List.length_pos_iff.mp positive)
  exact ⟨i,mismatch.mp (by rw [hit]; exact List.mem_cons_self)⟩

/-- Equal weights give either equality or two opposing mismatches. -/
private theorem compareWeight (eq : weight x = weight y) :
    x = y ∨ ∃ i j, Rise x y i ∧ Rise y x j := by
  have bal := balance x y
  by_cases zero : weight (gains x y) = 0
  · have none : weight (gains y x) = 0 := by omega
    have miss {u v : State n} (z : weight (gains u v) = 0) (i : Fin n)
        (r : Rise u v i) : False := by
      have pos : 0 < weight (gains u v) := List.length_pos_of_mem (mismatch.mpr r)
      omega
    left
    funext i
    cases a : x i <;> cases b : y i
    · rfl
    · exact False.elim (miss zero i ⟨a,b⟩)
    · exact False.elim (miss none i ⟨b,a⟩)
    · rfl
  obtain ⟨i,hi⟩ := rises (x := x) (y := y) (by omega)
  obtain ⟨j,hj⟩ := rises (x := y) (y := x) (by omega)
  exact .inr ⟨i,j,hi,hj⟩

/-- Each exchange removes an opposing pair of mismatches, eventually
constructing a permutation between any two states of the same weight. -/
theorem same_layer {x y : State n} (eq : weight x = weight y) :
    ∃ p : Fin n → Fin n, Permutes p ∧ y = x ∘ p := by
  rcases compareWeight eq with h|⟨i,j,up,down⟩
  · exact ⟨id,⟨fun _ _ e => e,fun k => ⟨k,rfl⟩⟩,h.symm⟩
  let z := x ∘ exchange i j
  have drop : Edge (gains z y) (gains x y) i := by
    refine ⟨⟨?_,?_⟩,?_⟩
    · simp [gains,z,exchange,down.2]
    · simp [gains,up.1,up.2]
    intro k a
    by_cases b : k = j
    · simp [gains,b,down.1]
    simp [gains,z,exchange,a,b]
  have lt : weight (gains z y) < weight (gains x y) := by
    rw [drop.step]
    exact Nat.lt_succ_self _
  have move := exchanged i j
  obtain ⟨p,perm,done⟩ := same_layer (x := z) ((weight_reindex move x).trans eq)
  refine ⟨exchange i j ∘ p,⟨fun a b h => perm.1 _ _ (move.1 _ _ h),?_⟩,done⟩
  intro k
  obtain ⟨b,rfl⟩ := move.2 k
  obtain ⟨a,rfl⟩ := perm.2 b
  exact ⟨a,rfl⟩
termination_by weight (gains x y)
decreasing_by exact lt

/-- Any change forces both input classes to change in full. Conservation
then requires equally many occupied and vacant positions. -/
theorem Isotropic.pointwise (iso : Isotropic F) (mass : Conserves F) (x : State n) :
    F x = x ∨ (2 * weight x = n ∧ F x = invert x) := by
  rcases compareWeight (mass x).symm with eq|⟨i,j,up,down⟩
  · exact .inl eq.symm
  have flip : F x = invert x := by
    funext k
    cases h : x k with
    | false =>
      rw [iso.same (h.trans up.1.symm),up.2]
      simp [invert,h]
    | true =>
      rw [iso.same (h.trans down.2.symm),down.1]
      simp [invert,h]
  have total := weight_invert x
  rw [← flip,mass] at total
  exact .inr ⟨by omega,flip⟩

private theorem vacant : weight (fun _ : Fin n => false) = 0 := by
  unfold weight support
  induction List.finRange n with
  | nil => rfl
  | cons _ _ ih => exact ih

private def initial (n k : Nat) : State n := fun i => decide (i.val < k)

private theorem initial_weight {k : Nat} (le : k ≤ n) : weight (initial n k) = k := by
  induction k with
  | zero =>
    have eq : initial n 0 = fun _ => false :=
      funext fun i => decide_eq_false (Nat.not_lt_zero i.val)
    rw [eq,vacant]
  | succ k ih =>
    have e : Edge (initial n k) (initial n (k+1)) ⟨k,le⟩ := by
      refine ⟨⟨decide_eq_false (Nat.lt_irrefl k),decide_eq_true (Nat.lt_succ_self k)⟩,?_⟩
      intro j ne
      have diff : j.val ≠ k := Fin.val_ne_of_ne ne
      apply Bool.eq_iff_iff.mpr
      simp only [initial,decide_eq_true_iff]
      constructor <;> intro h <;> omega
    rw [e.step,ih (by omega)]

/-- One probe of weight floor(n/2) suffices. If a middle layer exists,
every state there is a reindexing of that probe. All other layers are fixed. -/
theorem isotropy (iso : Isotropic F) (mass : Conserves F) : F = id ∨ F = middle := by
  let sample := initial n (n/2)
  have rank : weight sample = n/2 := initial_weight (by omega)
  have orbit (x : State n) (bal : 2 * weight x = n) :
      ∃ p : Fin n → Fin n, Permutes p ∧ x = sample ∘ p :=
    same_layer (by omega)
  have fixed (x : State n) (miss : 2 * weight x ≠ n) : F x = x :=
    (iso.pointwise mass x).resolve_right (fun h => miss h.1)
  rcases iso.pointwise mass sample with stay|⟨_,flip⟩
  · left
    funext x
    by_cases bal : 2 * weight x = n
    · obtain ⟨p,perm,rfl⟩ := orbit x bal
      rw [iso p perm,stay]
      rfl
    exact fixed x bal
  right
  funext x
  unfold middle
  split
  · next bal =>
    obtain ⟨p,perm,rfl⟩ := orbit x bal
    rw [iso p perm,flip]
    rfl
  · next miss => exact fixed x miss

theorem isotropy_iff : Isotropic F ∧ Conserves F ↔ F = id ∨ F = middle := by
  refine ⟨fun h => isotropy h.1 h.2,?_⟩
  rintro (rfl|rfl)
  · exact ⟨fun _ _ _ => rfl,fun _ => rfl⟩
  exact ⟨middle_isotropic,middle_conserves⟩

theorem Isotropic.reversible (iso : Isotropic F) (mass : Conserves F) : Reversible F := by
  rcases isotropy iso mass with rfl|rfl
  · exact twice fun _ => rfl
  exact middle_reversible

theorem odd_identity (iso : Isotropic F) (mass : Conserves F) (odd : n % 2 = 1) :
    F = id := by
  funext x
  exact (iso.pointwise mass x).resolve_right fun ⟨h,_⟩ => by omega

theorem isotropic_even (iso : Isotropic F) (mass : Conserves F) (moves : F ≠ id) :
    n % 2 = 0 :=
  (Nat.mod_two_eq_zero_or_one n).resolve_right fun odd => moves (odd_identity iso mass odd)

private theorem id_wires : Wires (id : State n → State n) :=
  ⟨id,⟨fun _ _ e => e,fun i => ⟨i,rfl⟩⟩,fun _ _ => rfl⟩

/-- In dimension at least four the single occupied probes are outside the
middle layer. The normalized branching theorem therefore applies directly. -/
theorem isotropic_branching (iso : Isotropic F) (mass : Conserves F) (large : 4 ≤ n) :
    Branches F ↔ F ≠ id := by
  refine ⟨fun h eq => id_wires.no_branch (eq ▸ h),?_⟩
  intro moves
  apply (normalized mass _).resolve_left moves
  intro i
  have e : Edge (fun _ => false) (unit i) i := by
    refine ⟨⟨rfl,by simp [unit]⟩,fun j ne => ?_⟩
    simp [unit,ne]
  have one := e.step
  rw [vacant] at one
  exact (iso.pointwise mass (unit i)).resolve_right fun ⟨h,_⟩ => by omega

theorem middle_branching (large : 4 ≤ n) : Branches (@middle n) ↔ n % 2 = 0 := by
  rw [isotropic_branching middle_isotropic middle_conserves large]
  refine ⟨isotropic_even middle_isotropic middle_conserves,?_⟩
  intro even same
  let x := initial n (n/2)
  have rank : weight x = n/2 := initial_weight (by omega)
  have bal : 2 * weight x = n := by omega
  have flip : invert x = x := by
    have eq : middle x = x := congrFun same x
    rwa [middle,ite_eq_left bal] at eq
  let i : Fin n := ⟨0,by omega⟩
  have bad := congrFun flip i
  unfold invert at bad
  cases h : x i <;> simp [h] at bad

/-- Exact criterion, including the empty cube and the two-wire swap. -/
theorem isotropic_branching_iff (iso : Isotropic F) (mass : Conserves F) :
    Branches F ↔ 4 ≤ n ∧ n % 2 = 0 ∧ F = middle := by
  constructor
  · intro branch
    have moves : F ≠ id := fun eq => id_wires.no_branch (eq ▸ branch)
    have even := isotropic_even iso mass moves
    refine ⟨?_,even,(isotropy iso mass).resolve_left moves⟩
    obtain ⟨_,_,_,a,b,c,_,ab,ac,bc,_⟩ := branch
    have := Fin.val_ne_of_ne ab
    have := Fin.val_ne_of_ne ac
    have := Fin.val_ne_of_ne bc
    omega
  rintro ⟨large,even,rfl⟩
  exact (middle_branching large).mpr even

#print axioms middle_twice
#print axioms middle_conserves
#print axioms middle_isotropic
#print axioms Isotropic.same
#print axioms same_layer
#print axioms isotropy_iff
#print axioms Isotropic.reversible
#print axioms isotropic_branching_iff
end OperationalNetwork.Inquiry.Branching

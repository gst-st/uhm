import ActicaFibreCost
import ActicaEntropyLedger
set_option autoImplicit false

/-! Which reversible contacts can create correlations? A pair of cells
that share one coordinate supports a product law. If their images cease
to share a coordinate, two equal counts already give positive mutual
information. If this never happens, the contact acts separately on the
factors, possibly after exchanging them.

The same pair also yields strictly positive product preparations of
arbitrarily small relative contrast. The ledger uses lists covering the
factors. Enumerating each value once counts each cell exactly once. -/
namespace UHM.ProductMixer
open FibreCost (Shuffle)
open EntropyLedger

variable {X Y A B : Type}

abbrev Aligned (u v : X × Y) := u.1 = v.1 ∨ u.2 = v.2

def Separate (F : X × Y → A × B) : Prop :=
  ∃ (f : X → A) (g : Y → B),
    (Function.Injective f ∧ Function.Surjective f) ∧
    (Function.Injective g ∧ Function.Surjective g) ∧
    ∀ x y, F (x,y) = (f x,g y)

/-- In the second case both factors admit bijections to the other. -/
def Relabeling (P : Shuffle (X × Y)) : Prop :=
  Separate P.run ∨ Separate (Prod.swap ∘ P.run)

private theorem oriented [DecidableEq X] [DecidableEq Y]
    (F : X × Y → A × B) (inj : Function.Injective F) (onto : Function.Surjective F)
    (h : ∀ u v, Aligned u v → Aligned (F u) (F v)) (a c : X) (b d : Y)
    (hx : (F (c,b)).1 ≠ (F (a,b)).1) (hy : (F (a,d)).2 ≠ (F (a,b)).2) :
    Separate F := by
  have alongX (x : X) : (F (x,b)).2 = (F (a,b)).2 := by
    rcases h (x,b) (a,b) (.inr rfl) with e|e
    · rcases h (x,b) (c,b) (.inr rfl) with t|t
      · exact False.elim (hx (t.symm.trans e))
      exact t.trans ((h (c,b) (a,b) (.inr rfl)).resolve_left hx)
    exact e
  have alongY (y : Y) : (F (a,y)).1 = (F (a,b)).1 := by
    rcases h (a,y) (a,b) (.inl rfl) with e|e
    · exact e
    rcases h (a,y) (a,d) (.inl rfl) with t|t
    · exact t.trans ((h (a,d) (a,b) (.inl rfl)).resolve_right hy)
    exact False.elim (hy (t.symm.trans e))
  let f := fun x => (F (x,b)).1
  let g := fun y => (F (a,y)).2
  have fi : Function.Injective f := fun x x' e =>
    congrArg Prod.fst (inj (Prod.ext e ((alongX x).trans (alongX x').symm)))
  have gi : Function.Injective g := fun y y' e =>
    congrArg Prod.snd (inj (Prod.ext ((alongY y).trans (alongY y').symm) e))
  have form (x : X) (y : Y) : F (x,y) = (f x,g y) := by
    by_cases ex : x = a
    · subst x
      exact Prod.ext (alongY y) rfl
    by_cases ey : y = b
    · subst y
      exact Prod.ext rfl (alongX x)
    rcases h (x,y) (x,b) (.inl rfl) with r|r <;>
      rcases h (x,y) (a,y) (.inr rfl) with s|s
    · exact False.elim (ex (fi (r.symm.trans (s.trans (alongY y)))))
    · exact Prod.ext r s
    · exact False.elim (ex (congrArg Prod.fst
        (inj (Prod.ext (s.trans (alongY y)) (r.trans (alongX x))))))
    · exact False.elim (ey (gi (s.symm.trans (r.trans (alongX x)))))
  refine ⟨f,g,⟨fi,?_⟩,⟨gi,?_⟩,form⟩
  · intro i
    obtain ⟨⟨x,y⟩,e⟩ := onto (i,g b)
    exact ⟨x,congrArg Prod.fst ((form x y).symm.trans e)⟩
  intro j
  obtain ⟨⟨x,y⟩,e⟩ := onto (f a,j)
  exact ⟨y,congrArg Prod.snd ((form x y).symm.trans e)⟩

/-- Pull an output diagonal back to the input. The other two corners
must occupy the two remaining output corners in some order. This fixes
the orientation on the whole grid, even without a finiteness premise. -/
theorem rigidity [DecidableEq X] [DecidableEq Y]
    (nx : ∃ i j : X, i ≠ j) (ny : ∃ i j : Y, i ≠ j)
    (P : Shuffle (X × Y)) (h : ∀ u v, Aligned u v → Aligned (P.run u) (P.run v)) :
    Relabeling P := by
  obtain ⟨i,j,ij⟩ := nx
  obtain ⟨k,l,kl⟩ := ny
  have onto : Function.Surjective P.run := fun z => ⟨P.undo z,P.right z⟩
  obtain ⟨⟨a,b⟩,e⟩ := onto (i,k)
  obtain ⟨⟨c,d⟩,t⟩ := onto (j,l)
  have cross (u : X × Y) (r : Aligned u (a,b)) (s : Aligned u (c,d)) :
      P.run u = (j,k) ∨ P.run u = (i,l) := by
    have r' := h _ _ r
    have s' := h _ _ s
    rw [e] at r'
    rw [t] at s'
    rcases r' with r'|r' <;> rcases s' with s'|s'
    · exact False.elim (ij (r'.symm.trans s'))
    · exact .inr (Prod.ext r' s')
    · exact .inl (Prod.ext s' r')
    · exact False.elim (kl (r'.symm.trans s'))
  have ne : P.run (c,b) ≠ P.run (a,d) := by
    intro eq
    have ac : a = c := (congrArg Prod.fst (P.injective eq)).symm
    have al := h (a,b) (c,d) (.inl ac)
    rw [e,t] at al
    exact al.elim ij kl
  rcases cross (c,b) (.inr rfl) (.inl rfl) with r|r <;>
    rcases cross (a,d) (.inl rfl) (.inr rfl) with s|s
  · exact False.elim (ne (r.trans s.symm))
  · left
    apply oriented P.run P.injective onto h a c b d
    · rw [r,e]; exact Ne.symm ij
    rw [s,e]; exact Ne.symm kl
  · right
    have sur : Function.Surjective (Prod.swap ∘ P.run) := by
      intro z
      exact ⟨P.undo z.swap,by rw [Function.comp_apply,P.right]; rfl⟩
    apply oriented _ (fun _ _ eq => P.injective (Prod.swap_inj.mp eq)) sur
      (fun u v m => Or.symm (h u v m)) a c b d
    · rw [r,e]; exact Ne.symm kl
    rw [s,e]; exact Ne.symm ij
  exact False.elim (ne (r.trans s.symm))

/-- Vanishing two by two minors. This formulation also handles zero
rows, zero columns and the empty table. -/
def RankAtMostOne (w : X → Y → Nat) :=
  ∀ x x' y y', w x y * w x' y' = w x y' * w x' y

private theorem scale (xs : List X) (r : X → Nat) (b : Nat) :
    b * (xs.map r).sum = (xs.map (fun x => b * r x)).sum := by
  induction xs <;> simp_all only [List.map_nil,List.map_cons,List.sum_nil,
    List.sum_cons,Nat.mul_zero,Nat.mul_add]

variable {xs : List X} {ys : List Y} {w : X → Y → Nat}

theorem RankAtMostOne.independent (h : RankAtMostOne w) : Independent xs ys w := by
  intro x _ y _
  have eq (a : X) : w x y * row ys w a = row ys w x * w a y := by
    rw [row,row,Nat.mul_comm _ (w a y),scale,scale]
    apply congrArg List.sum
    apply List.map_congr_left
    intro b _
    exact (h x a y b).trans (Nat.mul_comm _ _)
  rw [sumRows,rows,Nat.mul_comm _ (w x y),col,scale,scale]
  exact congrArg List.sum (List.map_congr_left (fun a _ => eq a))

theorem rank_iff (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys) :
    Independent xs ys w ↔ RankAtMostOne w := by
  refine ⟨?_,RankAtMostOne.independent⟩
  intro h x a y b
  let N := (cells xs ys w).sum
  rcases Nat.eq_zero_or_pos N with z|pos
  · have zero (i : X) (j : Y) : w i j = 0 := by
      have m : w i j ∈ cells xs ys w := List.mem_map.mpr ⟨(i,j),
        List.mem_flatMap.mpr ⟨i,fullX _,List.mem_map.mpr ⟨j,fullY _,rfl⟩⟩,rfl⟩
      obtain ⟨t,p⟩ := front m
      unfold N at z
      rw [p.sum_nat,List.sum_cons] at z
      omega
    simp only [zero,Nat.zero_mul]
  have e (i : X) (j : Y) : N * w i j = row ys w i * col xs w j :=
    h i (fullX _) j (fullY _)
  apply Nat.mul_left_cancel (Nat.mul_pos pos pos)
  rw [Nat.mul_mul_mul_comm N N,Nat.mul_mul_mul_comm N N,e,e,e,e]
  ac_rfl

/-- Forward transport assigns to each output the count of its unique
preimage. -/
def advance (P : Shuffle (X × Y)) (w : X → Y → Nat) (x : X) (y : Y) :=
  w (P.undo (x,y)).1 (P.undo (x,y)).2

theorem carried (P : Shuffle (X × Y)) (w : X → Y → Nat) (x : X) (y : Y) :
    advance P w (P.run (x,y)).1 (P.run (x,y)).2 = w x y := by
  unfold advance
  change w (P.undo (P.run (x,y))).1 (P.undo (P.run (x,y))).2 = _
  rw [P.left]

private theorem reindex {v : A → B → Nat} {f : X → A} {g : Y → B}
    (hf : Function.Surjective f) (hg : Function.Surjective g)
    (h : RankAtMostOne w) (e : ∀ x y, v (f x) (g y) = w x y) : RankAtMostOne v := by
  intro i j k l
  obtain ⟨x,rfl⟩ := hf i
  obtain ⟨a,rfl⟩ := hf j
  obtain ⟨y,rfl⟩ := hg k
  obtain ⟨b,rfl⟩ := hg l
  rw [e,e,e,e,h]

theorem preserves (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys)
    {P : Shuffle (X × Y)} (locality : Relabeling P) (input : Independent xs ys w) :
    Independent xs ys (advance P w) := by
  have h := (rank_iff fullX fullY).mp input
  apply RankAtMostOne.independent
  rcases locality with ⟨f,g,hf,hg,e⟩|⟨f,g,hf,hg,e⟩
  · apply reindex hf.2 hg.2 h
    intro x y
    simpa only [e] using carried P w x y
  have ht : RankAtMostOne (fun y x => w x y) :=
    fun y b x a => (h x a y b).trans (Nat.mul_comm _ _)
  apply reindex hg.2 hf.2 ht
  intro y x
  have eq : P.run (x,y) = (g y,f x) := Prod.swap_inj.mp (e x y)
  simpa only [eq] using carried P w x y

variable [DecidableEq X] [DecidableEq Y]

/-- Unit count at each point in the given support. -/
def two (u v : X × Y) (x : X) (y : Y) : Nat :=
  if (x,y) = u ∨ (x,y) = v then 1 else 0

theorem two_carried (P : Shuffle (X × Y)) (u v : X × Y) :
    advance P (two u v) = two (P.run u) (P.run v) := by
  have back (z a : X × Y) : P.undo z = a ↔ z = P.run a :=
    ⟨fun e => (P.right z).symm.trans (congrArg P.run e),
     fun e => (congrArg P.undo e).trans (P.left a)⟩
  funext x y
  unfold advance two
  simp only [← back]

theorem two_rank (u v : X × Y) : RankAtMostOne (two u v) ↔ Aligned u v := by
  rcases u with ⟨a,b⟩
  rcases v with ⟨c,d⟩
  change RankAtMostOne _ ↔ a = c ∨ b = d
  constructor
  · intro h
    by_cases e : a = c
    · exact .inl e
    by_cases t : b = d
    · exact .inr t
    have m := h a c b d
    simp [two,e,t,Ne.symm e,Ne.symm t] at m
  intro h x i y j
  rcases h with rfl|rfl
  · by_cases ex : x = a <;> by_cases ei : i = a <;>
      simp [two,ex,ei,Nat.mul_comm]
  by_cases ey : y = b <;> by_cases ej : j = b <;>
    simp [two,ey,ej,Nat.mul_comm]

/-- Scan one pair at a time, retaining only the list of cells. A
successful result gives the two input cells for either preparation. -/
def search (xs : List X) (ys : List Y) (P : Shuffle (X × Y)) :
    Option ((X × Y) × (X × Y)) :=
  let zs := grid xs ys
  zs.findSome? fun u =>
    (zs.find? fun v => decide (Aligned u v ∧ ¬ Aligned (P.run u) (P.run v))).map (u,·)

theorem found {P : Shuffle (X × Y)} {u v : X × Y}
    (h : search xs ys P = some (u,v)) :
    Aligned u v ∧ ¬ Aligned (P.run u) (P.run v) := by
  obtain ⟨_,x,_,_,m,_⟩ := List.findSome?_eq_some_iff.mp h
  obtain ⟨y,e,r⟩ := Option.map_eq_some_iff.mp m
  cases r
  have yes := List.find?_some e
  exact of_decide_eq_true yes

variable (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys)
    (nx : ∃ i j : X, i ≠ j) (ny : ∃ i j : Y, i ≠ j)
    (P : Shuffle (X × Y))

include fullX fullY nx ny

/-- Universal preservation of independent count tables is equivalent
to separate bijections, allowing exchange of the two factors. -/
theorem classification :
    (∀ w, Independent xs ys w → Independent xs ys (advance P w)) ↔ Relabeling P := by
  refine ⟨?_,fun h _ => preserves fullX fullY h⟩
  intro h
  apply rigidity nx ny P
  intro u v a
  have out := h (two u v) ((two_rank u v).mpr a).independent
  rw [two_carried,rank_iff fullX fullY,two_rank] at out
  exact out

theorem search_none : search xs ys P = none ↔ Relabeling P := by
  have full (u : X × Y) : u ∈ grid xs ys :=
    List.mem_flatMap.mpr ⟨u.1,fullX _,List.mem_map.mpr ⟨u.2,fullY _,rfl⟩⟩
  simp only [search,List.findSome?_eq_none_iff,Option.map_eq_none_iff,
    List.find?_eq_none,decide_eq_true_eq]
  constructor
  · intro no
    exact rigidity nx ny P (fun u v h =>
      Decidable.byContradiction (fun ne => no u (full _) v (full _) ⟨h,ne⟩))
  rintro localMap u _ v _ ⟨a,b⟩
  have out := preserves (P := P) fullX fullY localMap
    ((two_rank u v).mpr a).independent
  rw [two_carried,rank_iff fullX fullY,two_rank] at out
  exact b out

/-- A finite search for two points is complete. The selected inputs
differ in exactly one coordinate, the outputs in both. The conclusion
compares the actual transported table using the integer Shannon ledger. -/
theorem witness (mix : ¬ Relabeling P) :
    ∃ u v, u ≠ v ∧ Aligned u v ∧ ¬ Aligned (P.run u) (P.run v) ∧
      Independent xs ys (two u v) ∧
      marginal xs ys (advance P (two u v)) < joint xs ys (advance P (two u v)) := by
  cases e : search xs ys P with
  | none => exact False.elim (mix ((search_none fullX fullY nx ny P).mp e))
  | some pair =>
    obtain ⟨u,v⟩ := pair
    obtain ⟨a,b⟩ := found e
    refine ⟨u,v,?_,a,b,((two_rank u v).mpr a).independent,?_⟩
    · intro eq
      subst v
      exact b (.inl rfl)
    rw [strict_iff,two_carried,rank_iff fullX fullY,two_rank]
    exact b

theorem creates_iff :
    (∃ w, Independent xs ys w ∧
      marginal xs ys (advance P w) < joint xs ys (advance P w)) ↔ ¬ Relabeling P := by
  constructor
  · rintro ⟨w,start,gain⟩ h
    exact (strict_iff.mp gain) (preserves fullX fullY h start)
  intro mix
  obtain ⟨u,v,_,_,_,start,gain⟩ := witness fullX fullY nx ny P mix
  exact ⟨two u v,start,gain⟩

omit fullX fullY nx ny

omit [DecidableEq Y] in
/-- A single occupied cell, of any weight, cannot suffice. -/
theorem singleton (u : X × Y) (support : ∀ x y, w x y ≠ 0 → (x,y) = u) :
    Independent xs ys (advance P w) := by
  have only (x : X) (y : Y) (m : advance P w x y ≠ 0) : (x,y) = P.run u := by
    have e : P.undo (x,y) = u := support _ _ m
    exact (P.right _).symm.trans (congrArg P.run e)
  apply RankAtMostOne.independent
  intro x i y j
  by_cases e : x = i
  · subst i
    exact Nat.mul_comm _ _
  have zero (b d : Y) : advance P w x b * advance P w i d = 0 := by
    rcases Nat.eq_zero_or_pos (advance P w x b) with s|s
    · rw [s,Nat.zero_mul]
    rcases Nat.eq_zero_or_pos (advance P w i d) with t|t
    · rw [t,Nat.mul_zero]
    exact False.elim (e (congrArg Prod.fst
      ((only x b (Nat.ne_of_gt s)).trans (only i d (Nat.ne_of_gt t)).symm)))
  rw [zero,zero]

/-- Raise the count on selected coordinates by a single unit. Taking
n positive ensures full support. The relative contrast 1/n can be
made arbitrarily small. -/
def boost (n : Nat) (a b x : X) : Nat := if x = a ∨ x = b then n+1 else n

def preparation (n : Nat) (u v : X × Y) (x : X) (y : Y) :=
  boost n u.1 v.1 x * boost n u.2 v.2 y

private theorem boost_bounds (n : Nat) (a b x : X) :
    n ≤ boost n a b x ∧ boost n a b x ≤ n+1 := by
  rcases Decidable.em (x = a ∨ x = b) with h|h
  · rw [boost,ite_eq_left h]
    exact ⟨Nat.le_succ _,Nat.le_refl _⟩
  rw [boost,ite_eq_right h]
  exact ⟨Nat.le_refl _,Nat.le_succ _⟩

private theorem peaks (n : Nat) {u v : X × Y} (a : Aligned u v) (z : X × Y) :
    preparation n u v z.1 z.2 ≤ (n+1)*(n+1) ∧
    (preparation n u v z.1 z.2 = (n+1)*(n+1) ↔ z = u ∨ z = v) := by
  have bx := (boost_bounds n u.1 v.1 z.1).2
  have by' := (boost_bounds n u.2 v.2 z.2).2
  refine ⟨Nat.mul_le_mul bx by',?_,?_⟩
  · intro e
    have hx : z.1 = u.1 ∨ z.1 = v.1 := by
      apply Decidable.byContradiction
      intro no
      have lt : boost n u.1 v.1 z.1 < n+1 := by simp [boost,no]
      exact (Nat.ne_of_lt (Nat.lt_of_le_of_lt (Nat.mul_le_mul_left _ by')
        (Nat.mul_lt_mul_of_pos_right lt (Nat.succ_pos n)))) e
    have hy : z.2 = u.2 ∨ z.2 = v.2 := by
      apply Decidable.byContradiction
      intro no
      have lt : boost n u.2 v.2 z.2 < n+1 := by simp [boost,no]
      exact (Nat.ne_of_lt (Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ bx)
        (Nat.mul_lt_mul_of_pos_left lt (Nat.succ_pos n)))) e
    rcases a with r|r
    · rw [← r,or_self] at hx
      exact hy.imp (Prod.ext hx) (Prod.ext (hx.trans r))
    rw [← r,or_self] at hy
    exact hx.imp (fun e => Prod.ext e hy) (fun e => Prod.ext e (hy.trans r))
  rintro (rfl|rfl) <;> simp [preparation,boost]

include fullX fullY

/-- The same two cells suffice to design a full-support experiment.
Independence would force the other two corners of the output rectangle
to be maximal as well. -/
theorem boosted {u v : X × Y} (a : Aligned u v) (b : ¬ Aligned (P.run u) (P.run v))
    (n : Nat) :
    Independent xs ys (preparation n u v) ∧
    marginal xs ys (advance P (preparation n u v)) <
      joint xs ys (advance P (preparation n u v)) := by
  refine ⟨RankAtMostOne.independent ?_,?_⟩
  · intro x i y j
    unfold preparation
    ac_rfl
  rw [strict_iff,rank_iff fullX fullY]
  intro rank
  let M := (n+1)*(n+1)
  let w := advance P (preparation n u v)
  let c := ((P.run u).1,(P.run v).2)
  let d := ((P.run v).1,(P.run u).2)
  have small : w c.1 c.2 < M := by
    obtain ⟨le,eq⟩ := peaks n a (P.undo c)
    apply Nat.lt_of_le_of_ne le
    intro same
    rcases eq.mp same with hu|hv
    · have e : c = P.run u := (P.right c).symm.trans (congrArg P.run hu)
      have hy := congrArg Prod.snd e.symm
      exact b (.inr hy)
    have e : c = P.run v := (P.right c).symm.trans (congrArg P.run hv)
    have hx := congrArg Prod.fst e
    exact b (.inl hx)
  have le : w d.1 d.2 ≤ M := (peaks n a (P.undo d)).1
  have pos : 0 < M := Nat.mul_pos (Nat.succ_pos _) (Nat.succ_pos _)
  have lt := Nat.lt_of_le_of_lt (Nat.mul_le_mul_left _ le)
    (Nat.mul_lt_mul_of_pos_right small pos)
  have minor := rank (P.run u).1 (P.run v).1 (P.run u).2 (P.run v).2
  rw [carried P _ u.1 u.2,carried P _ v.1 v.2,
    (peaks n a u).2.mpr (.inl rfl),(peaks n a v).2.mpr (.inr rfl)] at minor
  exact (Nat.ne_of_lt lt) minor.symm

include nx ny

/-- One pair of input cells works for every positive baseline n.
Both factors use only n and n+1, so these witnesses need neither
empty cells nor a fixed amount of bias. -/
theorem full_support :
    (∃ u v, ∀ n : Nat, 0 < n →
      let w := preparation n u v
      (∀ x y, 0 < w x y) ∧ (∀ x y, n*n ≤ w x y ∧ w x y ≤ (n+1)*(n+1)) ∧
      Independent xs ys w ∧
      marginal xs ys (advance P w) < joint xs ys (advance P w)) ↔ ¬ Relabeling P := by
  constructor
  · rintro ⟨u,v,all⟩
    obtain ⟨_,_,start,gain⟩ := all 1 Nat.zero_lt_one
    exact (creates_iff fullX fullY nx ny P).mp ⟨preparation 1 u v,start,gain⟩
  intro mix
  obtain ⟨u,v,_,a,b,_⟩ := witness fullX fullY nx ny P mix
  refine ⟨u,v,?_⟩
  intro n pos
  have low (x : X) (y : Y) : n*n ≤ preparation n u v x y :=
    Nat.mul_le_mul (boost_bounds n u.1 v.1 x).1 (boost_bounds n u.2 v.2 y).1
  exact ⟨fun x y => Nat.lt_of_lt_of_le (Nat.mul_pos pos pos) (low x y),
    fun x y => ⟨low x y,(peaks n a (x,y)).1⟩,boosted fullX fullY P a b n⟩

end UHM.ProductMixer

import Std
set_option autoImplicit false

/-! One use of a finite deterministic map inside a globally reversible
device. Initial preparations are independent of the visible input.
The unused outputs may be assigned freely. No energy or duration
measure, distribution on inputs or resetting operation is assumed. -/

namespace UHM.FibreCost

structure Shuffle (A : Type) where
  run : A → A
  undo : A → A
  left : ∀ x, undo (run x) = x
  right : ∀ x, run (undo x) = x

variable {A I X : Type} {m r : Nat}

theorem Shuffle.injective (p : Shuffle A) : Function.Injective p.run :=
  fun x y eq => (p.left x).symm.trans ((congrArg p.undo eq).trans (p.left y))

section Extend
variable [DecidableEq A]

def exchange (a b z : A) : A := if z = a then b else if z = b then a else z

private theorem involution (a b z : A) : exchange a b (exchange a b z) = z := by
  by_cases e : a = b
  · subst b
    by_cases h : z = a <;> simp [exchange,h]
  by_cases h : z = a
  · subst z
    simp [exchange,Ne.symm e]
  by_cases h' : z = b
  · subst z
    simp [exchange,h]
  simp [exchange,h,h']

def insert (p : Shuffle A) (u v : A) : Shuffle A where
  run x := exchange (p.run u) v (p.run x)
  undo x := p.undo (exchange (p.run u) v x)
  left x := by rw [involution,p.left]
  right x := by rw [p.right,involution]

/-- Set one further output by swapping it into place. -/
def complete (s t : I → A) : List I → Shuffle A
  | [] => ⟨id,id,fun _ => rfl,fun _ => rfl⟩
  | x :: xs => insert (complete s t xs) (s x) (t x)

theorem completed (s t : I → A) (hs : Function.Injective s) (ht : Function.Injective t)
    {xs : List I} (once : xs.Nodup) (x : I) (mem : x ∈ xs) :
    (complete s t xs).run (s x) = t x := by
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    obtain ⟨miss,unique⟩ := List.nodup_cons.mp once
    let p := complete s t ys
    change exchange (p.run (s y)) (t y) (p.run (s x)) = t x
    rcases List.mem_cons.mp mem with e|inside
    · subst x
      simp [exchange]
    have diff : x ≠ y := fun e => miss (e ▸ inside)
    have first : p.run (s x) ≠ p.run (s y) := fun e => diff (hs (p.injective e))
    have rest : p.run (s x) = t x := ih unique inside
    have second : p.run (s x) ≠ t y := fun e => diff (ht (rest.symm.trans e))
    rw [exchange,ite_eq_right first,ite_eq_right second,rest]
end Extend

section Fibres
variable [DecidableEq X]

def fibre (xs : List I) (f : I → X) (y : X) : List I :=
  xs.filter fun i => decide (f i = y)

theorem member {xs : List I} {f : I → X} {y : X} {i : I} :
    i ∈ fibre xs f y ↔ i ∈ xs ∧ f i = y := by
  simp only [fibre,List.mem_filter,decide_eq_true_eq]

private theorem bound {ys : List (Fin m)} (nd : ys.Nodup) : ys.length ≤ m := by
  have aux (l zs : List (Fin m)) (once : l.Nodup) (sub : l ⊆ zs) :
      l.length ≤ zs.length := by
    induction l generalizing zs with
    | nil => exact Nat.zero_le _
    | cons x xs ih =>
      obtain ⟨a,b,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
      obtain ⟨different,unique⟩ := List.nodup_cons.mp once
      have shorter : xs ⊆ a ++ b := by
        intro y hy
        rcases List.mem_append.mp (sub (List.mem_cons_of_mem x hy)) with u|v
        · exact List.mem_append_left _ u
        exact List.mem_append_right _ ((List.mem_cons.mp v).resolve_left
          (fun eq => different (eq ▸ hy)))
      have len := ih _ unique shorter
      simp only [List.length_cons,List.length_append] at len ⊢
      omega
  have h := aux ys (List.finRange m) nd (fun {_} _ => List.mem_finRange _)
  rwa [List.length_finRange] at h

/-- Counting on just one fibre. Injectivity is needed only on the
specified inputs, not on unused machine states. -/
theorem lower (xs : List I) (once : xs.Nodup) (f : I → X) (y : X)
    (out : I → X × Fin m) (inj : Function.Injective out)
    (reads : ∀ i, (out i).1 = f i) :
    (fibre xs f y).length ≤ m := by
  have nd : (fibre xs f y).Nodup := List.Pairwise.filter _ once
  have ok : ((fibre xs f y).map (fun i => (out i).2)).Nodup := by
    apply List.pairwise_map.mpr
    apply nd.imp_of_mem
    intro i j wi wj ne same
    have eq : (out i).1 = (out j).1 := by
      rw [reads,reads,(member.mp wi).2,(member.mp wj).2]
    exact ne (inj (Prod.ext eq same))
  simpa using bound ok

variable [DecidableEq I]

private theorem index_lt {xs : List I} {x : I} (h : x ∈ xs) :
    xs.idxOf x < xs.length := by
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    rcases List.mem_cons.mp h with rfl|mem
    · rw [List.idxOf_cons_self,List.length_cons]
      exact Nat.zero_lt_succ _
    rw [List.idxOf_cons,List.length_cons]
    split
    · exact Nat.zero_lt_succ _
    exact Nat.succ_lt_succ (ih mem)

variable (xs : List I) (full : ∀ i, i ∈ xs)
    (f : I → X) (room : ∀ y, (fibre xs f y).length ≤ m)

/-- The index of an input *inside its own fibre* suffices as the
second output. There is no need to preserve a full input copy. -/
def code (i : I) : X × Fin m :=
  (f i,⟨(fibre xs f (f i)).idxOf i,Nat.lt_of_lt_of_le
    (index_lt (member.mpr ⟨full i,rfl⟩)) (room _)⟩)

theorem separated : Function.Injective (code xs full f room) := by
  intro i j eq
  have same : f i = f j := congrArg Prod.fst eq
  have matchIndex : (fibre xs f (f i)).idxOf i = (fibre xs f (f j)).idxOf j :=
    congrArg (fun z => z.2.val) eq
  rw [same] at matchIndex
  let l := fibre xs f (f j)
  have hi : l.idxOf i < l.length := index_lt (member.mpr ⟨full _,same⟩)
  have atIndex (k : Nat) (lt : k < l.length) (h : k = l.idxOf j) : l[k] = j := by
    subst k
    exact List.getElem_idxOf lt
  exact (List.getElem_idxOf hi).symm.trans (atIndex _ hi matchIndex)

def realize (s : I → X × Fin m) :=
  complete s (code xs full f room) xs

theorem realizes (once : xs.Nodup) (s : I → X × Fin m) (inj : Function.Injective s) (i : I) :
    ((realize xs full f room s).run (s i)).1 = f i :=
  congrArg Prod.fst (completed s _ inj (separated xs full f room) once i (full i))

end Fibres

section Preparation

def grid (xs : List X) (r : Nat) : List (X × Fin r) :=
  xs.flatMap fun x => (List.finRange r).map (Prod.mk x)

theorem grid_mem {xs : List X} (z : X × Fin r) : z ∈ grid xs r ↔ z.1 ∈ xs := by
  constructor
  · intro h
    obtain ⟨x,mem,p⟩ := List.mem_flatMap.mp h
    obtain ⟨i,_,eq⟩ := List.mem_map.mp p
    subst z
    exact mem
  · intro h
    exact List.mem_flatMap.mpr ⟨z.1,h,List.mem_map.mpr ⟨z.2,List.mem_finRange _,rfl⟩⟩

theorem grid_nodup {xs : List X} (once : xs.Nodup) (r : Nat) : (grid xs r).Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    obtain ⟨miss,unique⟩ := List.nodup_cons.mp once
    change (((List.finRange r).map (Prod.mk x)) ++ grid xs r).Nodup
    refine List.nodup_append.mpr ⟨List.Pairwise.map (Prod.mk x)
      (fun _ _ ne eq => ne (congrArg Prod.snd eq)) (List.nodup_finRange r), ih unique, ?_⟩
    rintro u hu v hv rfl
    obtain ⟨j,_,eq⟩ := List.mem_map.mp hu
    subst u
    exact miss ((grid_mem _).mp hv)

private def peak (u : X → Nat) : List X → Nat
  | [] => 0
  | y :: ys => max (u y) (peak u ys)

private theorem peak_iff (u : X → Nat) (xs : List X) (r m : Nat) :
    peak u xs * r ≤ m ↔ ∀ y ∈ xs, u y * r ≤ m := by
  induction xs with
  | nil => simp [peak]
  | cons x xs ih =>
    have split (a b : Nat) : max a b * r ≤ m ↔ a*r ≤ m ∧ b*r ≤ m := by
      constructor
      · intro h
        exact ⟨Nat.le_trans (Nat.mul_le_mul_right _ (Nat.le_max_left _ _)) h,
          Nat.le_trans (Nat.mul_le_mul_right _ (Nat.le_max_right _ _)) h⟩
      · intro h
        rcases Nat.le_total a b with l|l
        · rw [Nat.max_eq_right l]
          exact h.2
        rw [Nat.max_eq_left l]
        exact h.1
    simp [peak,split,ih]

variable [DecidableEq X]

def width (xs : List X) (f : X → X) : Nat :=
  peak (fun y => (fibre xs f y).length) xs

theorem grid_fibre (xs : List I) (f : I → X) (r : Nat) (y : X) :
    (fibre (grid xs r) (fun i => f i.1) y).length = (fibre xs f y).length * r := by
  have row (x : I) (l : List (Fin r)) :
      ((l.map (Prod.mk x)).filter fun i => decide (f i.1 = y)).length =
        if f x = y then l.length else 0 := by
    induction l with
    | nil => rw [List.length_nil,ite_self]; rfl
    | cons a t ih =>
      rw [List.map_cons,List.filter_cons]
      by_cases eq : f x = y
      · rw [ite_eq_left eq] at ih ⊢
        rw [ite_eq_left (decide_eq_true eq),List.length_cons,ih,List.length_cons]
      · rw [ite_eq_right eq] at ih ⊢
        rw [ite_eq_right (fun h => eq (of_decide_eq_true h)),ih]
  unfold fibre
  induction xs with
  | nil => rw [List.filter_nil,List.length_nil,Nat.zero_mul]; rfl
  | cons x xs ih =>
    change (List.filter _ (((List.finRange r).map (Prod.mk x)) ++ grid xs r)).length = _
    rw [List.filter_append,List.length_append,row,List.length_finRange,ih]
    rw [List.filter_cons]
    by_cases h : f x = y
    · rw [ite_eq_left h,ite_eq_left (decide_eq_true h),List.length_cons,Nat.succ_mul,Nat.add_comm]
    · rw [ite_eq_right h,ite_eq_right (fun eq => h (of_decide_eq_true eq)),Nat.zero_add]

def feed (slot : Fin r → Fin m) (z : X × Fin r) : X × Fin m :=
  (z.1,slot z.2)

omit [DecidableEq X] in
theorem feed_inj {slot : Fin r → Fin m} (inj : Function.Injective slot) :
    Function.Injective (feed (X := X) slot) :=
  fun _ _ h => Prod.ext (congrArg (@Prod.fst X (Fin m)) h) (inj (congrArg (@Prod.snd X (Fin m)) h))

/-- A single device must realize f on *every* allowed preparation. -/
def Supports (f : X → X) (slot : Fin r → Fin m) : Prop :=
  ∃ p : Shuffle (X × Fin m), ∀ x i, (p.run (x,slot i)).1 = f x

variable (xs : List X) (once : xs.Nodup) (full : ∀ x, x ∈ xs) (f : X → X)

include full once

theorem fixed_slots (slot : Fin r → Fin m) (inj : Function.Injective slot) :
    Supports f slot ↔ width xs f * r ≤ m := by
  have allGrid : ∀ i, i ∈ grid xs r := fun i => (grid_mem i).mpr (full _)
  have unique := grid_nodup once r
  let proj := fun z : X × Fin r => f z.1
  rw [width,peak_iff]
  constructor
  · rintro ⟨p,h⟩ y _
    rw [← grid_fibre]
    exact lower _ unique proj y (fun z => p.run (feed slot z))
      (fun _ _ e => feed_inj inj (p.injective e)) (fun z => h z.1 z.2)
  intro h
  have room : ∀ y, (fibre (grid xs r) proj y).length ≤ m := by
    intro y
    rw [show proj = fun z : X × Fin r => f z.1 from rfl,grid_fibre]
    exact h y (full y)
  exact ⟨realize _ allGrid proj room (feed slot),fun x i =>
    realizes _ allGrid proj room unique _ (feed_inj inj) (x,i)⟩

/-- The first bound pays for the preparation symbols themselves, even
on the empty alphabet. The second pays for the largest preimage. -/
theorem exact_cost (r m : Nat) :
    (∃ slot : Fin r → Fin m, Function.Injective slot ∧ Supports f slot) ↔
      max r (width xs f * r) ≤ m := by
  rw [Nat.max_le]
  constructor
  · rintro ⟨slot,inj,h⟩
    have nd : ((List.finRange r).map slot).Nodup :=
      List.Pairwise.map slot (fun _ _ ne eq => ne (inj eq)) (List.nodup_finRange r)
    have le := bound nd
    rw [List.length_map,List.length_finRange] at le
    exact ⟨le,(fixed_slots xs once full f slot inj).mp h⟩
  rintro ⟨le,ok⟩
  let slot : Fin r → Fin m := fun i => ⟨i.val,Nat.lt_of_lt_of_le i.isLt le⟩
  have inj : Function.Injective slot := fun _ _ h => Fin.ext (congrArg (@Fin.val m) h)
  exact ⟨slot,inj,(fixed_slots xs once full f slot inj).mpr ok⟩

/-- A blank is one designated symbol. For an empty alphabet the
maximum fibre has size zero but a designated symbol is still required. -/
theorem blank (m : Nat) :
    (∃ e : Fin m, ∃ p : Shuffle (X × Fin m), ∀ x, (p.run (x,e)).1 = f x) ↔
      max 1 (width xs f) ≤ m := by
  have h := exact_cost xs once full f 1 m
  rw [Nat.mul_one] at h
  rw [← h]
  constructor
  · rintro ⟨e,p,hp⟩
    exact ⟨fun _ => e,fun _ _ _ => Subsingleton.elim _ _,p,fun x _ => hp x⟩
  rintro ⟨slot,_,p,hp⟩
  exact ⟨slot 0,p,fun x => hp x 0⟩

omit once in
theorem width_pos (x : X) : 1 ≤ width xs f := by
  have h := (peak_iff (fun y => (fibre xs f y).length) xs 1 (width xs f)).mp
    (by rw [Nat.mul_one]; exact Nat.le_refl _) (f x) (full (f x))
  rw [Nat.mul_one] at h
  exact Nat.le_trans (List.length_pos_of_mem (member.mpr ⟨full x,rfl⟩)) h

/-- With nonempty environment and no preparation restriction,
an input collision cannot be made reversible by enlarging it. -/
theorem unprepared (m : Nat) (pos : 0 < m) :
    (∃ p : Shuffle (X × Fin m), ∀ x i, (p.run (x,i)).1 = f x) ↔
      Function.Injective f := by
  constructor
  · intro h
    have le := (fixed_slots xs once full f (id : Fin m → Fin m)
      (fun _ _ eq => eq)).mp h
    have one : width xs f ≤ 1 := Nat.le_of_mul_le_mul_right
      (show width xs f * m ≤ 1 * m by rw [Nat.one_mul]; exact le) pos
    have room (y : X) : (fibre xs f y).length ≤ 1 := by
      have peakOne := (peak_iff (fun y => (fibre xs f y).length) xs 1 1).mp
        (by rw [Nat.mul_one]; exact one) y (full y)
      rwa [Nat.mul_one] at peakOne
    intro i j eq
    exact separated xs full f room (Prod.ext eq (Subsingleton.elim _ _))
  intro inj
  let t := fun z : X × Fin m => (f z.1,z.2)
  have ht : Function.Injective t := by
    intro z w eq
    have e := congrArg Prod.snd eq
    exact Prod.ext (inj (congrArg Prod.fst eq)) e
  refine ⟨complete id t (grid xs m),fun x i => ?_⟩
  exact congrArg Prod.fst (completed id t (fun _ _ e => e) ht (grid_nodup once m)
    (x,i) ((grid_mem _).mpr (full x)))

end Preparation

end UHM.FibreCost

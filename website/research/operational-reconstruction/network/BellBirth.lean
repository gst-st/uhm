import BellCapacity
import SevenGap
set_option autoImplicit false

/-! Add one address to a stack. A message has two ordered endpoints
and a colour. The forward palette includes self contacts, the reverse
palette requires two addresses. Both palettes may use the same colours.
A stored message must still answer individual questions about its fields. -/
namespace OperationalNetwork.Bell.Birth
variable {M C R : Type}

abbrev Report (M C : Type) := M × M × C

variable (f b : List C)

/-- The newest address is at the head. Each contact with it is formed once. -/
def layer (x : M) (xs : List M) : List (Report M C) :=
  (x :: xs).flatMap (fun y => f.map (fun c => (y,x,c))) ++
  xs.flatMap (fun y => b.map (fun c => (x,y,c)))

def menu : List M → List (Report M C)
  | [] => []
  | x :: xs => menu xs ++ layer f b x xs

theorem growth (xs ys : List M) : (menu f b xs).IsPrefix (menu f b (ys ++ xs)) := by
  induction ys with
  | nil => exact ⟨[],List.append_nil _⟩
  | cons y ys ih => exact ih.trans (List.prefix_append _ _)

theorem contact (x : M) (xs : List M) (u v : M) (c : C) :
    (u,v,c) ∈ layer f b x xs ↔
    (v = x ∧ u ∈ x :: xs ∧ c ∈ f) ∨ (u = x ∧ v ∈ xs ∧ c ∈ b) := by
  simp only [layer,List.mem_append,List.mem_flatMap,List.mem_map,Prod.mk.injEq]
  constructor
  · rintro (⟨y,m,d,h,rfl,rfl,rfl⟩|⟨y,m,d,h,rfl,rfl,rfl⟩)
    · exact .inl ⟨rfl,m,h⟩
    exact .inr ⟨rfl,m,h⟩
  rintro (⟨rfl,m,h⟩|⟨rfl,m,h⟩)
  · exact .inl ⟨u,m,c,h,rfl,rfl,rfl⟩
  exact .inr ⟨v,m,c,h,rfl,rfl,rfl⟩

private theorem order (x u v : M) (xs : List M) :
    [u,v].Sublist (x :: xs) ↔ [u,v].Sublist xs ∨ u = x ∧ v ∈ xs := by
  rw [List.sublist_cons_iff]
  simp only [List.cons.injEq]
  refine or_congr_right ⟨?_,?_⟩
  · rintro ⟨_,⟨e,rfl⟩,h⟩
    exact ⟨e,List.singleton_sublist.mp h⟩
  rintro ⟨e,m⟩
  exact ⟨_,⟨e,rfl⟩,List.singleton_sublist.mpr m⟩

/-- Independent specification by order of addresses, including
a single forward self contact on each address. -/
theorem complete (xs : List M) (u v : M) (c : C) :
    (u,v,c) ∈ menu f b xs ↔
      (u = v ∧ u ∈ xs ∧ c ∈ f) ∨ ([v,u].Sublist xs ∧ c ∈ f) ∨
      ([u,v].Sublist xs ∧ c ∈ b) := by
  induction xs with
  | nil => simp [menu]
  | cons x xs ih =>
    rw [menu,List.mem_append,ih,contact,order,order,List.mem_cons]
    constructor
    · rintro ((⟨h,m,g⟩|⟨p,g⟩|⟨p,g⟩)|⟨rfl,m,g⟩|⟨rfl,m,g⟩)
      · exact .inl ⟨h,.inr m,g⟩
      · exact .inr (.inl ⟨.inl p,g⟩)
      · exact .inr (.inr ⟨.inl p,g⟩)
      · rcases m with e|m
        · exact .inl ⟨e,.inl e,g⟩
        exact .inr (.inl ⟨.inr ⟨rfl,m⟩,g⟩)
      exact .inr (.inr ⟨.inr ⟨rfl,m⟩,g⟩)
    rintro (⟨rfl,e|m,g⟩|⟨p|⟨e,m⟩,g⟩|⟨p|⟨e,m⟩,g⟩)
    · exact .inr (.inl ⟨e,.inl e,g⟩)
    · exact .inl (.inl ⟨rfl,m,g⟩)
    · exact .inl (.inr (.inl ⟨p,g⟩))
    · exact .inr (.inl ⟨e,.inr m,g⟩)
    · exact .inl (.inr (.inr ⟨p,g⟩))
    exact .inr (.inr ⟨e,m,g⟩)

private theorem ends (xs : List M) {u v : M} {c : C} (h : (u,v,c) ∈ menu f b xs) :
    u ∈ xs ∧ v ∈ xs := by
  rcases (complete ..).mp h with ⟨rfl,m,_⟩|⟨p,_⟩|⟨p,_⟩
  · exact ⟨m,m⟩
  · exact ⟨p.subset (by simp),p.subset (by simp)⟩
  exact ⟨p.subset (by simp),p.subset (by simp)⟩

/-- Removing just the contacts incident to the new address undoes
the extension. There is no stored length for the former menu. -/
def retract [DecidableEq M] (x : M) (l : List (Report M C)) :=
  l.filter (fun m => decide (m.1 ≠ x ∧ m.2.1 ≠ x))

theorem undo [DecidableEq M] {x : M} {xs : List M} (fresh : x ∉ xs) :
    retract x (menu f b (x :: xs)) = menu f b xs := by
  have keep : retract x (menu f b xs) = menu f b xs := by
    apply List.filter_eq_self.mpr
    rintro ⟨u,v,c⟩ m
    obtain ⟨s,t⟩ := ends f b _ m
    exact decide_eq_true ⟨fun h => fresh (h ▸ s),fun h => fresh (h ▸ t)⟩
  have erase (l : List (Report M C)) (sub : l ⊆ layer f b x xs) : retract x l = [] := by
    induction l with
    | nil => rfl
    | cons m l ih =>
      obtain ⟨u,v,c⟩ := m
      have e := ih fun _ h => sub (.tail _ h)
      unfold retract at e ⊢
      rw [List.filter_cons,e]
      rcases (contact ..).mp (sub (.head _)) with ⟨rfl,_⟩|⟨rfl,_⟩ <;>
        simp
  unfold retract at *
  rw [menu,List.filter_append,keep,erase _ (fun _ h => h),List.append_nil]

private theorem across {xs : List M} {cs : List C} (a : xs.Nodup) (d : cs.Nodup)
    (emit : M → C → R) (sep : ∀ i j c e, emit i c = emit j e → i = j ∧ c = e) :
    (xs.flatMap (fun i => cs.map (emit i))).Nodup := by
  apply List.pairwise_flatMap.mpr
  refine ⟨fun i _ => List.pairwise_map.mpr (d.imp (fun ne eq => ne (sep i i _ _ eq).2)),
    a.imp ?_⟩
  intro i j ne u m v n eq
  obtain ⟨c,_,rfl⟩ := List.mem_map.mp m
  obtain ⟨e,_,rfl⟩ := List.mem_map.mp n
  exact ne (sep i j c e eq).1

variable {f b} {xs : List M} (forward : f.Nodup) (backward : b.Nodup) (once : xs.Nodup)
include forward backward once in
theorem distinct : (menu f b xs).Nodup := by
  induction xs with
  | nil => exact .nil
  | cons x xs ih =>
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp once
    rw [menu,List.nodup_append]
    refine ⟨ih tail,?_,?_⟩
    · rw [layer,List.nodup_append]
      refine ⟨across once forward _ (by simp),across tail backward _ (by simp),?_⟩
      intro u h v k eq
      obtain ⟨i,_,m⟩ := List.mem_flatMap.mp h
      obtain ⟨j,n,t⟩ := List.mem_flatMap.mp k
      obtain ⟨c,_,rfl⟩ := List.mem_map.mp m
      obtain ⟨d,_,rfl⟩ := List.mem_map.mp t
      exact fresh ((Prod.mk.inj (Prod.mk.inj eq).2).1.symm ▸ n)
    rintro ⟨u,v,c⟩ h _ m rfl
    obtain ⟨s,t⟩ := ends f b _ h
    rcases (contact ..).mp m with ⟨rfl,_⟩|⟨rfl,_⟩
    · exact fresh t
    exact fresh s

theorem gain (f b : List C) (x : M) (xs : List M) :
    (layer f b x xs).length = f.length + xs.length * (f.length + b.length) := by
  simp only [layer,List.length_append,List.length_flatMap,List.length_map,
    List.map_const',List.sum_replicate_nat,List.length_cons,Nat.succ_mul,Nat.mul_add]
  omega

/-- The triangular term counts earlier partners over all pushes. -/
theorem size (f b : List C) (xs : List M) :
    ((menu f b xs).length : Int) =
      (xs.length : Int)*f.length + Capacity.pairs xs.length*((f.length:Int)+b.length) := by
  induction xs with
  | nil => simp [menu,Capacity.pairs,Capacity.total]
  | cons x xs ih =>
    rw [menu,List.length_append,gain,List.length_cons,Int.natCast_add,ih]
    unfold Capacity.pairs
    rw [Capacity.total]
    simp only [Int.natCast_add,Int.natCast_mul,Int.natCast_one,Int.add_mul,Int.one_mul]
    omega

/-- For an independently tested port this push construction realizes
its required count on every repetition. No routing law enters the construction. -/
theorem matchesPort {A : Type} {q : List A → Int} (h : Routing q)
    (x u : List A) (back : WordResponse.Undo q x u) (switch : Hidden q x u)
    (f b : List C) (a : (f.length : Int) = q x) (d : (b.length : Int) = q u)
    (xs : List M) :
    ((menu f b xs).length : Int) = Capacity.series q x xs.length := by
  rw [size,a,d,Capacity.prediction x u h back switch]

inductive Query (M C : Type) where
  | start (x : M)
  | finish (x : M)
  | colour (c : C)

variable [DecidableEq M] [DecidableEq C]

def answer (m : Report M C) : Query M C → Bool
  | .start x => decide (m.1 = x)
  | .finish x => decide (m.2.1 = x)
  | .colour c => decide (m.2.2 = c)

/-- Produce a single field test witnessing the distinction. -/
theorem separate {m n : Report M C} (ne : m ≠ n) :
    ∃ t, answer m t = true ∧ answer n t = false := by
  by_cases s : n.1 = m.1
  · by_cases t : n.2.1 = m.2.1
    · have u : n.2.2 ≠ m.2.2 := fun e => ne (Prod.ext s (Prod.ext t e)).symm
      exact ⟨.colour m.2.2,by simp [answer],by simp [answer,u]⟩
    exact ⟨.finish m.2.1,by simp [answer],by simp [answer,t]⟩
  exact ⟨.start m.1,by simp [answer],by simp [answer,s]⟩

def Correct (l : List (Report M C)) (write : Report M C → R) (read : R → Query M C → Bool) :=
  ∀ m ∈ l, ∀ t, read (write m) t = answer m t

include forward backward once in
theorem records {write : Report M C → R} {read : R → Query M C → Bool}
    (ok : Correct (menu f b xs) write read) : ((menu f b xs).map write).Nodup := by
  apply List.pairwise_map.mpr
  apply (distinct forward backward once).imp_of_mem
  intro m n h k ne same
  obtain ⟨t,u,v⟩ := separate ne
  have s := ok m h t
  rw [same,ok n k,u,v] at s
  contradiction

include forward backward once in
theorem minimum {write : Report M C → R} {read : R → Query M C → Bool}
    (ok : Correct (menu f b xs) write read)
    (slots : List R) (hit : ∀ m ∈ menu f b xs, write m ∈ slots) :
    (menu f b xs).length ≤ slots.length := by
  have inc : (menu f b xs).map write ⊆ slots := by
    intro r hr
    obtain ⟨m,h,rfl⟩ := List.mem_map.mp hr
    exact hit m h
  have bound := ChangeSpectrum.Gap.subsetLength (records forward backward once ok) inc
  rwa [List.length_map] at bound


private theorem index {X : Type} [DecidableEq X] {x : X} {l : List X} (h : x ∈ l) (r : List X) :
    l.idxOf x < l.length ∧ (l ++ r).idxOf x = l.idxOf x := by
  induction l with
  | nil => exact False.elim (List.not_mem_nil h)
  | cons y l ih =>
    by_cases eq : y = x
    · subst y
      simp
    obtain ⟨lt,e⟩ := ih ((List.mem_cons.mp h).resolve_left (Ne.symm eq))
    rw [List.cons_append,List.idxOf_cons,List.idxOf_cons,List.length_cons]
    simp only [beq_iff_eq,eq,↓reduceIte,e]
    exact ⟨Nat.succ_lt_succ lt,trivial⟩

/-- The first location of an old record never changes. -/
theorem stable (f b : List C) (xs ys : List M) {m : Report M C} (h : m ∈ menu f b xs) :
    (menu f b (ys ++ xs)).idxOf m = (menu f b xs).idxOf m := by
  obtain ⟨r,e⟩ := growth f b xs ys
  rw [← e]
  exact (index h r).2

def Fits (l : List (Report M C)) (k : Nat) :=
  ∃ (write : Report M C → Nat) (read : Nat → Query M C → Bool),
    Correct l write read ∧ ∀ m ∈ l, write m < k

theorem attain (l : List (Report M C)) (k : Nat) (room : l.length ≤ k) : Fits l k := by
  refine ⟨fun m => l.idxOf m,fun i t => (l[i]?.map (fun m => answer m t)).getD false,
    ?_, fun _ h => Nat.lt_of_lt_of_le (index h []).1 room⟩
  intro m h t
  have pos := (index h []).1
  dsimp only
  rw [List.getElem?_eq_getElem pos,List.getElem_idxOf pos]
  rfl

include forward backward once in
theorem sharp (k : Nat) :
    Fits (menu f b xs) k ↔
      (xs.length : Int)*f.length + Capacity.pairs xs.length*((f.length:Int)+b.length) ≤ k := by
  rw [← size,Int.ofNat_le]
  refine ⟨?_,attain _ k⟩
  rintro ⟨_,_,ok,bound⟩
  have h := minimum forward backward once ok (List.range k)
    (fun m t => List.mem_range.mpr (bound m t))
  rwa [List.length_range] at h

/-- Consecutive addresses and colours realize every pair of finite
palettes, including zero. Address n is added last at step n+1. -/
def board (a b n : Nat) := menu (List.range a) (List.range b) (List.range n).reverse

theorem push (a b n : Nat) : board a b (n+1) =
    board a b n ++ layer (List.range a) (List.range b) n (List.range n).reverse := by
  unfold board
  rw [List.range_succ,List.reverse_append]
  rfl

theorem pop (a b n : Nat) : retract n (board a b (n+1)) = board a b n := by
  unfold board
  rw [List.range_succ,List.reverse_append]
  exact undo _ _ (by simp)

private theorem rangeOnce (n : Nat) : (List.range n).Nodup := by
  induction n with
  | zero => exact .nil
  | succ n ih =>
    rw [List.range_succ,List.nodup_append]
    exact ⟨ih,by simp,by simp; omega⟩

theorem budget (a b n k : Nat) :
    Fits (board a b n) k ↔ (n:Int)*a + Capacity.pairs n*((a:Int)+b) ≤ k := by
  have nd : (List.range n).reverse.Nodup :=
    List.pairwise_reverse.mpr ((rangeOnce n).imp (fun ne => Ne.symm ne))
  simpa only [board,List.length_reverse,List.length_range] using
    sharp (rangeOnce a) (rangeOnce b) nd k

#print axioms growth
#print axioms complete
#print axioms undo
#print axioms distinct
#print axioms size
#print axioms matchesPort
#print axioms minimum
#print axioms stable
#print axioms sharp
#print axioms pop
#print axioms budget
end OperationalNetwork.Bell.Birth

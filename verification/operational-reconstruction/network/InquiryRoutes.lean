import Std
set_option autoImplicit false

/-! An edge certifies a pure exchange in every Boolean context. Edge
words run left to right. A position moves forward under the word, while
the value read at a destination comes from the inverse image. -/
namespace OperationalNetwork.Inquiry.Routes

abbrev Word (V : Type) := List (V × V)
variable {V A : Type} {E : V → V → Prop} {i j k : V} {w z : Word V} {xs ys : List V}

def Valid (E : V → V → Prop) (w : Word V) := ∀ p ∈ w, E p.1 p.2

theorem Valid.nil : Valid E [] := fun _ h => False.elim (List.not_mem_nil h)

theorem Valid.append (h : Valid E w) (g : Valid E z) : Valid E (w ++ z) := by
  intro p hp
  exact (List.mem_append.mp hp).elim (h p) (g p)

theorem Valid.reverse (h : Valid E w) : Valid E w.reverse :=
  fun p hp => h p (List.mem_reverse.mp hp)

/-- An exchange works in both directions even if E records only one
orientation of the physical connection. -/
inductive Reach (E : V → V → Prop) : V → V → Prop
  | refl {i : V} : Reach E i i
  | edge {i j : V} (e : E i j) : Reach E i j
  | symm {i j : V} (h : Reach E i j) : Reach E j i
  | trans {i j k : V} (h : Reach E i j) (g : Reach E j k) : Reach E i k

inductive Linked (E : V → V → Prop) : List V → List V → Prop
  | nil : Linked E [] []
  | cons {i j : V} {xs ys : List V} (head : Reach E i j) (tail : Linked E xs ys) :
      Linked E (i :: xs) (j :: ys)

theorem linked_iff (E : V → V → Prop) (xs ys : List V) :
    Linked E xs ys ↔ xs.length = ys.length ∧
      ∀ n (hx : n < xs.length) (hy : n < ys.length), Reach E xs[n] ys[n] := by
  constructor
  · intro h
    induction h with
    | nil => exact ⟨rfl,fun n hn => False.elim (Nat.not_lt_zero n hn)⟩
    | cons head _ ih =>
      refine ⟨congrArg Nat.succ ih.1,?_⟩
      rintro (_|n) hx hy
      · exact head
      exact ih.2 n (Nat.lt_of_succ_lt_succ hx) (Nat.lt_of_succ_lt_succ hy)
  rintro ⟨same,each⟩
  induction xs generalizing ys with
  | nil =>
    rw [List.length_eq_zero_iff.mp same.symm]
    exact .nil
  | cons x xs ih =>
    cases ys with
    | nil => cases same
    | cons y ys =>
      exact .cons (each 0 (Nat.succ_pos _) (Nat.succ_pos _))
        (ih ys (Nat.succ.inj same) fun n hx hy => each (n+1) (Nat.succ_lt_succ hx) (Nat.succ_lt_succ hy))

variable [DecidableEq V]

def swap (i j k : V) := if k = i then j else if k = j then i else k

theorem swap_left (i j : V) : swap i j i = j := by simp [swap]

theorem swap_right (i j : V) : swap i j j = i := by
  by_cases e : j = i
  · rw [e,swap_left]
  simp only [swap,e,↓reduceIte]

theorem swap_away (hi : k ≠ i) (hj : k ≠ j) : swap i j k = k := by
  simp only [swap,hi,hj,↓reduceIte]

theorem swap_self (i k : V) : swap i i k = k := by
  by_cases h : k = i
  · rw [h,swap_left]
  exact swap_away h h

theorem swap_symm (i j k : V) : swap i j k = swap j i k := by
  by_cases a : k = i
  · rw [a,swap_left,swap_right]
  by_cases b : k = j
  · rw [b,swap_right,swap_left]
  rw [swap_away a b,swap_away b a]

theorem swap_twice (i j k : V) : swap i j (swap i j k) = k := by
  by_cases a : k = i
  · rw [a,swap_left,swap_right]
  by_cases b : k = j
  · rw [b,swap_right,swap_left]
  rw [swap_away a b,swap_away a b]

private theorem conjugate (ki : k ≠ i) (kj : k ≠ j) (x : V) :
    swap i j (swap j k (swap i j x)) = swap i k x := by
  by_cases a : x = i
  · rw [a,swap_left,swap_left,swap_away ki kj,swap_left]
  by_cases b : x = k
  · rw [b,swap_away ki kj,swap_right,swap_right,swap_right]
  have ne : swap i j x ≠ j := fun h =>
    a ((swap_twice i j x).symm.trans ((congrArg (swap i j) h).trans (swap_right i j)))
  have nk : swap i j x ≠ k := fun h =>
    b ((swap_twice i j x).symm.trans ((congrArg (swap i j) h).trans (swap_away ki kj)))
  rw [swap_away ne nk,swap_twice,swap_away a b]

def forward : Word V → V → V
  | [], x => x
  | (i,j) :: w, x => forward w (swap i j x)

def backward (w : Word V) (i : V) := forward w.reverse i
def permute (w : Word V) (x : V → Bool) (i : V) := x (backward w i)

theorem forward_append (w z : Word V) (i : V) :
    forward (w ++ z) i = forward z (forward w i) := by
  induction w generalizing i with
  | nil => rfl
  | cons e w ih => exact ih _

theorem backward_forward (w : Word V) (i : V) : backward w (forward w i) = i := by
  unfold backward
  induction w generalizing i with
  | nil => rfl
  | cons e w ih =>
    simp only [List.reverse_cons,forward_append,forward,ih,swap_twice]

theorem forward_backward (w : Word V) (i : V) : forward w (backward w i) = i := by
  have h := backward_forward w.reverse i
  rw [backward,List.reverse_reverse] at h
  exact h

theorem forward_injective (w : Word V) : Function.Injective (forward w) := by
  intro i j e
  exact (backward_forward w i).symm.trans
    ((congrArg (backward w) e).trans (backward_forward w j))

theorem read_forward (w : Word V) (x : V → Bool) (i : V) :
    permute w x (forward w i) = x i := by
  rw [permute,backward_forward]

theorem permute_append (w z : Word V) (x : V → Bool) :
    permute (w ++ z) x = permute z (permute w x) := by
  funext i
  simp only [permute,backward,List.reverse_append,forward_append]

theorem permute_reverse (w : Word V) (x : V → Bool) :
    permute w.reverse (permute w x) = x := by
  funext i
  rw [permute,backward,List.reverse_reverse,read_forward]

theorem Valid.reach (ok : Valid E w) (x : V) : Reach E x (forward w x) := by
  induction w generalizing x with
  | nil => exact .refl
  | cons e w ih =>
    have edge : Reach E e.1 e.2 := .edge (ok e List.mem_cons_self)
    have first : Reach E x (swap e.1 e.2 x) := by
      by_cases a : x = e.1
      · rw [a,swap_left]; exact edge
      by_cases b : x = e.2
      · rw [b,swap_right]; exact edge.symm
      rw [swap_away a b]
      exact .refl
    exact first.trans (ih (fun p hp => ok p (List.mem_cons_of_mem _ hp)) _)

/-- First find a word that transports just the requested position,
without any promises about the other positions. -/
theorem Reach.travel (h : Reach E i j) :
    ∃ w : Word V, Valid E w ∧ forward w i = j := by
  induction h with
  | refl => exact ⟨[],.nil,rfl⟩
  | @edge i j e =>
    refine ⟨[(i,j)],?_,swap_left i j⟩
    intro p hp
    rw [List.mem_singleton.mp hp]
    exact e
  | symm _ ih =>
    obtain ⟨w,ok,eq⟩ := ih
    refine ⟨w.reverse,ok.reverse,?_⟩
    rw [← eq]
    exact backward_forward _ _
  | trans _ _ ab bc =>
    obtain ⟨u,hu,a⟩ := ab
    obtain ⟨v,hv,b⟩ := bc
    exact ⟨u ++ v,hu.append hv,by rw [forward_append,a,b]⟩

private theorem moved (h : swap i j k ≠ k) (x : V) :
    swap i j x = swap k (swap i j k) x := by
  by_cases a : k = i
  · rw [a,swap_left]
  by_cases b : k = j
  · rw [b,swap_right,swap_symm]
  exact False.elim (h (swap_away a b))

/-- Keep the destination of one position. Ignore irrelevant edges and
loops. Conjugating the remaining pure exchange by the first edge restores
the intermediate position. The output uses only edges of the input. -/
def isolate : Word V → V → Word V
  | [], _ => []
  | e :: w, i =>
    let j := swap e.1 e.2 i
    let k := forward w j
    if k = i then []
    else if j = i then isolate w i
    else if k = j then [e]
    else [e] ++ isolate w j ++ [e]

theorem Valid.isolated (ok : Valid E w) (i : V) :
    Valid E (isolate w i) ∧ (isolate w i).length ≤ 2*w.length-1 ∧
    ∀ x, forward (isolate w i) x = swap i (forward w i) x := by
  induction w generalizing i with
  | nil => exact ⟨.nil,Nat.le_refl _,fun x => (swap_self _ x).symm⟩
  | cons e w ih =>
    have edge : Valid E [e] := by
      intro p hp
      rw [List.mem_singleton.mp hp]
      exact ok e List.mem_cons_self
    have tail : Valid E w := fun q h => ok q (List.mem_cons_of_mem _ h)
    let j := swap e.1 e.2 i
    let k := forward w j
    have dest : forward (e :: w) i = k := rfl
    have splitWord : isolate (e :: w) i = if k = i then [] else if j = i then isolate w i
        else if k = j then [e] else [e] ++ isolate w j ++ [e] := by rw [isolate]
    rw [dest,List.length_cons,splitWord]
    by_cases loop : k = i
    · rw [ite_eq_left loop,loop]
      exact ⟨.nil,Nat.zero_le _,fun x => (swap_self _ x).symm⟩
    rw [ite_eq_right loop]
    by_cases idle : j = i
    · obtain ⟨valid,len,eq⟩ := ih tail i
      have stop : k = forward w i := congrArg (forward w) idle
      rw [ite_eq_left idle,stop]
      exact ⟨valid,by omega,eq⟩
    have one : ∀ x, forward [e] x = swap i j x := moved idle
    rw [ite_eq_right idle]
    by_cases last : k = j
    · rw [ite_eq_left last,last]
      exact ⟨edge,by simp only [List.length_cons,List.length_nil]; omega,one⟩
    rw [ite_eq_right last]
    obtain ⟨valid,len,eq⟩ := ih tail j
    have pos : 0 < w.length := by
      apply Nat.pos_of_ne_zero
      intro z
      apply last
      unfold k
      rw [List.length_eq_zero_iff.mp z]
      rfl
    refine ⟨(edge.append valid).append edge,?_,fun x => ?_⟩
    · simp only [List.length_append,List.length_cons,List.length_nil]
      omega
    rw [forward_append,forward_append,one,eq,one]
    exact conjugate loop last x

theorem Reach.exchange (h : Reach E i j) :
    ∃ w : Word V, Valid E w ∧ ∀ x, forward w x = swap i j x := by
  obtain ⟨w,ok,hit⟩ := h.travel
  obtain ⟨valid,_,eq⟩ := ok.isolated i
  rw [hit] at eq
  exact ⟨_,valid,eq⟩

theorem exchange_iff (E : V → V → Prop) (i j : V) :
    (∃ w : Word V, Valid E w ∧ ∀ x, forward w x = swap i j x) ↔ Reach E i j := by
  constructor
  · rintro ⟨w,ok,eq⟩
    have h := ok.reach i
    rwa [eq,swap_left] at h
  exact Reach.exchange

theorem map_append (w z : Word V) (xs : List V) :
    xs.map (forward (w ++ z)) = (xs.map (forward w)).map (forward z) := by
  rw [List.map_map]
  exact List.map_congr_left fun i _ => forward_append w z i

theorem Valid.linked (ok : Valid E w) (xs : List V) :
    Linked E xs (xs.map (forward w)) := by
  induction xs with
  | nil => exact .nil
  | cons i xs ih => exact .cons (ok.reach i) ih

/-- Route the tail first. Its occupied destinations contain neither the
head's new position (by injectivity) nor its requested destination (by
distinctness). A final pure exchange therefore preserves the whole tail.
No position outside the two lists needs to stay empty. -/
theorem Linked.route (h : Linked E xs ys) (hx : xs.Nodup) (hy : ys.Nodup) :
    ∃ w : Word V, Valid E w ∧ xs.map (forward w) = ys ∧
      ∀ k, k ∉ xs → k ∉ ys → forward w k = k := by
  induction h with
  | nil => exact ⟨[],.nil,rfl,fun _ _ _ => rfl⟩
  | @cons i j xs ys head _ ih =>
    obtain ⟨freshX,dx⟩ := List.nodup_cons.mp hx
    obtain ⟨freshY,dy⟩ := List.nodup_cons.mp hy
    obtain ⟨w,hw,tail,fixed⟩ := ih dx dy
    have free : forward w i ∉ ys := by
      rw [← tail]
      intro mem
      obtain ⟨x,hx,e⟩ := List.mem_map.mp mem
      exact freshX (forward_injective w e ▸ hx)
    obtain ⟨z,hz,eq⟩ := ((hw.reach i).symm.trans head).exchange
    refine ⟨w ++ z,hw.append hz,?_,?_⟩
    · rw [map_append,List.map_cons,tail,List.map_cons,eq,swap_left]
      have same : ys.map (forward z) = ys.map id := by
        apply List.map_congr_left
        intro k hk
        rw [eq]
        exact swap_away (fun e => free (e ▸ hk)) (fun e => freshY (e ▸ hk))
      rw [same,List.map_id]
    intro k outsideX outsideY
    have fx := fixed k (fun e => outsideX (List.mem_cons_of_mem _ e))
      (fun e => outsideY (List.mem_cons_of_mem _ e))
    have left : forward w k ≠ forward w i := fun e =>
      outsideX (List.mem_cons.mpr (.inl (forward_injective w e)))
    have right : forward w k ≠ j := fun e =>
      outsideY (List.mem_cons.mpr (.inl (fx.symm.trans e)))
    rw [forward_append,eq,swap_away left right,fx]

theorem route_iff (E : V → V → Prop) (hx : xs.Nodup) (hy : ys.Nodup) :
    (∃ w : Word V, Valid E w ∧ xs.map (forward w) = ys) ↔ Linked E xs ys := by
  constructor
  · rintro ⟨w,ok,rfl⟩
    exact ok.linked xs
  intro h
  obtain ⟨w,ok,eq,_⟩ := h.route hx hy
  exact ⟨w,ok,eq⟩

/-- Tests on all Boolean inputs determine the ordered sources, even
when there are infinitely many other positions. -/
private theorem separate (h : ∀ x : V → Bool, xs.map x = ys.map x) : xs = ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons => cases h (fun _ => false)
  | cons i xs ih =>
    cases ys with
    | nil => cases h (fun _ => false)
    | cons j ys =>
      have hit := (List.cons.inj (h (fun k => decide (k = i)))).1
      have eq : j = i := of_decide_eq_true (hit.symm.trans (decide_eq_true rfl))
      have rest := ih (ys := ys) (fun x => (List.cons.inj (h x)).2)
      rw [eq,rest]

def Carries (f : (V → Bool) → V → Bool) (xs ys : List V) :=
  ∀ x : V → Bool, ys.map (f x) = xs.map x

theorem carries_iff (w : Word V) (xs ys : List V) :
    Carries (permute w) xs ys ↔ xs.map (forward w) = ys := by
  constructor
  · intro h
    apply separate
    intro x
    have test := h (x ∘ forward w)
    have restore : permute w (x ∘ forward w) = x := by
      funext i
      rw [permute,Function.comp_apply,forward_backward]
    rw [List.map_map,← test,restore]
  rintro rfl x
  rw [List.map_map]
  exact List.map_congr_left fun i _ => read_forward w x i

theorem transport_iff (E : V → V → Prop) (hx : xs.Nodup) (hy : ys.Nodup) :
    (∃ w : Word V, Valid E w ∧ Carries (permute w) xs ys) ↔ Linked E xs ys := by
  simp only [carries_iff,route_iff E hx hy]

/-- A test on one marked source suffices to identify the preimage of
each position. This also checks the direction of the word. -/
theorem pure_iff (w : Word V) (i j : V) :
    (∀ x k, permute w x k = x (swap i j k)) ↔ ∀ k, forward w k = swap i j k := by
  constructor
  · intro h k
    have e := h (fun l => decide (l = k)) (forward w k)
    rw [read_forward] at e
    have hit : swap i j (forward w k) = k := of_decide_eq_true (e.symm.trans (decide_eq_true rfl))
    exact (swap_twice i j (forward w k)).symm.trans (congrArg (swap i j) hit)
  intro h x k
  have e := h (backward w k)
  rw [forward_backward] at e
  exact congrArg x ((swap_twice i j (backward w k)).symm.trans (congrArg (swap i j) e.symm))

theorem pure_exchange_iff (E : V → V → Prop) (i j : V) :
    (∃ w : Word V, Valid E w ∧ ∀ x k, permute w x k = x (swap i j k)) ↔ Reach E i j := by
  simp only [pure_iff,exchange_iff]

/-! Realization by the underlying actions. The alphabet can include
actions that do not themselves permute the ports. -/

def run (act : A → (V → Bool) → V → Bool) : List A → (V → Bool) → V → Bool
  | [], x => x
  | a :: cmd, x => run act cmd (act a x)

omit [DecidableEq V] in
theorem run_append (act : A → (V → Bool) → V → Bool) (s t : List A) (x : V → Bool) :
    run act (s ++ t) x = run act t (run act s x) := by
  induction s generalizing x with
  | nil => rfl
  | cons a s ih => exact ih _

def Primitive (act : A → (V → Bool) → V → Bool) (i j : V) :=
  ∃ a, ∀ x k, act a x k = x (swap i j k)

def Available (act : A → (V → Bool) → V → Bool) (i j : V) :=
  ∃ cmd, ∀ x k, run act cmd x k = x (swap i j k)

variable {act : A → (V → Bool) → V → Bool}

theorem primitive_basis (act : A → (V → Bool) → V → Bool) :
    ∀ i j, Primitive act i j → Available act i j := by
  rintro i j ⟨a,h⟩
  exact ⟨[a],h⟩

/-- Compile a finite edge word by collecting one witness per occurrence.
No global selection of representatives for E is required. -/
theorem compile (basis : ∀ i j, E i j → Available act i j) (ok : Valid E w) :
    ∃ cmd, ∀ x, run act cmd x = permute w x := by
  induction w with
  | nil => exact ⟨[],fun _ => rfl⟩
  | cons p w ih =>
    obtain ⟨s,hs⟩ := basis p.1 p.2 (ok p List.mem_cons_self)
    obtain ⟨t,ht⟩ := ih (fun q h => ok q (List.mem_cons_of_mem _ h))
    refine ⟨s ++ t,fun x => ?_⟩
    have eq : run act s x = permute [p] x := funext (hs x)
    rw [run_append,eq,ht]
    exact (permute_append [p] w x).symm

/-- To undo a compiled permutation, reverse the exchanges and compile
them again. The actions inside one exchange need not be reversible. -/
theorem compile_inverse (basis : ∀ i j, E i j → Available act i j) (ok : Valid E w) :
    ∃ s t, (∀ x, run act s x = permute w x) ∧ (∀ x, run act t x = permute w.reverse x) ∧
      (∀ x, run act t (run act s x) = x) ∧ (∀ x, run act s (run act t x) = x) := by
  obtain ⟨s,hs⟩ := compile basis ok
  obtain ⟨t,ht⟩ := compile basis ok.reverse
  refine ⟨s,t,hs,ht,fun x => ?_,fun x => ?_⟩
  · rw [hs,ht,permute_reverse]
  rw [ht,hs]
  simpa only [List.reverse_reverse] using permute_reverse w.reverse x

theorem Reach.available (h : Reach E i j) (basis : ∀ x y, E x y → Available act x y) :
    Available act i j := by
  obtain ⟨w,ok,eq⟩ := h.exchange
  obtain ⟨cmd,works⟩ := compile basis ok
  refine ⟨cmd,fun x k => ?_⟩
  rw [works]
  exact (pure_iff w i j).mpr eq x k

theorem reach_available (act : A → (V → Bool) → V → Bool) (i j : V) :
    Reach (Available act) i j ↔ Available act i j :=
  ⟨fun h => h.available (fun _ _ e => e),Reach.edge⟩

theorem Linked.realize (h : Linked E xs ys) (hx : xs.Nodup) (hy : ys.Nodup)
    (basis : ∀ i j, E i j → Available act i j) :
    ∃ cmd, Carries (run act cmd) xs ys ∧
      ∀ x k, k ∉ xs → k ∉ ys → run act cmd x k = x k := by
  obtain ⟨w,ok,eq,fix⟩ := h.route hx hy
  obtain ⟨cmd,works⟩ := compile basis ok
  refine ⟨cmd,?_,?_⟩
  · rw [funext works]
    exact (carries_iff w xs ys).mpr eq
  intro x k a b
  rw [works]
  exact (congrArg (permute w x) (fix k a b).symm).trans (read_forward w x k)

/-- The converse requires the actions being considered to lie in the
exchange closure. Each can be a whole word rather than a single edge. -/
def Generated (E : V → V → Prop) (act : A → (V → Bool) → V → Bool) :=
  ∀ a, ∃ w, Valid E w ∧ ∀ x, act a x = permute w x

theorem generated_of_edges
    (only : ∀ a, ∃ i j, E i j ∧ ∀ x k, act a x k = x (swap i j k)) :
    Generated E act := by
  intro a
  obtain ⟨i,j,e,h⟩ := only a
  refine ⟨[(i,j)],?_,fun x => funext (h x)⟩
  intro p hp
  rw [List.mem_singleton.mp hp]
  exact e

theorem Generated.word (h : Generated E act) (cmd : List A) :
    ∃ w, Valid E w ∧ ∀ x, run act cmd x = permute w x := by
  induction cmd with
  | nil => exact ⟨[],.nil,fun _ => rfl⟩
  | cons a cmd ih =>
    obtain ⟨w,hw,eq⟩ := h a
    obtain ⟨z,hz,rest⟩ := ih
    refine ⟨w ++ z,hw.append hz,fun x => ?_⟩
    rw [run,eq,rest,permute_append]

theorem available_iff (basis : ∀ i j, E i j → Available act i j) (h : Generated E act)
    (i j : V) : Available act i j ↔ Reach E i j := by
  constructor
  · rintro ⟨cmd,hcmd⟩
    obtain ⟨w,ok,eq⟩ := h.word cmd
    rw [funext eq] at hcmd
    exact (pure_exchange_iff E i j).mp ⟨w,ok,hcmd⟩
  exact fun path => path.available basis

theorem realization_iff (basis : ∀ i j, E i j → Available act i j) (h : Generated E act)
    (hx : xs.Nodup) (hy : ys.Nodup) :
    (∃ cmd, Carries (run act cmd) xs ys) ↔ Linked E xs ys := by
  constructor
  · rintro ⟨cmd,hcmd⟩
    obtain ⟨w,ok,eq⟩ := h.word cmd
    rw [funext eq] at hcmd
    exact (transport_iff E hx hy).mp ⟨w,ok,hcmd⟩
  intro link
  obtain ⟨cmd,hcmd,_⟩ := link.realize hx hy basis
  exact ⟨cmd,hcmd⟩

namespace Examples

/-- Two successive exchanges on three occupied positions form a cycle.
Isolating the first source instead exchanges the ends of this same path. -/
theorem occupied :
    let w : Word (Fin 3) := [(0,1),(1,2)]
    [0,1,2].map (forward w) = [2,0,1] ∧
    [0,1,2].map (forward (isolate w 0)) = [2,1,0] := by
  exact ⟨rfl,rfl⟩

def mixed (move : Bool) (x : Bool → Bool) (k : Bool) := !(x (if move then !k else k))

/-- Both commands complement the empty field. Neither is a primitive
exchange, but their composition exchanges the two positions. -/
theorem hidden :
    Available mixed false true ∧ ¬ Reach (Primitive mixed) false true := by
  have no (i j : Bool) : ¬ Primitive mixed i j := by
    rintro ⟨a,h⟩
    exact Bool.false_ne_true (h (fun _ => false) false).symm
  have same {i j : Bool} (h : Reach (Primitive mixed) i j) : i = j := by
    induction h with
    | refl => rfl
    | edge e => exact False.elim (no _ _ e)
    | symm _ ih => exact ih.symm
    | trans _ _ ih ik => exact ih.trans ik
  refine ⟨⟨[false,true],fun x k => ?_⟩,fun h => Bool.false_ne_true (same h)⟩
  cases k <;> simp [run,mixed,swap]

end Examples

#print axioms Valid.nil
#print axioms Valid.append
#print axioms Valid.reverse
#print axioms linked_iff
#print axioms swap_left
#print axioms swap_right
#print axioms swap_away
#print axioms swap_self
#print axioms swap_symm
#print axioms swap_twice
#print axioms conjugate
#print axioms forward_append
#print axioms backward_forward
#print axioms forward_backward
#print axioms forward_injective
#print axioms read_forward
#print axioms permute_append
#print axioms permute_reverse
#print axioms Valid.reach
#print axioms Reach.travel
#print axioms moved
#print axioms Valid.isolated
#print axioms Reach.exchange
#print axioms exchange_iff
#print axioms map_append
#print axioms Valid.linked
#print axioms Linked.route
#print axioms route_iff
#print axioms separate
#print axioms carries_iff
#print axioms transport_iff
#print axioms pure_iff
#print axioms pure_exchange_iff
#print axioms run_append
#print axioms primitive_basis
#print axioms compile
#print axioms compile_inverse
#print axioms Reach.available
#print axioms reach_available
#print axioms Linked.realize
#print axioms generated_of_edges
#print axioms Generated.word
#print axioms available_iff
#print axioms realization_iff
#print axioms Examples.occupied
#print axioms Examples.hidden
end OperationalNetwork.Inquiry.Routes

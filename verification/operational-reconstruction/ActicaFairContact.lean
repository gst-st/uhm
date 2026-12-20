import Std
set_option autoImplicit false

/-! An asynchronous source. Only completed actions count. The effect
predicate tests an executed edge, including its input and output.
A required port must recur after every finite prefix. There is no
bound on the gaps and no requirement to use a particular response.
All memory restricting future schedules must be in the state. -/

namespace UHM.FairContact

structure Source (X P : Type) where
  step : X → P → X → Prop
  effect : X → P → X → Prop

variable {X P : Type} (S : Source X P) (ports : List P)

def Quiet (x : X) (a : P) (y : X) := S.step x a y ∧ ¬ S.effect x a y

/-- A schedule of genuine completed calls witnessing perpetual silence. -/
def Silent (x : X) :=
  ∃ (s : Nat → X) (p : Nat → P), s 0 = x ∧
    (∀ n, Quiet S (s n) (p n) (s (n+1))) ∧
    ∀ a ∈ ports, ∀ n, ∃ m, n ≤ m ∧ p m = a

inductive Walk : X → List P → X → Prop where
  | stop (x) : Walk x [] x
  | push {x y z a w} : Quiet S x a y → Walk y w z → Walk x (a :: w) z

def Reach (x y : X) := ∃ w, Walk S x w y

/-- A block consumes at least one step, even for an empty obligation list. -/
def Block (x y : X) := ∃ w, Walk S x w y ∧ w ≠ [] ∧ ∀ a ∈ ports, a ∈ w

def Blocks : Nat → X → Prop
  | 0, _ => True
  | k+1, x => ∃ y, Block S ports x y ∧ Blocks k y

def Circuit (x : X) := ∃ y, Reach S x y ∧ Block S ports y y

variable {S ports} {x y z : X} {w v : List P}

theorem Walk.append (r : Walk S x w y) (s : Walk S y v z) : Walk S x (w ++ v) z := by
  induction r with
  | stop => exact s
  | push e _ ih => exact .push e (ih s)

theorem Block.extend (a : Block S ports x y) (b : Block S ports y z) :
    Block S ports x z := by
  obtain ⟨u,walk,nonempty,cover⟩ := a
  obtain ⟨v,next,_⟩ := b
  exact ⟨u ++ v,walk.append next,fun h => nonempty (List.append_eq_nil_iff.mp h).1,
    fun p mem => List.mem_append_left _ (cover p mem)⟩

private theorem enough (p : Nat → P) (again : ∀ a ∈ ports, ∀ n, ∃ m, n ≤ m ∧ p m = a) :
    ∃ k, 0 < k ∧ ∀ a ∈ ports, ∃ i, i < k ∧ p i = a := by
  induction ports with
  | nil => exact ⟨1,Nat.zero_lt_one,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons a ps ih =>
    obtain ⟨k,_,cover⟩ := ih (fun b mem => again b (.tail _ mem))
    obtain ⟨m,le,hit⟩ := again a (.head _) k
    refine ⟨m+1,Nat.zero_lt_succ _,?_⟩
    intro b mem
    rcases List.mem_cons.mp mem with rfl|rest
    · exact ⟨m,Nat.lt_succ_self _,hit⟩
    obtain ⟨i,lt,eq⟩ := cover b rest
    exact ⟨i,Nat.lt_succ_of_le (Nat.le_trans (Nat.le_of_lt lt) le),eq⟩

private theorem segment {s : Nat → X} {p : Nat → P}
    (k : Nat) (run : ∀ n, n < k → Quiet S (s n) (p n) (s (n+1))) :
    ∃ u, Walk S (s 0) u (s k) ∧ u.length = k ∧ ∀ i, i < k → p i ∈ u := by
  induction k with
  | zero => exact ⟨[],.stop _,rfl,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | succ k ih =>
    obtain ⟨u,walk,len,mem⟩ := ih (fun n lt => run n (Nat.lt_succ_of_lt lt))
    refine ⟨u ++ [p k],walk.append (.push (run k (Nat.lt_succ_self _)) (.stop _)),by simp [len],?_⟩
    intro i lt
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with prev|rfl
    · exact List.mem_append_left _ (mem i prev)
    exact List.mem_append_right _ (.head _)

theorem Silent.cut (h : Silent S ports x) (n : Nat) : Blocks S ports n x := by
  induction n generalizing x with
  | zero => exact trivial
  | succ n ih =>
    obtain ⟨s,p,rfl,run,again⟩ := h
    obtain ⟨k,pos,all⟩ := enough p again
    obtain ⟨u,walk,len,mem⟩ := segment (s := s) (p := p) (S := S) k (fun n _ => run n)
    refine ⟨s k,⟨u,walk,fun e => ?_,?_⟩,ih ⟨fun i => s (k+i),fun i => p (k+i),
      rfl,fun i => run (k+i),?_⟩⟩
    · exact Nat.ne_of_gt pos (len.symm.trans (congrArg List.length e))
    · intro a inside
      obtain ⟨i,lt,rfl⟩ := all a inside
      exact mem i lt
    intro a inside j
    obtain ⟨m,le,eq⟩ := again a inside (k+j)
    obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
    exact ⟨j+d,Nat.le_add_right _ _,by dsimp only; rw [← Nat.add_assoc]; exact eq⟩

private theorem split_list {xs : List X} (inside : x ∈ xs) :
    ∃ l : List X, l.length + 1 = xs.length ∧ ∀ u ∈ xs, u ≠ x → u ∈ l := by
  obtain ⟨l,r,join⟩ := List.append_of_mem inside
  refine ⟨l ++ r,by rw [join,List.length_append,List.length_append,List.length_cons,Nat.add_assoc],?_⟩
  rw [join]
  intro u mem diff
  rcases List.mem_append.mp mem with left|right
  · exact List.mem_append_left _ left
  exact List.mem_append_right _ ((List.mem_cons.mp right).resolve_left diff)

/-- Every removed state reaches the present endpoint through one
or more entire blocks. A repeated endpoint therefore closes a
nonempty walk covering every port. -/
private theorem visit [DecidableEq X] (rest : List X) {y : X} (here : Reach S x y)
    (seen : ∀ u, u ∉ rest → Reach S x u ∧ Block S ports u y)
    (steps : Blocks S ports rest.length y) : Circuit S ports x := by
  by_cases present : y ∈ rest
  · obtain ⟨l,len,keep⟩ := split_list present
    rw [← len] at steps
    obtain ⟨z,b,tail⟩ := steps
    have next : Reach S x z := by
      obtain ⟨u,r⟩ := here
      obtain ⟨v,h,_⟩ := b
      exact ⟨_,r.append h⟩
    refine visit l next ?_ tail
    intro u gone
    by_cases eq : u = y
    · subst u; exact ⟨here,b⟩
    obtain ⟨head,h⟩ := seen u fun mem => gone (keep _ mem eq)
    exact ⟨head,h.extend b⟩
  exact ⟨y,seen y present⟩
termination_by rest.length
decreasing_by exact Nat.lt_of_succ_le (Nat.le_of_eq len)

theorem circuit [DecidableEq X] (xs : List X) (full : ∀ a, a ∈ xs)
    (h : Blocks S ports xs.length x) : Circuit S ports x :=
  visit xs ⟨[],.stop _⟩ (fun a miss => False.elim (miss (full a))) h

/-- Extract a concrete state sequence from a finite proof. Its tail
after the last edge will never be read. -/
private theorem trace (walk : Walk S x w y) (d : P) :
    ∃ s : Nat → X, s 0 = x ∧ s w.length = y ∧
      ∀ n, n < w.length → Quiet S (s n) (w[n]?.getD d) (s (n+1)) := by
  induction walk with
  | stop x => exact ⟨fun _ => x,rfl,rfl,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | @push x y z a t e _ ih =>
    obtain ⟨s,start,last,steps⟩ := ih
    refine ⟨fun n => Nat.casesOn n x s,rfl,last,?_⟩
    intro n lt
    cases n with
    | zero => change Quiet S x a (s 0); rw [start]; exact e
    | succ i => exact steps i (Nat.lt_of_succ_lt_succ lt)

private theorem spin (loop : Block S ports x x) : Silent S ports x := by
  obtain ⟨u,r,nonempty,all⟩ := loop
  have pos := List.length_pos_iff.mpr nonempty
  let d := u[0]'pos
  obtain ⟨s,start,last,steps⟩ := trace r d
  have wraps (i : Nat) (le : i ≤ u.length) : s (i % u.length) = s i := by
    rcases Nat.lt_or_eq_of_le le with lt|rfl
    · rw [Nat.mod_eq_of_lt lt]
    rw [Nat.mod_self]
    exact start.trans last.symm
  refine ⟨fun i => s (i % u.length),fun i => u[i % u.length]?.getD d,?_,?_,?_⟩
  · dsimp only; rw [Nat.zero_mod]; exact start
  · intro n
    dsimp only
    rw [← Nat.mod_add_mod n u.length 1,wraps _ (Nat.mod_lt n pos)]
    exact steps _ (Nat.mod_lt n pos)
  intro a mem n
  obtain ⟨i,h,eq⟩ := List.getElem_of_mem (all a mem)
  refine ⟨i + u.length * n,Nat.le_trans (Nat.le_mul_of_pos_left _ pos) (Nat.le_add_left _ _),?_⟩
  dsimp only
  rw [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt h,List.getElem?_eq_getElem h]
  exact eq

theorem Circuit.run (h : Circuit S ports x) : Silent S ports x := by
  obtain ⟨y,⟨_,path⟩,loop⟩ := h
  have run := spin loop
  clear loop
  induction path with
  | stop => exact run
  | @push x y z a w e _ ih =>
    obtain ⟨s,p,start,steps,again⟩ := ih run
    refine ⟨fun n => Nat.casesOn n x s,fun n => Nat.casesOn n a p,rfl,?_,?_⟩
    · intro n
      cases n with
      | zero => change Quiet S x a (s 0); rw [start]; exact e
      | succ i => exact steps i
    intro b mem n
    obtain ⟨m,le,eq⟩ := again b mem n
    exact ⟨m+1,Nat.le_succ_of_le le,eq⟩

theorem silent_iff_circuit [DecidableEq X] (xs : List X) (full : ∀ a, a ∈ xs) :
    Silent S ports x ↔ Circuit S ports x :=
  ⟨fun h => circuit xs full (h.cut _),Circuit.run⟩

theorem silent_iff_blocks [DecidableEq X] (xs : List X) (full : ∀ a, a ∈ xs) :
    Silent S ports x ↔ Blocks S ports xs.length x :=
  ⟨fun h => h.cut _,fun h => Circuit.run (circuit xs full h)⟩

theorem halted (dead : ∀ a z, ¬ S.step x a z) : ¬ Silent S ports x := by
  rintro ⟨s,p,rfl,run,_⟩
  exact dead _ _ (run 0).1

/-- For every N = n+1 a total system has n silent covering blocks
and no indefinitely silent schedule. A reset is always possible. -/
def counter (n : Nat) : Source (Fin (n+1)) Unit where
  step i _ j := i.val < j.val ∨ j.val = 0
  effect _ _ j := j.val = 0

theorem sharp (n : Nat) :
    (List.finRange (n+1)).length = n+1 ∧
    (∀ i, i ∈ List.finRange (n+1)) ∧
    (∀ i, (counter n).step i () 0) ∧
    Blocks (counter n) [()] n 0 ∧ ¬ Silent (counter n) [()] 0 := by
  refine ⟨List.length_finRange,List.mem_finRange,fun _ => .inr rfl,?_,?_⟩
  · have chain (k : Nat) (i : Fin (n+1)) (bound : i.val + k ≤ n) :
        Blocks (counter n) [()] k i := by
      induction k generalizing i with
      | zero => exact trivial
      | succ k ih =>
        let j : Fin (n+1) := ⟨i.val+1,by omega⟩
        have e : Quiet (counter n) i () j := ⟨.inl (Nat.lt_succ_self _),Nat.succ_ne_zero _⟩
        exact ⟨j,⟨[()],.push e (.stop _),List.cons_ne_nil _ _,fun _ h => h⟩,ih j (by
          change i.val+1+k ≤ n
          omega)⟩
    exact chain n 0 (by simp)
  rintro ⟨s,p,_,run,_⟩
  have bound (i) : i ≤ (s i).val := by
    induction i with
    | zero => exact Nat.zero_le _
    | succ i ih => exact Nat.lt_of_le_of_lt ih ((run i).1.resolve_right (run i).2)
  exact Nat.not_lt_of_ge (bound (n+1)) (s (n+1)).isLt

/- Bounding the size of a block matters. Even when all complete states
are listed, a block in the original definition may be arbitrarily long.
Keep the first visit to each required port and shorten the intervening
quiet walks, without changing either endpoint. -/
private inductive Within (S : Source X P) (xs : List X) : X → X → Prop where
  | stop (x : X) : Within S xs x x
  | push {x y z : X} {a : P} : x ∈ xs → Quiet S x a y → Within S xs y z → Within S xs x z

private theorem remove [DecidableEq X] {xs l : List X} (route : Within S xs x y)
    (v : X) (keep : ∀ u ∈ xs, u ≠ v → u ∈ l) :
    Within S l x y ∨ ∃ a t, Quiet S v a t ∧ Within S l t y := by
  induction route with
  | stop => exact .inl (.stop _)
  | @push i j k a mem step _ ih =>
    rcases ih with tail|found
    · by_cases hit : i = v
      · subst i; exact .inr ⟨a,j,step,tail⟩
      exact .inl (.push (keep i mem hit) step tail)
    exact .inr found

private theorem shorten [DecidableEq X] (xs : List X) {x y : X} (h : Within S xs x y) :
    ∃ w, Walk S x w y ∧ w.length ≤ xs.length := by
  have split : x = y ∨ ∃ j a, x ∈ xs ∧ Quiet S x a j ∧ Within S xs j y := by
    cases h with
    | stop => exact .inl rfl
    | push mem step route => exact .inr ⟨_,_,mem,step,route⟩
  rcases split with rfl|⟨j,a,mem,step,route⟩
  · exact ⟨[],.stop _,Nat.zero_le _⟩
  · obtain ⟨l,len,keep⟩ := split_list mem
    obtain ⟨p,t,e,r⟩ : ∃ p t, Quiet S x p t ∧ Within S l t y :=
      (remove route x keep).elim (fun tail => ⟨a,j,step,tail⟩) id
    obtain ⟨w,walk,bound⟩ := shorten l r
    exact ⟨p::w,.push e walk,len ▸ Nat.succ_le_succ bound⟩
termination_by xs.length
decreasing_by exact Nat.lt_of_succ_le (Nat.le_of_eq len)

variable [DecidableEq X] (xs : List X) (full : ∀ u, u ∈ xs)

include full in
private theorem simple (walk : Walk S x w y) :
    ∃ v, Walk S x v y ∧ v.length < xs.length := by
  obtain ⟨l,len,keep⟩ := split_list (full y)
  have inside : Within S l x y := by
    clear len
    induction walk with
    | stop => exact .stop _
    | @push i j k a _ step _ ih =>
      by_cases hit : i = k
      · subst i; exact .stop _
      exact .push (keep _ (full _) hit) step (ih keep)
  obtain ⟨v,r,le⟩ := shorten l inside
  exact ⟨v,r,len ▸ Nat.lt_succ_of_le le⟩

variable [DecidableEq P]

omit [DecidableEq X] in
private theorem expose (walk : Walk S x w y) (nonempty : ports ≠ []) (all : ∀ a ∈ ports, a ∈ w) :
    ∃ u v a t, a ∈ ports ∧ Reach S x u ∧ Quiet S u a v ∧ Walk S v t y ∧
      ∀ b ∈ ports, b ≠ a → b ∈ t := by
  induction walk with
  | stop =>
    cases ports with
    | nil => exact False.elim (nonempty rfl)
    | cons a as => exact False.elim (List.not_mem_nil (all a (.head _)))
  | @push i j k a stepLetters step _ ih =>
    by_cases hit : a ∈ ports
    · exact ⟨i,j,a,stepLetters,hit,⟨[],.stop _⟩,step,by assumption,
        fun b mem ne => (List.mem_cons.mp (all b mem)).resolve_left ne⟩
    have tail (b) (mem : b ∈ ports) : b ∈ stepLetters :=
      (List.mem_cons.mp (all b mem)).resolve_left (fun eq => hit (eq ▸ mem))
    obtain ⟨u,v,p,t,mem,⟨q,r⟩,e,h,c⟩ := ih tail
    exact ⟨u,v,p,t,mem,⟨a::q,.push step r⟩,e,h,c⟩

include full in
private theorem pack {ports : List P} {x y : X} {w : List P} (walk : Walk S x w y)
    (all : ∀ a ∈ ports, a ∈ w) :
    ∃ v, Walk S x v y ∧ (∀ a ∈ ports, a ∈ v) ∧ v.length < (ports.length+1) * xs.length := by
  by_cases empty : ports = []
  · subst ports
    obtain ⟨v,r,le⟩ := simple xs full walk
    exact ⟨v,r,fun _ mem => False.elim (List.not_mem_nil mem),by simpa using le⟩
  obtain ⟨u,v,a,t,mem,⟨_,first⟩,e,last,allRest⟩ := expose walk empty all
  obtain ⟨s,r,lt⟩ := simple xs full first
  let todo := ports.filter (fun b => decide (b ≠ a))
  have less : todo.length < ports.length := by
    have sub : todo.Sublist ports := List.filter_sublist
    apply Nat.lt_of_le_of_ne sub.length_le
    intro eq
    have m : a ∈ todo := (sub.eq_of_length eq).symm ▸ mem
    exact of_decide_eq_true (List.mem_filter.mp m).2 rfl
  have rest (b) (inList : b ∈ todo) : b ∈ t :=
    allRest b (List.mem_filter.mp inList).1 (of_decide_eq_true (List.mem_filter.mp inList).2)
  obtain ⟨q,suffix,covers,small⟩ := pack last rest
  refine ⟨s ++ a::q,r.append (.push e suffix),?_,?_⟩
  · intro b h
    apply List.mem_append_right
    by_cases same : b = a
    · exact List.mem_cons.mpr (.inl same)
    exact .tail _ (covers b (List.mem_filter.mpr ⟨h,decide_eq_true same⟩))
  have bound : (todo.length + 1) * xs.length ≤ ports.length * xs.length :=
    Nat.mul_le_mul_right xs.length less
  rw [List.length_append,List.length_cons,Nat.succ_mul]
  omega
termination_by ports.length
decreasing_by exact less

include full in
theorem bounded (h : Block S ports x y) :
    ∃ w, Walk S x w y ∧ w ≠ [] ∧ (∀ a ∈ ports, a ∈ w) ∧
      w.length ≤ (ports.length + 1) * xs.length := by
  obtain ⟨w,r,pos,cover⟩ := h
  cases r with
  | stop => exact False.elim (pos rfl)
  | @push i j k a t e rest =>
    let todo := ports.filter (fun b => decide (b ≠ a))
    have tail (b) (h : b ∈ todo) : b ∈ t :=
      (List.mem_cons.mp (cover b (List.mem_filter.mp h).1)).resolve_left
        (of_decide_eq_true (List.mem_filter.mp h).2)
    obtain ⟨q,walk,all,lt⟩ := pack xs full rest tail
    have sub : todo.Sublist ports := List.filter_sublist
    refine ⟨a::q,.push e walk,List.cons_ne_nil _ _,?_,
      Nat.le_trans lt (Nat.mul_le_mul_right _ (Nat.succ_le_succ sub.length_le))⟩
    intro b h
    by_cases eq : b = a
    · exact List.mem_cons.mpr (.inl eq)
    exact .tail _ (all b (List.mem_filter.mpr ⟨h,decide_eq_true eq⟩))

/- Finite evaluation. Each row must list exactly the completed quiet
edges, including choices of ports which are not themselves required. -/

variable (out : X → List (P × X))
    (rows : ∀ x a y, (a,y) ∈ out x ↔ Quiet S x a y)

/-- Search at most k edges. A successful block always takes an edge.
Stopping as soon as the ports are covered is optional. -/
def pass (post : X → Bool) : Nat → X → List P → Bool
  | 0, _, _ => false
  | k+1, u, need => (out u).any fun e =>
    let todo := need.filter (fun b => decide (b ≠ e.1))
    (todo.isEmpty && post e.2) || pass post k e.2 todo

omit [DecidableEq X] in
private theorem covered (need : List P) (a : P) (v : List P) :
    (∀ b ∈ need, b ∈ a::v) ↔
      (∀ b ∈ need.filter (fun b => decide (b ≠ a)), b ∈ v) := by
  constructor
  · intro all b mem
    obtain ⟨m,d⟩ := List.mem_filter.mp mem
    exact (List.mem_cons.mp (all b m)).resolve_left (of_decide_eq_true d)
  intro all b mem
  by_cases same : b = a
  · exact List.mem_cons.mpr (.inl same)
  exact .tail _ (all b (List.mem_filter.mpr ⟨mem,decide_eq_true same⟩))

include rows in
omit [DecidableEq X] in
theorem pass_iff (post : X → Bool) (k : Nat) (u : X) (need : List P) :
    pass out post k u need = true ↔
      ∃ y w, Walk S u w y ∧ w ≠ [] ∧ (∀ a ∈ need, a ∈ w) ∧
        w.length ≤ k ∧ post y = true := by
  induction k generalizing u need with
  | zero =>
    refine ⟨fun h => False.elim (Bool.false_ne_true h),?_⟩
    rintro ⟨_,_,_,nonempty,_,small,_⟩
    exact False.elim (nonempty (List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero small)))
  | succ k ih =>
    rw [pass,List.any_eq_true]
    constructor
    · rintro ⟨⟨a,y⟩,mem,next⟩
      have step := (rows u a y).mp mem
      rcases Bool.or_eq_true_iff.mp next with done|more
      · obtain ⟨empty,hit⟩ := Bool.and_eq_true_iff.mp done
        refine ⟨y,[a],.push step (.stop _),List.cons_ne_nil _ _,(covered _ _ []).mpr ?_,
          Nat.succ_le_succ (Nat.zero_le _),hit⟩
        have eq : need.filter (fun b => decide (b ≠ a)) = [] := List.isEmpty_iff.mp empty
        rw [eq]
        exact fun _ => id
      obtain ⟨z,t,walk,_,all,le,hit⟩ := (ih _ _).mp more
      exact ⟨z,a::t,.push step walk,List.cons_ne_nil _ _,(covered _ _ _).mpr all,
        Nat.succ_le_succ le,hit⟩
    rintro ⟨z,w,walk,nonempty,all,small,hit⟩
    cases walk with
    | stop => exact False.elim (nonempty rfl)
    | @push x y z a t edge tail =>
      refine ⟨(a,y),(rows _ _ _).mpr edge,Bool.or_eq_true_iff.mpr ?_⟩
      have rest := (covered _ _ _).mp all
      by_cases empty : t = []
      · subst t
        have eq : need.filter (fun b => decide (b ≠ a)) = [] := by
          cases h : need.filter (fun b => decide (b ≠ a)) with
          | nil => rfl
          | cons b bs =>
            rw [h] at rest
            exact False.elim (List.not_mem_nil (rest b (.head _)))
        cases tail
        exact .inl (Bool.and_eq_true_iff.mpr ⟨List.isEmpty_iff.mpr eq,hit⟩)
      exact .inr ((ih _ _).mpr ⟨z,t,tail,empty,rest,Nat.le_of_succ_le_succ small,hit⟩)

/-- The k-th approximation keeps exactly those states from which k
complete silent blocks are possible. -/
def check (ports : List P) : Nat → X → Bool
  | 0, _ => true
  | k+1, x => pass out (check ports k) ((ports.length+1) * xs.length) x ports

include full rows in
theorem check_iff (ports : List P) (k : Nat) (x : X) :
    check xs out ports k x = true ↔ Blocks S ports k x := by
  induction k generalizing x with
  | zero => exact ⟨fun _ => trivial,fun _ => rfl⟩
  | succ k ih =>
    rw [check,pass_iff out rows]
    constructor
    · rintro ⟨y,w,walk,nonempty,cover,_,hit⟩
      exact ⟨y,⟨w,walk,nonempty,cover⟩,(ih y).mp hit⟩
    rintro ⟨y,b,tail⟩
    obtain ⟨w,walk,nonempty,cover,small⟩ := bounded xs full b
    exact ⟨y,w,walk,nonempty,cover,small,(ih y).mpr tail⟩

include full rows in
theorem decision (ports : List P) (x : X) :
    check xs out ports xs.length x = true ↔ Silent S ports x := by
  rw [check_iff xs full out rows, silent_iff_blocks xs full]

section Necessity

variable (S ports)

def Schedule (x : X) (s : Nat → X) (p : Nat → P) :=
  s 0 = x ∧ (∀ n, S.step (s n) (p n) (s (n+1))) ∧
    ∀ a ∈ ports, ∀ n, ∃ m, n ≤ m ∧ p m = a

def Necessary (x : X) :=
  (∃ s p, Schedule S ports x s p) ∧
  ∀ s p, Schedule S ports x s p → ∃ i, S.effect (s i) (p i) (s (i+1))

/-- Retain the actual step relation. Ignore the observed effect. -/
def unmarked : Source X P := { S with effect := fun _ _ _ => False }

variable {S ports}

omit [DecidableEq X] [DecidableEq P] in
theorem no_vacuity (dead : ∀ a z, ¬ S.step x a z) : ¬ Necessary S ports x := by
  rintro ⟨⟨s,p,rfl,step,_⟩,_⟩
  exact dead _ _ (step 0)

variable [test : ∀ x a y, Decidable (S.effect x a y)]

include test in
omit [DecidableEq X] [DecidableEq P] in
private theorem examine {s : Nat → X} {p : Nat → P} (h : Schedule S ports x s p) (n : Nat) :
    Blocks S ports n x ∨ ∃ i, S.effect (s i) (p i) (s (i+1)) := by
  induction n generalizing x s p with
  | zero => exact .inl trivial
  | succ n ih =>
    obtain ⟨rfl,steps,again⟩ := h
    obtain ⟨k,pos,cover⟩ := enough p again
    rcases Decidable.em (∃ i ∈ List.range k, S.effect (s i) (p i) (s (i+1))) with hit|miss
    · obtain ⟨i,_,e⟩ := hit
      exact .inr ⟨i,e⟩
    have quiet (i) (lt : i < k) : Quiet S (s i) (p i) (s (i+1)) :=
      ⟨steps i,fun e => miss ⟨i,List.mem_range.mpr lt,e⟩⟩
    obtain ⟨u,walk,len,mem⟩ := segment (s := s) (p := p) (S := S) k quiet
    have tail : Schedule S ports (s k) (fun i => s (k+i)) (fun i => p (k+i)) := by
      refine ⟨rfl,fun i => steps (k+i),?_⟩
      intro a inside j
      obtain ⟨m,le,eq⟩ := again a inside (k+j)
      obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
      exact ⟨j+d,Nat.le_add_right _ _,by dsimp only; rw [← Nat.add_assoc]; exact eq⟩
    rcases ih tail with blocks|⟨i,event⟩
    · refine .inl ⟨s k,⟨u,walk,fun e => ?_,?_⟩,blocks⟩
      · exact Nat.ne_of_gt pos (len.symm.trans (congrArg List.length e))
      intro a inside
      obtain ⟨i,lt,rfl⟩ := cover a inside
      exact mem i lt
    exact .inr ⟨k+i,event⟩

include full test in
omit [DecidableEq P] in
theorem necessity : Necessary S ports x ↔ Silent (unmarked S) ports x ∧ ¬ Silent S ports x := by
  constructor
  · rintro ⟨⟨s,p,start,steps,again⟩,must⟩
    refine ⟨⟨s,p,start,fun n => ⟨steps n,id⟩,again⟩,?_⟩
    rintro ⟨t,q,first,run,fair⟩
    obtain ⟨i,e⟩ := must t q ⟨first,fun n => (run n).1,fair⟩
    exact (run i).2 e
  rintro ⟨⟨s,p,start,steps,again⟩,none⟩
  refine ⟨⟨s,p,start,fun n => (steps n).1,again⟩,?_⟩
  intro t q run
  exact (examine run xs.length).resolve_left fun blocks =>
    none ((silent_iff_blocks xs full).mpr blocks)

include full rows test in
theorem exact_test (all : X → List (P × X)) (available : ∀ u a v, (a,v) ∈ all u ↔ S.step u a v)
    (ports : List P) (x : X) :
    (check xs all ports xs.length x && !check xs out ports xs.length x) = true ↔
      Necessary S ports x := by
  have erase (u a v) : (a,v) ∈ all u ↔ Quiet (unmarked S) u a v :=
    ⟨fun h => ⟨(available u a v).mp h,id⟩,fun h => (available u a v).mpr h.1⟩
  rw [Bool.and_eq_true_iff,Bool.not_eq_true',decision xs full all erase,necessity xs full,
    ← decision xs full out rows]
  cases check xs out ports xs.length x <;> simp

end Necessity

end UHM.FairContact

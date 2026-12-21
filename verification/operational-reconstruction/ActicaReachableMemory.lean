import Std
set_option autoImplicit false

/-! Reachability from one seed. Depth bounds the past word only.
Two memories agree when the fixed display agrees on every continuation,
including the empty one. No equality test on these functions is used. -/
namespace UHM.ReachableMemory

structure Dynamics (S A V : Type) where
  step : S → A → S
  out : S → V
  seed : S

variable {S A V M : Type} (D : Dynamics S A V)

def run (w : List A) := w.foldl D.step D.seed
def future (x : S) (v : List A) := D.out (v.foldl D.step x)
def response (w : List A) := future D (run D w)
def advance (f : List A → V) (a : A) (v : List A) := f (a :: v)

theorem next (w : List A) (a : A) :
    response D (w ++ [a]) = advance (response D w) a := by
  unfold response run
  rw [List.foldl_append]
  rfl

def Reach (n : Nat) (f : List A → V) :=
  ∃ w, w.length ≤ n ∧ response D w = f

def Plateau (n : Nat) := ∀ f, Reach D (n+1) f → Reach D n f

variable {D} {n m : Nat} {f : List A → V}

theorem Reach.mono (h : Reach D n f) (le : n ≤ m) : Reach D m f := by
  obtain ⟨w,l,e⟩ := h
  exact ⟨w,Nat.le_trans l le,e⟩

theorem Reach.step (h : Reach D n f) (a : A) : Reach D (n+1) (advance f a) := by
  obtain ⟨w,l,rfl⟩ := h
  exact ⟨w ++ [a],by simpa using l,next D w a⟩

private theorem words {P : List A → Prop} (start : P [])
    (step : ∀ w a, P w → P (w ++ [a])) (w : List A) : P w := by
  rw [← List.reverse_reverse w]
  induction w.reverse with
  | nil => exact start
  | cons a w ih => rw [List.reverse_cons]; exact step _ a ih

theorem plateau_iff : Plateau D n ↔ ∀ w, Reach D n (response D w) := by
  constructor
  · intro h
    exact words ⟨[],Nat.zero_le _,rfl⟩ fun w a ih => by
      rw [next]
      exact h _ (ih.step a)
  rintro h _ ⟨w,_,rfl⟩
  exact h w

theorem forever (h : Plateau D n) (le : n ≤ m) : Reach D m = Reach D n := by
  funext f
  apply propext
  constructor
  · rintro ⟨w,_,rfl⟩
    exact plateau_iff.mp h w
  exact fun r => r.mono le

private theorem consume {X : Type} {x : X} {xs : List X} (mem : x ∈ xs) :
    ∃ ys : List X, ys.length + 1 = xs.length ∧ ∀ y ∈ xs, y = x ∨ y ∈ ys := by
  obtain ⟨l,r,rfl⟩ := List.append_of_mem mem
  refine ⟨l ++ r,by simp [Nat.add_assoc],?_⟩
  simp only [List.mem_append,List.mem_cons]
  rintro y (a | b | c)
  · exact .inr (.inl a)
  · exact .inl b
  · exact .inr (.inr c)

/-- A cover may have repeated and unreachable entries. Along a word,
keep a depth k and a reserve of entries covering everything still
outside that depth. Each increase of k consumes one entry. -/
theorem compress (fs : List (List A → V)) (cover : ∀ w, response D w ∈ fs)
    (w : List A) : ∃ u, u.length < fs.length ∧ response D u = response D w := by
  let P := fun v => ∃ (k : Nat) (rest : List (List A → V)),
    k + 1 + rest.length = fs.length ∧ Reach D k (response D v) ∧
    ∀ t, Reach D k (response D t) ∨ response D t ∈ rest
  have start : P [] := by
    obtain ⟨rest,size,keep⟩ := consume (cover [])
    refine ⟨0,rest,(Nat.add_comm 1 rest.length).trans size,⟨[],Nat.le_refl _,rfl⟩,?_⟩
    intro t
    exact (keep _ (cover t)).imp_left fun eq => ⟨[],Nat.le_refl _,eq.symm⟩
  have step : ∀ v a, P v → P (v ++ [a]) := by
    rintro v a ⟨k,rest,size,hit,all⟩
    rcases all (v ++ [a]) with old | mem
    · exact ⟨k,rest,size,old,all⟩
    have reach : Reach D (k+1) (response D (v ++ [a])) := by
      rw [next]
      exact hit.step a
    obtain ⟨rest',size',keep⟩ := consume mem
    refine ⟨k+1,rest',?_,reach,?_⟩
    · rw [Nat.add_assoc (k+1),Nat.add_comm 1,size',size]
    intro t
    rcases all t with known | more
    · exact .inl (known.mono (Nat.le_succ _))
    apply (keep _ more).imp_left
    intro eq
    rwa [eq]
  obtain ⟨k,rest,size,⟨u,len,e⟩,_⟩ := words start step w
  refine ⟨u,?_,e⟩
  rw [← size]
  exact Nat.le_trans (Nat.succ_le_succ len) (Nat.le_add_right _ _)

variable (D)

/-- Only the output after each word is stipulated. -/
def Exact (E : Dynamics M A V) := ∀ w, E.out (run E w) = D.out (run D w)

def FiniteExact := ∃ (T : Type) (E : Dynamics T A V) (states : List T),
  Exact D E ∧ ∀ w, run E w ∈ states

def canonical : Dynamics (List A → V) A V where
  seed := response D []
  step := advance
  out f := f []

theorem canonical_run (w : List A) : run (canonical D) w = response D w := by
  induction w using words with
  | start => rfl
  | step w a ih =>
    rw [next,← ih]
    unfold run
    rw [List.foldl_append]
    rfl

theorem canonical_exact : Exact D (canonical D) := by
  intro w
  rw [canonical_run]
  rfl

variable {D} {E : Dynamics M A V}

theorem Exact.future_eq (h : Exact D E) (w : List A) :
    future E (run E w) = response D w := by
  funext v
  simpa only [response,future,run,List.foldl_append] using h (w ++ v)

theorem Exact.plateau (h : Exact D E) (states : List M) (all : ∀ w, run E w ∈ states) :
    Plateau D (states.length - 1) := by
  have cover (w) : response D w ∈ states.map (future E) := by
    rw [← h.future_eq]
    exact List.mem_map_of_mem (all _)
  apply plateau_iff.mpr
  intro w
  obtain ⟨u,len,eq⟩ := compress _ cover w
  rw [List.length_map] at len
  exact ⟨u,Nat.le_sub_one_of_lt len,eq⟩

private def levels (branches : S → List S) (x : S) : Nat → List S
  | 0 => [x]
  | k+1 => x :: (branches x).flatMap fun y => levels branches y k

/-- The alphabet may be infinite. Only a finite cover of the successors
of each state is used to turn a depth bound into a finite list. -/
theorem finite_iff (branches : S → List S) (covers : ∀ x a, D.step x a ∈ branches x) :
    FiniteExact D ↔ ∃ k, Plateau D k := by
  constructor
  · rintro ⟨_,_,states,h,all⟩
    exact ⟨_,h.plateau states all⟩
  rintro ⟨k,h⟩
  have bounded (i : Nat) (x : S) (w : List A) (len : w.length ≤ i) :
      w.foldl D.step x ∈ levels branches x i := by
    induction i generalizing x w with
    | zero => simp only [Nat.le_zero,List.length_eq_zero_iff] at len; simp [len,levels]
    | succ i ih =>
      cases w with
      | nil => simp [levels]
      | cons a w =>
        exact .tail _ (List.mem_flatMap.mpr ⟨_,covers x a,ih _ w (by simpa using len)⟩)
  refine ⟨_,canonical D,(levels branches D.seed k).map (future D),canonical_exact D,?_⟩
  intro w
  obtain ⟨u,len,e⟩ := plateau_iff.mp h w
  rw [canonical_run,← e]
  exact List.mem_map_of_mem (bounded k D.seed u len)

/-- Each strict increase comes with a witness at the new depth. -/
def Growth (D : Dynamics S A V) (n : Nat) :=
  ∀ k < n, ∃ f, Reach D (k+1) f ∧ ¬ Reach D k f

theorem separated (g : Growth D n) :
    ∃ ws : List (List A), ws.length = n+1 ∧ (∀ w ∈ ws, w.length ≤ n) ∧
      (ws.map (response D)).Nodup := by
  induction n with
  | zero => exact ⟨[[]],rfl,by simp,by simp⟩
  | succ n ih =>
    obtain ⟨ws,size,short,distinct⟩ := ih fun k l => g k (Nat.lt_succ_of_lt l)
    obtain ⟨_,⟨u,len,rfl⟩,fresh⟩ := g n (Nat.lt_succ_self n)
    refine ⟨u :: ws,by simp [size],?_,List.nodup_cons.mpr ⟨?_,distinct⟩⟩
    · intro w mem
      rcases List.mem_cons.mp mem with rfl | m
      · exact len
      exact Nat.le_succ_of_le (short w m)
    intro mem
    obtain ⟨w,m,e⟩ := List.mem_map.mp mem
    exact fresh ⟨w,short w m,e⟩

/-- Every exact implementation must separate the same histories. -/
theorem Exact.separates (h : Exact D E) {ws : List (List A)}
    (distinct : (ws.map (response D)).Nodup) : (ws.map (run E)).Nodup := by
  simp only [List.Nodup,List.pairwise_map] at distinct ⊢
  exact distinct.imp fun {u v} ne eq =>
    ne ((h.future_eq u).symm.trans ((congrArg (future E) eq).trans (h.future_eq v)))

theorem Exact.lower (h : Exact D E) (g : Growth D n)
    (states : List M) (all : ∀ w, run E w ∈ states) : n+1 ≤ states.length := by
  have pos := List.length_pos_of_mem (all [])
  by_cases large : n+1 ≤ states.length
  · exact large
  have le := Nat.le_of_lt_succ (Nat.lt_of_not_ge large)
  obtain ⟨f,r,fresh⟩ := g (states.length-1)
    (Nat.lt_of_lt_of_le (Nat.sub_lt pos (Nat.zero_lt_succ _)) le)
  exact False.elim (fresh (h.plateau states all f r))

section Unary

variable (U : Dynamics S Unit V)

def orbit (i : Nat) := U.out (Nat.repeat (fun x => U.step x ()) i U.seed)

private theorem unary (w : List Unit) : w = List.replicate w.length () :=
  List.eq_replicate_iff.mpr ⟨rfl,fun _ _ => rfl⟩

theorem tail (i t : Nat) :
    response U (List.replicate i ()) (List.replicate t ()) = orbit U (i+t) := by
  unfold response future run orbit
  rw [← List.foldl_append,List.replicate_append_replicate]
  apply congrArg U.out
  induction i+t with
  | zero => rfl
  | succ k ih => rw [List.replicate_succ',List.foldl_append,ih]; rfl

/-- Repetition refers to the entire output tail. -/
theorem unary_plateau (k : Nat) : Plateau U k ↔
    ∃ i ≤ k, ∀ t, orbit U (i+t) = orbit U (k+1+t) := by
  constructor
  · intro h
    obtain ⟨w,len,e⟩ := plateau_iff.mp h (List.replicate (k+1) ())
    refine ⟨w.length,len,fun t => ?_⟩
    rw [← tail,← tail,← unary w,e]
  rintro ⟨i,le,h⟩ _ ⟨w,len,rfl⟩
  by_cases short : w.length ≤ k
  · exact ⟨w,short,rfl⟩
  refine ⟨List.replicate i (),by simpa using le,?_⟩
  funext v
  rw [unary w,Nat.le_antisymm len (Nat.lt_of_not_ge short),unary v,tail,tail,h]

theorem unary_finite : FiniteExact U ↔
    ∃ i j, i < j ∧ ∀ t, orbit U (i+t) = orbit U (j+t) := by
  rw [finite_iff (fun x => [U.step x ()]) (fun _ _ => List.mem_singleton.mpr rfl)]
  constructor
  · rintro ⟨k,h⟩
    obtain ⟨i,le,same⟩ := (unary_plateau U k).mp h
    exact ⟨i,k+1,Nat.lt_succ_of_le le,same⟩
  rintro ⟨i,_|j,lt,same⟩
  · exact False.elim (Nat.not_lt_zero _ lt)
  exact ⟨j,(unary_plateau U j).mpr ⟨i,Nat.le_of_lt_succ lt,same⟩⟩

theorem unary_growth (apart : ∀ i j, i < j → ¬ ∀ t, orbit U (i+t) = orbit U (j+t))
    (n : Nat) : Growth U n := by
  intro k _
  refine ⟨_,⟨List.replicate (k+1) (),by simp,rfl⟩,?_⟩
  rintro ⟨w,len,e⟩
  apply apart w.length (k+1) (Nat.lt_succ_of_le len)
  intro t
  rw [← tail,← tail,← unary w,e]

end Unary

end UHM.ReachableMemory

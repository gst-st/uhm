import Std
set_option autoImplicit false

/-! The partition induced by a fixed reading of a closed autonomous state.
A retained distinction concerns the two *current* readings at equal elapsed
time. Keeping the entire observed history is a different operation. -/
namespace UHM.PersistentCuts

variable {S Y : Type} {F : S → S} {O : S → Y} {x y : S}

def now (F : S → S) (O : S → Y) (t : Nat) (x : S) := O (Nat.repeat F t x)

def Keeps (F : S → S) (O : S → Y) :=
  ∀ x y, O x ≠ O y → O (F x) ≠ O (F y)

def Repeats (a : Nat → Y) := ∃ i p : Nat, 0 < p ∧ a i = a (i+p)

private theorem add (F : S → S) (i j : Nat) (x : S) :
    Nat.repeat F (i+j) x = Nat.repeat F j (Nat.repeat F i x) := by
  induction j with
  | zero => rfl
  | succ _ ih => exact congrArg F ih

theorem later (keep : Keeps F O) (diff : O x ≠ O y) (n : Nat) :
    now F O n x ≠ now F O n y := by
  induction n with
  | zero => exact diff
  | succ _ ih => exact keep _ _ ih

/-- Two returns of the *reading* suffice. The physical states need not
return. Subtract the shorter loop from the longer one, comparing their
last segments. This proof needs no decision procedure on the readings. -/
theorem loops (keep : Keeps F O) (same : O x = O y) (split : O (F x) ≠ O (F y))
    {p q : Nat} (hp : 0 < p) (hq : 0 < q) (a : O x = now F O p x)
    (b : O y = now F O q y) : False := by
  have aux (k i j : Nat) (bound : i+j ≤ k) (hi : 0 < i) (hj : 0 < j)
      (u : O x = now F O i x) (v : O y = now F O j y) : False := by
    induction k generalizing i j with
    | zero => omega
    | succ k ih =>
      have close := u.symm.trans (same.trans v)
      rcases Nat.lt_trichotomy i j with lt|rfl|gt
      · have d : O x ≠ O (Nat.repeat F (j-i) y) :=
          fun e => ih i (j-i) (by omega) hi (by omega) u (same.symm.trans e)
        apply later keep d i
        unfold now
        rw [← add,show j-i+i = j by omega]
        exact close
      · cases i with
        | zero => omega
        | succ i =>
          apply later keep split i
          unfold now at close ⊢
          rw [Nat.add_comm i,add,add F 1 i y] at close
          exact close
      · have d : O (Nat.repeat F (i-j) x) ≠ O y :=
          fun e => ih (i-j) j (by omega) (by omega) hj (same.trans e.symm) v
        apply later keep d j
        unfold now
        rw [← add,show i-j+j = i by omega]
        exact close
  exact aux (p+q) p q (Nat.le_refl _) hp hq a b

/-- Even one repeated reading anywhere along each orbit rules out a
split at their common starting reading. The two repeats can be at
different times with unrelated gaps. -/
theorem noSplit (keep : Keeps F O) (same : O x = O y)
    (a : Repeats fun i => now F O i x) (b : Repeats fun i => now F O i y) :
    ¬ O (F x) ≠ O (F y) := by
  rintro split
  obtain ⟨i,p,hp,eq⟩ := a
  obtain ⟨j,q,hq,eq'⟩ := b
  have back (z : S) (t d : Nat) (e : now F O t z = now F O (t+d) z) :
      ¬ O z ≠ now F O d z := by
    intro diff
    apply later keep diff t
    unfold now
    rw [← add,Nat.add_comm d]
    exact e
  exact back x i p eq fun u => back y j q eq' fun v => loops keep same split hp hq u v

/-- Each new visit spends one entry from a finite catalogue. -/
private theorem collision {a : Nat → Y} (ys : List Y) (cover : ∀ i, a i ∈ ys) :
    ∃ i p : Nat, 0 < p ∧ i+p ≤ ys.length ∧ a i = a (i+p) := by
  have aux (m k : Nat) (l : List Y) (size : l.length = m)
      (all : ∀ t, a t ∈ l ∨ ∃ i < k, a i = a t) :
      ∃ i p : Nat, 0 < p ∧ i+p ≤ k+m ∧ a i = a (i+p) := by
    induction m generalizing k l with
    | zero =>
      obtain ⟨i,lt,e⟩ := (all k).resolve_left (by simp [List.length_eq_zero_iff.mp size])
      exact ⟨i,k-i,by omega,by omega,by rwa [show i+(k-i) = k by omega]⟩
    | succ m ih =>
      rcases all k with hit|⟨i,lt,e⟩
      · obtain ⟨s,r,rfl⟩ := List.append_of_mem hit
        rw [show k+(m+1) = k+1+m by omega]
        apply ih (k+1) (s ++ r)
        · simp only [List.length_append,List.length_cons] at size ⊢
          omega
        intro t
        rcases all t with h|⟨i,lt,e⟩
        · simp only [List.mem_append,List.mem_cons] at h ⊢
          rcases h with h|e|h
          · exact .inl (.inl h)
          · exact .inr ⟨k,Nat.lt_succ_self _,e.symm⟩
          exact .inl (.inr h)
        exact .inr ⟨i,Nat.lt_succ_of_lt lt,e⟩
      exact ⟨i,k-i,by omega,by omega,by rwa [show i+(k-i) = k by omega]⟩
  simpa only [Nat.zero_add] using aux ys.length 0 ys rfl fun i => .inl (cover i)

/-- In particular no finite closed dynamics can refine a fixed display
while retaining all distinctions, even if the update is many-to-one.
Finiteness of the displayed range alone already suffices. -/
theorem finiteRange (keep : Keeps F O) (ys : List Y) (cover : ∀ z, O z ∈ ys)
    (same : O x = O y) : ¬ O (F x) ≠ O (F y) := by
  have repeats (z : S) : Repeats fun t => now F O t z := by
    obtain ⟨i,p,pos,_,e⟩ := collision ys (fun t => cover (Nat.repeat F t z))
    exact ⟨i,p,pos,e⟩
  exact noSplit keep same (repeats x) (repeats y)

/-- Under pointwise repetition of observations, the current partition
is fixed at every elapsed time. -/
theorem fixedCut (keep : Keeps F O)
    (again : ∀ z, Repeats fun i => now F O i z) (n : Nat) :
    now F O n x ≠ now F O n y ↔ O x ≠ O y := by
  refine ⟨?_,fun diff => later keep diff n⟩
  induction n with
  | zero => exact id
  | succ n ih =>
    intro diff
    exact ih fun e => noSplit keep e (again _) (again _) diff

/-- Each point can have its own period, with no common bound. -/
theorem periodic (keep : Keeps F O)
    (returns : ∀ z, ∃ p, 0 < p ∧ Nat.repeat F p z = z) (n : Nat) :
    now F O n x ≠ now F O n y ↔ O x ≠ O y := by
  apply fixedCut keep _ n
  intro z
  obtain ⟨p,hp,e⟩ := returns z
  exact ⟨0,p,hp,by rw [Nat.zero_add]; exact congrArg O e.symm⟩

/-- On a finite physical system a pair that separates at step
n+1 and stays apart forces at least n+2 states. This time retention
is required only of that pair, and only after the split. -/
theorem delayed (states : List S) (full : ∀ z, z ∈ states) (n : Nat)
    (same : now F O n x = now F O n y)
    (apart : ∀ k, n < k → now F O k x ≠ now F O k y) :
    n+2 ≤ states.length := by
  apply Nat.le_of_not_lt
  intro small
  have cycle (z : S) : ∃ p : Nat, 0 < p ∧ ∀ m, now F O (n+p*m) z = now F O n z := by
    obtain ⟨i,p,pos,le,e⟩ := collision states (fun t => full (Nat.repeat F t z))
    have step : Nat.repeat F (n+p) z = Nat.repeat F n z := by
      have eq := congrArg (Nat.repeat F (n-i)) e.symm
      rwa [← add,← add,show i+p+(n-i) = n+p by omega,show i+(n-i) = n by omega] at eq
    refine ⟨p,pos,fun m => congrArg O ?_⟩
    induction m with
    | zero => rfl
    | succ m ih =>
      rw [Nat.mul_succ,← Nat.add_assoc,add F (n+p*m),ih,← add,step]
  obtain ⟨p,hp,a⟩ := cycle x
  obtain ⟨q,hq,b⟩ := cycle y
  apply apart (n+p*q) (Nat.lt_add_of_pos_right (Nat.mul_pos hp hq))
  rw [a,Nat.mul_comm p,b,same]

private theorem double {A : Type} {f g : A → Y}
    (keep : ∀ a b, f a ≠ f b → g a ≠ g b)
    (fork : ∀ a, ∃ b, f a = f b ∧ g a ≠ g b)
    (l : List A) (sep : l.Pairwise fun a b => f a ≠ f b) :
    ∃ m : List A, m.length = l.length * 2 ∧
      (m.Pairwise fun a b => g a ≠ g b) ∧ ∀ b ∈ m, ∃ a ∈ l, f a = f b := by
  induction l with
  | nil => exact ⟨[],rfl,.nil,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons a l ih =>
    obtain ⟨out,tail⟩ := List.pairwise_cons.mp sep
    obtain ⟨m,size,distinct,old⟩ := ih tail
    obtain ⟨b,tie,diff⟩ := fork a
    have fresh (u : A) (eq : f a = f u) (v : A) (mem : v ∈ m) : g u ≠ g v := by
      obtain ⟨w,hw,e⟩ := old v mem
      exact keep u v fun h => out w hw (eq.trans (h.trans e.symm))
    refine ⟨a::b::m,by simp only [List.length_cons,size]; omega,?_,?_⟩
    · refine List.pairwise_cons.mpr ⟨?_,List.pairwise_cons.mpr ⟨fresh b tie,distinct⟩⟩
      intro v mem
      rcases List.mem_cons.mp mem with rfl|inm
      · exact diff
      exact fresh a rfl v inm
    intro v mem
    simp only [List.mem_cons] at mem
    rcases mem with rfl|rfl|inm
    · exact ⟨_,List.mem_cons_self,rfl⟩
    · exact ⟨_,List.mem_cons_self,tie⟩
    obtain ⟨w,hw,e⟩ := old _ inm
    exact ⟨w,List.mem_cons_of_mem _ hw,e⟩

private theorem witnesses {A : Type} (start : A → S) (read : S → Y) (l : List A)
    (sep : l.Pairwise fun a b => read (start a) ≠ read (start b)) :
    (l.map start).Nodup ∧ ((l.map start).map read).Nodup := by
  simp only [List.Nodup,List.pairwise_map]
  exact ⟨sep.imp fun d e => d (congrArg read e),sep⟩

/-- If every live class splits at every step, one obtains 2^n
physically distinct initial states with pairwise distinct current
readings. Preparations may have aliases. Only comparisons between
the specified preparations at equal ages must persist. -/
theorem binary {A : Type} (start : A → S) (seed : A) (n : Nat)
    (keep : ∀ t < n, ∀ a b, now F O t (start a) ≠ now F O t (start b) →
      now F O (t+1) (start a) ≠ now F O (t+1) (start b))
    (fork : ∀ t < n, ∀ a, ∃ b, now F O t (start a) = now F O t (start b) ∧
      now F O (t+1) (start a) ≠ now F O (t+1) (start b)) :
    ∃ l : List A, l.length = 2^n ∧ (l.map start).Nodup ∧
      ((l.map start).map (now F O n)).Nodup := by
  have reps : ∃ l : List A, l.length = 2^n ∧
      l.Pairwise (fun a b => now F O n (start a) ≠ now F O n (start b)) := by
    induction n with
    | zero => exact ⟨[seed],rfl,by simp⟩
    | succ n ih =>
      obtain ⟨l,size,sep⟩ := ih (fun t h => keep t (Nat.lt_succ_of_lt h))
        (fun t h => fork t (Nat.lt_succ_of_lt h))
      obtain ⟨m,len,diff,_⟩ := double (keep n (Nat.lt_succ_self _))
        (fork n (Nat.lt_succ_self _)) l sep
      exact ⟨m,by rw [len,size,Nat.pow_succ],diff⟩
  obtain ⟨l,len,sep⟩ := reps
  exact ⟨l,len,witnesses start (now F O n) l sep⟩

/-- The same preparation can acquire one new distinction per step
without every class splitting. Each witness has a different time
of separation from the reference, yielding a linear lower bound. -/
theorem successive {A : Type} (start : A → S) (ref : A) (n : Nat)
    (keep : ∀ t < n, ∀ a b, now F O t (start a) ≠ now F O t (start b) →
      now F O (t+1) (start a) ≠ now F O (t+1) (start b))
    (split : ∀ t < n, ∃ b, now F O t (start ref) = now F O t (start b) ∧
      now F O (t+1) (start ref) ≠ now F O (t+1) (start b)) :
    ∃ l : List A, l.length = n+1 ∧ (l.map start).Nodup ∧
      ((l.map start).map (now F O n)).Nodup := by
  have reps : ∃ l : List A, ref ∈ l ∧ l.length = n+1 ∧
      l.Pairwise (fun a b => now F O n (start a) ≠ now F O n (start b)) := by
    induction n with
    | zero => exact ⟨[ref],List.mem_cons_self,rfl,by simp⟩
    | succ n ih =>
      obtain ⟨l,mem,size,sep⟩ := ih (fun t h => keep t (Nat.lt_succ_of_lt h))
        (fun t h => split t (Nat.lt_succ_of_lt h))
      obtain ⟨b,tie,diff⟩ := split n (Nat.lt_succ_self _)
      refine ⟨b::l,List.mem_cons_of_mem b mem,by rw [List.length_cons,size],
        List.pairwise_cons.mpr ⟨?_,sep.imp (keep n (Nat.lt_succ_self _) _ _)⟩⟩
      intro a ha
      obtain ⟨i,hi,ei⟩ := List.mem_iff_getElem.mp mem
      obtain ⟨j,hj,ej⟩ := List.mem_iff_getElem.mp ha
      subst ref a
      rcases Nat.lt_trichotomy i j with lt|e|gt
      · apply keep n (Nat.lt_succ_self _)
        exact fun eq => sep.rel_getElem_of_lt hi hj lt (tie.trans eq)
      · subst j
        exact Ne.symm diff
      apply keep n (Nat.lt_succ_self _)
      exact fun eq => sep.rel_getElem_of_lt hj hi gt (tie.trans eq).symm
  obtain ⟨l,_,len,sep⟩ := reps
  exact ⟨l,len,witnesses start (now F O n) l sep⟩

/-- Translation on the integers is reversible. Its positive part
retains every distinction and separates a new pair at each step.
The pair of starting points varies with the elapsed time. -/
theorem translation :
    (∀ z : Int, z+1-1 = z ∧ z-1+1 = z) ∧ Keeps (· + 1) Int.toNat ∧
    ∀ n, ∃ x y : Int, now (· + 1) Int.toNat n x = now (· + 1) Int.toNat n y ∧
      now (· + 1) Int.toNat (n+1) x ≠ now (· + 1) Int.toNat (n+1) y := by
  refine ⟨by intro z; constructor <;> omega,?_,?_⟩
  · intro x y d e
    change (x+1).toNat = (y+1).toNat at e
    omega
  have eval (z : Int) (n : Nat) : Nat.repeat (· + 1) n z = z + n := by
    induction n with
    | zero => simp [Nat.repeat]
    | succ n ih => rw [Nat.repeat.eq_2,ih]; omega
  intro n
  refine ⟨-(n : Int),-(n : Int)-1,?_⟩
  simp only [now,eval]
  constructor <;> omega

/-- On a two-cell rotating register the middle readings differ. The
current readings coincide again, although the history still separates
the starts. A recorder keeping that history would be extra state. -/
theorem rotation :
    let f := now (Prod.swap (α := Bool) (β := Bool)) Prod.fst
    let x := (false,false)
    let y := (false,true)
    f 0 x = f 0 y ∧ f 1 x ≠ f 1 y ∧ f 2 x = f 2 y ∧
      ¬ (∀ t ≤ 2, f t x = f t y) := by
  exact ⟨rfl,by decide,rfl,fun h => Bool.noConfusion (h 1 (by decide))⟩

#print axioms noSplit
#print axioms finiteRange
#print axioms fixedCut
#print axioms periodic
#print axioms delayed
#print axioms binary
#print axioms successive
#print axioms translation
#print axioms rotation
end UHM.PersistentCuts

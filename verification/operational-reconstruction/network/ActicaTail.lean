import Std
set_option autoImplicit false

/-! Persistent reports in a closed deterministic source. The observer
can read the current output but does not see a clock, the initial
condition, or the path. The target and restoration test are fixed
independently of the readout. -/
namespace OperationalNetwork.Actica.Tail

structure Setup (S B K : Type) where
  states : List S
  full : ∀ s, s ∈ states
  step : S → S
  adm : S → Bool
  read : S → B
  target : S → K
  restore : S → S → Bool

variable {S B K : Type} (D : Setup S B K)

def run : Nat → S → S
  | 0, s => s
  | n+1, s => D.step (run n s)

def Recurrent (s u : S) := ∀ t, ∃ n ≥ t, run D n s = u

def Correct (d : B → Option K) (s u : S) :=
  D.restore s u = true ∧ d (D.read u) = some (D.target s)

def Decodable :=
  ∃ d : B → Option K, ∀ s, D.adm s = true →
    ∃ t, ∀ n ≥ t, Correct D d s (run D n s)

/-- Restoration holds on each reachable cycle. Equal readings on
any two cycles, possibly at unrelated phases, agree on the answer. -/
def Compatible :=
  (∀ s u, D.adm s = true → Recurrent D s u → D.restore s u = true) ∧
  (∀ s u t v, D.adm s = true → Recurrent D s u →
    D.adm t = true → Recurrent D t v → D.read u = D.read v → D.target s = D.target t)

theorem necessary (h : Decodable D) : Compatible D := by
  obtain ⟨d,ok⟩ := h
  have good (s u : S) (ad : D.adm s = true) (recurs : Recurrent D s u) : Correct D d s u := by
    obtain ⟨t,res⟩ := ok s ad
    obtain ⟨n,late,rfl⟩ := recurs t
    exact res n late
  refine ⟨fun s u a h => (good s u a h).1, ?_⟩
  intro s u t v a h b k eq
  exact Option.some.inj (((good s u a h).2.symm.trans (congrArg d eq)).trans (good t v b k).2)

/-- Consume one census entry per fresh visit. No equality test on the
hidden state type is used by the proof or by the observer. -/
theorem repeatVisit (states : List S) (full : ∀ x, x ∈ states) (f : Nat → S) :
    ∃ i j, i < j ∧ j ≤ states.length ∧ f i = f j := by
  have aux (m k : Nat) (xs : List S) (size : xs.length = m)
      (cover : ∀ x, x ∈ xs ∨ ∃ i < k, f i = x) :
      ∃ i j, i < j ∧ j ≤ k+m ∧ f i = f j := by
    induction m generalizing k xs with
    | zero =>
      rcases cover (f k) with mem|⟨i,lt,eq⟩
      · rw [List.length_eq_zero_iff.mp size] at mem
        exact False.elim (List.not_mem_nil mem)
      exact ⟨i,k,lt,Nat.le_refl _,eq⟩
    | succ m ih =>
      rcases cover (f k) with mem|⟨i,lt,eq⟩
      · obtain ⟨l,r,rfl⟩ := List.append_of_mem mem
        rw [show k+(m+1) = k+1+m by omega]
        apply ih (k+1) (l ++ r)
        · simp only [List.length_append,List.length_cons] at size ⊢
          omega
        intro x
        rcases cover x with seen|⟨i,lt,eq⟩
        · rcases List.mem_append.mp seen with a|b
          · exact .inl (List.mem_append_left _ a)
          rcases List.mem_cons.mp b with eq|c
          · exact .inr ⟨k,Nat.lt_succ_self _,eq.symm⟩
          exact .inl (List.mem_append_right _ c)
        exact .inr ⟨i,Nat.lt_succ_of_lt lt,eq⟩
      exact ⟨i,k,lt,Nat.le_add_right _ _,eq⟩
  simpa only [Nat.zero_add] using aux states.length 0 states rfl (fun x => .inl (full x))

/-- Each trajectory is periodic after at most N-1 steps with gap ≤ N. -/
def warmup := D.states.length - 1

private theorem period (s : S) :
    ∃ p, 0 < p ∧ p ≤ D.states.length ∧
      ∀ n ≥ warmup D, run D (n+p) s = run D n s := by
  obtain ⟨i,j,lt,le,eq⟩ := repeatVisit D.states D.full (fun n => run D n s)
  refine ⟨j-i,by omega,by omega,?_⟩
  have later (k : Nat) : run D (j+k) s = run D (i+k) s := by
    induction k with
    | zero => exact eq.symm
    | succ k ih =>
      exact congrArg D.step ih
  intro n late
  unfold warmup at late
  have h := later (n-i)
  rwa [show j+(n-i) = n+(j-i) by omega, show i+(n-i) = n by omega] at h

theorem returns (s : S) {n : Nat} (late : warmup D ≤ n) :
    Recurrent D s (run D n s) := by
  obtain ⟨p,pos,_,again⟩ := period D s
  intro t
  induction t with
  | zero => exact ⟨n,Nat.zero_le _,rfl⟩
  | succ t ih =>
    obtain ⟨k,h,eq⟩ := ih
    by_cases lt : n ≤ k
    · exact ⟨k+p,by omega,(again _ (Nat.le_trans late lt)).trans eq⟩
    exact ⟨n,by omega,rfl⟩

private def sample : Nat → S → List S
  | 0,_ => []
  | n+1,s => s :: sample n (D.step s)

private theorem sampleIff (s u : S) (n m : Nat) :
    u ∈ sample D n (run D m s) ↔ ∃ k < n, run D (m+k) s = u := by
  induction n generalizing m with
  | zero => simp [sample]
  | succ n ih =>
    rw [sample,List.mem_cons]
    change u = run D m s ∨ u ∈ sample D n (run D (m+1) s) ↔ _
    rw [ih]
    constructor
    · rintro (rfl|⟨k,lt,eq⟩)
      · exact ⟨0,Nat.zero_lt_succ _,rfl⟩
      exact ⟨k+1,Nat.succ_lt_succ lt,by rwa [show m+(k+1) = m+1+k by omega]⟩
    rintro ⟨_|k,lt,eq⟩
    · exact .inl eq.symm
    exact .inr ⟨k,Nat.lt_of_succ_lt_succ lt,by rwa [show m+1+k = m+(k+1) by omega]⟩

/-- One census-sized window after warmup contains exactly the recurrent
states, including phases occurring later than the first full cycle. -/
def orbit (s : S) : List S :=
  sample D D.states.length (run D (warmup D) s)

theorem orbitIff (s u : S) : u ∈ orbit D s ↔ Recurrent D s u := by
  rw [orbit,sampleIff]
  constructor
  · rintro ⟨k,_,rfl⟩
    exact returns D s (Nat.le_add_right _ _)
  intro recur
  obtain ⟨p,pos,le,again⟩ := period D s
  obtain ⟨n,late,hit⟩ := recur (warmup D)
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases large : warmup D + p ≤ n
    · apply ih (n-p) (by omega) (by omega)
      have eq := again (n-p) (by omega)
      rw [Nat.sub_add_cancel (by omega : p ≤ n),hit] at eq
      exact eq.symm
    exact ⟨n-warmup D,by omega,by rwa [Nat.add_sub_of_le late]⟩

def table : List (S × S) :=
  (D.states.filter D.adm).flatMap fun s => (orbit D s).map fun u => (s,u)

theorem entry (s u : S) :
    (s,u) ∈ table D ↔ D.adm s = true ∧ Recurrent D s u := by
  simp only [table,List.mem_flatMap,List.mem_filter,List.mem_map,Prod.mk.injEq,orbitIff]
  constructor
  · rintro ⟨_,⟨_,ok⟩,_,recur,rfl,rfl⟩
    exact ⟨ok,recur⟩
  exact fun h => ⟨s,⟨D.full s,h.1⟩,u,h.2,rfl,rfl⟩

variable [DecidableEq B]

def codebook : List (B × K) :=
  (table D).map fun p => (D.read p.2,D.target p.1)

def lookup (rows : List (B × K)) (b : B) : Option K :=
  (rows.find? (fun p => decide (p.1 = b))).map Prod.snd

/-- Only a compiled table of visible readings and answers is needed
at runtime. A reading absent from the table yields no answer. -/
def decode : B → Option K := lookup (codebook D)

private theorem agrees (h : Compatible D) {s u : S} (pair : (s,u) ∈ table D) :
    Correct D (decode D) s u := by
  obtain ⟨ad,recurs⟩ := (entry D s u).mp pair
  refine ⟨h.1 s u ad recurs,?_⟩
  have hit : ((codebook D).find? (fun p => decide (p.1 = D.read u))).isSome :=
    List.find?_isSome.mpr ⟨(D.read u,D.target s),List.mem_map.mpr ⟨(s,u),pair,rfl⟩,decide_eq_true rfl⟩
  obtain ⟨row,eq⟩ := Option.isSome_iff_exists.mp hit
  obtain ⟨⟨t,v⟩,mem,rfl⟩ := List.mem_map.mp (List.mem_of_find?_eq_some eq)
  obtain ⟨ok,seen⟩ := (entry D t v).mp mem
  have obs := List.find?_some eq
  have same := h.2 t v s u ok seen ad recurs (of_decide_eq_true obs)
  unfold decode lookup
  rw [eq]
  exact congrArg some same

theorem bounded (h : Compatible D) (s : S) (ad : D.adm s = true)
    {n : Nat} (late : warmup D ≤ n) : Correct D (decode D) s (run D n s) :=
  agrees D h ((entry D _ _).mpr ⟨ad,returns D s late⟩)

theorem criterion : Decodable D ↔ Compatible D :=
  ⟨necessary D,fun h => ⟨decode D,fun s ad => ⟨warmup D,fun _ late => bounded D h s ad late⟩⟩⟩

def check [DecidableEq K] : Bool :=
  let d := decode D
  (table D).all fun p =>
    D.restore p.1 p.2 && decide (d (D.read p.2) = some (D.target p.1))

theorem checkIff [DecidableEq K] : check D = true ↔ Decodable D := by
  simp only [check,List.all_eq_true,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · intro h
    refine ⟨decode D,fun s ad => ⟨warmup D,fun n late => ?_⟩⟩
    exact h (s,run D n s) ((entry D _ _).mpr ⟨ad,returns D s late⟩)
  rintro h ⟨s,u⟩ pair
  exact agrees D (necessary D h) pair

#print axioms orbitIff
#print axioms criterion
#print axioms checkIff
end OperationalNetwork.Actica.Tail

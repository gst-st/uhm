import ActicaValueSign
set_option autoImplicit false

/-! A fixed return can act again until every edge refuses. Only actual
changes are counted. Sources can fan out, share targets or be absent. -/
namespace UHM.Priority
open LearningLoop

variable {I J : Type} [DecidableEq J]

def fire (s : I → Nat) (v : J → Nat) (e : I × J) (j : J) :=
  if j = e.2 then hit (s e.1) (v j) else v j

def quiet (s : I → Nat) (edges : List (I × J)) (v : J → Nat) :=
  ∀ e ∈ edges, s e.1 < v e.2

inductive Writes (s : I → Nat) (edges : List (I × J)) (v : J → Nat) :
    Nat → (J → Nat) → Prop
  | empty : Writes s edges v 0 v
  | more {n : Nat} {u : J → Nat} (e : I × J) :
      Writes s edges v n u → e ∈ edges → u e.2 ≤ s e.1 →
      Writes s edges v (n+1) (fire s u e)

def fuel (s : I → Nat) (edges : List (I × J)) (v : J → Nat) :=
  (edges.map (fun e => s e.1+1-v e.2)).sum

variable {s : I → Nat} {edges : List (I × J)} {v u : J → Nat} {n : Nat}

theorem raises (s : I → Nat) (v : J → Nat) (e : I × J) (j : J) :
    v j ≤ fire s v e j := by
  unfold fire hit
  split
  · split <;> omega
  exact Nat.le_refl _

theorem spends (e : I × J) (live : v e.2 ≤ s e.1) (ls : List (I × J)) :
    fuel s ls (fire s v e) ≤ fuel s ls v ∧
    (e ∈ ls → fuel s ls (fire s v e) < fuel s ls v) := by
  induction ls with
  | nil => exact ⟨Nat.le_refl _,fun h => False.elim (List.not_mem_nil h)⟩
  | cons f ls ih =>
    simp only [fuel,List.map_cons,List.sum_cons] at ih ⊢
    obtain ⟨le,lt⟩ := ih
    have mono := raises s v e f.2
    refine ⟨by omega,?_⟩
    intro mem
    rcases List.mem_cons.mp mem with eq|inside
    · subst f
      have inc : fire s v e e.2 = v e.2+1 := by
        simp only [fire,ite_true,hit,ite_eq_left live]
      rw [inc]
      omega
    have := lt inside
    omega

theorem budget (h : Writes s edges v n u) : n + fuel s edges u ≤ fuel s edges v := by
  induction h with
  | empty => rw [Nat.zero_add]; exact Nat.le_refl _
  | more e _ mem ok ih =>
    have := (spends _ ok _).2 mem
    omega

/-- Construct a completion from any legal prefix, without a fairness
assumption about infinite sequences of refused requests. -/
theorem finish (h : Writes s edges v n u) :
    ∃ t w, Writes s edges v (n+t) w ∧ quiet s edges w := by
  have find (a : J → Nat) (ls : List (I × J)) :
      quiet s ls a ∨ ∃ e ∈ ls, a e.2 ≤ s e.1 := by
    induction ls with
    | nil => exact .inl fun _ bad => False.elim (List.not_mem_nil bad)
    | cons e l ih =>
      rcases Nat.lt_or_ge (s e.1) (a e.2) with lt|ge
      · rcases ih with all|⟨f,mem,ok⟩
        · left
          intro f mem
          rcases List.mem_cons.mp mem with eq|inList
          · subst f
            exact lt
          exact all f inList
        exact .inr ⟨f,List.mem_cons_of_mem _ mem,ok⟩
      exact .inr ⟨e,List.mem_cons_self,ge⟩
  suffices aux : ∀ k a i, Writes s edges v i a → fuel s edges a ≤ k →
      ∃ t w, Writes s edges v (i+t) w ∧ quiet s edges w from
    aux _ _ _ h (Nat.le_refl _)
  intro k
  induction k with
  | zero =>
    intro a i path low
    rcases find a edges with stop|⟨e,mem,ok⟩
    · exact ⟨0,a,path,stop⟩
    exact False.elim (Nat.not_lt_zero _ (Nat.lt_of_lt_of_le ((spends _ ok _).2 mem) low))
  | succ k ih =>
    intro a i path low
    rcases find a edges with stop|⟨e,mem,ok⟩
    · exact ⟨0,a,path,stop⟩
    have lt := (spends _ ok _).2 mem
    obtain ⟨t,w,p,q⟩ := ih _ _ (.more e path mem ok) (by omega)
    exact ⟨t+1,w,by rwa [show i+(t+1) = i+1+t by omega],q⟩

/-- Pointwise least closed extension, even for overlapping routes. -/
theorem envelope (h : Writes s edges v n u) (done : quiet s edges u) (j : J) (b : Nat) :
    u j ≤ b ↔ v j ≤ b ∧ ∀ e ∈ edges, e.2 = j → s e.1 < b := by
  constructor
  · intro le
    have grows {k : Nat} {w : J → Nat} (p : Writes s edges v k w) : v j ≤ w j := by
      induction p with
      | empty => exact Nat.le_refl _
      | more e _ _ _ ih => exact Nat.le_trans ih (raises _ _ _ _)
    refine ⟨Nat.le_trans (grows h) le,?_⟩
    intro e mem eq
    exact Nat.lt_of_lt_of_le (done e mem) (eq.symm ▸ le)
  rintro ⟨lo,ceil⟩
  clear done
  induction h with
  | empty => exact lo
  | more e _ mem ok ih =>
    unfold fire
    split
    · rename_i eq
      have lt := ceil e mem eq.symm
      unfold hit
      split <;> omega
    exact ih

theorem independent {k : Nat} {w : J → Nat}
    (h : Writes s edges v n u) (p : Writes s edges v k w)
    (a : quiet s edges u) (b : quiet s edges w) (j : J) : u j = w j := by
  have e (c : Nat) := (envelope h a j c).trans (envelope p b j c).symm
  exact Nat.le_antisymm ((e _).mpr (Nat.le_refl _)) ((e _).mp (Nat.le_refl _))

end UHM.Priority

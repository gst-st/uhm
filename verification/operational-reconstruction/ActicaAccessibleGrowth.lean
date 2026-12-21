import ActicaRecordLift
import ActicaDisplayEntropy
import ActicaPersistentCuts
set_option autoImplicit false

/-! Separate a split available somewhere in state space from a
renewable supply in one initial display class. -/
namespace UHM.AccessibleGrowth
open RecordLift FibreCost PersistentCuts

variable {S V : Type} {o : S → V} {P : V → V} (D : Shuffle S)

theorem forwards (n : Nat) (x : S) :
    Nat.repeat D.run n (Nat.repeat D.undo n x) = x := by
  induction n with
  | zero => rfl
  | succ n ih =>
    conv => lhs; arg 2; rw [Nat.add_comm]
    rw [CorrelationAge.join D.run]
    change Nat.repeat D.run n (D.run (D.undo _)) = _
    rw [D.right,ih]

theorem samePast {F : S → S} (h : Lifts o P F) (x y : S) {i j : Nat} (le : i ≤ j)
    (tied : now F o j x = now F o j y) : now F o i x = now F o i y := by
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le le
  unfold now at tied ⊢
  rw [CorrelationAge.join,CorrelationAge.join] at tied
  exact (allPast h _ k).symm.trans ((congrArg (Nat.repeat P k) tied).trans (allPast h _ k))

theorem keeps {F : S → S} (h : Lifts o P F) : Keeps F o :=
  fun x y e same => e (retains h x y same)

/-- One genuine split implies a permanent difference starting at any
prescribed delay somewhere in the complete state space. The pair of
preparations can depend on that delay. -/
theorem delayed (h : Lifts o P D.run) (new : New o D.run) (n : Nat) :
    ∃ x y, (∀ i ≤ n, now D.run o i x = now D.run o i y) ∧
      ∀ j, n < j → now D.run o j x ≠ now D.run o j y := by
  obtain ⟨a,b,same,diff⟩ := new
  refine ⟨Nat.repeat D.undo n a,Nat.repeat D.undo n b,?_,?_⟩
  · intro i le
    apply samePast h _ _ le
    unfold now
    rw [forwards,forwards,same]
  intro j lt eq
  have atNext := samePast h _ _ lt eq
  unfold now at atNext
  change o (D.run (Nat.repeat D.run n _)) = o (D.run (Nat.repeat D.run n _)) at atNext
  rw [forwards,forwards] at atNext
  exact diff atNext

/-- The supply condition can be checked entirely on the predecessor. -/
def Forks (P : V → V) := ∀ u, ∃ v w, P v = u ∧ P w = u ∧ v ≠ w

def Supply (o : S → V) (F : S → S) :=
  ∀ t x, ∃ y, (∀ i ≤ t, now F o i x = now F o i y) ∧
    now F o (t+1) x ≠ now F o (t+1) y

variable [DecidableEq V]

theorem criterion (pick : V → S) (covers : ∀ v, o (pick v) = v) (h : Lifts o P D.run) :
    Supply o D.run ↔ Forks P := by
  constructor
  · intro supply u
    obtain ⟨y,same,diff⟩ := supply 0 (pick u)
    have prev : o (pick u) = o y := same 0 (Nat.le_refl _)
    exact ⟨o (D.run (pick u)),o (D.run y),(h _).trans (covers u),
      (h y).trans (prev.symm.trans (covers u)),diff⟩
  intro fork t x
  obtain ⟨v,w,pv,pw,ne⟩ := fork (now D.run o t x)
  have other : ∃ z, P z = now D.run o t x ∧ now D.run o (t+1) x ≠ z := by
    by_cases e : now D.run o (t+1) x = v
    · exact ⟨w,pw,fun a => ne (e.symm.trans a)⟩
    exact ⟨v,pv,e⟩
  obtain ⟨z,hz,different⟩ := other
  let y := Nat.repeat D.undo (t+1) (pick z)
  have after : now D.run o (t+1) y = z := (congrArg o (forwards D _ _)).trans (covers z)
  refine ⟨y,?_,fun eq => different (eq.trans after)⟩
  intro i le
  exact samePast h _ _ le (hz.symm.trans ((congrArg P after.symm).trans (h _)))

omit [DecidableEq V] in
/-- The different histories can all start at ONE specified display.
They are supported by different hidden preparations in that fibre. -/
theorem within (h : Lifts o P D.run) (supply : Supply o D.run) (x : S) (n : Nat) :
    ∃ l : List (Fibre o (o x)), l.length = 2^n ∧
      (l.map Subtype.val).Nodup ∧ ((l.map Subtype.val).map (now D.run o n)).Nodup := by
  refine binary (F := D.run) (O := o) (Subtype.val : Fibre o (o x) → S) ⟨x,rfl⟩ n ?_ ?_
  · intro i _ a b diff
    exact keeps h _ _ diff
  intro i _ a
  obtain ⟨y,eq,next⟩ := supply i a.val
  have prev : o a.val = o y := eq 0 (Nat.zero_le _)
  exact ⟨⟨y,prev.symm.trans a.property⟩,eq i (Nat.le_refl _),next⟩

/-- The product law is sharp on the occupied support, including
nonuniform and duplicated preparations. -/
theorem grows (h : Lifts o P D.run) (xs : List S) (n : Nat) :
    DisplayEntropy.weight xs (now D.run o (n+1)) < DisplayEntropy.weight xs (now D.run o n) ↔
    ∃ x ∈ xs, ∃ y ∈ xs, now D.run o n x = now D.run o n y ∧
      now D.run o (n+1) x ≠ now D.run o (n+1) y := by
  let f := now D.run o n
  have lift : Lifts f P D.run := by
    intro x
    have commute : Nat.repeat D.run n (D.run x) = Nat.repeat D.run (n+1) x := by
      rw [Nat.add_comm,CorrelationAge.join]; rfl
    unfold f now
    rw [commute]
    exact h _
  have eq : now D.run o (n+1) = f ∘ D.run := by
    funext x
    unfold f now
    rw [Nat.add_comm,CorrelationAge.join]; rfl
  rw [eq]
  exact (DisplayEntropy.strict xs (retains lift)).2.2

end UHM.AccessibleGrowth

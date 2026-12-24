import ActicaSelfSupply
set_option autoImplicit false

/-! Accounting for a recorded program and actually producing that
program from a smaller preparation are different tests. No external
scheduler chooses the commands on the smaller preparation. -/
namespace UHM.Regeneration
open ExistenceLaw SelfSupply StockWord
variable {d : Nat} {X : Type} (P : Source X d) (M : Meter d) (x : X)

/-- Every active cycle has at least one positive working requirement.
The proof uses funding before receipts, not a prescribed list of needs. -/
theorem activeNeed (c : Complete P) (h : Checked P M) (s : selects P x = true) :
    ∃ i, 0 < need P M x i := by
  let b := start P x
  have ng := closed P x (account P M x h)
  have changed := (allSteps P x c).mp ((selection P x c ng).mp s) b
  by_cases z : ∀ i, need P M x i = 0
  · apply False.elim
    apply changed
    apply ng b (b+1) (Nat.lt_succ_self _)
    intro i
    have w := (least P M x h (fun _ => 0)).mpr (fun j => Nat.le_of_eq (z j)) i
    unfold cycleWord at w
    cases l : span P x with
    | zero => exact False.elim (Nat.ne_of_gt (positive P x) l)
    | succ k =>
      rw [l,word,Runs] at w
      obtain ⟨t,eq,_⟩ := w
      have e : stock P x (b+1) i + (entry M (stock P x b) i).take =
          stock P x b i + (entry M (stock P x b) i).give := h.balance _ _
      unfold b at *
      omega
  · obtain ⟨i,ne⟩ := Decidable.not_forall.mp z
    exact ⟨i,Nat.pos_of_ne_zero ne⟩

theorem remade (h : Checked P M) (i : Fin d) (pos : 0 < need P M x i) :
    (∃ a ∈ cycleWord P M x i, 0 < a.take) ∧ (∃ a ∈ cycleWord P M x i, 0 < a.give) :=
  turnover (repeated P M x h i) pos

def Same (u v : Stock d) := M.move u = M.move v ∧ M.leak u = M.leak v

/-- All edges, including unused ones, and all losses are compared. -/
def Matches (y : X) (n : Nat) := ∀ t, t < span P x →
  Same M (stock P y (n+t)) (stock P x (start P x+t))

theorem sameWord {y : X} {n : Nat} (e : Matches P M x y n) (i : Fin d) :
    word P M y i n (span P x) = cycleWord P M x i := by
  have aux (k l r : Nat) (eq : ∀ t, t < k →
      Same M (stock P y (l+t)) (stock P x (r+t))) :
      word P M y i l k = word P M x i r k := by
    induction k generalizing l r with
    | zero => rfl
    | succ k ih =>
      obtain ⟨m,b⟩ := eq 0 (Nat.zero_lt_succ _)
      simp only [Nat.add_zero] at m b
      rw [word,word]
      rw [List.cons.injEq]
      constructor
      · simp only [entry,m,b]
      · apply ih
        intro t lt
        rw [Nat.add_right_comm l 1 t,Nat.add_right_comm r 1 t]
        exact eq _ (Nat.succ_lt_succ lt)
  exact aux _ _ _ e

theorem replay (h : Checked P M) {y : X} (e : Matches P M x y 0) :
    stock P y 0 = stock P y (span P x) ∧ ∀ i, need P M x i ≤ P.read y i := by
  have same (i : Fin d) :
      stock P y 0 i = stock P y (span P x) i ∧ need P M x i ≤ stock P y 0 i := by
    have r := paid P M y h i 0 (span P x)
    rw [sameWord P M x e,Nat.zero_add] at r
    obtain ⟨t,a,b⟩ := (exactRun _ _ _).mp r
    rw [← balanced (repeated P M x h i)] at b
    exact ⟨a.trans b.symm,a.symm ▸ Nat.le_add_right _ _⟩
  exact ⟨funext (fun i => (same i).1),fun i => (same i).2⟩

/-- One autonomous replay certifies all future replays. -/
theorem forever (c : Complete P) (h : Checked P M) (y : X) :
    Matches P M x y 0 ↔ ∀ k, Matches P M x y (k*span P x) := by
  constructor
  · intro first k
    have r := (replay P M x h first).1
    induction k with
    | zero => rwa [Nat.zero_mul]
    | succ k ih =>
      intro t l
      rw [Nat.succ_mul,Nat.add_comm (k*span P x),Nat.add_assoc]
      have a := transport P y c r (k*span P x+t)
      rw [Nat.zero_add] at a
      rw [← a]
      exact ih _ l
  · intro all
    simpa only [Nat.zero_mul] using all 0

/-- Exact criterion that a realization actually uses the minimum.
Every port independently loses its inherited stock at some contact,
possibly at different instants. -/
theorem replacement (h : Checked P M) {y : X} (e : Matches P M x y 0) :
    P.read y = need P M x ↔ ∀ i,
      Exhausts (word P M y i 0 (span P x)) (P.read y i) (P.read y i) := by
  have single (i) : need P M x i = P.read y i ↔
      Exhausts (word P M y i 0 (span P x)) (P.read y i) (P.read y i) := by
    rw [sameWord P M x e]
    have r := (least P M x h _).mpr (replay P M x h e).2 i
    apply tight r
    unfold cycleWord
    cases n : span P x with
    | zero => exact False.elim (Nat.ne_of_gt (positive P x) n)
    | succ _ => rw [word]; exact List.cons_ne_nil _ _
  exact ⟨fun eq i => (single i).mp (congrFun eq.symm i),
    fun all => funext fun i => ((single i).mpr (all i)).symm⟩

end UHM.Regeneration

import ActicaSeedTest
set_option autoImplicit false

/-! The recorded activity and the measured transfers agree forever.
The autonomous realizability of the minimum is opposite, even allowing
arbitrary preparations of the second device. -/
namespace UHM.SeedTest
open ExistenceLaw SelfSupply StockWord Rebuilt

theorem noDebit (l : Bool) :
    need (switch l) (wiring l) full 2 = 0 := by
  have idle : ∀ b k, entry (wiring l) (display (b,k)) 2 = ⟨0,0⟩ := by
    intro b k
    cases l <;> cases b <;> cases k <;> rfl
  have zero (n k : Nat) : summary (word (switch l) (wiring l) full 2 n k) = ⟨0,0⟩ := by
    induction k generalizing n with
    | zero => rfl
    | succ k ih =>
      rw [word,summary,ih]
      let z := state (switch l) full n
      change (entry (wiring l) (display z) 2).compose ⟨0,0⟩ = _
      rw [idle z.1 z.2]
      rfl
  unfold need cycleWord
  rw [zero]

theorem cannot (y : Body) : ¬Regenerates (switch true) (wiring true) full y := by
  intro r
  have eq := (criterion _ _ _ _ (covered true) (funded true) intervention.2.1).mp r
  have off : y.2.toNat = 0 := (congrFun eq.1 2).trans (noDebit true)
  have fixed : tick (switch true) y = y := by
    obtain ⟨b,k⟩ := y
    cases k
    · rfl
    · exact False.elim (Nat.one_ne_zero off)
  exact (allSteps _ _ (covered true)).mp r.1 0 (congrArg display fixed.symm)

private theorem eraseKey (x : Body) :
    ∀ i, (entry (wiring false) (display x) i).take = display (x.1,false) i := by
  obtain ⟨b,k⟩ := x
  cases b <;> cases k <;> decide

theorem rebuild : ∃ y, Regenerates (switch false) (wiring false) full y := by
  let P := switch false
  let M := wiring false
  let t := start P full
  let z := state P full t
  let y := (z.1,false)
  have law : Checked P M := funded false
  have tracks (n : Nat) : (state P y n).1 = (state P full (t+n)).1 := by
    induction n with
    | zero => rfl
    | succ _ ih => exact congrArg Bool.not ih
  have matchFirst : Regeneration.Matches P M full y 0 := by
    intro n _
    have agree : ∀ a b c : Bool, ∀ i j,
        M.move (display (a,b)) i j = M.move (display (a,c)) i j := by
      unfold M
      decide
    refine ⟨?_,rfl⟩
    rw [Nat.zero_add]
    have b := agree (state P full (t+n)).1 (state P y n).2 (state P full (t+n)).2
    have e : state P y n = ((state P full (t+n)).1,(state P y n).2) :=
      Prod.ext (tracks n) rfl
    unfold stock
    rw [e]
    exact funext (fun i => funext (b i))
  refine ⟨y,(criterion P M full y (covered false) law intervention.1).mpr ⟨?_,matchFirst⟩⟩
  funext i
  apply Nat.le_antisymm _ ((Regeneration.replay P M full law matchFirst).2 i)
  have a : P.read y i = (entry M (stock P full t) i).take := (eraseKey z i).symm
  rw [a]
  unfold need cycleWord
  cases e : span P full with
  | zero => exact False.elim (Nat.ne_of_gt (positive P full) e)
  | succ k =>
    rw [word,summary]
    exact Nat.le_add_right _ _

end UHM.SeedTest

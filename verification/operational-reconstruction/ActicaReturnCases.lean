import ActicaPoweredGrowth
set_option autoImplicit false

namespace UHM.Powered
open OperationalNetwork.Inquiry Iteration Threshold Point
open Development ReturnPort ActicaProduction

def actual (k : Int) (x : Point) (r : Nat) :=
  (plant k).prod x ((plant k).desc x) r

theorem wired (k : Int) : Wired (actual k) (instrument k) :=
  fun _ => ⟨rfl,rfl⟩

theorem ordered (k : Int) : OrderLaw (instrument k) arrow :=
  ⟨Threshold.refl,Threshold.trans,fun {_ _ _ _} => FirstSource.joint k _ _ _ _⟩

theorem upgradeable :
    arrow ((instrument 1).step FirstSource.anchor FirstSource.anchor) FirstSource.anchor ∧
    ¬ Trap (instrument 1) arrow FirstSource.anchor := by
  apply internal (ordered 1) FirstSource.chain
  · exact (show ¬ (1 : Int) ≤ 0 by decide)
  · exact .inr (show (0 : Int) ≤ 1 by decide)
  intro n
  refine ⟨_,_,.root,.root,?_⟩
  exact (bilateral n).1

/-- Each new command defeats the whole old vocabulary, including all
its words. In this model the saturation depth is one. -/
theorem required (i : Nat) :
    let d := name (instrument 1).step FirstSource.anchor
    ¬ ∃ x, Old (instrument 1) arrow (d i) x ∧ arrow x (d (i+1+1)) := by
  apply upgrade (ordered 1) upgradeable.1 upgradeable.2 i 1
  have h (x : Point) : law 1 x (law 1 x x) = law 1 x x := by
    cases x with
    | low | high => rfl
    | cell j =>
      change law 1 (cell j) (closed 1 (cell j)) = closed 1 (cell j)
      rw [(bilateral j).1]
      simp [law,applyAt,shift]
  let b := name (instrument 1).step FirstSource.anchor i
  change arrow (law 1 b b) (law 1 b (law 1 b b))
  rw [h]
  exact Threshold.refl _

theorem gate (s : Body) :
    (∀ i j, arrow (history (actual 1) (FirstSource.anchor,s) i).1
      (history (actual 1) (FirstSource.anchor,s) j).1 ↔ j ≤ i) ↔
        2 ≤ available s ∧ available s ≤ 4 := by
  rw [exact_growth (wired 1) (ordered 1) upgradeable.1 s]
  exact ⟨And.right,fun h => ⟨upgradeable.2,h⟩⟩

theorem stationary (x : Point) (s : Body) (n : Nat) :
    history (actual 0) (x,s) n = (x,s) := by
  have fix (i : Nat) : name (instrument 0).step x i = x := by
    induction i with
    | zero => rfl
    | succ i ih => rw [name,ih]; exact frozen x
  rw [run (wired 0),fix]

theorem moving (j : Int) (s : Body) (n : Nat) :
    history (actual 1) (cell j,s) n = (cell (j + ↑(n*quota s)),s) := by
  have advance (i : Nat) : name (instrument 1).step (cell j) i = cell (j + i) := by
    induction i with
    | zero => rw [name]; simp
    | succ i ih =>
      rw [name,ih]
      exact ((bilateral (j+i)).1).trans (congrArg cell (by omega))
  rw [run (wired 1),advance]

/-- Permanently divert whatever is present at the outlet. This is a
different physical connection. No return from the sink is credited. -/
def drain (s : Body) : Body :=
  let z := contact ((contact s).1,false)
  (turn z.1,z.2)

def spent (s : Body) : Nat → Nat
  | 0 => 0
  | n+1 => (contact s).2.toNat + spent (drain s) n

theorem finite_sink (s : Body) (n : Nat) : spent s n ≤ stock s := by
  induction n generalizing s with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    have cost : stock (drain s) = CarrierLoop.mass (contact s).1 := by
      unfold drain stock
      simp only [balance]
      exact loan ((contact s).1,false)
    have h := ih (drain s)
    rw [cost] at h
    rw [spent,← loan s,stock,Nat.add_comm]
    exact Nat.add_le_add_right h _

end UHM.Powered

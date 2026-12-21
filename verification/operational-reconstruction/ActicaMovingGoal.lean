import ActicaReturnCases
import ActicaSelfTrace
set_option autoImplicit false

/-! The budget b limits commands only. It does not bound the unknown
signal s. Crossing is tested against the initial signal, not the budget. -/
namespace UHM.MovingGoal
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry Iteration
open Development

theorem invariant {M : AutRealObj} (C : SelfReproCert M)
    {G : Type} (g : M.O → G) (x : SelfTrace.State M) (n : Nat) :
    g (SelfTrace.org (Carry.orbit (SelfTrace.update C) x n)) = g (SelfTrace.org x) :=
  congrArg g (SelfTrace.holds C x n)

variable {X O V : Type} {P : System X X O V} {R : X → X → Prop}
  {a b s : X} {i j : Nat}

def Escapes (P : System X X O V) (R : X → X → Prop) (b s : X) :=
  ∃ w : List X, (∀ k ∈ w, R b k) ∧ ¬ R s (run P w s)

def Stops (P : System X X O V) (R : X → X → Prop) (a : X) :=
  let f := name P.step a
  ∀ n, R (f (n+1)) (P.step (f n) (f (n+1)))

local notation "d" => name P.step a
variable (L : OrderLaw P R)
include L

theorem one : Escapes P R b s ↔ ¬ R s (P.step b s) := by
  constructor
  · rintro ⟨w,allowed,out⟩ stop
    apply out
    suffices ∀ x, R s x → R s (run P w x) from this s (L.refl _)
    clear out
    induction w with
    | nil => exact fun _ h => h
    | cons k w ih =>
      intro x h
      exact ih (fun u hu => allowed u (List.mem_cons_of_mem _ hu)) _
        (L.trans stop (L.both (allowed k List.mem_cons_self) h))
  intro h
  refine ⟨[b],?_,h⟩
  intro k hk
  obtain rfl := List.mem_singleton.mp hk
  exact L.refl _

variable (up : R (P.step a a) a)
include up

theorem bounded (halt : Stops P R a) (lt : i < j) :
    R (d j) (P.step (d i) (d j)) := by
  cases j with
  | zero => exact False.elim (Nat.not_lt_zero _ lt)
  | succ k =>
    exact L.trans (halt k) (L.both (later L up (Nat.le_of_lt_succ lt)) (L.refl _))

theorem cut (clear : ¬ Trap P R a) (halt : Stops P R a) (i j : Nat) :
    Escapes P R (d i) (d j) ↔ j ≤ i := by
  rw [one L]
  refine ⟨fun h => Nat.le_of_not_gt fun lt => h (bounded L up halt lt),?_⟩
  intro hit back
  exact Nat.not_succ_le_self j (((criterion L up).mp clear j (j+1)).mp
    (L.trans back (L.both (later L up hit) (L.refl _))))

/-- Stability is needed only to recover positive local containment from
the negative fact that no word escapes. Decidability suffices. -/
theorem exact_cut (stable : ∀ x y, (¬ ¬ R x y) → R x y) :
    (¬ Trap P R a ∧ Stops P R a) ↔ ∀ i j, Escapes P R (d i) (d j) ↔ j ≤ i := by
  refine ⟨fun h => cut L up h.1 h.2,fun h => ⟨?_,?_⟩⟩
  · apply (criterion L up).mpr
    intro i j
    refine ⟨fun cover => Nat.le_of_not_gt fun lt => ?_,later L up⟩
    exact (one L).mp ((h i i).mpr (Nat.le_refl _))
      (L.trans cover (later L up (Nat.succ_le_of_lt lt)))
  intro i
  exact stable _ _ fun cross =>
    Nat.not_succ_le_self i ((h i (i+1)).mp ((one L).mpr cross))

/-- The next requirement on replacement commands is determined by the
current test on the very same candidates used as signals. -/
theorem dual (clear : ¬ Trap P R a) (halt : Stops P R a) (i j : Nat) :
    Escapes P R (d i) (d (j+1)) ↔ ¬ Escapes P R (d j) (d i) := by
  rw [cut L up clear halt, cut L up clear halt]
  exact ⟨Nat.not_le_of_gt,Nat.lt_of_not_ge⟩

/-- Without assuming a formula for the interaction, derive it on the
orbit from lower and upper bounds. No stability hypothesis. -/
theorem transition (halt : Stops P R a)
    (anti : ∀ x y, R x y → R y x → x = y)
    (lo : R (P.step (d i) (d j)) (d j))
    (hi : R (d (j+1)) (P.step (d i) (d j))) :
    P.step (d i) (d j) = d (if j ≤ i then j+1 else j) := by
  split
  · rename_i hit
    exact anti _ _ (L.both (later L up hit) (L.refl _)) hi
  · rename_i miss
    exact anti _ _ lo (bounded L up halt (Nat.lt_of_not_ge miss))

open Threshold Point ActicaProduction

omit L up in
theorem realized (i j : Nat) :
    let f := name (instrument 1).step FirstSource.anchor
    Escapes (instrument 1) arrow (f i) (f j) ↔ j ≤ i := by
  apply cut (Powered.ordered 1) Powered.upgradeable.1 Powered.upgradeable.2
  intro n
  have eq (i : Nat) : name (instrument 1).step FirstSource.anchor i = cell i := by
    induction i with
    | zero => rfl
    | succ i ih =>
      rw [name,ih]
      exact ((bilateral i).1).trans (congrArg cell (by omega))
  change arrow (name (instrument 1).step FirstSource.anchor (n+1))
    (law 1 (name (instrument 1).step FirstSource.anchor n)
      (name (instrument 1).step FirstSource.anchor (n+1)))
  rw [eq,eq]
  change (if (n:Int)+1 < (n:Int)+1 then (n:Int)+1+1 else (n:Int)+1) ≤ (n:Int)+1
  rw [ite_eq_right (Int.lt_irrefl _)]
  exact Int.le_refl _

end UHM.MovingGoal

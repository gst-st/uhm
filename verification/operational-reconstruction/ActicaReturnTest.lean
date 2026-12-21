import ActicaReturnCriterion
import ActicaReturnQueue
import ActicaReturnPairs
import ActicaReachableMemory
set_option autoImplicit false

/-! An executable decision. No unbounded stream or candidate period is
sampled. The decision works on two tables of at most |X|² pairs. -/
namespace UHM.ReturnTest
open ReturnQueue ReturnOrbit ReturnCriterion DepthKernel ReturnPairs ReachableMemory
variable {X : Type} (l r : X → X) (s : X)

def plant : Dynamics (List X) Unit X where
  seed := [s]
  step queue _ := step l r queue
  out queue := queue.headD s

theorem counted (n : Nat) : Nat.repeat (step l r) n [s] = state l r s n := by
  induction n with
  | zero => rfl
  | succ _ ih => exact congrArg (step l r) ih

theorem observed (n : Nat) : orbit (plant l r s) n = q l r s n :=
  congrArg (fun a : List X => a.headD s) (counted l r s n)

theorem finite : FiniteExact (plant l r s) ↔ Repeats Eq (q l r s) := by
  simp only [unary_finite,observed]
  constructor
  · rintro ⟨i,j,lt,h⟩
    refine ⟨i,j-i,by omega,?_⟩
    intro n ge
    rw [show n+(j-i) = j+(n-i) by omega,← h,show i+(n-i) = n by omega]
  rintro ⟨i,p,pos,h⟩
  refine ⟨i,i+p,by omega,fun t => ?_⟩
  rw [show i+p+t=i+t+p by omega]
  exact h _ (by omega)

variable [DecidableEq X] (xs : List X)

def closes : Bool :=
  let related := table l r xs (xs.length-1)
  let pairs := catalogue l r s xs
  pairs.all fun a => pairs.all fun b =>
    decide ((a.1,b.1) ∈ related → (a.2,b.2) ∈ related)

variable (full : ∀ x, x ∈ xs)
include full

theorem check :
    closes l r s xs = true ↔ Follows (Same l r (xs.length-1)) (q l r s) := by
  have occ := occurs l r (q l r s) (q_left l r s) (q_right l r s) xs full
  rw [q_zero] at occ
  simp only [closes,List.all_eq_true,decide_eq_true_eq,table_iff l r xs full]
  constructor
  · intro h i j
    exact h _ ((occ _).mpr ⟨i,rfl⟩) _ ((occ _).mpr ⟨j,rfl⟩)
  intro h a m b n
  obtain ⟨i,rfl⟩ := (occ _).mp m
  obtain ⟨j,rfl⟩ := (occ _).mp n
  exact h i j

theorem decision :
    closes l r s xs = true ↔ FiniteExact (plant l r s) := by
  rw [finite,criterion l r _ (q_left l r s) (q_right l r s) xs full, check l r s xs full]

theorem grows : closes l r s xs = false ↔ ∀ n, Growth (plant l r s) n := by
  constructor
  · intro h
    apply unary_growth
    intro i j lt tail
    have ok := (decision l r s xs full).mpr ((unary_finite _).mpr ⟨i,j,lt,tail⟩)
    rw [h] at ok
    contradiction
  intro g
  cases h : closes l r s xs with
  | false => rfl
  | true =>
    obtain ⟨_,_,states,exact',all⟩ := (decision l r s xs full).mp h
    have le := exact'.lower (g states.length) states all
    omega

end UHM.ReturnTest

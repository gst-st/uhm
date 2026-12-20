import Std
set_option autoImplicit false

/-! Exact concentration order for a fixed coarse partition.
Each row holds the integer masses of its microstates. Rows may have
different lengths. At threshold u/v, v>0, the positive-part sum
for the cell averages uses no division. The hidden term is measured
on the current joint table, without resampling between steps. -/
namespace UHM.Concentration

abbrev Table := List (List Nat)
def micro (u v : Nat) (l : List Nat) := (l.map fun x => v*x-u).sum
def shortage (u v : Nat) (l : List Nat) := (l.map fun x => u-v*x).sum
def row (u v : Nat) (l : List Nat) := v*l.sum - u*l.length
def visible (u v : Nat) (m : Table) := (m.map (row u v)).sum
def hidden (u v : Nat) (m : Table) :=
  (m.map fun l => min (micro u v l) (shortage u v l)).sum
def Flat (m : Table) := ∀ l ∈ m, ∀ x ∈ l, ∀ y ∈ l, x = y
def Spreads (m n : Table) := ∀ u v, visible u v n ≤ visible u v m

variable {m n : Table} (u v : Nat)
theorem rowBudget (l : List Nat) :
    row u v l + min (micro u v l) (shortage u v l) = micro u v l := by
  have signed : micro u v l + u*l.length = shortage u v l + v*l.sum := by
    induction l with
    | nil => simp [micro,shortage]
    | cons x l ih =>
      simp only [micro,shortage,List.map_cons,List.sum_cons,List.length_cons,
        Nat.mul_add,Nat.mul_succ] at ih ⊢
      omega
  unfold row
  omega

theorem balance (m : Table) :
    visible u v m + hidden u v m = micro u v m.flatten := by
  induction m with
  | nil => rfl
  | cons l t ih =>
    have step : micro u v (l ++ t.flatten) = micro u v l + micro u v t.flatten := by
      simp only [micro,List.map_append,List.sum_append]
    rw [List.flatten_cons,step,← ih,← rowBudget u v l]
    simp only [visible,hidden,List.map_cons,List.sum_cons]
    omega

private theorem total {l r : List Nat} (same : l.Perm r) : l.sum = r.sum := by
  induction same with
  | nil => rfl
  | cons x _ ih => simp only [List.sum_cons,ih]
  | swap => simp only [List.sum_cons]; omega
  | trans _ _ a b => exact a.trans b

theorem conserved (same : m.flatten.Perm n.flatten) :
    m.flatten.sum = n.flatten.sum ∧
    visible u v m + hidden u v m = visible u v n + hidden u v n := by
  rw [balance,balance]
  exact ⟨total same,total (same.map _)⟩

theorem direction (same : m.flatten.Perm n.flatten) :
    Spreads m n ↔ ∀ a b, hidden a b m ≤ hidden a b n := by
  constructor <;> intro order a b <;>
    have h := (conserved a b same).2 <;> have le := order a b <;> omega

private theorem sumZero (l : List Nat) (f : Nat → Nat) :
    (l.map f).sum = 0 ↔ ∀ x ∈ l, f x = 0 := by
  induction l with
  | nil => simp
  | cons x l ih => simp only [List.map_cons,List.sum_cons,Nat.add_eq_zero_iff,ih,List.forall_mem_cons]

theorem noGap (m : Table) :
    hidden u v m = 0 ↔ ∀ l ∈ m, (∀ x ∈ l, v*x ≤ u) ∨ (∀ x ∈ l, u ≤ v*x) := by
  induction m with
  | nil => simp [hidden]
  | cons l t ih =>
    have a : micro u v l = 0 ↔ ∀ x ∈ l, v*x ≤ u := by
      simp only [micro,sumZero,Nat.sub_eq_zero_iff_le]
    have b : shortage u v l = 0 ↔ ∀ x ∈ l, u ≤ v*x := by
      simp only [shortage,sumZero,Nat.sub_eq_zero_iff_le]
    rw [List.forall_mem_cons,← ih,← a,← b]
    have eqMin (x y : Nat) : min x y = 0 ↔ x = 0 ∨ y = 0 := by
      constructor
      · intro e
        rcases Nat.le_total x y with h|h
        · exact .inl ((Nat.min_eq_left h).symm.trans e)
        exact .inr ((Nat.min_eq_right h).symm.trans e)
      rintro (rfl|rfl)
      · exact Nat.min_eq_left (Nat.zero_le _)
      exact Nat.min_eq_right (Nat.zero_le _)
    simp only [hidden,List.map_cons,List.sum_cons,Nat.add_eq_zero_iff,eqMin]

theorem detect (m : Table) : Flat m ↔ ∀ a b, hidden a b m = 0 := by
  constructor
  · intro flat a b
    apply (noGap _ _ _).mpr
    rintro (_|⟨x,l⟩) mem
    · exact .inl (by simp)
    rcases Nat.le_total (b*x) a with le|le
    · exact .inl (fun y hy => (flat _ mem x List.mem_cons_self y hy) ▸ le)
    exact .inr (fun y hy => (flat _ mem x List.mem_cons_self y hy) ▸ le)
  intro h l mem x hx y hy
  rcases (noGap _ _ _).mp (h (x+y) 2) l mem with low|high
  · have a := low x hx
    have b := low y hy
    omega
  have a := high x hx
  have b := high y hy
  omega

theorem fromFlat (same : m.flatten.Perm n.flatten) (start : Flat m) :
    Spreads m n ∧ (Spreads n m ↔ Flat n) := by
  have zero := (detect _).mp start
  refine ⟨(direction same).mpr (fun a b => by rw [zero]; exact Nat.zero_le _),?_⟩
  rw [direction same.symm,detect n]
  simp only [zero,Nat.le_zero]

/-- A forward step and its exact reversal at fixed cell sizes.
Only the internal arrangement of the same four masses changes. -/
def sorted : Table := [[2,2],[0,0]]
def mixed : Table := [[2,0],[2,0]]
theorem echo : sorted.flatten.Perm mixed.flatten ∧ Spreads sorted mixed ∧
    ¬ Spreads mixed sorted ∧ visible 1 1 mixed < visible 1 1 sorted := by
  have p : sorted.flatten.Perm mixed.flatten := .cons 2 (.swap 0 2 [0])
  have flat : Flat sorted := by simp [Flat,sorted]
  have strict : visible 1 1 mixed < visible 1 1 sorted := by decide
  exact ⟨p,(fromFlat p flat).1,fun h => Nat.not_le_of_lt strict (h 1 1),strict⟩

/-- Identical observed probabilities and the same microscopic multiset.
Exchange only sites 3 and 4, with a single fixed observation partition.
Two preparations differing within the cells give opposite directions. -/
def faces (a b c d e f : Nat) : Table := [[a,b,c],[d,e,f]]
def exchange (a b c d e f : Nat) : Table := faces a b d c e f
theorem swapLaw (a b c d e f : Nat) :
    (faces a b c d e f).flatten.Perm (exchange a b c d e f).flatten :=
  .cons a (.cons b (.swap d c [e,f]))

theorem opposite :
    let a := faces 4 0 1 0 2 1
    let b := faces 4 1 0 2 0 1
    let c := exchange 4 0 1 0 2 1
    let d := exchange 4 1 0 2 0 1
    a.flatten.Perm b.flatten ∧ a.map List.sum = b.map List.sum ∧
    a.flatten.Perm c.flatten ∧ b.flatten.Perm d.flatten ∧
    Spreads a c ∧ ¬ Spreads c a ∧ Spreads d b ∧ ¬ Spreads b d := by
  have same : (faces 4 0 1 0 2 1).flatten.Perm (faces 4 1 0 2 0 1).flatten :=
    .cons 4 ((List.Perm.swap 1 0 [0,2,1]).trans (.cons 1 (.cons 0 (.swap 2 0 [1]))))
  refine ⟨same,rfl,swapLaw _ _ _ _ _ _,swapLaw _ _ _ _ _ _,?_,?_,?_,?_⟩
  · intro h k
    simp only [visible,faces,exchange,row,List.map_cons,List.map_nil,List.sum_cons,
      List.sum_nil,List.length_cons,List.length_nil]
    omega
  · exact fun h => (by decide : ¬ visible 4 3 (faces 4 0 1 0 2 1) ≤
      visible 4 3 (exchange 4 0 1 0 2 1)) (h 4 3)
  · intro h k
    simp only [visible,faces,exchange,row,List.map_cons,List.map_nil,List.sum_cons,
      List.sum_nil,List.length_cons,List.length_nil]
    omega
  exact fun h => (by decide : ¬ visible 4 3 (exchange 4 1 0 2 0 1) ≤
      visible 4 3 (faces 4 1 0 2 0 1)) (h 4 3)

end UHM.Concentration

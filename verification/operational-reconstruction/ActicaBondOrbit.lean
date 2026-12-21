import ActicaBondActivation
set_option autoImplicit false

/-! A decision for any ordered exchange list, including cycles.
The underlying graph may be connected even if the transport permutation
has several orbits. The orbits are computed from the actual order. -/
namespace UHM.BondOrbit
open BondTree ReturnTest ReachableMemory

variable {V : Type} [DecidableEq V]
def swap (e : Edge V) (v : V) : V :=
  if v = e.1 then e.2 else if v = e.2 then e.1 else v

def wire : List (Edge V) → V → V
  | [], v => v
  | e :: es, v => swap e (wire es v)

theorem reading (es : List (Edge V)) (x : Field V) (v : V) :
    sweep es x v = x (wire es v) := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih =>
    rw [sweep,ih,wire,exchange,swap]
    split
    · rfl
    split <;> rfl

theorem injective (es : List (Edge V)) : Function.Injective (wire es) := by
  intro a b eq
  let mark := fun v => decide (v=a)
  have inv (i : V) : sweep es.reverse mark (wire es i) = mark i :=
    (reading es (sweep es.reverse mark) i).symm.trans (congrFun (sweep_reverse es mark) i)
  have same : mark b = true := by rw [← inv b,← eq,inv]; simp [mark]
  exact (of_decide_eq_true same).symm

variable (es : List (Edge V))
def Transitive := ∀ a b, ∃ n, Nat.repeat (wire es) n a = b

theorem uniform (single : Transitive es) (x : Field V) (fixed : sweep es x = x) :
    Uniform x := by
  intro a b
  obtain ⟨n,rfl⟩ := single a b
  induction n with
  | zero => rfl
  | succ n ih =>
    exact ih.trans ((congrFun fixed _).symm.trans (reading es x _))

private theorem closed (vs : List V) (full : ∀ i, i ∈ vs) (a : V) :
    ∃ p, 0 < p ∧ p ≤ vs.length ∧ Nat.repeat (wire es) p a = a := by
  obtain ⟨i,p,pos,le,hit⟩ := PersistentCuts.collision vs
    (fun n => full (Nat.repeat (wire es) n a))
  refine ⟨p,pos,Nat.le_trans (Nat.le_add_left _ _) le,?_⟩
  clear le
  induction i with
  | zero => rw [Nat.zero_add] at hit; exact hit.symm
  | succ i ih =>
    rw [Nat.succ_add] at hit
    exact ih (injective _ hit)

/-- An orbit indicator supplies an explicit passive preparation whenever
two sites are not connected by the iterated transport. -/
theorem criterion (vs : List V) (full : ∀ i, i ∈ vs) :
    (∀ x : Field V, ¬ Uniform x →
      ∀ n, Growth (plant (sweep es) (sweep es.reverse) x) n) ↔ Transitive es := by
  constructor
  · intro force a b
    obtain ⟨p,pos,_,back⟩ := closed es vs full a
    let atN := fun n => Nat.repeat (wire es) n a
    let orbit := (List.range p).map atN
    have member (x : V) : x ∈ orbit ↔ ∃ i < p, atN i = x := by
      simp [orbit]
    have start := (member a).mpr ⟨0,pos,rfl⟩
    have along (x : V) : wire es x ∈ orbit ↔ x ∈ orbit := by
      constructor
      · intro hit
        obtain ⟨i,lt,e⟩ := (member _).mp hit
        cases i with
        | zero =>
          obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt pos)
          exact (member _).mpr ⟨m,Nat.lt_succ_self _,injective es (back.trans e)⟩
        | succ i => exact (member _).mpr ⟨i,by omega,injective es e⟩
      intro hit
      obtain ⟨i,lt,rfl⟩ := (member _).mp hit
      rcases Nat.eq_or_lt_of_le lt with last|early
      · rw [← last] at back
        exact (member _).mpr ⟨0,pos,back.symm⟩
      exact (member _).mpr ⟨i+1,early,rfl⟩
    let x : Field V := fun y => decide (y ∈ orbit)
    have steady : sweep es x = x := by
      funext v
      rw [reading]
      simp [x,along]
    have seen : b ∈ orbit := by
      by_cases h : b ∈ orbit
      · exact h
      have non : ¬ Uniform x := by
        intro flat
        have e := flat a b
        simp [x,start,h] at e
      exact False.elim (((BondActivation.exact_law es x).mp (force x non)) steady)
    obtain ⟨i,_,e⟩ := (member _).mp seen
    exact ⟨i,e⟩
  intro trans x non
  exact (BondActivation.exact_law es x).mpr (fun fixed => non (uniform es trans x fixed))

end UHM.BondOrbit

import ActicaTape
set_option autoImplicit false

/-! One common moving marker. Each line only observes whether it
meets the marker, and retains equality of its own readings. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy

variable {I X : Type} [DecidableEq X] (T : X → X) (pin : I → X) (x : X)

def beacon : Opening I X Bool := ⟨T,fun y i => decide (y = pin i)⟩

def Hits (y : X) := ∃ n, run T n x = y

def Split (a b : X) := (Hits T x a ∨ Hits T x b) ∧
  ∃ n, run T n x ≠ a ∧ run T n x ≠ b

private theorem visitOrMiss (states : List X) (full : ∀ y, y ∈ states) (P : X → Prop)
    [DecidablePred P] : (∃ j, P (run T j x)) ∨ ∀ j, ¬P (run T j x) := by
  cases eq : (List.range states.length).any (fun i => decide (P (run T i x))) with
  | true =>
    obtain ⟨i,_,ok⟩ := List.any_eq_true.mp eq
    exact .inl ⟨i,of_decide_eq_true ok⟩
  | false =>
    right
    intro j yes
    obtain ⟨i,lt,e⟩ := revisit states full T x j
    have done' : (List.range states.length).any (fun i => decide (P (run T i x))) = true := List.any_eq_true.mpr
      ⟨i,List.mem_range.mpr lt,decide_eq_true (e.symm ▸ yes)⟩
    exact Bool.noConfusion (eq.symm.trans done')

private theorem lamps (i j : I) (ne : pin i ≠ pin j)
    (hit : Hits T x (pin i))
    (out : ∃ n, run T n x ≠ pin i ∧ run T n x ≠ pin j) :
    ¬ Same ((beacon T pin).trace x i) ((beacon T pin).trace x j) := by
  obtain ⟨n,on⟩ := hit
  obtain ⟨m,a,b⟩ := out
  intro tie
  have t := tie n m
  simp only [Opening.trace,beacon,decide_eq_true on,decide_eq_false a,decide_eq_false b,
    decide_eq_false (show run T n x ≠ pin j from fun e => ne (on.symm.trans e))] at t
  exact Bool.noConfusion (t.mpr True.intro)

theorem markerIff (states : List X) (full : ∀ y, y ∈ states) (i j : I) :
    ¬ Same ((beacon T pin).trace x i) ((beacon T pin).trace x j) ↔
        pin i ≠ pin j ∧ Split T x (pin i) (pin j) := by
  constructor
  · intro diff
    have ne : pin i ≠ pin j := by
      intro e
      apply diff
      intro a b
      simp only [Opening.trace,beacon,e]
    refine ⟨ne,?_,?_⟩
    · rcases visitOrMiss T x states full (fun y => y = pin i) with yes|a
      · exact .inl yes
      rcases visitOrMiss T x states full (fun y => y = pin j) with yes|b
      · exact .inr yes
      apply False.elim
      apply diff
      intro m n
      simp only [Opening.trace,beacon,decide_eq_false (a m),decide_eq_false (a n),
        decide_eq_false (b m),decide_eq_false (b n)]
    rcases visitOrMiss T x states full (fun y => y ≠ pin i ∧ y ≠ pin j) with yes|no
    · exact yes
    apply False.elim
    apply diff
    have alt (n : Nat) :
        (beacon T pin).trace x j n = !((beacon T pin).trace x i n) := by
      by_cases e : run T n x = pin i
      · simp [Opening.trace,beacon,e,ne]
      have t : run T n x = pin j := Decidable.byContradiction fun bad => no n ⟨e,bad⟩
      simp [Opening.trace,beacon,t,Ne.symm ne]
    intro a b
    rw [alt,alt]
    cases (beacon T pin).trace x i a <;> cases (beacon T pin).trace x i b <;> decide
  rintro ⟨ne,hit|hit,out⟩
  · exact lamps T pin x i j ne hit out
  obtain ⟨n,p,q⟩ := out
  exact fun t => lamps T pin x j i (Ne.symm ne) hit ⟨n,q,p⟩ fun a b => (t a b).symm

theorem many (reach : ∀ i, Hits T x (pin i))
    (distinct : ∀ i j, pin i = pin j → i = j)
    (third : ∀ i j : I, i ≠ j → ∃ k, k ≠ i ∧ k ≠ j) :
    (beacon T pin).Different x id := by
  intro i j same
  have ne : ¬ pin j ≠ pin i := by
    intro diff
    obtain ⟨k,a,b⟩ := third j i (fun t => diff (congrArg pin t))
    obtain ⟨n,h⟩ := reach k
    exact lamps T pin x j i diff (reach j)
      ⟨n,fun e => a (distinct k j (h.symm.trans e)),fun e => b (distinct k i (h.symm.trans e))⟩ same
  exact distinct _ _ (Decidable.byContradiction ne)

#print axioms markerIff
#print axioms many
end OperationalNetwork.Actica.Temporal

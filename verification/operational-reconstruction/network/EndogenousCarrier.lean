import EndogenousFeedback
import EndogenousClock
set_option autoImplicit false

/-! Capacity is counted on the attainable histories in each current
readout fibre. The current symbol is free. A delay coordinate is not
identified with a particular physical site. -/
namespace UHM.EndogenousCarrier
open OperationalNetwork.Actica.Autonomy (run append)
open OperationalNetwork.Actica.Recall (window horizon windowIff window_append)
open EndogenousFeedback
variable {X B Z : Type} (states : List X) (F : X → X) (h : X → B)
local notation "g" => late states F h

def before (n : Nat) (x : X) : List B := (window F g n x).dropLast
def now (n : Nat) (x : X) := g (run F n x)
def Adequate (n : Nat) (record : X → Z) :=
  ∀ x y, now states F h n x = now states F h n y → record x = record y →
    ∀ i, g (run F i (run F n x)) = g (run F i (run F n y))

theorem join (n : Nat) (x : X) :
    window F g n x = before states F h n x ++ [now states F h n x] := by
  cases n with
  | zero => rfl
  | succ n =>
    unfold before now
    rw [window_append,List.dropLast_concat]

variable {n : Nat} (cover : ∀ x, x ∈ states)
include cover

theorem recover (c : Closes F g n) (x y : X) :
    (∀ i, g (run F i (run F n x)) = g (run F i (run F n y))) ↔
      window F g n x = window F g n y := by
  constructor
  · intro e
    have reverse (k : Nat) (u v : X) (a : window F g n (run F k u) = window F g n (run F k v)) :
        window F g n u = window F g n v := by
      induction k generalizing u v with
      | zero => exact a
      | succ k ih =>
        have prev := ih (F u) (F v) a
        apply (predictive c ..).mpr
        rintro (_|j)
        · exact restore states F h cover c _ _ prev
        · exact (predictive c _ _).mp prev j
    exact reverse n x y ((predictive c _ _).mpr e)
  · intro w i
    rw [← append,← append]
    exact (predictive c _ _).mp w _

theorem capacity (c : Closes F g n) (record : X → Z) :
    Adequate states F h n record ↔
      ∀ x y, now states F h n x = now states F h n y → record x = record y →
        before states F h n x = before states F h n y := by
  constructor
  · intro good x y eq same
    exact congrArg List.dropLast ((recover states F h cover c x y).mp (good x y eq same))
  · intro ok x y e a
    apply (recover states F h cover c x y).mpr
    rw [join,join states F h n y,ok x y e a,e]

theorem attained (c : Closes F g n) :
    Adequate states F h n (before states F h n) :=
  (capacity states F h cover c _).mpr (fun _ _ _ a => a)

/-- A complete physical snapshot taken at the comparison time
has room for all distinguishable pasts, even without a recorder. -/
theorem snapshot (c : Closes F g n) (x y : X)
    (eq : run F (horizon states+n) x = run F (horizon states+n) y) :
    window F g n x = window F g n y := by
  apply (recover states F h cover c x y).mp
  intro i
  unfold late
  have rearrange (z : X) :
      run F (horizon states) (run F i (run F n z)) = run F i (run F (horizon states+n) z) := by
    rw [← append F n,← append F (n+i),← append F (horizon states+n),
        Nat.add_comm (n+i),Nat.add_assoc]
  rw [rearrange,rearrange,eq]

variable [DecidableEq B]

theorem periodBound {p : Nat} (period : EndogenousPhase.Period F h p) :
    depth states F g + 1 ≤ p := by
  obtain ⟨pos,hp⟩ := period
  have same (x : X) : following F g (p-1) x = g x := by
    have e := (EndogenousPhase.atHorizon states cover).mp hp x (cover x)
    unfold following late
    rw [Nat.sub_add_cancel pos,← append,Nat.add_comm,EndogenousPhase.run_eq,
      EndogenousPhase.run_eq]
    exact e
  have c : Closes F g (p-1) := by
    intro x y eq
    rw [same,same]
    exact (windowIff F g).mp eq 0 (Nat.zero_le _)
  have bound := (shortest states F g cover).2 _ c
  omega

end UHM.EndogenousCarrier

namespace UHM.EndogenousBit
open EndogenousFeedback
variable {X : Type} (states : List X) (F : X → X) (h : X → Bool)
local notation "g" => late states F h

/-- A missing middle word stays unsupported. -/
def correction (n : Nat) (s : List Bool) : Option Bool :=
  (states.find? fun x => decide (middle F g n x = s)).map
    (fun x => g x ^^ following F g n x)

theorem unsupported (n : Nat) (s : List Bool) :
    correction states F h n s = none ↔ ∀ x ∈ states, middle F g n x ≠ s := by
  simp only [correction,Option.map_eq_none_iff,List.find?_eq_none,decide_eq_true_eq]

private theorem bitLaw : ∀ a b c d : Bool, ((a = b) ↔ (c = d)) → (b ^^ (a ^^ c)) = d := by
  decide

theorem feedback (cover : ∀ x, x ∈ states) {n : Nat} (c : Closes F g n) (x : X) :
    (correction states F h n (middle F g n x)).map (fun v => g x ^^ v)
      = some (following F g n x) := by
  unfold correction
  cases e : states.find? (fun y => decide (middle F g n y = middle F g n x)) with
  | none => exact False.elim (List.find?_eq_none.mp e x (cover x) (decide_eq_true rfl))
  | some a =>
    have tie : middle F g n a = middle F g n x := by
      have yes := List.find?_some e
      exact of_decide_eq_true yes
    exact congrArg some (bitLaw _ _ _ _ (reversible states F h cover c a x tie).symm)

end UHM.EndogenousBit

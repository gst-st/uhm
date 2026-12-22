import EffectRetention
import ActicaRecall
import ProtocolMetric
set_option autoImplicit false

/-! Observable phases of an autonomous map. The initial state is free.
Two delays agree when they give the same readings for every initial
state at all sufficiently late times, with a single uniform cutoff. -/
namespace UHM.EndogenousPhase
open OperationalNetwork (scan scanBound scanWitness)
open OperationalNetwork.Actica
open OperationalNetwork.Bell (orbit)
open EffectRetention (plus Returns)

variable {X O : Type} {F : X → X} {h : X → O} {p a b : Nat}

def SamePhase (F : X → X) (h : X → O) (a b : Nat) : Prop :=
  ∃ t, ∀ x n, t ≤ n → h (orbit F (n+a) x) = h (orbit F (n+b) x)

def Period (F : X → X) (h : X → O) (p : Nat) : Prop :=
  0 < p ∧ SamePhase F h p 0

def Least (F : X → X) (h : X → O) (p : Nat) : Prop :=
  Period F h p ∧ ∀ q, Period F h q → p ≤ q

theorem run_eq (F : X → X) (n : Nat) (x : X) :
    Autonomy.run F n x = orbit F n x := by
  induction n with
  | zero => rfl
  | succ n ih => exact (Autonomy.append F n 1 x).trans (congrArg F ih)

/-- A full list may have repetitions. Equality of states need not be decidable. -/
theorem commonPeriod (states : List X) (cover : ∀ x, x ∈ states) (F : X → X) :
    ∃ p, 0 < p ∧ ∀ x n, states.length - 1 ≤ n → orbit F (n+p) x = orbit F n x := by
  simpa only [run_eq, Recall.horizon] using Recall.commonPeriod states cover F

theorem recurrent (states : List X) (cover : ∀ x, x ∈ states) (F : X → X)
    (x : X) (n : Nat) (late : states.length - 1 ≤ n) : Returns F Eq (orbit F n x) := by
  obtain ⟨p,pos,ret⟩ := commonPeriod states cover F
  refine ⟨p-1,?_⟩
  rw [plus,Nat.sub_add_cancel pos]
  exact ret x n late

theorem SamePhase.onCycle (same : SamePhase F h a b) {y : X} (back : Returns F Eq y) :
    h (orbit F a y) = h (orbit F b y) := by
  obtain ⟨t,agree⟩ := same
  obtain ⟨k,ret⟩ := back
  have repeatAt (m : Nat) : orbit F ((k+1)*m) y = y := by
    induction m with
    | zero => rfl
    | succ m ih => rw [Nat.mul_succ,← plus,ih,ret]
  have eq := agree y _ (Nat.le_mul_of_pos_left t (Nat.succ_pos k))
  rwa [← plus,← plus,repeatAt] at eq

/-- It suffices to compare one row at the common horizon. The later
rows follow by changing the initial state before this comparison. -/
theorem atHorizon (states : List X) (cover : ∀ x, x ∈ states) :
    SamePhase F h a b ↔ ∀ x ∈ states,
      h (orbit F (states.length - 1 + a) x) = h (orbit F (states.length - 1 + b) x) := by
  let t := states.length - 1
  constructor
  · intro same x _
    rw [← plus,← plus]
    exact same.onCycle (recurrent states cover F x t (Nat.le_refl _))
  intro row
  refine ⟨t,fun x n late => ?_⟩
  have eq := row (orbit F (n-t) x) (cover _)
  change h (orbit F (t+a) _) = h (orbit F (t+b) _) at eq
  rwa [plus,plus,← Nat.add_assoc,← Nat.add_assoc,Nat.sub_add_cancel late] at eq

private theorem gap (same : SamePhase F h a b) (lt : a < b) : Period F h (b-a) := by
  obtain ⟨t,agree⟩ := same
  refine ⟨by omega,t+a,fun x n late => ?_⟩
  have eq := (agree x (n-a) (by omega)).symm
  rwa [show n-a+b = n+(b-a) by omega,Nat.sub_add_cancel (by omega : a ≤ n)] at eq

namespace Least
variable (least : Least F h p)
include least

theorem unique {q : Nat} (other : Least F h q) : p = q :=
  Nat.le_antisymm (least.2 q other.1) (other.2 p least.1)

/-- The quotient of delays by equality of all future readings is exactly
the residues modulo p. An individual trajectory can have fewer phases. -/
theorem phaseIff (a b : Nat) : SamePhase F h a b ↔ a % p = b % p := by
  obtain ⟨t,again⟩ := least.1.2
  have reduce (x : X) (n : Nat) (late : t ≤ n) (i : Nat) :
      h (orbit F (n+i) x) = h (orbit F (n+i%p) x) := by
    have many (k : Nat) : h (orbit F (n+i%p+p*k) x) = h (orbit F (n+i%p) x) := by
      induction k with
      | zero => rfl
      | succ k ih =>
        rw [Nat.mul_succ,← Nat.add_assoc]
        exact (again x _ (by omega)).trans ih
    have eq := many (i/p)
    rwa [Nat.add_assoc,Nat.mod_add_div] at eq
  constructor
  · rintro ⟨s,agree⟩
    have same : SamePhase F h (a%p) (b%p) :=
      ⟨max s t,fun x n late => (reduce x n (by omega) a).symm.trans
        ((agree x n (by omega)).trans (reduce x n (by omega) b))⟩
    have ha := Nat.mod_lt a least.1.1
    have hb := Nat.mod_lt b least.1.1
    rcases Nat.lt_trichotomy (a%p) (b%p) with lt|eq|gt
    · have := least.2 _ (gap same lt)
      omega
    · exact eq
    obtain ⟨u,eq⟩ := same
    have := least.2 _ (gap ⟨u,fun x n le => (eq x n le).symm⟩ gt)
    omega
  intro residues
  refine ⟨t,fun x n late => ?_⟩
  rw [reduce x n late a,reduce x n late b,residues]

theorem periodIff (q : Nat) : Period F h q ↔ 0 < q ∧ p ∣ q := by
  rw [Period,least.phaseIff,Nat.zero_mod]
  exact and_congr_right fun _ => ⟨Nat.dvd_of_mod_eq_zero,Nat.mod_eq_zero_of_dvd⟩

end Least

variable [DecidableEq O]

/-- The candidate test inspects readings only. -/
def test (states : List X) (F : X → X) (h : X → O) (p : Nat) : Bool :=
  decide (0 < p) && states.all fun x =>
    decide (h (orbit F (states.length - 1 + p) x) = h (orbit F (states.length - 1) x))

theorem testIff (states : List X) (cover : ∀ x, x ∈ states) :
    test states F h p = true ↔ Period F h p := by
  simp only [test,Bool.and_eq_true,List.all_eq_true,decide_eq_true_eq,Period,
    atHorizon states cover,Nat.add_zero]

/-- A hidden return supplies a bound for the search. The least observed
period itself depends only on the dynamics and the readout. -/
theorem existsLeast (states : List X) (cover : ∀ x, x ∈ states) (F : X → X) (h : X → O) :
    ∃ p, Least F h p := by
  obtain ⟨b,pos,ret⟩ := commonPeriod states cover F
  have hit : Period F h b := ⟨pos,states.length - 1,fun x n late => congrArg h (ret x n late)⟩
  let check := test states F h
  have ok (q : Nat) : check q = true ↔ Period F h q := testIff states cover
  refine ⟨scan check b,(ok _).mp (scanWitness check b b (Nat.le_refl _) ((ok b).mpr hit)).1,?_⟩
  intro q per
  rcases Nat.le_total q b with le|le
  · exact (scanWitness check b q le ((ok q).mpr per)).2
  exact Nat.le_trans (scanBound _ _) le

/-- Distinct delays can be separated by an actual recurrent state. -/
theorem distinctIff (states : List X) (cover : ∀ x, x ∈ states) :
    ¬ SamePhase F h a b ↔ ∃ y, Returns F Eq y ∧ h (orbit F a y) ≠ h (orbit F b y) := by
  constructor
  · intro ne
    let t := states.length - 1
    let diff (x : X) := decide (h (orbit F (t+a) x) ≠ h (orbit F (t+b) x))
    cases seen : states.any diff with
    | true =>
      obtain ⟨x,_,hit⟩ := List.any_eq_true.mp seen
      refine ⟨_,recurrent states cover F x t (Nat.le_refl _),?_⟩
      rw [plus,plus]
      exact of_decide_eq_true hit
    | false =>
      apply False.elim
      apply ne
      apply (atHorizon states cover).mpr
      intro x mem
      exact Decidable.byContradiction fun miss =>
        List.any_eq_false.mp seen x mem (decide_eq_true miss)
  rintro ⟨_,back,diff⟩ same
  exact diff (same.onCycle back)

/-- A visible change in the transient alone cannot witness a nontrivial rhythm. -/
theorem Least.nontrivialIff (least : Least F h p) (states : List X) (cover : ∀ x, x ∈ states) :
    1 < p ↔ ∃ y, Returns F Eq y ∧ h (F y) ≠ h y := by
  change 1 < p ↔ ∃ y, Returns F Eq y ∧ h (orbit F 1 y) ≠ h (orbit F 0 y)
  rw [← distinctIff states cover]
  constructor
  · exact fun big same => Nat.not_le_of_gt big (least.2 1 ⟨Nat.zero_lt_one,same⟩)
  intro ne
  have pos := least.1.1
  exact Nat.lt_of_not_ge fun le => ne ((show p = 1 by omega) ▸ least.1.2)

#print axioms run_eq
#print axioms commonPeriod
#print axioms recurrent
#print axioms SamePhase.onCycle
#print axioms atHorizon
#print axioms Least.unique
#print axioms Least.phaseIff
#print axioms Least.periodIff
#print axioms testIff
#print axioms existsLeast
#print axioms distinctIff
#print axioms Least.nontrivialIff
end UHM.EndogenousPhase

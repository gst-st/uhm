import ActicaPaidRelay
import ActicaCapacity
import ActicaCausalControls
set_option autoImplicit false

namespace UHM.Source.Feedback.Transmission
open Pool OperationalNetwork.Inquiry
open OperationalNetwork.Inquiry.Brood Stream

def switcher (s : Nat) := relay s (fun _ => strictPartner)

theorem one_return (i : Nat) : sent i (reciprocal strictPartner) = 1 := by
  have ne' := Nat.ne_of_lt (Nat.lt_succ_self (i+1))
  have far : i+1+1 ≠ i := by omega
  by_cases odd : i%2 = 1 <;>
    simp only [sent,reciprocal,strictPartner,carry,gain,stage,fresh,
      Realization.alternating,ite_true,ite_false,Bool.false_eq_true,Nat.lt_irrefl,
      Nat.lt_succ_self,Nat.not_lt_of_ge (Nat.le_succ i),and_false,false_and,true_and,
      odd,ne',far,ne'.symm] <;> decide

theorem switch_rates (s t : Nat) :
    (switcher s).B t = 1 ∧ (switcher s).D t = 1 ∧ (switcher s).A t = 1 := by
  have h := relay_rates s t (fun _ => strictPartner)
  rw [strict_slot] at h
  refine ⟨h.1,h.2.1,?_⟩
  simp [switcher,Trial.A,Trial.rate,relay,rows,one_return]

theorem collective (s : Nat) :
    (∀ i j, play strictPartner.act i j 3 = j+3) ∧
    (switcher s).Advantage ∧ ∀ t,
      (switcher s).control t = 1 ∧ (switcher s).size t = t+1 ∧ (switcher s).kept t = 1 := by
  refine ⟨Realization.merged,((switcher s).threshold (switch_rates s)).mpr (by decide),?_⟩
  intro t
  induction t with
  | zero => simp [Trial.control,Trial.size,Trial.kept,Trial.cohort,population,distinct,initial_gain]
  | succ t ih =>
    obtain ⟨b,d,a⟩ := switch_rates s t
    rw [Trial.control_step,(Trial.balance _ t).1,(Trial.balance _ t).2,b,d,a,
      ih.1,ih.2.1,ih.2.2]
    simp

/-- One extra visit per parent, with the very same restrictive contact,
but its children renew the signal alone and therefore coalesce. -/
def crowded (s : Nat) : Trial :=
  ⟨s,fun _ => [reciprocal strictPartner,⟨strictPartner,⟨idle,false⟩,⟨idle,true⟩⟩]⟩

theorem crowded_rates (s t : Nat) :
    (crowded s).B t = 2 ∧ (crowded s).D t = 2 ∧ (crowded s).A t = 1 := by
  have h : sent (s+t) ⟨strictPartner,⟨idle,false⟩,⟨idle,true⟩⟩ = 0 := by
    simp [sent,gain,carry,idle]
  simp only [Trial.B,Trial.D,Trial.A,Trial.rate,crowded,rows,List.map_cons,List.map_nil,
    List.sum_cons,List.sum_nil,one_return,h]
  simp [common,missed,reciprocal,strict_slot]

theorem overload (s : Nat) :
    ¬ (crowded s).Advantage ∧ ∀ t, (crowded s).kept t = 1 ∧
    0 < (crowded s).D t ∧ (crowded s).size t + 2 = 3 * (crowded s).control t := by
  refine ⟨fun win => by have := ((crowded s).threshold (crowded_rates s)).mp win;omega,?_⟩
  intro t
  suffices h : (crowded s).size t + 2 = 3 * (crowded s).control t ∧ (crowded s).kept t = 1 from
    ⟨h.2,by rw [(crowded_rates s t).2.1];decide,h.1⟩
  induction t with
  | zero => simp [Trial.control,Trial.size,Trial.kept,Trial.cohort,population,distinct,initial_gain]
  | succ t ih =>
    obtain ⟨b,d,a⟩ := crowded_rates s t
    rw [Trial.control_step,(Trial.balance _ t).1,(Trial.balance _ t).2,b,d,a,ih.2]
    constructor <;> omega

/-- Even the identity of the mechanism can be replaced at each step.
Each replacement in isolation loses both signal orientations. -/
theorem changing :
    (∀ t, Lost (cutoff (t+1)) 0) ∧ (relay 0 (fun t => cutoff (t+1))).Advantage := by
  refine ⟨fun t => ⟨_,(sharp (t+1)).2.2⟩,(relay_iff _ _).mpr ?_⟩
  intro t
  rw [recycled,Nat.zero_add]
  intro p
  have h := p.2
  change t+1+min 1 (min (t+1-t) (t+1-t)) = t+1 at h
  omega

/-- The same indefinitely persistent operation in both roles. Denying
one shared signal (here both addresses use the high one) erases the
only relative difference, despite unchanged local operations. -/
def bypass : Trial := ⟨0,fun _ => [⟨lasting,⟨lasting,true⟩,⟨lasting,true⟩⟩]⟩

theorem routing :
    Persists lasting 0 ∧ (relay 0 (fun _ => lasting)).Advantage ∧ ¬ bypass.Advantage := by
  refine ⟨never,(relay_iff _ _).mpr ?_,fun win => ?_⟩
  · intro t
    rw [recycled,Nat.zero_add]
    exact fun h => Nat.zero_ne_one ((restricts (never (t+1))).symm.trans
      (ite_eq_left (show Together lasting.act (0+t) (0+t+1) by simpa using h)))
  have a := bypass.inheritance win 0
  exact Nat.not_lt_zero _ (show 0 < 0 from a)

/-- Holding every participant, wiring and command fixed, the production
certificate alone cannot distinguish the two delivery histories. -/
theorem availability (s : Nat) :
    let h := strictPartner.law.signal
    Realization.Admitted strictPartner.act ∧
    (∀ t, returns (Realization.cert h) (Realization.initial h) (fun _ => (1:Nat)) (s+t)) ∧
    (∀ t, ¬ returns (Realization.cert h) (Realization.initial h) (fun _ => (0:Nat)) (s+t)) := by
  intro h
  obtain ⟨link,cross,sound⟩ := Realization.implementation h strictPartner.law.sync
  refine ⟨Realization.admitted strictPartner.law,?_,?_⟩
  · apply (sustained (r := strictPartner) link (Realization.order h) cross sound _ _).mpr
    exact ⟨fun t => provision (Realization.cert h) (Realization.initial h) (s+t),(collective s).2.1⟩
  intro t ok
  have bad := ((funded (r := strictPartner) link (Realization.order h) cross sound _ _).mp ok).1
  exact Nat.lt_irrefl 0 bad.1

/-- The one active lineage needs a new simultaneous place per generation
if all its descendants are kept, despite an ever smaller active fraction. -/
theorem places (s t k : Nat) :
    (∃ es y, Reserve.run ⟨0,0⟩ es = some y ∧ Reserve.inflow es ≤ k ∧
      (switcher s).size t ≤ Reserve.live y) ↔ t ≤ k := by
  rw [Capacity.housing,((collective s).2.2 t).2.1]
  simp only [Reserve.live]
  constructor <;> intro le <;> omega

end UHM.Source.Feedback.Transmission

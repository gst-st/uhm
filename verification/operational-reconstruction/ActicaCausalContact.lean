import ActicaContactWindow
import ActicaRouteModels
import InquiryStream
set_option autoImplicit false

/-! Two interventions on the command alone, with the signal held fixed.
Every partner supplies its own reciprocal operation to both contacts.
Neither the interaction being tested nor the partner sees a fitness label. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood

structure Rule where
  act : Table
  law : Local act

variable {r q : Rule} {s t u : Nat}

/-- The orientation b chooses the common signal. A change of p changes
only the command. The two calls at age t are financed separately. -/
def offer (r : Rule) (s : Nat) (b p : Bool) (t : Nat) :=
  play r.act (stage s p) (stage s b) t

abbrev Apart (r : Rule) (s : Nat) (b : Bool) (t : Nat) :=
  offer r s b false t ≠ offer r s b true t

def Persists (r : Rule) (s : Nat) := ∀ t, Survives r.act s t
def Lost (r : Rule) (s : Nat) := ∃ t, ¬ Survives r.act s t

/-- One birth requires both partner products to realize their addressed
successors. There is a distinct address for each of the two trials. -/
def slot (q : Rule) (i j : Nat) :=
  if q.act i j = j+1 ∧ q.act j i = i+1 then 1 else 0

def births (r q : Rule) (s : Nat) (b : Bool) (t : Nat) :=
  slot q (offer r s b false t) (s+t) + slot q (offer r s b true t) (s+t+1)

theorem diagonal (q : Rule) (i : Nat) : slot q i i = 1 :=
  ite_eq_left ⟨q.law.sync i,q.law.sync i⟩

theorem swap (q : Rule) (i j : Nat) : slot q i j = slot q j i := by
  unfold slot
  simp only [and_comm]

theorem slot_le (q : Rule) (i j : Nat) : slot q i j ≤ 1 := by
  unfold slot
  split <;> decide

theorem apart (r : Rule) (s t : Nat) :
    Survives r.act s t ↔ Apart r s true t ∨ Apart r s false t := by
  unfold Survives Apart offer
  simp only [stage,ite_true,Bool.false_eq_true,ite_false,r.law.self]
  exact or_congr Iff.rfl ne_comm

theorem earlier (r : Rule) (s : Nat) (b : Bool) (le : u ≤ t)
    (ok : Apart r s b t) : Apart r s b u := by
  intro same
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
  unfold Apart offer at ok
  rw [restart,restart r.act (stage s true)] at ok
  exact ok (congrArg (fun x => play r.act x (stage s b+u) d) same)

theorem later (le : t ≤ u) (hit : ¬ Survives r.act s t) : ¬ Survives r.act s u := by
  intro yes
  apply hit
  rw [apart] at yes ⊢
  exact yes.imp (earlier _ _ _ le) (earlier _ _ _ le)

theorem split_birth (r q : Rule) (s : Nat) (b : Bool) (t : Nat)
    (ok : Apart r s b t) : births r q s b t = 2 := by
  cases b
  · change play r.act s s t ≠ play r.act (s+1) s t at ok
    rw [r.law.self] at ok
    have survives := (r.law.neighbors (Or.inr rfl) t).mp
      (Ne.symm ok : play r.act (s+1) s t ≠ s+t)
    change slot q (play r.act s s t) (s+t) + slot q (play r.act (s+1) s t) _ = _
    rw [r.law.self,follows_run survives,show s+1+t=s+t+1 by omega,diagonal,diagonal]
  change play r.act s (s+1) t ≠ play r.act (s+1) (s+1) t at ok
  rw [r.law.self] at ok
  have survives := (r.law.neighbors (Or.inl rfl) t).mp ok
  change slot q (play r.act s (s+1) t) (s+t) + slot q (play r.act (s+1) (s+1) t) _ = _
  rw [r.law.self,follows_run survives,show s+1+t=s+t+1 by omega,diagonal,diagonal]

theorem fused_birth (r q : Rule) (s : Nat) (b : Bool) (t : Nat)
    (hit : ¬ Apart r s b t) :
    births r q s b t = 1 + slot q (s+t) (s+t+1) := by
  have eq : offer r s b false t = offer r s b true t := Decidable.byContradiction hit
  unfold births
  cases b
  · rw [← eq]
    change slot q (play r.act s s t) _ + slot q (play r.act s s t) _ = _
    rw [r.law.self,diagonal]
  rw [eq]
  change slot q (play r.act (s+1) (s+1) t) _ + slot q (play r.act (s+1) (s+1) t) _ = _
  rw [r.law.self,show s+1+t=s+t+1 by omega,diagonal,swap,Nat.add_comm]

/-- One further surviving step makes the partner restrictive at this
round. This is derived from the actual dynamics of the partner. -/
theorem restricts (ok : Survives r.act s (t+1)) :
    slot r (s+t) (s+t+1) = 0 := by
  apply ite_eq_right
  intro e
  exact Nat.ne_of_lt (Nat.lt_succ_self _) ((r.law.window ok
    (by omega) (by omega) (by omega) (by omega)).mp (show Together r.act (s+t) (s+t+1) from e))

/- The same physical calls used in the two preceding experiments. -/
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open SelfTrace

theorem realized (q : Rule) :
    Realization.Admitted q.act ∧
    ∀ i j, slot q i j = 1 ↔
      MatchAt (Realization.cert q.law.signal) (Realization.initial q.law.signal) i j := by
  have order : Signal q.act := q.law.signal
  obtain ⟨link,cross,_⟩ := Realization.implementation order q.law.sync
  refine ⟨Realization.admitted q.law,fun i j => ?_⟩
  rw [matches_iff link (Realization.order order) cross]
  change (if q.act i j = j+1 ∧ q.act j i = i+1 then 1 else 0) = 1 ↔ _
  unfold Together
  split
  · rename_i h; exact ⟨fun _ => h,fun _ => rfl⟩
  rename_i h; exact ⟨fun e => False.elim (Nat.zero_ne_one e),fun e => False.elim (h e)⟩

theorem offered (r : Rule) (s t : Nat) (b p : Bool) :
    bench (Realization.cert r.law.signal) (Realization.initial r.law.signal)
      (stage s p) (stage s b) t =
    some (Realization.stream r.law.signal (offer r s b p t)).val :=
  bench_run (Realization.implementation r.law.signal r.law.sync).2.1 _ _ _

end UHM.Source.Feedback.Pool

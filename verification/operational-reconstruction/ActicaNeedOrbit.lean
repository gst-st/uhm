import ActicaNeedEpisode
set_option autoImplicit false

namespace UHM.NeedOrder
open Recontact SelfTrace InquirySource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema

/-- Erasure is an explicit change to retention at engagement.
No extra input is supplied in between engagements. -/
def reset := coupled (fun _ => 0)

def visit : Nat → Nat
  | 0 => 0
  | i+1 => visit i + (i+2)

theorem advance (m n : Nat) (a : Pair) :
    Nat.repeat reset (m+n) a = Nat.repeat reset n (Nat.repeat reset m a) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg reset ih

theorem available (i : Nat) :
    Nat.repeat reset (visit i) (ready 0) = ready i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [visit,advance,ih]
    exact automatic (fun _ => 0) i (Nat.zero_le _)

theorem during (i r : Nat) (h : r ≤ i) :
    Nat.repeat reset (visit i + (r+1)) (ready 0) = spent i r := by
  rw [advance,available]
  induction r with
  | zero => exact engage (fun _ => 0) i
  | succ r ih =>
    change reset (Nat.repeat reset (r+1) (ready i)) = _
    rw [ih (by omega)]
    change rearm (spent i r) = _
    have no : reciprocal (i+1) (r+1) = false :=
      Bool.eq_false_iff.mpr (fun e => by have := (same_level _ _).mp e; omega)
    unfold spent
    rw [reach _ _ (by omega),no]

theorem all_episodes (x : Episode) :
    ∃ n, Nat.repeat reset n (ready 0) = x.val := by
  rcases valid x with ⟨i,h⟩|⟨i,r,lo,h⟩
  · exact ⟨_,(available i).trans h.symm⟩
  exact ⟨_,(during i r lo).trans h.symm⟩

/-- The very same trajectory, with a single invariant organization
label, visits all repair depths under both readings of self-action. -/
theorem realized :
    SatAll13Act (Rooted.rooted reset (ready 0)) ∧
    SatA5_inj (Rooted.rooted reset (ready 0)) ∧
    ∃ C : SelfReproCert (Rooted.realization reset (fun _ => ())),
      ∀ x : Episode, ∃ n,
        let S := Rooted.rooted reset (ready 0)
        let a : State (Rooted.realization reset (fun _ => ())) :=
          ⟨ready 0,trivial⟩
        (Nat.repeat (update C) n a).val = x.val ∧
        Nat.repeat (fun y => S.act y y) n (Loom.loc (ready 0)) =
          Loom.loc x.val := by
  have base := Rooted.axioms reset (ready 0)
  refine ⟨base.1,base.2.1,Rooted.certificate _ _ (fun _ => rfl),fun x => ?_⟩
  obtain ⟨n,h⟩ := all_episodes x
  exact ⟨n,((Rooted.same reset (ready 0) (fun _ => ()) (fun _ => rfl) n).1.trans h),
    (Rooted.iterate reset (ready 0) n).trans (congrArg Loom.loc h)⟩

end UHM.NeedOrder

import ActicaAimGoal
set_option autoImplicit false

namespace UHM.Aim
open LearningLoop Recontact InternalValue
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

/-- Both a recoverable pair and a single outgoing pulse fit inside
this bound. Overshooting by two or more is a separate sector. -/
def envelope (u : Pair × Nat) := decide (u.1.peer ≤ u.1.main+1)

theorem nonconstant :
    envelope start = true ∧ envelope (⟨0,2,false⟩,0) = false := ⟨rfl,rfl⟩

variable {g : Nat → Nat}

private theorem shifted (g : Nat → Nat) (w : Nat → Bool) (m p x : Nat) (le : p ≤ m) :
    envelope (micro g w (⟨m,p,false⟩,x)) = envelope (⟨m,p,false⟩,x) := by
  change decide ((rearm ⟨m,p,false⟩).peer ≤ (rearm ⟨m,p,false⟩).main+1) = decide (p ≤ m+1)
  rw [reach _ _ le]
  exact (decide_eq_true (Nat.succ_le_succ le)).trans (decide_eq_true (Nat.le_succ_of_le le)).symm

theorem preserved (low : ∀ k, g k ≤ k) (w : Nat → Bool) (u : Pair × Nat) :
    envelope (micro g w u) = envelope u := by
  rcases u with ⟨⟨m,p,i⟩,x⟩
  cases i
  · rcases Nat.lt_or_ge m p with large|le
    · simp only [micro,rearm,Bool.false_eq_true,ite_false,(bit m p).mpr large,
        Bool.false_or,ite_true,Bool.not_true,Bool.false_and]
    exact shifted _ _ _ _ _ le
  change envelope (drive g false ⟨m,p,localPort m x⟩,x) = _
  cases localPort m x
  · rcases Nat.lt_or_ge m p with large|le
    · simp only [drive,Bool.false_eq_true,ite_false,(bit m p).mpr large,ite_true,envelope]
    rw [push _ _ le]
    exact (decide_eq_true (Nat.succ_le_succ le)).trans (decide_eq_true (Nat.le_succ_of_le le)).symm
  change envelope (Recontact.tick g ⟨m,p,true⟩,x) = _
  by_cases eq : m = p
  · subst p
    rw [show Recontact.tick g ⟨m,m,true⟩ = spent m (g m) from engage _ _]
    exact (decide_eq_true (Nat.le_succ_of_le (Nat.le_succ_of_le (low m)))).trans
      (decide_eq_true (Nat.le_succ m)).symm
  rw [stalled _ _ _ eq]

theorem anchor (low : ∀ k, g k ≤ k) (w : Nat → Bool) :
    SatAll13Act (Rooted.rooted (micro g w) start) ∧ SatA5_inj (Rooted.rooted (micro g w) start) ∧
    ∃ C : SelfReproCert (Rooted.realization (micro g w) envelope), ∀ n,
      let S := Rooted.rooted (micro g w) start
      let a : {x : Pair × Nat // (Rooted.realization (micro g w) envelope).Valid x} :=
        ⟨start,trivial⟩
      (Nat.repeat (update C) n a).val = path g w n ∧
      Nat.repeat (fun y => S.act y y) n (Loom.loc start) = Loom.loc (path g w n) := by
  have h := Rooted.axioms (micro g w) start
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ (preserved low w),
    fun n => ⟨(Rooted.same _ start _ (preserved low w) n).1,Rooted.iterate _ _ n⟩⟩

/-- Same retention and start. Same sensors and start. Neither
retention nor visibility alone determines permanent continuation. -/
theorem alternatives :
    sustained (fun _ => 0) (fun _ => false) ∧
    sustained (fun i => i) (fun _ => true) ∧
    ¬ sustained (fun _ => 0) (fun _ => true) := by
  refine ⟨(sustained_iff (fun _ => Nat.zero_le _)).mpr ?_,
    (sustained_iff (fun _ => Nat.le_refl _)).mpr ?_,?_⟩
  · exact one_port (fun _ _ _ _ h _ => Bool.false_ne_true h) _
  · intro m
    induction m with
    | zero => exact Nat.le_refl _
    | succ n ih =>
      rw [total,Nat.sub_self,tally]
      exact Nat.le_succ_of_le ih
  intro stays
  have h := (sustained_iff (fun _ => Nat.zero_le _)).mp stays 4
  exact Nat.not_succ_le_self 4 (Nat.le_trans (by decide) h)

end UHM.Aim

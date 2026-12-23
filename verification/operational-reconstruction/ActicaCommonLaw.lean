import ActicaFutureLaw
set_option autoImplicit false

/-! A single action rule can realize the entire diagram of equations
and observational equivalences. All contexts of the surrounding source
are included. The forward direction needs no finiteness assumptions. -/
namespace UHM.SelfContext
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open FreeLaw
variable {X I : Type}

def sharp (X : Type) : Setoid X := ⟨Eq, fun _ => rfl, Eq.symm, Eq.trans⟩
def blind (X : Type) : Setoid X :=
  ⟨fun _ _ => True,fun _ => trivial,fun _ => trivial,fun _ _ => trivial⟩

theorem precise (m : X → X → X) : stable m (sharp X) := by
  constructor
  · exact fun _ _ _ _ e f => congr (congrArg m e) f
  · rintro x y (e : x = y)
    rw [e]

theorem interpret {S : Actica13Sig} {m : X → X → X}
    (p : Part m S) (v : I → X) (s : Tree I) :
    eval S.act (p.point ∘ v) s = p.point (eval m v s) := by
  induction s with
  | var => rfl
  | app a b l r => rw [eval,l,r,p.acts,eval]

/-- No special family of probes for each equation. The same intrinsic
fixed-point question works simultaneously for every pair of programs. -/
theorem exactProfiles {C : Tree I → Tree I → Prop} (h : Congruence C) :
    ∃ S : Actica13Sig, Joint S ∧ ∃ u : I → S.C.Obj,
      (∀ a, S.IsA (S.ρ (eval S.act u a))) ∧
      ∀ a b, (eval S.act u a = eval S.act u b ↔ C a b) ∧
        ((indist S.act).r (eval S.act u a) (eval S.act u b) ↔ C a b) := by
  obtain ⟨S,ok,p,e⟩ := (range h.op _).mp (precise h.op)
  refine ⟨S,ok,p.point ∘ h.input,fun a => ?_,fun a b => ?_⟩
  · rw [interpret]
    exact p.active _
  · rw [interpret,interpret,h.factor,h.factor,p.inj.eq_iff]
    exact ⟨h.exactly _ _,(e _ _).trans (h.exactly _ _)⟩

/-- Even with the same test closed under both slots, common consequences
of observed equations are exactly their congruence consequences. -/
theorem complete (E : Tree I → Tree I → Prop) (s t : Tree I) :
    (∀ S : Actica13Sig, Joint S → ∀ u : I → S.C.Obj,
      let F := fun a b => (indist S.act).r (eval S.act u a) (eval S.act u b)
      (∀ a b, E a b → F a b) → F s t) ↔ Generated E s t := by
  constructor
  · intro law
    obtain ⟨S,ok,u,_,e⟩ := exactProfiles (generated (E := E))
    exact (e _ _).2.mp (law S ok u (fun a b h => (e _ _).2.mpr (.given h)))
  · intro proof S _ u
    let F := fun a b => (indist S.act).r (eval S.act u a) (eval S.act u b)
    have h : Congruence F :=
      ⟨⟨fun _ => (indist S.act).iseqv.refl _,fun e => (indist S.act).iseqv.symm e,
        fun e f => (indist S.act).iseqv.trans e f⟩,
        fun e f => (natural S.act).1 _ _ _ _ e f⟩
    exact fun pre => least h pre proof

/-- Two ambient sources, one closed dynamics, identical forward access
even via ambient words, and opposite observational extremes. -/
theorem anyOrder (P : X → X → Prop) [DecidableRel P] (refl : ∀ x, P x x)
    (trans : ∀ x y z, P x y → P y z → P x z) :
    ∃ m : X → X → X, (∀ x y, reaches m x y ↔ P x y) ∧
      (∀ x, fixed m x) ∧
      ∀ R : Setoid X, R = sharp X ∨ R = blind X →
        ∃ S : Actica13Sig, Joint S ∧ ∃ p : Part m S,
          (∀ x y, reaches S.act (p.point x) (p.point y) ↔ P x y) ∧
          (∀ x y, p.view.r x y ↔ R.r x y) := by
  let m := fun a x => if P x a then a else x
  have one (x y : X) (h : P x y) : m y x = y := ite_eq_left h
  have step (a x : X) : P x (m a x) := by
    unfold m
    split
    · assumption
    · exact refl _
  have paths (x y : X) : reaches m x y ↔ P x y := by
    refine ⟨?_,fun e => ⟨[y],one x y e⟩⟩
    rintro ⟨w,rfl⟩
    induction w generalizing x with
    | nil => exact refl x
    | cons a _ ih => exact trans _ _ _ (step a x) (ih _)
  have diag (x : X) : fixed m x := one x x (refl _)
  refine ⟨m,paths,diag,fun R ext => ?_⟩
  have ok : stable m R := by
    rcases ext with rfl|rfl
    · exact precise m
    · exact ⟨fun _ _ _ _ _ _ => trivial,fun x y _ => ⟨fun _ => diag y,fun _ => diag x⟩⟩
  let p := Extension.part m R
  exact ⟨_,liftJoint _,p,fun x y => ⟨fun h => (paths x y).mp
    (Extension.noShortcut m R x y h),fun h =>
      ⟨[p.point y],(p.acts y x).trans (congrArg p.point (one x y h))⟩⟩,
    Extension.exactView m R ok⟩

end UHM.SelfContext

import ContactFormation
set_option autoImplicit false

/-! Build the two-input experiment without a table of offspring.
The ambient sort describes possible operators. Only the two seeds
and their finite products under the contact are available. -/
namespace UHM.ContactTransport.Operator
open Recipe
variable {X : Type}

abbrev Agent (X : Type) := {f : X → X // ∀ x, f (f x) = x}

def conjugate (a b : Agent X) : Agent X :=
  ⟨fun x => a.val (b.val (a.val x)),fun x => by
    simp only [a.property,b.property]⟩

/-- If the earlier actor moves behind the later actor and their total
external effect is preserved, the new response is determined, including
on probes not supplied during formation. -/
theorem forced (a b : Agent X) (c : X → X) :
    (∀ x, c (b.val x) = b.val (a.val x)) ↔ c = (conjugate b a).val := by
  constructor
  · intro h
    funext x
    have e := h (b.val x)
    rw [b.property] at e
    exact e
  · rintro rfl x
    simp only [conjugate,b.property]

theorem twice (a b : Agent X) : conjugate a (conjugate a b) = b := by
  apply Subtype.ext
  funext x
  simp only [conjugate,a.property]

theorem law : Law (conjugate (X:=X)) := by
  refine ⟨fun a y => ⟨conjugate a y,twice a y⟩,fun a b c h => ?_,(overlap _).mpr ?_⟩
  · rw [← twice a b, h,twice]
  · intro a b c
    apply Subtype.ext
    funext x
    simp only [conjugate,a.property]

/-- The companion action on probes is not replaced by the action on
operators. Distinct operators can induce the same conjugation. -/
def model (a b : Agent X) := Mirror.mk a.val b.val a.property b.property

theorem response (a b : Agent X) (t : Recipe Bool) :
    (t.make conjugate (pair a b)).val = (model a b).row (index t) ∧
    (t.make conjugate (pair b a)).val = (model a b).row (1-index t) := by
  induction t with
  | leaf i =>
    cases i
    · exact ⟨(model a b).seedA.symm,(model a b).seedB.symm⟩
    · exact ⟨(model a b).seedB.symm,(model a b).seedA.symm⟩
  | join t u ht hu =>
    constructor
    · funext x
      simp only [make,conjugate,index,ht.1,hu.1,Mirror.conjugate]
    · funext x
      simp only [make,conjugate,index,ht.2,hu.2,Mirror.conjugate,
        show 2*(1-index t)-(1-index u) = 1-(2*index t-index u) by omega]

def Shared (a b c : Agent X) :=
  ∃ t : Recipe Bool, t.make conjugate (pair a b) = c ∧ t.make conjugate (pair b a) = c

theorem recognition {a b c : Agent X} (ok : Shared a b c) :
    ∃ i, (model a b).Period (2*i-1) ∧ (model a b).row i = c.val := by
  obtain ⟨t,h,k⟩ := ok
  obtain ⟨u,v⟩ := response a b t
  rw [h] at u
  rw [k] at v
  refine ⟨index t,((model a b).selected _).mp ?_,u.symm⟩
  rw [Mirror.image,← v,← u]

theorem classification (a b : Agent X) :
    (∃ c, Shared a b c) ↔ (model a b).OddReturn := by
  constructor
  · rintro ⟨c,h⟩
    obtain ⟨i,per,_⟩ := recognition h
    exact (model a b).odd i per
  · rintro ⟨n,ret⟩
    let t := (adjacent n).2
    have e := ((model a b).selected _).mpr ((model a b).construction n ret)
    rw [Mirror.image] at e
    refine ⟨_,t,rfl,Subtype.ext ?_⟩
    rw [(response a b t).2,(response a b t).1]
    exact e

theorem unique {a b c d : Agent X} (u : Shared a b c) (v : Shared a b d) : c = d := by
  obtain ⟨i,p,h⟩ := recognition u
  obtain ⟨j,q,k⟩ := recognition v
  exact Subtype.ext (h.symm.trans (((model a b).unique p q).trans k))

/-- A program realized by named actors has exactly this concrete effect. -/
theorem transfer {L : X → X → X} {a b : X} (e : Encounter L a b) (t : Recipe Bool) :
    L (t.make L (pair a b)) =
      (t.make conjugate (pair ⟨L a,e.twiceA⟩ ⟨L b,e.twiceB⟩)).val :=
  (e.represent t).1.trans (response ⟨L a,e.twiceA⟩ ⟨L b,e.twiceB⟩ t).1.symm

end UHM.ContactTransport.Operator

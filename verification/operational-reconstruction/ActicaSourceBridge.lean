import ActicaLawScale
import ActicaSourceInstrument
import ActicaTransportLaw
set_option autoImplicit false

/-! A-8 supplies a ray of support tests in the strict preorder models.
The hypotheses linking the ray to physical production are separate.
All resource tests below call prod on the actual description. -/
namespace UHM.Source
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry
open SelfTrace ActicaSupport TransportLaw

variable {M : AutRealObj} {S : Actica13Sig}
  {C : SelfReproCert M} {x : State M} {c : Nat → S.C.Obj} {m : Table}

abbrev history (C : SelfReproCert M) (x : State M) := Carry.orbit (update C) x
abbrev sensor (C : SelfReproCert M) (x : State M) (i : Nat) := M.obs (history C x i).val
abbrev usable (C : SelfReproCert M) (x : State M) (i : Nat) :=
  Realizes (history C x i) (history C x (i+1))

theorem provision (C : SelfReproCert M) (x : State M) (i : Nat) :
    usable C x i (C.witnessRes (history C x i).val) := executes C (history C x i)

def OrderedRay (S : Actica13Sig) (c : Nat → S.C.Obj) :=
  ∀ i j, Arrow S (c i) (c j) ↔ j ≤ i

/-- Correspondence is only requested along the executed orbit.
The production need not be diagonal on the rest of the carrier. -/
structure Link (S : Actica13Sig) (c : Nat → S.C.Obj)
    (C : SelfReproCert M) (x : State M) (m : Table) (place : State M → S.C.Obj) : Prop where
  atStage : ∀ i, place (history C x i) = c i
  copies : ∀ i, place (update C (history C x i)) = S.act (c i) (c i)
  closed : ∀ i j, S.act (c i) (c j) = c (m i j)

variable {place : State M → S.C.Obj}

theorem Link.sync (h : Link S c C x m place) (ord : OrderedRay S c) :
    Synchronous m := by
  intro i
  have e : c (i+1) = c (m i i) :=
    (h.atStage (i+1)).symm.trans ((h.copies i).trans (h.closed i i))
  have f := (ord (i+1) (m i i)).mp (by rw [e];exact ⟨S.C.id1 _⟩)
  have g := (ord (m i i) (i+1)).mp (by rw [e];exact ⟨S.C.id1 _⟩)
  exact Nat.le_antisymm f g

def Miss (S : Actica13Sig) (c : Nat → S.C.Obj) :=
  ∃ i j, ¬ Arrow S (S.act (c i) (c j)) (c (j+1))

theorem Link.candidate (h : Link S c C x m place) (ord : OrderedRay S c)
    {t : Nat} {q : Nat → Nat} (meter : Survey m t q) (miss : Miss S c) : Candidate 0 m := by
  have sync := h.sync ord
  obtain ⟨i,j,bad⟩ := miss
  rw [h.closed, ord] at bad
  exact ⟨sync 0,⟨t,t,meter.scale sync⟩,i,j,by rw [sync _];omega⟩

theorem Link.threshold (h : Link S c C x m place) (ord : OrderedRay S c)
    {t : Nat} {q : Nat → Nat} (meter : Survey m t q) (miss : Miss S c) (i j : Nat) :
    Arrow S (S.act (c i) (c j)) (c (j+1)) ↔ j ≤ i := by
  have a := h.candidate ord meter miss
  obtain ⟨_,_,s⟩ := a.tested
  rw [h.closed,ord,← h.sync ord j]
  exact s.pass (by have := a.rate;omega) a.brake i j

/-- The ray is obtained before quantifying over production, action
tables or instruments. The compatibility requirements remain explicit. -/
theorem from_actica {X : Type} {P : X → X → Prop} {r : ∀ i, P i i}
    {tr : ∀ {i j k}, P i j → P j k → P i k}
    (pre : S.C = preorderZ2Cat X P r tr) (a8 : SatA8 S) :
    ∃ L, S.IsA L ∧ ∃ a, S.IsAnchor a ∧
      let line := stages S L a
      OrderedRay S line ∧
        ∀ (M : AutRealObj) (C : SelfReproCert M) (x : State M) (m : Table)
          (f : State M → S.C.Obj) (t : Nat) (q : Nat → Nat),
          Link S line C x m f → Survey m t q → Miss S line →
          ∀ i j, Arrow S (S.act (line i) (line j)) (line (j+1)) ↔ j ≤ i := by
  obtain ⟨L,l,a,anc,ord⟩ := from_A8 pre a8
  exact ⟨L,l,a,anc,ord,fun _ _ _ _ _ _ _ h meter miss => h.threshold ord meter miss⟩

theorem Link.controller [DecidableEq M.Obs] (h : Link S c C x m place) (ord : OrderedRay S c)
    {t : Nat} {q : Nat → Nat} (meter : Survey m t q) (miss : Miss S c)
    (retains : ∀ i j, Arrow S (S.act (c i) (c j)) (c j)) (n : Nat) :
    Nonempty (Instrument m (sensor C x) (usable C x) n) ↔
    ∃ k, k ≤ n ∧ Visible (sensor C x) k ∧ Serves (usable C x) k := by
  have fw : Forward m := by
    intro i j
    have ok := retains i j
    rwa [h.closed,ord] at ok
  exact instrument_iff (h.candidate ord meter miss) fw
    (fun i => C.witnessRes (history C x i).val) (provision C x)

end UHM.Source

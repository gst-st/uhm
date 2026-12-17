import ActicaProduction
import ActicaSupport
import InquiryCarry
import InquiryProvision
set_option autoImplicit false

/-! Turn a certificate of production into its unique conditional
update. Distinguish structural progress, resource availability, and
the event of presenting the input. -/
namespace UHM.SelfTrace
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open Carry Provision ActicaSupport

section Stage
variable {S : Actica13Sig} {A : S.EndCat.Obj} {a : S.C.Obj}

/-- An intrinsic family of tests on objects. It need not be decidable
or accessible at the concrete observation port. -/
theorem stage_test (h : Cofinal.Chain (Arrow S) (stages S A a)) (i j : Nat) :
    Arrow S (stages S A a i) (stages S A a j) ↔ j ≤ i :=
  ⟨fun p => Nat.le_of_not_gt fun lt => no_reverse h lt p,h.later⟩

/-- Derive the full staircase from the supplied A-8, rather than
postulating a different activation or a state counter. -/
theorem from_A8 {X : Type} {P : X → X → Prop} {r : ∀ x, P x x}
    {t : ∀ {x y z}, P x y → P y z → P x z}
    (pre : S.C = MathFoundations.Metatheory.Diakrisis13.preorderZ2Cat X P r t)
    (h : SatA8 S) :
    ∃ L, S.IsA L ∧ ∃ x, S.IsAnchor x ∧
      ∀ i j, Arrow S (stages S L x i) (stages S L x j) ↔ j ≤ i := by
  obtain ⟨L,l,x,start,_,chain⟩ := of_a8 pre h
  exact ⟨L,l,x,start,stage_test chain⟩
end Stage

variable {M : AutRealObj}
abbrev State (M : AutRealObj) := {x : M.S // M.Valid x}

variable (C : SelfReproCert M)
def call (x : State M) := M.prod x.val (M.desc x.val) (C.witnessRes x.val)

private def extract (x : State M) (res : Option M.S)
    (ok : ∃ y, res = some y ∧ M.Valid y ∧ M.sem y = M.sem x.val) : State M :=
  match res with
  | none => False.elim (by obtain ⟨_,h,_⟩ := ok; contradiction)
  | some y => ⟨y,by
      obtain ⟨_,h,v,_⟩ := ok
      exact (Option.some.inj h).symm ▸ v⟩

def update (x : State M) : State M :=
  extract x (call C x) (C.defined_next x.val x.property)

theorem executes (x : State M) :
    M.Admissible x.val (M.desc x.val) (C.witnessRes x.val) ∧
    call C x = some (update C x).val ∧ M.sem (update C x).val = M.sem x.val := by
  refine ⟨C.admissible _ x.property,?_⟩
  have aux (z : Option M.S)
      (ok : ∃ y, z = some y ∧ M.Valid y ∧ M.sem y = M.sem x.val) :
      z = some (extract x z ok).val ∧ M.sem (extract x z ok).val = M.sem x.val := by
    obtain ⟨y,rfl,_,eq⟩ := ok
    exact ⟨rfl,eq⟩
  exact aux (call C x) (C.defined_next x.val x.property)

def org (x : State M) := M.sem x.val

theorem holds (x : State M) (i : Nat) : org (orbit (update C) x i) = org x := by
  induction i with
  | zero => rfl
  | succ i ih => exact (executes C _).2.2.trans ih

theorem distinction {x y : State M} (initial : org x ≠ org y) (i j : Nat) :
    org (orbit (update C) x i) ≠ org (orbit (update C) y j) :=
  fun eq => initial (((holds C x i).symm.trans eq).trans (holds C y j))

theorem no_age (x : State M) (read : M.O → Nat)
    (exactAge : ∀ i, read (org (orbit (update C) x i)) = i) : False := by
  have hit := exactAge 1
  rw [holds] at hit
  exact Nat.zero_ne_one ((exactAge 0).symm.trans hit)

/-- The cost and return are explicit additional physics. The
certificate by itself contains neither an account nor a funding law. -/
def book (cost back : M.O → Nat) : Ledger (State M) :=
  ⟨update C,fun x => cost (org x),fun x => back (org x)⟩

theorem reserve (cost back : M.O → Nat) (x : State M) (b : Nat) :
    Forever (book C cost back) x b ↔
      cost (org x) ≤ b ∧ cost (org x) ≤ back (org x) :=
  steady _ _ _ (fun y => congrArg cost (executes C y).2.2)
    (fun y => congrArg back (executes C y).2.2)

section Joint
variable {S : Actica13Sig} {L : S.EndCat.Obj} {a : S.C.Obj}
  (embed : State M → S.C.Obj) (D : S.C.Obj → S.C.Obj)
  (matchStep : ∀ y, embed (update C y) = D (embed y))
include matchStep

theorem projects (x : State M) (n : Nat) :
    embed (orbit (update C) x n) = orbit D (embed x) n := by
  induction n with
  | zero => rfl
  | succ n ih => exact (matchStep _).trans (congrArg D ih)

theorem joint (x : State M) (start : embed x = a)
    (h : Calibration (Arrow S) (S.eval L).obj D a) {p q : Nat}
    (hit : Arrow S (orbit D a p) ((S.eval L).obj a))
    (top : Arrow S (orbit (S.eval L).obj a q) (D a))
    (cost back : M.O → Nat) (b : Nat) :
    (∀ i, ∃ z, run (book C cost back) i x b = some z ∧ org z.1 = org x ∧
      ∀ j, Arrow S (embed z.1) (orbit D a j) ↔ j ≤ i) ↔
      cost (org x) ≤ b ∧ cost (org x) ≤ back (org x) := by
  rw [← reserve C cost back x b]
  constructor
  · intro ok i
    obtain ⟨z,r,_⟩ := ok i
    exact ⟨z,r⟩
  intro paid i
  obtain ⟨z,r⟩ := paid i
  refine ⟨z,r,?_⟩
  have eq : z.1 = orbit (update C) x i := realized _ _ _ _ _ r
  rw [eq,projects C embed D matchStep,start]
  exact ⟨holds C x i,cuts h hit top i⟩

end Joint
end UHM.SelfTrace

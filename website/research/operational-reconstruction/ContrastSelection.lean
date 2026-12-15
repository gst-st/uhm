import ActicaSelection
import ObservableCuts
import AllActions

/-! A separate information-theoretic formulation. Questions are
functions of operational classes, hence constant on histories with
identical futures. Only successful transitions constrain a question.
No question, inverse, action coordinate or origin is named in advance. -/
set_option autoImplicit false
namespace UHM.ContrastSelection

open UHM.EndogenousActions UHM.ActicaSelection
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Refusal

variable {X : Type} {m : X → X → X}

/-- A contrast either changes on all successful transitions of a given
command or on none of them. The choice may differ between commands. -/
def Contrast (m : X → X → X) (f b : X → Bool) : Prop :=
  ∀ {a x y}, Edge m a x y → f y = (f x ^^ b a)

/-- Test the full space of such contrasts for command aliases. -/
def Resolves (m : X → X → X) : Prop :=
  ∀ p q, p ≠ q → ∃ f b, Contrast m f b ∧ b p ≠ b q

/-- The response of a contrast to a walk is an observable difference. -/
def parity (b : X → Bool) : List X → Bool
  | [] => false
  | i :: w => b i ^^ parity b w

theorem response {x y w} {f b : X → Bool} (bit : Contrast m f b)
    (path : Walk m x w y) : f y = (f x ^^ parity b w) := by
  induction path with
  | done => simp only [parity,Bool.xor_false]
  | more step _ ih => rw [ih,bit step,parity,Bool.xor_assoc]

/-- A single failed local check makes two command signatures identical
in every contrast, even with arbitrarily many candidate questions. -/
theorem alias {p q s x y z w} (a : Edge m p x y) (b : Edge m q y z)
    (r : Edge m p z w) (t : Edge m s w x) {f g : X → Bool}
    (bit : Contrast m f g) : g q = g s := by
  have h := response bit (.more a (.more b (.more r (.more t (.done _)))))
  simp only [parity,Bool.xor_false] at h
  exact (show ∀ i j k l : Bool, i = (i ^^ (j ^^ (k ^^ (j ^^ l)))) →
    k = l by decide) _ _ _ _ h

theorem checks [DecidableEq X] (sep : Resolves m) : Checks m := by
  constructor
  · intro p q x y e t
    by_cases eq : p = q
    · exact eq
    obtain ⟨f,b,bit,ne⟩ := sep p q eq
    have h := response bit (.more e (.more t (.done _)))
    simp only [parity,Bool.xor_false] at h
    exact False.elim (ne ((show ∀ i j k : Bool, i = (i ^^ (j ^^ k)) → j = k by decide) _ _ _ h))
  · intro p q s x y z w a b r t
    by_cases eq : q = s
    · exact eq
    obtain ⟨f,g,bit,ne⟩ := sep q s eq
    exact False.elim (ne (alias a b r t bit))

/-- Existence in the other direction does not require choosing a basis. -/
theorem complete [DecidableEq X] (c : Census X) (d : Direct m) (live : Active m) :
    Resolves m ↔ Checks m := by
  refine ⟨checks,fun h p q ne => ?_⟩
  obtain ⟨f,b,diff,bit⟩ := ObservableCuts.separate c (pairs c d h live) (cover c d h live) ne
  refine ⟨fun x => f (some x),b,?_,diff⟩
  intro a x y e
  have eq := bit a (some x)
  rw [CompletedCycles.edge (F := exchange c d h live a) e.to e.moves] at eq
  exact eq

theorem information [DecidableEq X] (c : Census X) (d : Direct m) (live : Active m) :
    Resolves m ↔ ShortTest m :=
  (complete c d live).trans ((globalChecks c d live).trans (localToGlobal c d live).symm)

variable [DecidableEq X] {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X)

/-- Predict the branch directly from contrasts on the sector, without
assuming any particular count of primitives, refusal rule or circuit test. -/
theorem branch (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (requests : Requests B) (sep : Resolves B.op) :
    Overlap B ↔ Count X 7 :=
  ActicaSelection.branch B h c conn requests (checks sep)

/-- One readout for the full repertoire, all classes and all composable
changes. Both the stops and the dimension are conclusions. -/
theorem joint (h : SatAll13Act S) (c : Census X) (conn : Accessible B) (req : Requests B)
    (sep : Resolves B.op) (o : Overlap B) :
    Count X 7 ∧ GlobalTest B.op ∧
    ∃ r : X → BitVec 3,
      (∀ x y u v, AllActions.Together B.op x y u v ↔ r x ^^^ r y = r u ^^^ r v) ∧
      (∀ a b : BitVec 3, ∃ x y z,
        r x ^^^ r y = a ∧ r y ^^^ r z = b ∧ r x ^^^ r z = a ^^^ b) ∧
      ∀ p, ∃ s, (∀ z, B.op p z = z ↔ z = s) ∧
        ∀ x y, Edge B.op p x y → r x ^^^ r y = r s := by
  have d := direct B h conn req
  have test := checks sep
  have focus := (overlapTest B).mp o
  have live := activeOfFocus focus
  let C := exchange c d test live
  obtain ⟨i,j,k,tri,ct⟩ := DefectSelection.fromCentral (pairs c d test live)
    (cover c d test live) focus
  exact ⟨ct,(globalChecks c d live).mp test,read (C i) (C j) (C k),
    fun _ _ _ _ => AllActions.allOrbits d test (C := C) (fun _ => rfl) tri ct,tri.chain,
    fun p => ⟨(C p).stop,(C p).fixed,fun _ _ => AllActions.predict d test (C := C)
      (fun _ => rfl) tri ct⟩⟩

open Lean Elab Command in
run_cmd
  for decl in [``response, ``alias, ``checks, ``complete, ``information, ``branch, ``joint] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms information
#print axioms joint
end UHM.ContrastSelection

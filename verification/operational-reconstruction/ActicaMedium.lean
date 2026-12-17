import ActicaLoom
import InquiryMedium
import InquirySurvey
import InquiryTurnover
set_option autoImplicit false

/-! A simultaneous realization of the survey and the working alphabet.
At depth zero every probe and every letter of a compiled word acts through
the same ρ, on the same objects. No automatic choice of a schedule follows
from this realization. -/
namespace UHM.InquirySource.Medium
open UHM.ActicaCountermodels
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open Cuts Coupling CarrierLoop

variable {X A B : Type}
abbrev Address (X A B : Type) := (A ⊕ B) ⊕ X
def apply (probe : A → X → X) (op : B → X → X) :
    Address X A B → Address X A B → Address X A B
  | .inl (.inl a), .inr x => .inr (probe a x)
  | .inl (.inr b), .inr x => .inr (op b x)
  | _, y => y

def enact (probe : A → X → X) (op : B → X → X) (c : A ⊕ B) (x : X) :=
  Loom.eval (apply probe op) (.inl c) (.inr x)

def replay (probe : A → X → X) (op : B → X → X) (w : List B) (x : X) :=
  run (fun b => Loom.eval (apply probe op) (.inl (.inr b))) w (.inr x)

theorem working (probe : A → X → X) (op : B → X → X) (w : List B) (x : X) :
    replay probe op w x = .inr (run op w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons b w ih => exact ih (op b x)

def Law (probe : A → X → X) (op : B → X → X) :=
  SatAll13Act (source (Loom.table (apply probe op))) ∧
  SatA5_inj (source (Loom.table (apply probe op))) ∧
  (∀ a x, enact probe op (.inl a) x = .inr (probe a x)) ∧
  ∀ w x, replay probe op w x = .inr (run op w x)

theorem law (probe : A → X → X) (op : B → X → X) : Law probe op :=
  ⟨(Loom.complete _).1,(Loom.complete _).2.1,fun _ _ => rfl,working _ _⟩

/-- Same probe geometry and axiom package. A second source in which the
working commands stutter loses every exchange of distinguishable ports. -/
def quiet (_ : B) (x : X) := x

theorem unchanged (w : List B) (x : X) : run quiet w x = x := by
  induction w with
  | nil => rfl
  | cons _ _ ih => exact ih

theorem alternative (s : Survey X A) (op : B → X → X) (i j : s.Port) (ne : i ≠ j) :
    Law s.step op ∧ Law s.step (@quiet X B) ∧ ¬ Link s (@quiet X B) i j := by
  refine ⟨law _ _,law _ _,?_⟩
  rintro ⟨w,h⟩
  apply ne
  refine Subtype.ext (funext fun x => ?_)
  have eq := congrFun (h x) i
  rw [unchanged] at eq
  change s.code x i = s.code x (Routes.swap i j i) at eq
  rwa [Routes.swap_left] at eq

open OperationalNetwork.Inquiry.Medium in
theorem cycle (s : Survey X A) (op : B → X → X) (p : Sites s.Port)
    (conn : Connected s op p) {q : Locations s.Port} (nd : (names q).Nodup)
    (path : Routes.Linked (Link s op) (names (quartet p)) (names q))
    (use : Access.Available s op (gate q)) :
    Law s.step op ∧ ∃ u v, Acts s op p u step ∧ Acts s op p v rotate ∧
      ∀ x, sees s op p (periodWord u v) x = eligible (row p (s.code x)) ∧
        (eligible (row p (s.code x)) = true →
          replay s.step op (fourfold (periodWord u v)) x = .inr x) := by
  obtain ⟨u,v,hu,hv,h⟩ := realize s op p conn nd path use
  exact ⟨law _ _,u,v,hu,hv,fun x => ⟨(h x).1,fun ok =>
    (working _ _ _ _).trans (congrArg Sum.inr ((h x).2 ok))⟩⟩

#print axioms law
#print axioms alternative
#print axioms cycle
end UHM.InquirySource.Medium

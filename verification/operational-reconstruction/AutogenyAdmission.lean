import JointDemand
import MathFoundations.Autogeny.AlgebraicOpenSynthesis

/-! A single-actor certificate for partial response programs. We ask
Autogeny's bounded search to check shifts and relative responses to
one anchor. The candidate never provides a command identifier. -/
set_option autoImplicit false
namespace UHM.AutogenyAdmission

open UHM.GeneratedClosure UHM.EndogenousActions
open OperationalNetwork.Refusal
open MathFoundations.Autogeny.AlgebraicOpenSynthesis

variable {X P : Type} [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)

local infixl:70 " ⋆ " => act c m

include d h live in
theorem uniqueAct (u x y : X) : u ⋆ x = y ↔ u = x ⋆ y := by
  rw [GeneratedClosure.sym c d h live u x]
  constructor
  · rintro rfl
    exact (cancel c d h x u).symm
  intro e
  rw [e,cancel c d h]

def check (m : X → X → X) (a b x y : X) : Bool :=
  decide (a ≠ b ∧ x ≠ y ∧
    ((a = x ∧ b = y) ∨ (a ≠ x ∧ b ≠ y ∧ m a x = m b y)))

include d h live in
theorem squareIff (a b x y : X) :
    check (act c m) a b x y = true ↔
    a ≠ b ∧ x ≠ y ∧ (a ⋆ b) ⋆ x = y := by
  rw [check,decide_eq_true_iff]
  have first := (uniqueAct c d h live (a ⋆ b) a b).mpr rfl
  constructor
  · rintro ⟨ab,e,⟨rfl,rfl⟩|⟨ax,by',eq⟩⟩
    · exact ⟨ab,e,first⟩
    have left : Edge m (idle c m (a ⋆ x)) a x :=
      ⟨(uniqueAct c d h live _ _ _).mpr rfl,ax⟩
    have right : Edge m (idle c m (a ⋆ x)) b y :=
      ⟨(uniqueAct c d h live _ _ _).mpr eq,by'⟩
    have top : Edge m (idle c m (a ⋆ b)) a b := ⟨first,ab⟩
    exact ⟨ab,e,square (m := m) d h top right left⟩
  rintro ⟨ab,e,last⟩
  refine ⟨ab,e,?_⟩
  by_cases ax : a = x
  · rw [← ax] at last
    exact .inl ⟨ax,first.symm.trans last⟩
  have by' : b ≠ y := by
    intro same
    apply ax
    exact (cancel c d h (a ⋆ b) a).symm.trans
      ((congrArg (act c m (a ⋆ b)) (first.trans (same.trans last.symm))).trans
        (cancel c d h _ _))
  have left : a ⋆ b ≠ a := by
    intro stop
    rw [stop,diagonal c d h] at first
    exact ab first
  have right : a ⋆ b ≠ x := by
    intro stop
    rw [stop,diagonal c d h] at last
    exact e last
  have p := parallel c d h live left right ax
  rw [first,last] at p
  exact .inr ⟨ax,by',p.symm⟩

def problem (m : X → X → X) (a : X) (F : P → X → Option X) (cost : P → Nat) :
    SynthProblem P X Bool where
  eval p x := do
    let b ← F p a
    let y ← F p x
    return check m a b x y
  cost := cost

def tests (l : List X) := l.map (fun x => (x,true))

variable (F : P → X → Option X) (cost : P → Nat) {a : X} {l : List X}

omit [DecidableEq X] in
def Implements (F : P → X → Option X) (m : X → X → X) (l : List X) (p : P) (u : X) :=
  ∀ x ∈ l, F p x = some (m u x)

theorem row {b x : X} {p : P} (ref : F p a = some b) :
    FitsExample (problem m a F cost) p (x,true) ↔
      ∃ y, F p x = some y ∧ check m a b x y = true := by
  cases e : F p x <;> simp [FitsExample,problem,e,ref]

include d h live in
theorem oneActor (anchor : a ∈ l) (p : P) :
    FitsAll (problem (act c m) a F cost) (tests l) p ↔
      ∃ u, u ∉ l ∧ Implements F (act c m) l p u := by
  constructor
  · intro pass
    have rowA := pass (a,true) (List.mem_map_of_mem (f := fun x => (x,true)) anchor)
    cases ha : F p a with
    | none => simp [FitsExample,problem,ha] at rowA
    | some b =>
      have all (x : X) (hx : x ∈ l) : (a ⋆ b) ⋆ x ≠ x ∧ F p x = some ((a ⋆ b) ⋆ x) := by
        have fit := pass (x,true) (List.mem_map_of_mem (f := fun x => (x,true)) hx)
        obtain ⟨y,read,ok⟩ := (row F cost ha).mp fit
        obtain ⟨_,ne,hit⟩ := (squareIff c d h live a b x y).mp ok
        exact ⟨by rw [hit];exact Ne.symm ne,by rw [hit,read]⟩
      exact ⟨_,fun old => (all _ old).1 (diagonal c d h _),fun x hx => (all x hx).2⟩
  rintro ⟨u,out,all⟩ z mem
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp mem
  refine (row F cost (all a anchor)).mpr ⟨_,all x hx,(squareIff c d h live _ _ _ _).mpr ?_⟩
  have diff (x : X) (hx : x ∈ l) : x ≠ u ⋆ x :=
    Ne.symm (moves c d h live fun e => out (e.symm ▸ hx))
  have who := (uniqueAct c d h live u a _).mp rfl
  exact ⟨diff _ anchor,diff _ hx,by rw [← who]⟩

include d h live in
theorem identify (anchor : a ∈ l) {p : P} {u b : X}
    (agrees : Implements F (act c m) l p u) (ref : F p a = some b) : u = a ⋆ b :=
  (uniqueAct c d h live _ _ _).mp (Option.some.inj ((agrees _ anchor).symm.trans ref))

include d h live in
/-- For a closed stage, every output of a successful program is
external. Even an input-dependent switch between old actors must fail. -/
theorem noSwitch (st : Stage m l) (anchor : a ∈ l) {p : P}
    (fit : FitsAll (problem (act c m) a F cost) (tests l) p) :
    ∀ x ∈ l, ∀ y, F p x = some y → y ∉ l := by
  obtain ⟨u,out,works⟩ := (oneActor c d h live F cost anchor p).mp fit
  intro x old y eq
  rw [← Option.some.inj ((works x old).symm.trans eq)]
  exact (fresh c d h live st.closed out old).1

/-- Exact semantics of the three search verdicts. On timeout the
certificate covers only the visited prefix. -/
def Verdict (valid : P → Prop) (H : List P) (budget seen rem : Nat) :
    BoundedSynthVerdict P → Prop
  | .solved p => p ∈ H.take rem ∧ valid p
  | .exhausted n =>
      n = seen + H.length ∧ H.length ≤ rem ∧ ∀ p ∈ H, ¬ valid p
  | .budgetRefused n b =>
      n = seen + rem ∧ b = budget ∧ rem < H.length ∧ ∀ p ∈ H.take rem, ¬ valid p

private theorem visitPrefix {I : Type} (S : SynthProblem P I Bool) (E : List (I × Bool))
    (valid : P → Prop) (ok : ∀ p, FitsAll S E p ↔ valid p)
    (budget : Nat) (H : List P) (seen rem : Nat) :
    Verdict valid H budget seen rem (boundedPrefixSearchAux S E budget seen H rem) := by
  induction H generalizing seen rem with
  | nil => simp [boundedPrefixSearchAux,Verdict]
  | cons p ps ih =>
    cases rem with
    | zero => simp [boundedPrefixSearchAux,Verdict]
    | succ rem =>
      rw [boundedPrefixSearchAux]
      split
      next test => exact ⟨by simp, (ok _).mp test⟩
      next bad =>
        have fail : ¬ valid p := fun e => bad ((ok p).mpr e)
        have sub := ih (seen+1) rem
        cases eq : boundedPrefixSearchAux S E budget (seen+1) ps rem with
        | solved q =>
          rw [eq] at sub
          exact ⟨List.mem_cons_of_mem _ sub.1,sub.2⟩
        | exhausted n =>
          rw [eq] at sub
          obtain ⟨len,le,none⟩ := sub
          refine ⟨by rw [List.length_cons];omega,by rw [List.length_cons];omega,?_⟩
          intro q hq
          rcases List.mem_cons.mp hq with rfl|e
          · exact fail
          exact none q e
        | budgetRefused n b =>
          rw [eq] at sub
          obtain ⟨len,bd,lt,none⟩ := sub
          refine ⟨by omega,bd,by rw [List.length_cons];omega,?_⟩
          intro q hq
          rcases List.mem_cons.mp hq with rfl|e
          · exact fail
          exact none q e

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection UHM.JointDemand UHM.InformationLaws

variable {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool} (B : Sector S r X)

def Valid (l : List X) (p : P) := ∃ u, Pass B l u ∧ Implements F B.op l p u

include c in
/-- Full substitution into an observed Actica sector. The program is
checked on this panel only. Agreement says nothing about its behaviour
at untested positions. -/
theorem agrees (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) (trial : Joint B.op) (many : ∃ x y : X, x ≠ y)
    (anchor : a ∈ l) (p : P) :
    FitsAll (problem B.op a F cost) (tests l) p ↔ Valid F B l p := by
  have input := (faithfulIff B sat).mp reflects
  have self (x : X) := (identityTest B x x).mpr (cal x)
  obtain ⟨dir,test,active⟩ := recovered c input trial enough many
  have iff := oneActor c dir test active F cost anchor p
  rw [raw c dir test self] at iff
  exact iff.trans (exists_congr fun u => and_congr (passIff B input self l u).symm Iff.rfl)

include c in
theorem search (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) (trial : Joint B.op) (many : ∃ x y : X, x ≠ y)
    (anchor : a ∈ l) (H : List P) (budget : Nat) :
    Verdict (Valid F B l) H budget 0 budget
      (boundedPrefixSearch (problem B.op a F cost) H (tests l) budget) :=
  visitPrefix _ _ _ (agrees c F cost B sat reflects cal enough trial many anchor) _ _ _ _

namespace Control
open UHM.EndogenousExamples

/-- Seven old positions in a fifteen-position sector. The first
candidate swaps two inputs before using the outside actor. Every output
is individually fresh and the outputs are distinct. -/
def panel : List (Point 4) := [0,1,2,3,4,5,6]

def image (honest : Bool) (x : Point 4) : Point 4 :=
  step 7 (if honest then x else if x = 1 then 2 else if x = 2 then 1 else x)

def exercise (programs : List Bool) (budget : Nat) :=
  boundedPrefixSearch (problem (@step 4) 0 (fun p x => some (image p x)) (fun _ => 1))
    programs (tests panel) budget

theorem switched :
    history (census 4) step [0,1,3] = panel ∧
    (panel.all fun x => (image false x).val ≥ 7) = true ∧
    ((panel.map (fun x => (image false x).val)).Nodup) ∧
    exercise [false] 1 = .exhausted 1 ∧
    exercise [false,true] 1 = .budgetRefused 1 1 ∧
    exercise [false,true] 2 = .solved true := by decide +kernel

end Control

open Lean Elab Command in
run_cmd
  for decl in [``uniqueAct, ``squareIff, ``row, ``oneActor, ``identify,
      ``noSwitch, ``visitPrefix, ``agrees, ``search, ``Control.switched] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms oneActor
#print axioms agrees
#print axioms search
#print axioms Control.switched
end UHM.AutogenyAdmission

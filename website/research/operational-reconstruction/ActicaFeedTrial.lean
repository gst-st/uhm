import ActicaPolarity
import ActicaChains
import ActicaRegister
set_option autoImplicit false

/-! Feed the result of the actual evaluation back as both inputs.
Only constants from the sector are used. A separate Actica source
exhibits the failure in the presence of irreversible resets. -/
namespace UHM.ActicaFeedTrial
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Actica
open UHM.ActicaSelection UHM.ActicaPolarity UHM.EndogenousActions UHM.InformationLaws

section StateTests
variable {A : Type} [DecidableEq A] {K : Arena A}

/-- A single common left command, chosen for the pair, suffices
precisely under the stronger memory law. -/
theorem leftBitIff : Essential K ↔ ∀ f : A → Bool, Trial.Detects K f →
    ∀ u v, Trial.Future K f u v → u = v := by
  constructor
  · intro all f seen u v same
    obtain ⟨a,b,z,apart⟩ := seen
    let code := fun x c => f (K.mul c x)
    have stable : Stable K code := by
      intro c i j h
      exact funext (Trial.shift c _ _ (r := f) (G := K) (fun d => congrFun h d))
    have fired : code (K.mul a (K.mul b z)) ≠ code (K.mul b (K.mul a z)) :=
      fun h => apart (Trial.now (G := K) (fun d => congrFun h d))
    exact all code stable a b z fired (funext same)
  intro recover
  apply essentialIff.mpr
  intro P loss a b
  apply (erasedIff _ _).mp _ P loss
  cases hit : compression K (K.mul a b) (K.mul b a) with
  | none => rfl
  | some t =>
    obtain ⟨live,stable,tie,apart⟩ := retained hit
    have diff : ∃ d, inCycle K t (K.mul a b) d ≠ inCycle K t (K.mul b a) d := by
      refine ⟨K.mul b a,fun h => apart ?_⟩
      have k := (memory t live).2.2
      exact (k _ _).mpr ((inCycleIff _ _ _).mp (h.trans
        ((inCycleIff _ _ _).mpr ((k _ _).mp rfl))))
    obtain ⟨d,sep⟩ := diff
    let f := fun i => inCycle K t i d
    have seen : Trial.Detects K f := by
      refine ⟨a,b,K.e,?_⟩
      rwa [K.right,K.right]
    exact False.elim (live (recover f seen t K.e (fun c => congrFun (stable c _ _ tie) d)))
end StateTests

variable {A O : Type} {S : Actica13Sig} {r : O → S.C.Obj → Bool} (B : Sector S r A)
local notation "R" => Equivalent (contexts S r)

def fire (S : Actica13Sig) (u v : S.C.Obj) := (S.eval (S.ρ u)).obj v

def fromObject (z : S.C.Obj) : Trial.Program A → S.C.Obj
  | .input => z
  | .fixed a => B.rep a
  | .act p q => fire S (fromObject z p) (fromObject z q)

abbrev tree (x : A) := fromObject B (B.rep x)

def experiment (x : A) : A × Option A → S.C.Obj
  | (b,none) => fire S (B.rep b) (B.rep x)
  | (b,some a) =>
    let u := fire S (B.rep a) (B.rep x)
    fire S (B.rep b) (fire S u u)

variable [DecidableEq A] (sat : SatAll13Act S) (c : Census A) (faith : Reflects B)
  (chains : Chains B) (e : A)
  (silent : ∀ x, Equivalent (contexts S r) (S.act (B.rep e) (B.rep x)) (B.rep x))

local notation "G" => arena B sat c faith chains e silent

theorem fromRep {z : S.C.Obj} {x : A} (h : R z (B.rep x)) (p : Trial.Program A) :
    R (fromObject B z p) (B.rep (Trial.eval G x p)) := by
  have ev : SatA4 S := sat.2.2.2.2.1
  induction p with
  | input => exact h
  | fixed => exact equivalent_refl _ _
  | act _ _ a b =>
    rw [fromObject,fire,← ev]
    exact representative B a b

theorem treeRep (x : A) (p : Trial.Program A) :
    R (tree B x p) (B.rep (Trial.eval G x p)) :=
  fromRep B sat c faith chains e silent (equivalent_refl _ _) p

theorem actual (x : A) (w : A × Option A) :
    R (experiment B x w) (B.rep (Trial.run G x w)) := by
  rcases w with ⟨b,_|a⟩
  · exact treeRep B sat c faith chains e silent x (.act (.fixed b) .input)
  let p : Trial.Program A := .act (.fixed a) .input
  exact treeRep B sat c faith chains e silent x (.act (.fixed b) (.act p p))

theorem measured (o : O) (x : A) (w : A × Option A) :
    r o (experiment B x w) = r o (B.rep (Trial.run G x w)) :=
  actual B sat c faith chains e silent x w _ (.seed o)

include sat c faith chains silent in
theorem allPrograms (o : O) (x y : A) :
    (∀ w, r o (experiment B x w) = r o (experiment B y w)) ↔
      ∀ p, r o (tree B x p) = r o (tree B y p) := by
  have reading (z : A) (p : Trial.Program A) :
      r o (tree B z p) = r o (B.rep (Trial.eval G z p)) :=
    treeRep B sat c faith chains e silent z p _ (.seed o)
  simp only [reading,measured B sat c faith chains e silent]
  exact Trial.bounded (r := fun u => r o (B.rep u))

theorem identifies (closed : ClosedFragile G) (o : O)
    (seen : Trial.Detects G (fun x => r o (B.rep x))) (x y : A) :
    (∀ w, r o (experiment B x w) = r o (experiment B y w)) ↔ x = y := by
  simp only [measured B sat c faith chains e silent]
  exact ⟨Trial.reconstruct closed seen,fun h _ => by rw [h]⟩

/-- Selection expressed through all binary recodings of the sector, with fresh preparations for each test. -/
theorem singleProbe :
    inventory G = true ↔ (∃ a b, B.op a b ≠ B.op b a) ∧
      ∀ f : A → Bool, Trial.Detects G f →
        ∀ x y, (∀ b, f (B.op b x) = f (B.op b y)) → x = y := by
  rw [resolution,leftBitIff]
  rfl

open OperationalNetwork.Actica.SingleRun OperationalNetwork.Actica.SingleRun.Inquiry

/-- No re-preparation or oracle for the sector name. Execute on the raw object. -/
def advance {X : Type} (S : Actica13Sig) (rep : X → S.C.Obj) (cmd : Option X) (z : S.C.Obj) :=
  match cmd with
  | none => fire S z z
  | some a => fire S (rep a) z

def execute {C X : Type} (S : Actica13Sig) (rep : X → S.C.Obj) (f : S.C.Obj → Bool) :
    Plan X Bool C → S.C.Obj → C × S.C.Obj
  | .done g,z => (g (f z),z)
  | .query choose next,z =>
    execute S rep f (next (f z)) (advance S rep (choose (f z)) z)

abbrev drive {C : Type} (o : O) := execute (C := C) S B.rep (r o)

theorem simulation {C : Type} (o : O) (p : Plan A Bool C) {z : S.C.Obj} {x : A}
    (hz : R z (B.rep x)) :
    (drive B o p z).1 = answer G (fun y => r o (B.rep y)) p x ∧
      R (drive B o p z).2 (B.rep (endState G (fun y => r o (B.rep y)) p x)) := by
  have ev : SatA4 S := sat.2.2.2.2.1
  induction p generalizing x z with
  | done f => exact ⟨congrArg f (hz _ (.seed o)),hz⟩
  | query choose next ih =>
    have bit : r o z = r o (B.rep x) := hz _ (.seed o)
    unfold drive
    rw [execute,move,endState,bit]
    cases choose (r o (B.rep x)) with
    | none =>
      apply ih
      change R (fire S z z) (B.rep (B.op x x))
      rw [fire,← ev]
      exact representative B hz hz
    | some a =>
      apply ih
      change R (fire S (B.rep a) z) (B.rep (B.op a x))
      rw [fire,← ev]
      exact representative B (equivalent_refl _ (B.rep a)) hz

/-- The report identifies exactly the tests of this sensor, and running
any such test on the returned object yields its original reading. -/
theorem continuation (o : O) (p : Plan A Bool (List Bool))
    (back : Restores G (fun y => r o (B.rep y)) p)
    (readout : ∀ x y, answer G (fun y => r o (B.rep y)) p x =
      answer G (fun y => r o (B.rep y)) p y ↔ Same G (fun y => r o (B.rep y)) x y)
    {z w : S.C.Obj} {x y : A} (hz : R z (B.rep x)) (hw : R w (B.rep y)) :
    ((drive B o p z).1 = (drive B o p w).1 ↔
      ∀ t, r o (fromObject B z t) = r o (fromObject B w t)) ∧
    (∀ t, r o (fromObject B (drive B o p z).2 t) = r o (fromObject B z t)) := by
  obtain ⟨first,last⟩ := simulation B sat c faith chains e silent o p hz
  have reading {u : S.C.Obj} {a : A} (h : R u (B.rep a)) (t : Trial.Program A) :
      r o (fromObject B u t) = r o (B.rep (Trial.eval G a t)) :=
    fromRep B sat c faith chains e silent h t _ (.seed o)
  constructor
  · rw [first,(simulation B sat c faith chains e silent o p hw).1,readout]
    simp only [reading hz,reading hw]
    exact Trial.complete
  intro t
  rw [reading last,reading hz]
  exact Trial.complete.mp (back x) t

/-- Write to an independent, idle copy by one ordinary evaluation.
The original sensor and protocol read it back, even when raw objects
have no public names. This is a two-component capability assumption. -/
theorem readBack (o : O) (p : Plan A Bool (List Bool)) {z m : S.C.Obj} {x : A}
    (hz : R z (B.rep x)) (hm : R m (B.rep e)) :
    let f := fun y => r o (B.rep y)
    let s := (drive B o p z).1
    (drive B o p (fire S (B.rep (labelFor G f p s)) m)).1 = s := by
  let f := fun y => r o (B.rep y)
  let s := (drive B o p z).1
  have ev : SatA4 S := sat.2.2.2.2.1
  have stored : R (fire S (B.rep (labelFor G f p s)) m) (B.rep (inscribe G f p s (G).e)) := by
    rw [fire,← ev]
    exact representative B (equivalent_refl _ (B.rep (labelFor G f p s))) hm
  have h : s = answer G f p x := (simulation B sat c faith chains e silent o p hz).1
  apply (simulation B sat c faith chains e silent o p stored).1.trans
  change answer G f p (inscribe G f p s (G).e) = s
  rw [h,replay]

#print axioms readBack
#print axioms continuation
#print axioms leftBitIff
#print axioms singleProbe
#print axioms allPrograms
#print axioms identifies
end UHM.ActicaFeedTrial

namespace UHM.ActicaFeedTrial.Reset
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection UHM.ActicaCountermodels

/-- Identity and two constant maps. Composition retains the last
reset. An activity depth accompanies the label in the actual source. -/
abbrev D := Option Bool
abbrev Obj := Nat × D
def prod : D → D → D
  | none,x => x
  | some b,_ => some b

def T : Table D := ⟨none,prod,fun _ => rfl⟩
abbrev model := source T

def sensor (_ : Unit) (u : Obj) := decide (u.2 = some true)

def experiment : System Obj (Option Obj) Unit Bool where
  step
    | some a => fire model a
    | none => fun x => fire model x x
  read := sensor

theorem associative (u v w : Obj) :
    fire model (fire model u v) w = fire model u (fire model v w) := by
  apply Prod.ext
  · exact (Nat.add_assoc w.1 v.1 u.1).symm
  change prod (prod u.2 v.2) w.2 = prod u.2 (prod v.2 w.2)
  cases u.2 <;> rfl

theorem blind {u v : Obj} (h : sensor () u = sensor () v) : Equivalent experiment u v := by
  intro f hf
  induction hf generalizing u v with
  | seed => exact h
  | pullback cmd _ _ ih =>
    apply ih
    cases cmd with
    | none =>
      have self (z : Obj) : sensor () (fire model z z) = sensor () z := by
        rcases z with ⟨i,_|b⟩ <;> rfl
      exact (self u).trans (h.trans (self v).symm)
    | some a =>
      rcases a with ⟨i,_|b⟩
      · exact h
      · rfl

/-- The two preparations agree under every left/self word, but
differ immediately as commands on the same argument. Even the
injective representation and homogeneous source admit this gap. -/
theorem obstruction :
    SatAll13Act model ∧ SatA5_inj model ∧ SatTEpsHom model ∧
    Equivalent experiment (0,none) (0,some false) ∧
    (¬ Equivalent (contexts model sensor) (0,none) (0,some false)) ∧
    (∀ a, prod a (some false) ≠ none) := by
  refine ⟨allThirteen T,injective T,homogeneous T,blind rfl,?_,?_⟩
  · intro h
    have tie := equivalent_step _ h (.inr (0,some true))
    exact (by decide : true ≠ false) (tie _ (.seed ()))
  rintro (_|b) <;> simp [prod]

#print axioms associative
#print axioms obstruction
end UHM.ActicaFeedTrial.Reset

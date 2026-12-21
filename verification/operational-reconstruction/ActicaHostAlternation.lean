import ActicaContactHosts
import ActicaBondOrigin
set_option autoImplicit false

/-! At zero external stock the visible configurations of a contested host
are vacant, serving the first request, or serving the second. Here one tick
means one actual change of one request. Idle time is not modelled. -/
namespace UHM.HostAlternation
open ContactRow ContactSupply
open ContactField (toggle)
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace

abbrev Visible := Option Bool

def bits : Visible → ContactField.State Bool
  | none => vacant
  | some i => fun j => j == i

def Allowed (x y : Visible) :=
  ∃ i, reply (device 1 (bits x) i) 0 = some 0 ∧ toggle (bits x) i = bits y

abbrev Next : Visible → Visible → Prop
  | none, some _ => True
  | some _, none => True
  | _, _ => False

private theorem sameBits (x y : ContactField.State Bool) :
    x = y ↔ x false = y false ∧ x true = y true :=
  ⟨fun e => by rw [e]; simp, fun h => funext fun i => by cases i; exact h.1; exact h.2⟩

theorem graph (x y : Visible) : Allowed x y ↔ Next x y := by
  unfold Allowed
  simp only [sameBits,Bool.exists_bool]
  cases x with
  | none =>
    cases y with
    | none => decide
    | some j => cases j <;> decide
  | some i =>
    cases y with
    | none => cases i <;> decide
    | some j => cases i <;> cases j <;> decide

theorem graph_from_hosts {P : Type} [DecidableEq P] (a b : List P) (ha : a ≠ []) (hb : b ≠ [])
    (conflict : seats a b = 1) (x y : Visible) :
    (∃ i, ContactHosts.Contact a b (bits x) i 0 0 ∧ toggle (bits x) i = bits y) ↔ Next x y := by
  rw [← graph]
  simp only [Allowed,ContactHosts.derived a b ha hb,conflict]

def Covers {X : Type} (F : X → X) (see : X → Visible) :=
  ∀ x, Allowed (see x) (see (F x))

theorem forced {X : Type} {F : X → X} {see : X → Visible}
    (h : Covers F see) (x : X) {i : Bool} (e : see x = some i) : see (F x) = none := by
  have step := (graph _ _).mp (h x)
  rw [e] at step
  cases s : see (F x) with
  | none => rfl
  | some j => rw [s] at step; contradiction

theorem locked (f : Visible → Visible) (h : Covers f id) :
    ∃ i, f none = some i ∧ (∀ j, f (some j) = none) ∧ ∀ x, f (f (f x)) = f x := by
  have reset (i : Bool) : f (some i) = none := forced h _ (i:=i) rfl
  have p : Next none (f none) := (graph _ _).mp (h none)
  cases e : f none with
  | none => rw [e] at p; contradiction
  | some i =>
    refine ⟨i,rfl,reset,?_⟩
    intro x
    cases x <;> simp [e,reset]

def mirror : Visible → Visible := Option.map Bool.not

theorem no_anonymous (f : Visible → Visible) (h : Covers f id) :
    ¬ (∀ x, f (mirror x) = mirror (f x)) := by
  intro equiv
  obtain ⟨i,e,_⟩ := locked f h
  have bad := equiv none
  change f none = mirror (f none) at bad
  rw [e] at bad
  cases i <;> contradiction

/-- The lower bound does not require equal durations, a clock, or
symmetry of the hidden implementation. Both alternative choices must
be reachable if both successors occur after an empty observation. -/
theorem distinguish {X : Type} (F : X → X) (see : X → Visible)
    (both : ∀ i, ∃ x, see x = none ∧ see (F x) = some i) :
    ∃ x y, see x = none ∧ see y = none ∧ x ≠ y ∧ see (F x) ≠ see (F y) := by
  obtain ⟨x,a,b⟩ := both false
  obtain ⟨y,c,d⟩ := both true
  have ne : see (F x) ≠ see (F y) := by rw [b,d]; decide
  exact ⟨x,y,a,c,fun e => ne (congrArg (fun z => see (F z)) e),ne⟩

/-- An occupied host retains its owner mark through release. On recapture
the opposite mark takes the host. These are explicit local update rules. -/
abbrev Marked := Bool × Bool
def observe (z : Marked) : Visible := if z.1 then some z.2 else none
def move (z : Marked) : Marked := (!z.1,if z.1 then z.2 else !z.2)
def reflect (z : Marked) : Marked := (z.1,!z.2)

theorem lift : Covers move observe := by
  rintro ⟨a,b⟩
  rw [graph]
  cases a <;> cases b <;> trivial

theorem alternate (z : Marked) :
    move (move z) = reflect z ∧ move (reflect z) = reflect (move z) ∧
      observe (reflect z) = mirror (observe z) ∧ move (move (move (move z))) = z := by
  obtain ⟨a,b⟩ := z
  cases a <;> cases b <;> decide

theorem attained :
    (∀ i, ∃ z, observe z = none ∧ observe (move z) = some i) ∧
    (∀ z, observe z = none ↔ z = (false,false) ∨ z = (false,true)) := by
  constructor
  · intro i
    exact ⟨(false,!i),by cases i <;> decide⟩
  rintro ⟨a,b⟩
  cases a <;> cases b <;> decide

/-- In the minimal marked space even the form of the return map can
be recovered. Reflection exchanges both owners and the two empty marks. -/
theorem dichotomy (F : Marked → Marked) (h : Covers F observe)
    (eqv : ∀ z, F (reflect z) = reflect (F z)) :
    (∀ z, F (F z) = z) ∨ (∀ z, F (F z) = reflect z) := by
  have changes (z : Marked) : (F z).1 = !z.1 := by
    have p := (graph _ _).mp (h z)
    unfold observe at p
    cases a : z.1 <;> cases b : (F z).1 <;> simp [a,b,Next] at p ⊢
  let start : Marked := (true,false)
  have all (z : Marked) : z = start ∨ z = reflect start ∨ z = F start ∨ z = reflect (F start) := by
    have first : (F start).1 = false := changes start
    obtain ⟨a,b⟩ := z
    cases a with
    | true => cases b; exact .inl rfl; exact .inr (.inl rfl)
    | false =>
      right; right
      by_cases e : b = (F start).2
      · exact .inl (Prod.ext first.symm e)
      have ne : b = !(F start).2 := by
        cases b <;> cases u : (F start).2 <;> simp [u] at e ⊢
      exact .inr (Prod.ext first.symm ne)
  have first : (F (F start)).1 = true := by rw [changes,changes]; rfl
  have initial : F (F start) = start ∨ F (F start) = reflect start := by
    cases e : (F (F start)).2
    · exact .inl (Prod.ext first e)
    exact .inr (Prod.ext first e)
  rcases initial with fixed|crossed
  · left
    intro z
    rcases all z with rfl|rfl|rfl|rfl <;> simp only [eqv,fixed]
  right
  intro z
  rcases all z with rfl|rfl|rfl|rfl <;> simp only [eqv,crossed]

/-- Zero units are on loan at every visible state. The host is internal. -/
def stock (x : Visible) := count (bits x) - 1

theorem zero (x : Visible) : stock x = 0 := by
  cases x with
  | none => rfl
  | some i => cases i <;> rfl

def Realized {X : Type} [DecidableEq X] (F : X → X) (see : X → Visible) (x : X) :=
  let R := Rooted.rooted F x
  let label := fun z => stock (see z)
  let M := Rooted.realization F label
  let c := Rooted.certificate F label (fun z => (zero (see (F z))).trans (zero (see z)).symm)
  SatAll13Act R ∧ SatA5_inj R ∧
    ∀ n, (Nat.repeat (update c) n (⟨x,trivial⟩ : State M)).val =
      Nat.repeat F n x ∧
      Nat.repeat (fun u => R.act u u) n (Loom.loc x) = Loom.loc (Nat.repeat F n x)

theorem embed {X : Type} [DecidableEq X] (F : X → X) (see : X → Visible) (x : X) :
    Realized F see x := by
  have a := Rooted.axioms F x
  exact ⟨a.1,a.2.1,fun n => ⟨(Rooted.same F x (fun z => stock (see z))
    (fun z => (zero _).trans (zero _).symm) n).1,Rooted.iterate F x n⟩⟩

def priority : Visible → Visible
  | none => some false
  | some _ => none

theorem independence :
    Realized priority id none ∧ Covers priority id ∧
    Realized move observe (false,false) ∧ Covers move observe ∧
    Realized id id (none : Visible) ∧ ¬Covers id (id : Visible → Visible) := by
  refine ⟨embed ..,?_,embed ..,lift,embed ..,?_⟩
  · intro x
    rw [graph]
    cases x <;> trivial
  intro c
  have p : Next none none := (graph _ _).mp (c none)
  contradiction

end UHM.HostAlternation

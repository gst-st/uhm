import ActicaContactFormation
import EncounterLatch
import EncounterGeneration
set_option autoImplicit false

/-! Operational origin and limits of pair conservation. The antecedent
tests positive returns of probes, without asking for a particular output
of any pair or providing a decoder. -/
namespace UHM.ActicaEncounter
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ActicaContactFormation ContactTransport EncounterRecurrence OpenContact JunctionAccess

variable {X I : Type} (L : X → X → X) (u : I → X → Bool)

def Stable := ∀ p, Robust u (effect L p) (effect L (renew L p))

theorem permutes (rev : ∀ a, Permutes (L a)) (p : X × X) : Permutes (effect L p) :=
  ⟨(rev p.2).1.comp (rev p.1).1,(rev p.2).2.comp (rev p.1).2⟩

theorem recover (rev : ∀ a, Permutes (L a)) (sep : Distinguishes u) (ok : Stable L u) :
    Nonempty (SelfReproCert (plant L)) := by
  rw [criterion,← organization]
  exact fun p => required u (permutes L rev p) (permutes L rev _) sep (ok p)

theorem test (xs : List X) (cover : ∀ x, x ∈ xs)
    (rev : ∀ a, Permutes (L a)) (sep : Distinguishes u) :
    Stable L u ↔ Nonempty (SelfReproCert (plant L)) := by
  refine ⟨recover L u rev sep,fun cert p i => ?_⟩
  have eq := (organization L).mpr ((criterion L).mp cert) p
  rw [eq]
  exact (characterize xs cover (permutes L rev _) (permutes L rev _) _).mpr
    fun _ _ h => congrArg (u i) ((permutes L rev _).1 h)

variable {T : X → X} (A B : Route T)

/-- A single common period of visits suffices. Each available delay
defines one stationary trial, repeated from its current probe input. -/
def probes (i : Fin (Nat.lcm A.period B.period)) := gate A B i.val

theorem distinguishProbes :
    Distinguishes (probes A B) ↔ ∀ x y, Together A B x y → x = y := by
  refine ⟨fun h x y e => h x y (fun i => (traceEq A B x y).mpr e i.val),
    fun h x y e => h x y (bounded A B x y (fun t lt => e ⟨t,lt⟩))⟩

theorem junction (xs : List X) (cover : ∀ x, x ∈ xs)
    (rev : ∀ a, Permutes (L a)) (sep : ∀ x y, Together A B x y → x = y) :
    Stable L (probes A B) ↔ Nonempty (SelfReproCert (plant L)) :=
  test L _ xs cover rev ((distinguishProbes A B).mpr sep)

/-- A baseline observation of positive returns after double passage
through each single participant suffices. No inverse is supplied. -/
def Baseline := ∀ a, Cyclic (effect L (a,a))

theorem reversible (baseRun : Baseline L) (a : X) : Permutes (L a) := by
  have r := invertible (baseRun a)
  refine ⟨fun _ _ eq => r.1 (congrArg (L a) eq),fun y => ?_⟩
  obtain ⟨z,e⟩ := r.2 y
  exact ⟨L a z,e⟩

theorem equivalence (xs : List X) (cover : ∀ x, x ∈ xs)
    (sep : ∀ x y, Together A B x y → x = y) :
    Baseline L ∧ Stable L (probes A B) ↔ Law L := by
  constructor
  · rintro ⟨r,ok⟩
    have rev := reversible L r
    exact ⟨fun a => (rev a).2,fun a => (rev a).1,
      (criterion L).mp ((junction L A B xs cover rev sep).mp ok)⟩
  · intro law
    have rev : ∀ a, Permutes (L a) := fun a => ⟨law.cancel a,law.onto a⟩
    exact ⟨fun a => periodic xs cover (permutes L rev (a,a)).1,
      (junction L A B xs cover rev sep).mpr ((criterion L).mpr law.consistency)⟩

open EncounterSocket EncounterLatch

/-- The device only emits an actor. The conclusion describes its
external action. Trial delays and the run-time junction can differ. -/
theorem endToEnd (sep : ∀ x y, Together A B x y → x = y)
    (r : Baseline L) (ok : Stable L (probes A B))
    {Y : Type} {S : Y → Y} (P Q : Route S) (y : Y)
    (a b x : X) (i : ∀ z, L a (L a z) = z) (j : ∀ z, L b (L b z) = z)
    (f : Field X) (one : One f x)
    (span : (Mirror.mk (L a) (L b) i j).Spans x) (W : X → X) :
    (∃ t c, report P Q x
      (machine P Q y L (Mirror.mk (L a) (L b) i j) x a b f t) = some c ∧ L c = W) ↔
      Compatible P Q y ∧ Neutral L a b W := by
  have rev := reversible L r
  obtain ⟨c⟩ := recover L _ rev ((distinguishProbes A B).mpr sep) ok
  have e : Encounter L a b := ⟨certified c rev,i,j⟩
  exact exactOutput P Q y e one span W

section Single
open EncounterGeneration
variable [DecidableEq X] {a b : X} (i : Twice L a) (j : Twice L b)
    (xs : List X) (full : ∀ z, z ∈ xs) (span : (frame L i j).Spans a)

/- Reduction to generator trials, without a baseline run, a panel
of delays, or a reversibility postulate for the other participants. -/
include xs full span in
theorem reduced :
    Tests L i j ↔ Nonempty (SelfReproCert (plant L)) ∧ ∀ z, Twice L z := by
  rw [generated L i j xs full span,criterion]
  exact ⟨fun ⟨l,w⟩ => ⟨l.consistency,w⟩,fun ⟨c,w⟩ =>
    ⟨⟨fun z => (EncounterGeneration.reversible L (w z)).2,
       fun z => (EncounterGeneration.reversible L (w z)).1,c⟩,w⟩⟩

/- Once the trials succeed and the two seeds span, even the existence
of the neutral action follows. Only access to the junction can prevent
this device from emitting it. -/
include xs full span in
theorem selectionFromReturns (tests : Tests L i j) {Y : Type} {S : Y → Y}
    (P Q : Route S) (y : Y) (f : Field X) (one : One f a) :
    ∃ W, Neutral L a b W ∧ ∀ V,
      (∃ t c, report P Q a (machine P Q y L (frame L i j) a a b f t) = some c ∧ L c = V) ↔
        Compatible P Q y ∧ V = W := by
  have e : Encounter L a b := ⟨(EncounterGeneration.exact L i j xs full span).mp tests,i,j⟩
  obtain ⟨W,w⟩ := e.exactChoice.mpr (oddFromPath L e (span b))
  refine ⟨W,w,fun V => ?_⟩
  exact (exactOutput P Q y e one span V).trans
    ⟨fun ⟨p,v⟩ => ⟨p,e.only v w⟩,fun ⟨p,v⟩ => ⟨p,v.symm ▸ w⟩⟩
end Single

/- A complete Actica source with a nonconstant reproduced mark,
involutive rows, and an exactly returning pair. -/
def add (a x : Bool) := a ^^ x
def mark (p : Bool × Bool) := p.1 || p.2

abbrev marked : AutRealObj := { plant add with
    O := Bool
    sem := mark
    Goal := fun p => mark (renew add p) = mark p }

theorem kept (p : Bool × Bool) : mark (renew add p) = mark p := by
  rcases p with ⟨_|_,_|_⟩ <;> rfl

def witness : SelfReproCert marked where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next p _ := ⟨renew add p,rfl,trivial,kept p⟩

theorem flipRows (a : Bool) : Permutes (add a) := by
  have invol (x : Bool) : add a (add a x) = x := by cases a <;> cases x <;> rfl
  exact ⟨Function.LeftInverse.injective (g := add a) invol,fun y => ⟨_,invol y⟩⟩

theorem blind : Stable add (fun i _ : Bool => i) := by
  intro p i
  apply (characterize [false,true] (by intro x; cases x <;> simp)
    (permutes add flipRows p) (permutes add flipRows (renew add p)) _).mpr
  exact fun _ _ _ => rfl

theorem loss : ¬ Nonempty (SelfReproCert (plant add)) := by
  intro cert
  have h := (organization add).mpr ((criterion add).mp cert) (true,true)
  have bad : true = false := congrFun h false
  contradiction

theorem limit :
    SatAll13Act (source add) ∧ SatA5_inj (source add) ∧
    Nonempty (SelfReproCert marked) ∧ mark (false,false) ≠ mark (false,true) ∧
    (∀ p, Nat.repeat (renew add) 3 p = p) ∧ Stable add (fun i _ : Bool => i) ∧
    ¬ Stable add (fun _ : Unit => id) ∧ ¬ Nonempty (SelfReproCert (plant add)) := by
  refine ⟨(base add).1,(base add).2.1,⟨witness⟩,by decide,?_,blind,
    fun h => loss (recover add _ flipRows (fun _ _ eq => eq ()) h),loss⟩
  rintro ⟨_|_,_|_⟩ <;> rfl

end UHM.ActicaEncounter

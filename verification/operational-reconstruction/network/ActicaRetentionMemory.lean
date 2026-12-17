import ActicaRetentionSensor
import ActicaHistory
set_option autoImplicit false

/-! An episode has two phases. A hidden preparation x leaves a record.
After any delay, with no clock and no fresh access to x, a command is
latched. The coupled system then runs autonomously. Continued activity
means that it never settles to a fixed point. This is an explicit
physical condition, not an objective implied by a total update law.

Reproducing all possibilities and keeping one possibility open are
different requirements. The second needs one command that works on
the entire set of preparations consistent with a record. -/
namespace OperationalNetwork.Actica.Retention.Memory
open Autonomy
variable {A X S M : Type}

def Continues (f : S → S) (z : S) := ∀ i, run f (i+1) z ≠ run f i z

private theorem idle (n : Nat) (m : M) : run id n m = m := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem continuesIff (f : S → S) (z : S) :
    Continues f z ↔ ¬ ∃ i, ∀ k, run f (i+k) z = run f i z := by
  constructor
  · rintro live ⟨i,stop⟩
    exact live i (stop 1)
  intro never i same
  apply never
  refine ⟨i,fun k => ?_⟩
  induction k with
  | zero => rfl
  | succ k ih => rw [← Nat.add_assoc,append,ih,← append,same]

section
variable (T : X → A → S → S) (write : X → M) (tick : M → M)

/-- The initial probe is arbitrary. A command must work from every
preparation of that probe, with the hidden input held fixed. -/
def possible (x : X) (a : A) := ∀ z, Continues (T x a) z

theorem possibleIff (x : X) (a : A) : possible T x a ↔ ∀ z, T x a z ≠ z := by
  refine ⟨fun h z => h z 0,?_⟩
  intro h z n
  rw [append]
  exact h _

def Preserves := ∃ report : M → A → Prop, ∀ x n a,
  report (run tick n (write x)) a ↔ possible T x a

def Protects := ∃ issue : M → A, ∀ x n,
  possible T x (issue (run tick n (write x)))

/-- Every collision of records, even across different delays, must
identify identical sets of possible continuations. Conversely this
condition gives a well-defined report, with no choice of witnesses. -/
theorem preservesIff : Preserves T write tick ↔
    ∀ x y i j, run tick i (write x) = run tick j (write y) →
      possible T x = possible T y := by
  constructor
  · rintro ⟨report,ok⟩ x y i j tie
    funext a
    apply propext
    rw [← ok x i,← ok y j,tie]
  intro agree
  refine ⟨fun m a => ∃ x i, run tick i (write x) = m ∧ possible T x a,?_⟩
  intro y j a
  constructor
  · rintro ⟨x,i,tie,yes⟩
    rw [← agree x y i j tie]
    exact yes
  exact fun yes => ⟨y,j,rfl,yes⟩

/-- The lower bound on distinctions is attained as a mathematical
record. This statement does not assume that such a record is writable
through an arbitrary restricted sensor. -/
theorem minimal : Preserves T (possible T) id :=
  ⟨id,fun x n a => by rw [idle]; exact Iff.rfl⟩

theorem incompatible (ok : Protects T write tick) (x y : X)
    (conflict : ∀ a, possible T x a → ¬ possible T y a) (i j : Nat) :
    run tick i (write x) ≠ run tick j (write y) := by
  rintro eq
  obtain ⟨issue,works⟩ := ok
  have first := works x i
  rw [eq] at first
  exact conflict _ first (works y j)

end

section
variable (G : Arena A) (write : A → M) (tick : M → M)
local infixl:70 " ◇ " => G.mul

/-- Two successive left actions. No test selects a stopping state. -/
def turn (x a z : A) := x ◇ (a ◇ z)

theorem motion (x a : A) : possible (turn G) x a ↔ x ◇ a ≠ G.e := by
  rw [possibleIff]
  constructor
  · intro live eq
    apply live G.e
    rw [turn,← G.assoc,eq,G.left]
  intro ne z same
  apply ne
  apply cancelRight G z
  dsimp only
  rw [G.assoc,G.left]
  exact same

theorem test (x y : A) : possible (turn G) x (reverse G y) ↔ x ≠ y := by
  rw [possibleIff]
  exact ⟨fun all eq => all G.e ((probeIff G x y G.e).mpr eq),
    fun ne z h => ne ((probeIff G x y z).mp h)⟩

/-- If x and y differed, issuing the reversal of x would stop one
trajectory and sustain the other. Thus a full report forces a lossless
record even when the record itself continues to evolve. -/
theorem allIff [DecidableEq A] : Preserves (turn G) write tick ↔
    ∀ x y i j, run tick i (write x) = run tick j (write y) → x = y := by
  rw [preservesIff]
  refine ⟨?_,fun h x y i j e => congrArg _ (h x y i j e)⟩
  intro h x y i j tie
  have agree := h x y i j tie
  have no : ¬ x ≠ y := by
    intro ne
    have live := (test G x y).mpr ne
    rw [agree] at live
    exact (test G y y).mp live rfl
  exact Decidable.byContradiction no

/-- For one safe command, a record need only exclude one preparation.
The excluded preparation may differ from one record to the next. -/
def Omits := ∀ m, ∃ x, ∀ n, run tick n (write x) ≠ m

theorem necessary (ok : Protects (turn G) write tick) : Omits write tick := by
  obtain ⟨issue,works⟩ := ok
  intro m
  refine ⟨reverse G (issue m),fun n eq => ?_⟩
  have good := (motion G _ _).mp (works (reverse G (issue m)) n)
  rw [eq] at good
  apply good
  simpa only [G.right] using undo G (issue m) G.e

theorem contrast (ok : Protects (turn G) write tick) : ∃ x y, write x ≠ write y := by
  obtain ⟨x,apart⟩ := necessary G write tick ok (write G.e)
  exact ⟨x,G.e,apart 0⟩

/-- Two different record values suffice for a static register.
Only the record alphabet needs a comparison for the selector. -/
theorem staticIff [DecidableEq M] :
    Protects (turn G) write id ↔ ∃ x y, write x ≠ write y := by
  refine ⟨contrast G write id,?_⟩
  rintro ⟨x,y,diff⟩
  refine ⟨fun m => reverse G (if m = write x then y else x),fun z n => ?_⟩
  rw [idle,test]
  split
  next tie => exact fun e => diff (tie.symm.trans (congrArg write e))
  next ne => exact fun e => ne (congrArg write e)

/-- Invertible one-bit evolution can still lose the distinction
when the deadline is unmarked. Every preparation reaches false. -/
theorem phaseLoss (bit : A → Bool) : ¬ Protects (turn G) bit Bool.not := by
  intro ok
  obtain ⟨x,avoids⟩ := necessary G bit Bool.not ok false
  cases e : bit x with
  | false => exact avoids 0 e
  | true => exact avoids 1 (by rw [e]; rfl)

/-- A command acting without the preparation supplies a control.
Motion by itself places no lower bound above one memory state. -/
theorem independent (a : A) (active : a ≠ G.e) :
    Protects (fun _ : A => G.mul) (fun _ => ()) id := by
  refine ⟨fun _ => a,fun _ _ => (possibleIff ..).mpr ?_⟩
  intro z fixed
  exact active (cancelRight G z (fixed.trans (G.left z).symm))

variable [DecidableEq M] (cells : List M) (full : ∀ m, m ∈ cells)

def excluded (m : M) (x : A) :=
  (List.range cells.length).all fun i => decide (run tick i (write x) ≠ m)

def select (m : M) :=
  (G.names.find? (excluded write tick cells m)).map (reverse G)

include full in
theorem excludedIff (m : M) (x : A) :
    excluded write tick cells m x = true ↔ ∀ i, run tick i (write x) ≠ m := by
  simp only [excluded,List.all_eq_true,List.mem_range,decide_eq_true_iff]
  refine ⟨?_,fun h i _ => h i⟩
  intro h i
  obtain ⟨j,lt,e⟩ := Temporal.revisit cells full tick (write x) i
  rw [← e]
  exact h j lt

include full in
theorem foundIff (m : M) :
    (select G write tick cells m).isSome ↔ ∃ x, ∀ n, run tick n (write x) ≠ m := by
  simp only [select,Option.isSome_map,List.find?_isSome,G.full,true_and,
    excludedIff write tick cells full]

include full in
theorem safe {m : M} {a : A} (hit : select G write tick cells m = some a)
    (x : A) (n : Nat) (atCell : run tick n (write x) = m) : possible (turn G) x a := by
  obtain ⟨y,found,rfl⟩ := Option.map_eq_some_iff.mp hit
  have avoids := (excludedIff write tick cells full m y).mp (List.find?_some found)
  apply (test G _ _).mpr
  rintro rfl
  exact avoids n atCell

include full in
theorem oneIff : Protects (turn G) write tick ↔ Omits write tick := by
  refine ⟨necessary G write tick,fun omits => ?_⟩
  have found (m : M) := (foundIff G write tick cells full m).mpr (omits m)
  refine ⟨fun m => (select G write tick cells m).get (found m),fun x n => ?_⟩
  exact safe G write tick cells full (Option.some_get (found _)).symm x n rfl

end

section
open Sensor
variable (G : Arena A) (lit : A → Bool)

/-- The retained bit alone controls which reversal gets latched.
Both references are fixed before the hidden input arrives. -/
def latch (a b : A) (bit : Bool) := reverse G (if bit then a else b)

def Flows (a b : A) := ∀ x z n,
  let event := Sensor.scan G lit x a z
  Continues (turn G x (latch G a b (run id n event.1))) event.2

/-- A distinction between just the two references is sufficient.
No identification of the hidden input is required. The probe that
ran the sweep is the one that must continue moving. -/
theorem latchIff (a b : A) : Flows G lit a b ↔ ¬ Feedback G (Trial.Future G lit) b a := by
  constructor
  · intro ok blind
    have live := ok b G.e 0
    dsimp only [latch] at live
    rw [idle,(blindIff G lit b a G.e).mpr blind] at live
    exact live 0 ((probeIff G b b _).mpr rfl)
  intro apart x z n
  dsimp only [latch]
  rw [idle]
  apply (test G _ _).mpr
  cases h : (Sensor.scan G lit x a z).1 with
  | false =>
    have tied := (blindIff ..).mp h
    change x ≠ b
    exact fun eq => apart (eq ▸ tied)
  | true =>
    intro eq
    have tied : Feedback G (Trial.Future G lit) x a := by
      change x = a at eq
      rw [eq]
      exact fun _ _ => rfl
    exact Bool.noConfusion (h.symm.trans ((blindIff ..).mpr tied))

/-- Calibration requires access to the one-bit reading of the listed
preparations. Failure is reported if either polarity is absent. -/
def calibrate := do
  let a ← G.names.find? lit
  let b ← G.names.find? fun u => !lit u
  return (a,b)

theorem calibrated {a b : A} (hit : calibrate G lit = some (a,b)) :
    lit a = true ∧ lit b = false := by
  unfold calibrate at hit
  cases first : G.names.find? lit with
  | none => rw [first] at hit; contradiction
  | some u =>
  cases second : G.names.find? (fun x => !lit x) with
  | none => rw [first,second] at hit; contradiction
  | some v =>
  rw [first,second] at hit
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj (show (u,v) = (a,b) from Option.some.inj hit)
  exact ⟨List.find?_some first,by simpa using List.find?_some second⟩

theorem readyIff : (calibrate G lit).isSome ↔ ∃ x y, lit x ≠ lit y := by
  constructor
  · intro ok
    obtain ⟨⟨a,b⟩,hit⟩ := Option.isSome_iff_exists.mp ok
    obtain ⟨p,q⟩ := calibrated G lit hit
    exact ⟨a,b,by rw [p,q]; decide⟩
  rintro ⟨x,y,apart⟩
  have both : (∃ a, lit a = true) ∧ ∃ b, lit b = false := by
    cases h : lit x <;> cases k : lit y
    · exact False.elim (apart (h.trans k.symm))
    · exact ⟨⟨y,k⟩,x,h⟩
    · exact ⟨⟨x,h⟩,y,k⟩
    exact False.elim (apart (h.trans k.symm))
  obtain ⟨⟨a,p⟩,b,q⟩ := both
  have on := List.find?_isSome.mpr ⟨a,G.full _,p⟩
  have off : (G.names.find? fun u => !lit u).isSome :=
    List.find?_isSome.mpr ⟨b,G.full _,by simp [q]⟩
  rw [calibrate,← Option.some_get on,← Option.some_get off]
  rfl

theorem closedLoop {a b : A} (hit : calibrate G lit = some (a,b)) :
    Flows G lit a b := by
  obtain ⟨p,q⟩ := calibrated G lit hit
  apply (latchIff G lit a b).mpr
  intro blind
  exact Bool.noConfusion (q.symm.trans ((Trial.now (Feedback.forget blind)).trans p))

end

namespace Example
open Triangle Sensor.Example

theorem oneNotAll : Protects (turn G) contact id ∧ ¬ Preserves (turn G) contact id := by
  refine ⟨(staticIff G contact).mpr ⟨(false,0),(false,1),by decide⟩,fun keep => ?_⟩
  have eq := (allIff G contact id).mp keep (true,0) (false,0) 0 0 rfl
  exact (by decide : (true,0) ≠ ((false,0) : Triangle.A)) eq

/-- Any two preparations admit a shared command, yet no command is
safe on the entire fibre of a one-state register. -/
theorem pairwise :
    (∀ x y, ∃ a, possible (turn G) x a ∧ possible (turn G) y a) ∧
      ¬ Protects (turn G) (fun _ => ()) id := by
  constructor
  · intro x y
    obtain ⟨i,p,q⟩ := (by decide : ∀ u v : Fin 3, ∃ i, u ≠ i ∧ v ≠ i) x.2 y.2
    exact ⟨reverse G (false,i),(test G _ _).mpr (fun e => p (congrArg Prod.snd e)),
      (test G _ _).mpr (fun e => q (congrArg Prod.snd e))⟩
  intro ok
  obtain ⟨_,_,d⟩ := contrast G _ _ ok
  exact d rfl

end Example

#print axioms continuesIff
#print axioms possibleIff
#print axioms preservesIff
#print axioms minimal
#print axioms incompatible
#print axioms motion
#print axioms test
#print axioms allIff
#print axioms necessary
#print axioms contrast
#print axioms staticIff
#print axioms phaseLoss
#print axioms independent
#print axioms excludedIff
#print axioms foundIff
#print axioms safe
#print axioms oneIff
#print axioms latchIff
#print axioms calibrated
#print axioms readyIff
#print axioms closedLoop
#print axioms Example.oneNotAll
#print axioms Example.pairwise
end OperationalNetwork.Actica.Retention.Memory

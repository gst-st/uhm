import ActicaNecessityBirth
set_option autoImplicit false

/-! The same disjoint, paid birth can be followed by independent
addresses or a broadcast. Production and the later interventions
use the same binary action on the same two places. The birth budget
counts occupied places and the production step only. -/
namespace UHM.ReceiverBirth
open MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open FreeLaw NecessityBirth
open NecessityTwin (phase port step lab)

abbrev Cmd := Bool × Bool

def pair (x y : Nat) : Slots := (some x,some y)

/-- The first bit addresses the parent (false) or the child (true).
The second is the intervention on a single reflecting ray. -/
def sender (a : Cmd) : Slots :=
  if a.1 then (none,some a.2.toNat) else (some a.2.toNat,none)

variable (c : Bool)

def move (a : Cmd) (i : Bool) (x : Nat) :=
  if c || a.1 == i then step none a.2 x else x

/-- A sparse target receives the actual birth operation with the
declared input of two units. A refused production leaves it intact.
On an occupied pair only the wiring of a single address varies. -/
def act (a s : Slots) : Slots :=
  match s with
  | (some x,some y) =>
    match a with
    | (some p,none) => pair (step none (phase p) x) (move c (false,phase p) true y)
    | (none,some p) => pair (move c (true,phase p) false x) (step none (phase p) y)
    | (some _,some _) => pair (x+1) (y+1)
    | (none,none) => s
  | _ => (produce s a.1 2).getD s

def read (i : Bool × Fin 2) (z : Nat × Option Slots) : Option Bool :=
  z.2.bind fun s => (if i.1 then s.2 else s.1).map (port i.2)

def instrument : System (Nat × Option Slots) Cmd (Bool × Fin 2) (Option Bool) :=
  actual (lift (act c)) (embed ∘ sender) read

/-- The larger experiment also permits every other embedded sender. -/
def full : System (Nat × Option Slots) Slots (Bool × Fin 2) (Option Bool) :=
  actual (lift (act c)) embed read

theorem productionStep (n : Nat) :
    Joint (lift (act c)) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial n) (2 : Nat) ∧
    device.prodStep (initial n) (device.desc (initial n)) (2 : Nat) = some (filled n) ∧
    (lift (act c)).act (embed (initial n)) (embed (initial n)) = embed (filled n) ∧
    (∀ k, (instrument c).read (true,k) (embed (initial n)) = none) ∧
    ∀ i k, (instrument c).read (i,k) (embed (filled n)) = some (port k n) := by
  have out : produce (initial n) (initial n).1 2 = some (filled n) :=
    (production _ _ _ _).mpr ⟨n,rfl,rfl,rfl,rfl⟩
  refine ⟨liftJoint _,birth n,out,?_,fun _ => rfl,fun i _ => by cases i <;> rfl⟩
  change embed ((produce (initial n) (initial n).1 2).getD (initial n)) = _
  rw [out]
  rfl

/-- Agreement includes every level and every input to self-application. -/
theorem sameDiagonal (z : Nat × Option Slots) :
    (lift (act false)).act z z = (lift (act true)).act z z := by
  rcases z with ⟨l,_|⟨_|x,_|y⟩⟩ <;> rfl

theorem grow (x y : Nat) :
    (lift (act c)).act (embed (pair x y)) (embed (pair x y)) =
      embed (pair (x+1) (y+1)) := rfl

def project (i : Bool) : List Cmd → List Bool
  | [] => []
  | a::w => if c || a.1 == i then a.2 :: project i w else project i w

theorem addressed (a : Cmd) (x y : Nat) :
    (instrument c).step a (embed (pair x y)) =
      embed (pair (move c a false x) (move c a true y)) := by
  rcases a with ⟨i,b⟩
  cases i <;> cases b <;> cases c <;> rfl

/-- The projection is exact at every prefix, for arbitrary
interleavings. With broadcast both projections retain every bit. -/
theorem projection (w : List Cmd) (x y : Nat) :
    run (instrument c) w (embed (pair x y)) =
      embed (pair (run (lab none) (project c false w) x)
        (run (lab none) (project c true w) y)) := by
  induction w generalizing x y with
  | nil => rfl
  | cons a w ih =>
    rw [run,addressed,ih]
    have part (i : Bool) (z : Nat) :
        run (lab none) (project c i (a::w)) z =
          run (lab none) (project c i w) (move c a i z) := by
      rw [project,move]
      split <;> rfl
    rw [part,part]

theorem reading (w : List Cmd) (x y : Nat) (i : Bool) (k : Fin 2) :
    (instrument c).read (i,k) (run (instrument c) w (embed (pair x y))) =
      some (port k (run (lab none) (project c i w) (if i then y else x))) := by
  rw [projection]
  cases i <;> rfl

private theorem own (i : Bool) (w : List Bool) :
    project c i (w.map (Prod.mk i)) = w := by
  induction w with
  | nil => rfl
  | cons b w ih => simp [project,ih]

private theorem other (i : Bool) (w : List Bool) :
    project false (!i) (w.map (Prod.mk i)) = [] := by
  induction w with
  | nil => rfl
  | cons b w ih => simp [project,ih]

/-- In either device the two small readouts per place detect all
differences after suitable continuations. No exact register display
is assumed. -/
theorem distinguish (x y x' y' : Nat) :
    Equivalent (instrument c) (embed (pair x y)) (embed (pair x' y')) ↔
      x = x' ∧ y = y' := by
  constructor
  · intro e
    have point (i : Bool) : (if i then y else x) = (if i then y' else x') := by
      rw [← NecessityTwin.openIff,equivalent_iff_all_words]
      intro k w
      have h := (equivalent_iff_all_words _ _ _).mp e (i,k) (w.map (Prod.mk i))
      rw [reading,reading,own] at h
      exact Option.some.inj h
    exact ⟨point false,point true⟩
  rintro ⟨rfl,rfl⟩
  exact equivalent_refl _ _

/-- Arbitrary separate endpoints are reachable by two addressed
words, even when starting at different values. -/
theorem independent (x y p q : Nat) : ∃ w,
    run (instrument false) w (embed (pair x y)) = embed (pair p q) := by
  obtain ⟨f,h⟩ := NecessityTwin.control none x
  obtain ⟨g,k⟩ := NecessityTwin.control none y
  refine ⟨(f p).map (Prod.mk false) ++ (g q).map (Prod.mk true),?_⟩
  have a : project false true ((f p).map (Prod.mk false)) = [] := other false _
  have b : project false false ((g q).map (Prod.mk true)) = [] := other true _
  rw [append,projection,own,a,h,projection,own,b]
  exact congrArg (fun v => embed (pair p v)) (k q)

/-- Even replacing an address by a more general sender cannot
split a synchronized pair. -/
theorem locked (n : Nat) (w : List Slots) :
    ∃ z, run (full true) w (embed (filled n)) = embed (filled z) := by
  induction w generalizing n with
  | nil => exact ⟨n,rfl⟩
  | cons a w ih =>
    rcases a with ⟨_|x,_|y⟩
    · exact ih n
    · exact ih (step none (phase y) n)
    · exact ih (step none (phase x) n)
    exact ih (n+1)

/-- The independent device reaches the full product. The broadcast
device reaches exactly its diagonal, with every diagonal value realized. -/
theorem endpoints (n x y : Nat) :
    (∃ w, run (instrument c) w (embed (filled n)) = embed (pair x y)) ↔
      c = false ∨ x = y := by
  cases c
  · exact ⟨fun _ => .inl rfl,fun _ => independent n n x y⟩
  have sync (w : List Cmd) : project true false w = project true true w := by
    induction w with
    | nil => rfl
    | cons a w ih => exact congrArg (a.2 :: ·) ih
  unfold filled
  change (∃ w, run (instrument true) w (embed (pair n n)) = embed (pair x y)) ↔ _
  constructor
  · rintro ⟨w,h⟩
    rw [projection,sync] at h
    have e := Option.some.inj (congrArg Prod.snd h)
    exact .inr ((Option.some.inj (congrArg Prod.fst e)).symm.trans
      (Option.some.inj (congrArg Prod.snd e)))
  rintro (bad|rfl)
  · contradiction
  obtain ⟨f,h⟩ := NecessityTwin.control none n
  exact ⟨(f x).map (Prod.mk true),by rw [projection,sync,own,h]⟩

/-- Fix either address and either intervention. All addressed
readings agree, but the other register changes parity only on the
broadcast device. This also works at the reflecting boundary. -/
theorem probe (n : Nat) (a : Cmd) :
    (∀ k, (instrument false).read (a.1,k)
        (run (instrument false) [a] (embed (filled n))) =
      (instrument true).read (a.1,k) (run (instrument true) [a] (embed (filled n)))) ∧
    (instrument false).read (!a.1,0) (run (instrument false) [a] (embed (filled n))) ≠
      (instrument true).read (!a.1,0) (run (instrument true) [a] (embed (filled n))) := by
  rcases a with ⟨i,b⟩
  constructor
  · intro k
    cases i <;> cases b <;> rfl
  intro e
  apply NecessityTwin.active none b n
  cases i <;> cases b <;> exact Option.some.inj e.symm

/-- The observer at either address must see exactly the history
produced by sending only that address's commands to an isolated copy. -/
def Autonomous (n : Nat) :=
  ∀ w i k, (instrument c).read (i,k) (run (instrument c) w (embed (filled n))) =
    some (port k (run (lab none) (project false i w) n))

theorem autonomy (n : Nat) : Autonomous c n ↔ c = false := by
  have isolated : Autonomous false n := by
    intro w i k
    change (instrument false).read (i,k)
      (run (instrument false) w (embed (pair n n))) = _
    rw [reading,ite_self]
  cases c
  · exact ⟨fun _ => rfl,fun _ => isolated⟩
  constructor
  · intro h
    exact False.elim ((probe n (true,false)).2
      ((isolated [(true,false)] false 0).trans (h [(true,false)] false 0).symm))
  intro e
  contradiction

/-- One certified birth, one common diagonal and a different answer
to the all-continuations autonomy test at the actual newborn. -/
theorem separation (n : Nat) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial n) (2 : Nat) ∧
    (∀ b, Joint (lift (act b)) ∧
      (lift (act b)).act (embed (initial n)) (embed (initial n)) = embed (filled n)) ∧
    (∀ z, (lift (act false)).act z z = (lift (act true)).act z z) ∧
    Autonomous false n ∧ ¬ Autonomous true n :=
  ⟨birth n,fun b => ⟨(productionStep b n).1,(productionStep b n).2.2.2.1⟩,sameDiagonal,
    (autonomy false n).mpr rfl,fun h => Bool.false_ne_true ((autonomy true n).mp h).symm⟩

end UHM.ReceiverBirth

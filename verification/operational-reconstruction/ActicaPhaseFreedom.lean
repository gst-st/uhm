import ActicaFreeLaw
import ActicaBornChannel
set_option autoImplicit false

/-! Transport of a pair of pulses without a coherent splitter. The
local action is reversible. The distinguishing tests below quantify
over *all* ambient continuations, including the vertical activations.
The only sensor in the Autogeny system is refusal of an action. -/
namespace UHM.PhaseFreedom

open OperationalNetwork.SevenReadout (G sq)
open BornChannel (unit turn plus minus)
open MathFoundations.Autogeny.ActionObservation
open FreeLaw (Joint embed lift)

inductive Mode where
  | axial | unmarked | marked
  deriving DecidableEq

inductive Key where
  | idle | swap | reverse | clock | mirror
  deriving DecidableEq

abbrev Signal := G × G
abbrev Cell := Key × Signal
abbrev Address := Nat × Option Cell

def origin : G := ⟨0,0⟩
def opposite (z : G) : G := ⟨-z.re,-z.im⟩
def reflect (z : G) : G := ⟨z.re,-z.im⟩
def both (f : G → G) (p : Signal) : Signal := (f p.1,f p.2)

def drive (m : Mode) (k : Key) (p : Signal) : Signal :=
  match k with
  | .idle => p
  | .swap => p.swap
  | .reverse => both opposite p
  | .clock => if m = .axial then p else both turn p
  | .mirror => if m = .unmarked then p else both reflect p

def step (m : Mode) (a x : Cell) : Cell := (x.1,drive m a.1 x.2)
def key (k : Key) : Cell := (k,origin,origin)
def place (p : Signal) : Cell := (.idle,p)

variable (m : Mode)
def localLab := ActicaRealization.localSystem (step m)
def lab := ActicaCountermodels.full (ActicaRealization.table (step m))

theorem source : Joint (lift (step m)) ∧
    (∀ a, (lift (step m)).IsA ((lift (step m)).ρ (embed a))) ∧
    ∀ a x, (lab m).step (embed a) (embed x) = embed (step m a x) :=
  ⟨FreeLaw.liftJoint _,(ActicaRealization.realized _).2.2.1,fun _ _ => rfl⟩

theorem additive (k : Key) (x y : Signal) :
    drive m k (plus x.1 y.1,plus x.2 y.2) =
      (plus (drive m k x).1 (drive m k y).1,plus (drive m k x).2 (drive m k y).2) := by
  cases k <;> cases m <;>
    simp [drive,both,opposite,turn,reflect,plus,Int.neg_add]

theorem reversible (a x : Cell) :
    step m a (step m a (step m a (step m a x))) = x := by
  rcases a with ⟨k,_⟩
  cases k <;> cases m <;> simp [step,drive,both,opposite,turn,reflect]

/-- Any function of each squared magnitude is allowed. In particular
both squares and fourth powers give conserved totals. -/
def total (f : Int → Int) (p : Signal) := f (sq p.1) + f (sq p.2)

theorem conserved (f : Int → Int) (k : Key) (p : Signal) :
    total f (drive m k p) = total f p := by
  cases k <;> cases m <;>
    simp [total,drive,both,opposite,turn,reflect,sq,Int.neg_mul_neg,Int.add_comm]

def single (p : Signal) := (p.1 = origin ∧ p.2 ≠ origin) ∨ (p.1 ≠ origin ∧ p.2 = origin)

private theorem singleBoth (f : G → G) (hf : ∀ z, f z = origin ↔ z = origin)
    (p : Signal) (h : single p) : single (both f p) := by
  simpa only [single,both,ne_eq,hf] using h

private theorem singleStep (k : Key) (p : Signal) (h : single p) : single (drive m k p) := by
  cases k with
  | idle => exact h
  | swap => exact h.elim (fun u => .inr u.symm) (fun u => .inl u.symm)
  | reverse => exact singleBoth opposite (by rintro ⟨x,y⟩; simp [opposite,origin]) _ h
  | clock =>
    have u := singleBoth turn (by rintro ⟨x,y⟩; simp [turn,origin,and_comm]) _ h
    cases m
    · exact h
    · exact u
    · exact u
  | mirror =>
    have u := singleBoth reflect (by rintro ⟨x,y⟩; simp [reflect,origin]) _ h
    cases m
    · exact u
    · exact h
    · exact u

theorem transport (f : Int → Int) (x : Cell) (w : List Cell) :
    let y := run (localLab m) w x
    total f y.2 = total f x.2 ∧ (single x.2 → single y.2) := by
  induction w generalizing x with
  | nil => exact ⟨rfl,id⟩
  | cons a w ih =>
    have u := ih (step m a x)
    exact ⟨u.1.trans (conserved m f a.1 x.2),fun h => u.2 (singleStep m a.1 x.2 h)⟩

def solitary := place (unit,origin)
def split := place (plus unit origin,minus unit origin)

/-- A single-pulse input cannot even simulate the two occupied outputs
of a signed splitter up to observational equivalence. The swap test
distinguishes the target from every reachable state. -/
theorem noFanout (w : List Address) :
    ¬ Equivalent (lab m) (run (lab m) w (embed solitary)) (embed split) := by
  unfold lab embed
  rw [ActicaRealization.fullRun,ActicaRealization.closure]
  intro h
  have e := h _ (.seed (key .swap))
  let x := run (localLab m) (w.filterMap Prod.snd) solitary
  have a : decide (step m (key .swap) x = x) = true := e.trans (decide_eq_true rfl)
  have b : x.2.2 = x.2.1 := congrArg (fun u : Cell => u.2.1) (of_decide_eq_true a)
  have u : single x.2 := (transport m id solitary _).2 (by unfold single; decide)
  exact u.elim (fun l => l.2 (b.trans l.1)) (fun l => l.1 (b.symm.trans l.2))

def turned := place (turn unit,origin)

theorem quarter (clock : m ≠ .axial) (x : Cell) :
    step m (key .clock) x = (x.1,both turn x.2) ∧
    step m (key .clock) (step m (key .clock) x) = step m (key .reverse) x := by
  simp [step,key,drive,clock,both,turn,opposite]

private theorem commute (h : m ≠ .marked) (a b x : Cell) :
    step m a (step m b x) = step m b (step m a x) := by
  rcases a with ⟨i,_⟩
  rcases b with ⟨j,_⟩
  cases m with
  | marked => exact False.elim (h rfl)
  | axial | unmarked => cases i <;> cases j <;>
      simp [step,drive,both,opposite,turn,reflect]

private theorem commutes (w : List Cell) (a x : Cell)
    (h : ∀ b y, step m b (step m a y) = step m a (step m b y)) :
    run (localLab m) w (step m a x) = step m a (run (localLab m) w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons b w ih =>
    change run (localLab m) w (step m b (step m a x)) =
      step m a (run (localLab m) w (step m b x))
    rw [h,ih]

/-- An elementary abelian family cannot implement a square root of
sign reversal, even by cascading arbitrarily many of its operations. -/
theorem involutions (w : List Cell) (x : Cell) :
    run (localLab .axial) w (run (localLab .axial) w x) = x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    change run (localLab .axial) w (step .axial a
      (run (localLab .axial) w (step .axial a x))) = x
    rw [commutes .axial w a _ (fun b => commute .axial (by decide) b a),ih]
    rcases a with ⟨i,_⟩
    cases i <;> simp [step,drive,both,opposite,reflect]

private theorem stable (y a b : Cell) (h : step m b (step m a y) = step m a (step m b y)) :
    (localLab m).read b y = (localLab m).read b (step m a y) := by
  apply Bool.eq_iff_iff.mpr
  change decide (step m b y = y) = true ↔ decide (step m b (step m a y) = step m a y) = true
  rw [decide_eq_true_iff,decide_eq_true_iff,h]
  constructor
  · exact congrArg _
  · intro e
    exact (reversible m a _).symm.trans
      ((congrArg (fun p => step m a (step m a (step m a p))) e).trans (reversible m a _))

private theorem silent (x a : Cell)
    (h : ∀ b y, step m b (step m a y) = step m a (step m b y)) :
    Equivalent (localLab m) x (step m a x) := by
  apply (equivalent_iff_all_words _ _ _).mpr
  intro b w
  rw [commutes m w a x h]
  exact stable _ _ _ _ (h b _)

/-- The quarter-turned pulse is distinguishable by the existing
mirror probe from every state reachable in the axial model. -/
theorem noQuarter (w : List Address) :
    ¬ Equivalent (lab .axial) (run (lab .axial) w (embed solitary)) (embed turned) := by
  unfold lab embed
  rw [ActicaRealization.fullRun,ActicaRealization.closure]
  have quiet (v : List Cell) (x : Cell) :
      Equivalent (localLab .axial) x (run (localLab .axial) v x) := by
    induction v generalizing x with
    | nil => exact equivalent_refl _ _
    | cons a v ih => exact equivalent_trans _ (silent .axial x a
        (fun b => commute .axial (by decide) b a)) (ih _)
  intro e
  have bad := equivalent_trans _ (quiet (w.filterMap Prod.snd) solitary) e
  have q := bad _ (.seed (key .mirror))
  exact (by decide : (localLab .axial).read (key .mirror) solitary ≠
      (localLab .axial).read (key .mirror) turned) q

/-- Even all global continuations cannot reveal this transformation
to refusal observations when the turn commutes with every local probe. -/
theorem blind (x : Cell) :
    Equivalent (lab .unmarked) (embed x) (embed (step .unmarked (key .clock) x)) := by
  unfold lab embed
  rw [ActicaRealization.closure]
  exact silent .unmarked _ _ (fun b => commute .unmarked (by decide) b _)

private def alike (x : Cell) :=
  (x.2.1.im = 0 ∧ x.2.2.im = 0) ↔ (x.2.1.re = 0 ∧ x.2.2.re = 0)

private theorem mirrorTest (x : Cell) :
    (localLab .marked).read (key .mirror) x =
    (localLab .marked).read (key .mirror) (step .marked (key .clock) x) ↔ alike x := by
  have neg (v : Int) : -v = v ↔ v = 0 := by constructor <;> intro h <;> omega
  rcases x with ⟨k,⟨a,b⟩,⟨c,d⟩⟩
  rw [Bool.eq_iff_iff]
  simp [alike,localLab,ActicaRealization.localSystem,step,key,drive,both,reflect,turn,neg]

private theorem invariant (x a : Cell) (h : alike x) : alike (step .marked a x) := by
  rcases a with ⟨i,_⟩
  cases i <;> simp [alike,step,drive,both,reflect,turn,opposite] at h ⊢
  · exact h
  · simpa only [and_comm] using h
  · exact h
  · exact h.symm
  · exact h

private theorem central (x : Cell) :
    Equivalent (localLab .marked) x (step .marked (key .reverse) x) := by
  apply silent
  rintro ⟨i,_⟩ y
  cases i <;> simp [step,key,drive,both,opposite,turn,reflect]

/-- Exact phase classification in the marked instrument. A quarter
turn is visible precisely if exactly one coordinate axis contains
both pulses. Arbitrary further actions cannot improve that test. -/
theorem criterion (x : Cell) :
    Equivalent (lab .marked) (embed x) (embed (step .marked (key .clock) x)) ↔
    ((x.2.1.im = 0 ∧ x.2.2.im = 0) ↔ (x.2.1.re = 0 ∧ x.2.2.re = 0)) := by
  unfold lab embed
  rw [ActicaRealization.closure]
  constructor
  · intro h
    exact (mirrorTest x).mp (h _ (.seed (key .mirror)))
  · change alike x → Equivalent (localLab .marked) x (step .marked (key .clock) x)
    intro h f hf
    induction hf generalizing x with
    | seed a =>
      rcases a with ⟨i,d⟩
      by_cases e : i = .mirror
      · subst i; exact (mirrorTest _).mpr h
      apply stable
      cases i <;> simp_all [step,key,drive,both,turn,opposite]
    | pullback a f hf ih =>
      let y := step .marked a x
      change f y = f (step .marked a (step .marked (key .clock) x))
      refine (ih y (invariant _ _ h)).trans ?_
      rcases a with ⟨i,d⟩
      by_cases e : i = .mirror
      · subst i
        refine (central _ f hf).trans ?_
        simp [y,step,key,drive,both,turn,reflect,opposite]
      cases i <;> simp_all [y,step,key,drive,both,turn,opposite]

/-- Adding a noncommuting reflection changes no squared magnitudes
but exposes the same phase to a single refusal reading. -/
theorem visible :
    (lab .marked).step (embed (key .clock)) (embed solitary) = embed turned ∧
    ¬ Equivalent (lab .marked) (embed solitary) (embed turned) := by
  refine ⟨rfl,fun h => ?_⟩
  have q := h _ (.seed (embed (key .mirror)))
  exact (by decide : (lab .marked).read (embed (key .mirror)) (embed solitary) ≠
      (lab .marked).read (embed (key .mirror)) (embed turned)) q

/-- Even testing the *entire* two-port mixing balance for each meter,
as well as turn invariance of the aggregate, does not ensure that a
specified component retains its reading. The two sensitivities exchange. -/
theorem complementary :
    let f := BornChannel.diagonal 1 2
    let g := BornChannel.diagonal 2 1
    (∀ u v, BornChannel.Buffered (2*(f u + f v)) (f (plus u v) + f (minus u v)) ∧
      BornChannel.Buffered (2*(g u + g v)) (g (plus u v) + g (minus u v))) ∧
    (∀ z, f (turn z) = g z ∧ g (turn z) = f z ∧
      f (turn z) + g (turn z) = f z + g z) ∧
    f (turn unit) ≠ f unit := by
  refine ⟨fun u v => ⟨BornChannel.twoPort _ _ u v,BornChannel.twoPort _ _ u v⟩,
    fun z => ?_,by decide⟩
  simp only [BornChannel.diagonal,turn,Int.neg_mul_neg]
  exact ⟨Int.add_comm _ _,Int.add_comm _ _,by omega⟩

end UHM.PhaseFreedom

import MathFoundations.Origin.Apartness
import MathFoundations.Autogeny.ActionObservation
import MathFoundations.Metatheory.DualActica13Axioms2Cat
import TwoExperiments
import Lean

/-!
Check with check_action_access.py against the built math-foundations kernel.
The two shift countermodels concern the declared evaluation action. They
do not restrict arbitrary external operations added to a laboratory.
-/
set_option autoImplicit false
namespace UHM.ActicaLimits

open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Origin

/-- Even a local return up to object equivalence forces the acting shift
to be idle, in each of the two published models of thirteen conditions. -/
theorem shiftLimits :
    (SatAll13Act ActShift2Cat_Z2 ∧
      ∀ d x : Nat, ObjEquiv ActShift2Cat_Z2.C
        (ActShift2Cat_Z2.act d (ActShift2Cat_Z2.act d x)) x → d = 0) ∧
    (SatAll13 Shift2Cat_Z2 ∧
      ∀ d x : Nat, ObjEquiv Shift2Cat_Z2.C
        (Shift2Cat_Z2.act d (Shift2Cat_Z2.act d x)) x → d = 0) := by
  constructor
  · refine ⟨actShift2Cat_Z2_satisfies_all_13, ?_⟩
    intro d x h
    have eq := (natOp2CatZ2_objEquiv_iff (x + d + d) x).mp h
    omega
  · refine ⟨shift2Cat_Z2_satisfies_all_13, ?_⟩
    intro d x h
    have eq := (nat2CatZ2_objEquiv_iff (x + d + d) x).mp h
    omega

universe u v w
variable {S : Type u} {A : Type v} {O : Type w}

/-- If the generating step is represented everywhere by an involution on
the observed labels, any such observation sees at most the two parity classes.
This need not hold for partial action domains or external resets. -/
theorem parityBound (q : Nat → S) (step : S → S)
    (models : ∀ x : Nat, q (ActShift2Cat_Z2.act 1 x) = step (q x))
    (undo : ∀ x, step (step (q x)) = q x) (n : Nat) :
    q n = q (n % 2) := by
  have eq (x : Nat) : q (x + 1) = step (q x) := models x
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 | 1 => rfl
    | n + 2 =>
      change q (n + 1 + 1) = q ((n + 2) % 2)
      rw [eq (n+1), eq n, undo, show (n + 2) % 2 = n % 2 by omega]
      exact ih n (by omega)

theorem parityAttained :
    (∀ x : Nat, ActShift2Cat_Z2.act 1 x % 2 = 1 - x % 2) ∧
    (∀ x : Nat, 1 - (1 - x % 2) = x % 2) ∧ (0 : Nat) % 2 ≠ 1 % 2 := by
  refine ⟨?_, ?_, by decide⟩
  · intro x
    change (x + 1) % 2 = _
    omega
  · intro x
    omega

/-- Constructive apartness uses one positive finite witness. Its negation
is exactly observational equivalence for Boolean answers. -/
@[instance_reducible] def witnessed (m : System S A O Bool) : ApartnessSpace S where
  apart x y := ∃ o word, m.read o (run m word x) ≠ m.read o (run m word y)
  irrefl _ h := by
    obtain ⟨_, _, e⟩ := h
    exact e rfl
  symm h := by
    obtain ⟨o, w, e⟩ := h
    exact ⟨o, w, Ne.symm e⟩
  cotrans z h := by
    obtain ⟨o, w, e⟩ := h
    rename_i x y
    by_cases g : m.read o (run m w x) = m.read o (run m w z)
    · exact Or.inr ⟨o, w, fun h => e (g.trans h)⟩
    · exact Or.inl ⟨o, w, g⟩

theorem observationalSetoid (m : System S A O Bool) (x y : S) :
    @indistinguishable S (witnessed m) x y ↔ Equivalent m x y := by
  rw [equivalent_iff_all_words]
  constructor
  · intro h o word
    by_cases e : m.read o (run m word x) = m.read o (run m word y)
    · exact e
    · exact False.elim (h ⟨o, word, e⟩)
  · rintro h ⟨o, word, e⟩
    exact e (h o word)

/-- The domain is explicit. No answer at an omitted port is inspected. -/
def Preserves (D : S → Prop) (T : S → S) (p : S → Bool) : Prop :=
  ∀ x y, D x → D y → p x = p y → p (T x) = p (T y)

def Stable (D : S → Prop) (T : S → S) (p : S → Bool) : Prop :=
  ∀ x y, D x → D y → (p x = p y ↔ p (T x) = p (T y))

def Uniform (D : S → Prop) (T : S → S) (p : S → Bool) : Prop :=
  ∀ x y, D x → D y → (p x ^^ p (T x)) = (p y ^^ p (T y))

theorem stable_iff_uniform (D : S → Prop) (T : S → S) (p : S → Bool) :
    Stable D T p ↔ Uniform D T p := by
  have bit : ∀ a b c d : Bool,
      (a = b ↔ c = d) ↔ (a ^^ c) = (b ^^ d) := by decide
  exact ⟨fun h x y dx dy => (bit _ _ _ _).mp (h x y dx dy),
         fun h x y dx dy => (bit _ _ _ _).mpr (h x y dx dy)⟩

theorem partialUniform (D : S → Prop) (T : S → S) (p : S → Bool)
    (closed : ∀ x, D x → D (T x))
    (undo : ∀ x, D x → p (T (T x)) = p x) :
    Preserves D T p ↔ Uniform D T p := by
  rw [← stable_iff_uniform]
  refine ⟨?_, fun h x y dx dy => (h x y dx dy).mp⟩
  intro h x y dx dy
  refine ⟨h x y dx dy, ?_⟩
  intro e
  rw [← undo x dx, ← undo y dy]
  exact h _ _ (closed x dx) (closed y dy) e

/-- Each question is independently predictive. A decoder using the joint
answer to *all* questions would give a strictly weaker condition. -/
def Predictable (m : System S A O Bool) :=
  ∀ o a, Preserves (fun _ => True) (m.step a) (m.read o)

/-- The same undo word works at every state. It need only restore the
observations of the initial state in every declared continuation. -/
def UndoWords (m : System S A O Bool) :=
  ∀ a, ∃ w, ∀ x, Equivalent m (run m w (m.step a x)) x

private theorem preservesWord (m : System S A O Bool) (h : Predictable m)
    (o : O) (w : List A) (x y : S) (e : m.read o x = m.read o y) :
    m.read o (run m w x) = m.read o (run m w y) := by
  induction w generalizing x y with
  | nil => exact e
  | cons a w ih => exact ih _ _ (h o a x y trivial trivial e)

theorem seedSuffices (m : System S A O Bool) (h : Predictable m) (x y : S) :
    Equivalent m x y ↔ ∀ o, m.read o x = m.read o y := by
  rw [equivalent_iff_all_words]
  exact ⟨fun eq o => eq o [], fun eq o w => preservesWord m h o w x y (eq o)⟩

private theorem stableWord (m : System S A O Bool) (undo : UndoWords m)
    (h : Predictable m) (o : O) (w : List A) :
    Stable (fun _ => True) (run m w) (m.read o) := by
  induction w with
  | nil => exact fun _ _ _ _ => Iff.rfl
  | cons a w ih =>
    intro x y _ _
    refine Iff.trans ?_ (ih (m.step a x) (m.step a y) trivial trivial)
    refine ⟨h o a x y trivial trivial, ?_⟩
    intro e
    obtain ⟨back, restores⟩ := undo a
    have u (z : S) := restores z _ (Closure.seed o)
    exact (u x).symm.trans ((preservesWord m h o back _ _ e).trans (u y))

/-- Exactly when each seed question survives each action as an answer
partition, every contextual question has source-independent change
under every action word. This applies to total Autogeny systems only. -/
theorem predictable_iff_contextual (m : System S A O Bool) (undo : UndoWords m) :
    Predictable m ↔ ∀ f, Closure m f → ∀ w, Uniform (fun _ => True) (run m w) f := by
  constructor
  · intro h f hf w
    obtain ⟨o, u, rfl⟩ := closure_has_word m hf
    rw [← stable_iff_uniform]
    intro x y _ _
    have eq (s t : S) := stableWord m undo h o u s t trivial trivial
    exact (eq x y).symm.trans ((stableWord m undo h o w x y trivial trivial).trans
      (eq (run m w x) (run m w y)))
  · intro h o a x y dx dy
    exact ((stable_iff_uniform _ _ _).mpr (h _ (.seed o) [a]) x y dx dy).mp

/-- The two-coordinate readout is complete, and the action undoes itself.
Nonetheless its fixed point prevents *any* independently stable binary
questions from distinguishing the two points of its nontrivial orbit. -/
def shear : System (Bool × Bool) Unit Bool Bool where
  step _ s := (s.1 ^^ s.2, s.2)
  read o s := if o then s.1 else s.2

theorem shearComplete : UndoWords shear ∧
    (∀ x y, Equivalent shear x y ↔ x = y) ∧
    ¬ Predictable shear := by
  refine ⟨?_, ?_, ?_⟩
  · intro a
    refine ⟨[a], fun x => ?_⟩
    have inv : ∀ b z, run shear [b] (shear.step b z) = z := by
      rintro _ ⟨i,j⟩
      cases i <;> cases j <;> rfl
    rw [inv]
    exact equivalent_refl shear x
  · intro x y
    exact ⟨fun h => Prod.ext (h _ (.seed true)) (h _ (.seed false)),
      fun e => e ▸ equivalent_refl shear x⟩
  · intro h
    exact absurd (h true () (false,false) (false,true) trivial trivial rfl) (by decide)

theorem shearObstruction (p : Bool × Bool → Bool)
    (h : Preserves (fun _ => True) (shear.step ()) p) :
    p (false,true) = p (true,true) := by
  have inv : ∀ x, shear.step () (shear.step () x) = x := by
    rintro ⟨i,j⟩
    cases i <;> cases j <;> rfl
  have u := (partialUniform _ _ _ (fun _ _ => trivial)
    (fun x _ => congrArg p (inv x))).mp h
  have e : (p (false,false) ^^ p (false,false)) = (p (false,true) ^^ p (true,true)) :=
    u (false,false) (false,true) trivial trivial
  exact (show ∀ a b c : Bool, (a ^^ a) = (b ^^ c) → b = c by decide) _ _ _ e

section Experiments
open OperationalNetwork.ChangeSpectrum
variable {n : Nat} {m : System S A O Bool} {p : S → BitVec n}
    {B D : Support n} {a b : BitVec n} {f g : A}

/-- Each bit must be a genuine question in the action-observation closure.
The number of raw states and the multiplicities of the records are arbitrary. -/
structure Panel (m : System S A O Bool) (p : S → BitVec n) (B : Support n) : Prop where
  question : ∀ i : Fin n, Closure m (fun s => (p s).getLsbD i)
  image : ∀ x, B x = true ↔ ∃ s, p s = x

theorem panelDescends (h : Panel m p B) {s t : S} (e : Equivalent m s t) : p s = p t := by
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  exact e _ (h.question ⟨i,hi⟩)

/-- Only runs starting outside the named exclusion are admitted. -/
structure Trial (m : System S A O Bool) (p : S → BitVec n) (a : BitVec n) (f : A) : Prop where
  omitted : ∃ s, p s = a
  stays : ∀ s, p s ≠ a → p (m.step f s) ≠ a
  changes : ∃ s, p s ≠ a ∧ p s ≠ p (m.step f s)
  test : ∀ i : Fin n, Stable (fun s => p s ≠ a) (m.step f) (fun s => (p s).getLsbD i)

def records (m : System S A O Bool) (p : S → BitVec n) (a : BitVec n) (f : A) :
    Experiment n := fun x y => ∃ s, p s ≠ a ∧ p s = x ∧ p (m.step f s) = y

theorem observed (h : Panel m p B) (t : Trial m p a f) : Row B a (records m p a f) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rintro _ _ ⟨s,d,rfl,rfl⟩
    exact ⟨(h.image _).mpr ⟨_, rfl⟩, d, (h.image _).mpr ⟨_, rfl⟩, t.stays _ d⟩
  · intro x hx
    obtain ⟨s, rfl⟩ := (h.image _).mp hx
    exact fun d => ⟨_,s,d,rfl,rfl⟩
  · obtain ⟨s,d,e⟩ := t.changes
    exact ⟨_,_,⟨s,d,rfl,rfl⟩,e⟩
  · rintro _ _ _ _ ⟨s,ds,rfl,rfl⟩ ⟨u,du,rfl,rfl⟩ i
    exact t.test i s u ds du

/-- This is a return in the full operational quotient only under a
separating panel. Raw states need not recur. -/
theorem returnsUpToObservation (h : Panel m p B) (t : Trial m p a f)
    (sep : ∀ s u, p s = p u → Equivalent m s u)
    (s : S) (d : p s ≠ a) : Equivalent m (m.step f (m.step f s)) s := by
  apply sep
  exact (returns (observed h t) (x := p s) (y := p (m.step f s))
    ⟨s,d,rfl,rfl⟩).2 _ ⟨_,t.stays s d,rfl,rfl⟩

/-- Two calibration trials determine predictions for every trial that
satisfies the same local test, including previously unmeasured actions. -/
theorem forecast (h : Panel m p B) (law : Complete B D) (seven : size B = 7)
    (ta : Trial m p a f) (tb : Trial m p b g) (ne : a ≠ b) :
    ∃ r, Chart B D r ∧ ∀ c k, Trial m p c k → ∀ s, p s ≠ c →
        p (m.step k s) = p s ^^^ (c ^^^ r) := by
  have ha := (h.image _).mpr ta.omitted
  have hb := (h.image _).mpr tb.omitted
  obtain ⟨r,hr,_⟩ := twoExperiments law seven ha hb ne (observed h ta) (observed h tb)
  refine ⟨r,hr,fun c k tc s ds => ?_⟩
  have hc := (h.image _).mpr tc.omitted
  have pred : Predicts (records m p c k) (c ^^^ r) := by
    by_cases ca : c = a
    · obtain ⟨u,hu,pr,_⟩ := twoExperiments law seven hc hb (fun e => ne (ca.symm.trans e))
        (observed h tc) (observed h tb)
      rw [← chartUnique law ha hu hr]; exact pr
    obtain ⟨u,hu,pr,_⟩ := twoExperiments law seven hc ha ca (observed h tc) (observed h ta)
    rw [← chartUnique law ha hu hr]; exact pr
  exact pred ⟨s,ds,rfl,rfl⟩

end Experiments

open Lean Elab Command in
run_cmd
  for decl in [``shiftLimits, ``parityBound, ``parityAttained, ``witnessed,
      ``observationalSetoid, ``stable_iff_uniform, ``partialUniform,
      ``preservesWord, ``seedSuffices, ``stableWord, ``predictable_iff_contextual,
      ``shearComplete, ``shearObstruction, ``panelDescends, ``observed,
      ``returnsUpToObservation, ``forecast] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms shiftLimits
#print axioms parityBound
#print axioms observationalSetoid
#print axioms partialUniform
#print axioms predictable_iff_contextual
#print axioms shearObstruction
#print axioms returnsUpToObservation
#print axioms forecast

end UHM.ActicaLimits

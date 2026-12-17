import EndogenousActions
set_option autoImplicit false

/-!
Construct observable binary cuts without a prior coordinate system.
A partial colouring is propagated through a finite list of commands.
The inner Option in the input is the completed space. The output
Option indicates whether a colour has already been assigned.
-/
namespace UHM.ObservableCuts
open OperationalNetwork.Refusal
open CompletedCycles
open EndogenousActions (Census)

variable {X : Type} [DecidableEq X] {C : X → Exchange X}
  {f : Option X → Option Bool} {d x : Option X} {b : Bool}

private def tint (v : Option Bool) (b : Bool) := v.map (· ^^ b)

/-- A coloured translation carries all assigned colours, and also
preserves the uncoloured region. -/
structure Partial (C : X → Exchange X) (f : Option X → Option Bool) : Prop where
  origin : f none = some false
  transport : ∀ {g : Option X → Option X}, Translation C g → ∀ {b}, f (g none) = some b →
    ∀ x, f (g x) = tint (f x) b

def seed (d x : Option X) : Option Bool :=
  if x = none then some false else if x = d then some true else none

theorem seedValid (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (ne : d ≠ none) : Partial C (seed d) := by
  refine ⟨by simp [seed],?_⟩
  intro g hg b col x
  by_cases zero : g none = none
  · have e := hg.rigid cover (g := id) (fun _ _ => rfl) zero
    rw [zero] at col
    simp [seed] at col
    rw [e,col]
    change seed d x = tint (seed d x) false
    cases seed d x <;> simp [tint]
  by_cases eq : g none = d
  · rw [eq] at col
    simp [seed,ne] at col
    rw [col]
    have gd : g d = none := by rw [← eq,hg.involutive pairs cover]
    by_cases a : x = none
    · rw [a,eq]
      simp [seed,ne,tint]
    by_cases c : x = d
    · rw [c,gd]
      simp [seed,ne,tint]
    have n : g x ≠ none := fun e => c (by rw [← hg.involutive pairs cover x,e,eq])
    have m : g x ≠ d := fun e => a (by rw [← hg.involutive pairs cover x,e,gd])
    simp [seed,n,m,a,c,tint]
  simp [seed,zero,eq] at col

private def first : Option Bool → Option Bool → Option Bool
  | some v, _ => some v
  | none, y => y

private def copy (C : X → Exchange X) (i : X) (f : Option X → Option Bool)
    (x : Option X) := first (f x) (f (complete (C i) x))

/-- Old translations remain valid on both copies. -/
private theorem copied {i : X} {g : Option X → Option X} (h : Partial C f)
    (hg : Translation C g) (hit : f (g none) = some b) (x : Option X) :
    copy C i f (g x) = tint (copy C i f x) b := by
  unfold copy
  rw [← hg i x,h.transport hg hit,h.transport hg hit]
  cases f x <;> rfl

/-- An uncoloured translate of the domain is disjoint from the domain.
Consequently the order of the two copies makes no difference. -/
private theorem stable (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (h : Partial C f) {i : X}
    (fresh : f (complete (C i) none) = none) (x : Option X) :
    copy C i f (complete (C i) x) = copy C i f x := by
  unfold copy
  rw [undo]
  cases e : f x with
  | none => cases f (complete (C i) x) <;> rfl
  | some v =>
    obtain ⟨g,hg,rfl⟩ := reach pairs cover x
    rw [← hg i none,h.transport hg e,fresh]
    rfl

private theorem copyValid (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (h : Partial C f) {i : X}
    (fresh : f (complete (C i) none) = none) : Partial C (copy C i f) := by
  refine ⟨by rw [copy,h.origin]; rfl,?_⟩
  intro g hg b col x
  unfold copy at col
  cases e : f (g none) with
  | some v =>
    rw [e] at col
    exact copied h hg (e.trans col) x
  | none =>
    rw [e] at col
    have kg : Translation C (complete (C i) ∘ g) :=
      Translation.comp (commute pairs i) hg
    have same := stable pairs cover h fresh (g x)
    exact same.symm.trans (copied h kg col x)

def adjoin (C : X → Exchange X) (i : X) (f : Option X → Option Bool) :=
  match f (complete (C i) none) with
  | some _ => f
  | none => copy C i f

theorem kept (C : X → Exchange X) (i : X) (e : f x = some b) :
    adjoin C i f x = some b := by
  unfold adjoin
  cases f (complete (C i) none) with
  | some _ => exact e
  | none => change copy C i f x = some b; rw [copy,e]; rfl

theorem extendsDomain (h : Partial C f) (i : X) :
    ∃ b, adjoin C i f (complete (C i) none) = some b := by
  cases e : f (complete (C i) none) with
  | some v => exact ⟨v,kept C i e⟩
  | none =>
    refine ⟨false,?_⟩
    simp only [adjoin,e,copy,undo,h.origin,first]

theorem adjoinValid (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (h : Partial C f) (i : X) :
    Partial C (adjoin C i f) := by
  unfold adjoin
  cases e : f (complete (C i) none) with
  | some _ => exact h
  | none => exact copyValid pairs cover h e

/-- Duplicates and enumeration order are unrestricted. The resulting
cut may depend on the order, but its separation property does not. -/
def grow (C : X → Exchange X) (f : Option X → Option Bool) : List X → Option X → Option Bool
  | [] => f
  | i :: is => adjoin C i (grow C f is)

theorem conserved (C : X → Exchange X) (e : f x = some b) (l : List X) :
    grow C f l x = some b := by
  induction l with
  | nil => exact e
  | cons i _ ih => exact kept C i ih

theorem growValid (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (h : Partial C f) (l : List X) :
    Partial C (grow C f l) := by
  induction l with
  | nil => exact h
  | cons i _ ih => exact adjoinValid pairs cover ih i

theorem included (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (h : Partial C f) {l : List X}
    {i : X} (mem : i ∈ l) : ∃ b, grow C f l (complete (C i) none) = some b := by
  induction l with
  | nil => cases mem
  | cons j js ih =>
    rcases List.mem_cons.mp mem with rfl | rest
    · exact extendsDomain (growValid pairs cover h js) _
    · obtain ⟨v,e⟩ := ih rest
      exact ⟨v,kept C j e⟩

def cut (c : Census X) (C : X → Exchange X) (d x : Option X) :=
  decide (grow C (seed d) c.states x = some true)

/-- Every point receives a colour. No unspecified output is used
to establish the transport equation. -/
theorem total (c : Census X) (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (ne : d ≠ none) (x : Option X) :
    grow C (seed d) c.states x = some (cut c C d x) := by
  have h := seedValid pairs cover ne
  have existsBit : ∃ b, grow C (seed d) c.states x = some b := by
    cases x with
    | none => exact ⟨false,conserved C h.origin c.states⟩
    | some a =>
      obtain ⟨i,rfl⟩ := cover a
      exact included pairs cover h (c.all i)
  obtain ⟨v,e⟩ := existsBit
  rw [cut,e]
  cases v <;> rfl

/-- Each nonzero displacement admits an executable character taking
value true there. This law applies to all completed translations,
including arbitrary compositions of the original commands. -/
theorem character (c : Census X) (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (ne : d ≠ none) :
    cut c C d none = false ∧ cut c C d d = true ∧
      ∀ {g}, Translation C g → ∀ x, cut c C d (g x) = (cut c C d x ^^ cut c C d (g none)) := by
  have h := growValid pairs cover (seedValid pairs cover ne) c.states
  have yes := conserved C (show seed d d = some true by simp [seed,ne]) c.states
  have eq := total c pairs cover ne
  refine ⟨Option.some.inj ((eq _).symm.trans h.origin),
    Option.some.inj ((eq _).symm.trans yes),?_⟩
  intro g hg x
  have law := h.transport hg (eq (g none)) x
  rw [eq (g x),eq x] at law
  exact Option.some.inj law

/-- A cut separating two command labels is seeded at their relative
displacement. The labels' bits are obtained by evaluating that same
cut at their stops. -/
theorem separate (c : Census X) (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) {p q : X} (ne : p ≠ q) :
    ∃ (f : Option X → Bool) (b : X → Bool), b p ≠ b q ∧
      ∀ i x, f (complete (C i) x) = (f x ^^ b i) := by
  let u := complete (C q) none
  let delta := complete (C p) u
  have nz : delta ≠ none := by
    intro e
    have eq := congrArg (complete (C p)) e
    unfold delta at eq
    rw [CompletedCycles.undo] at eq
    exact CompletedCycles.separate (pairs p q ne) none eq.symm
  obtain ⟨_,yes,law⟩ := character c pairs cover nz
  have action (i x) := law (g := complete (C i)) (commute pairs i) x
  refine ⟨cut c C delta,fun i => cut c C delta (complete (C i) none),?_,action⟩
  intro same
  have atU := action p u
  change cut c C delta (complete (C p) none) = cut c C delta u at same
  rw [same,Bool.xor_self] at atU
  exact Bool.noConfusion (yes.symm.trans atU)

open Lean Elab Command in
run_cmd
  for decl in [``seedValid, ``copied, ``stable, ``copyValid, ``kept, ``extendsDomain,
      ``adjoinValid, ``conserved, ``growValid, ``included, ``total, ``character, ``separate] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms character
#print axioms separate
end UHM.ObservableCuts

import MathFoundations.Autogeny.ActionReflection
set_option autoImplicit false

/-! Recovery from a known endpoint and recovery by one fixed word.
Both tests use only forward actions from the preparation. They also
apply to the classes of histories under all future observations. -/
namespace UHM.ReachReturn
open MathFoundations.Autogeny ActionObservation
open MathFoundations.Autogeny.ActionReflection (append)

variable {X A I Y : Type} (S : System X A I Y) (o : X)

def Reach (x y : X) := ∃ w, run S w x = y

def Returns := ∀ x, Reach S o x → Reach S x o

def Closed (P : X → Prop) := ∀ x a, P x → P (S.step a x)

def Trap := ∃ P : X → Prop, (∃ x, Reach S o x ∧ P x) ∧ Closed S P ∧ ¬ P o

def Sync := ∀ x y, Reach S o x → Reach S o y → ∃ w, run S w x = run S w y

def Reset := ∃ w, ∀ x, Reach S o x → run S w x = o

variable {S o} {x y z : X}

theorem Reach.refl (S : System X A I Y) (x : X) : Reach S x x := ⟨[],rfl⟩

theorem Reach.follow (h : Reach S x y) (w : List A) : Reach S x (run S w y) := by
  obtain ⟨p,rfl⟩ := h
  exact ⟨p ++ w,append S p w x⟩

theorem Reach.closed (S : System X A I Y) (x : X) : Closed S (Reach S x) :=
  fun _ a h => h.follow [a]

theorem Closed.keep {P : X → Prop} (closed : Closed S P) (p : P x)
    (h : Reach S x y) : P y := by
  obtain ⟨w,rfl⟩ := h
  induction w generalizing x with
  | nil => exact p
  | cons a w ih => exact ih (closed _ a p)

/-- The positive form works even without a test for reachability.
Apply it to the forward cone of the visited state for the converse. -/
theorem closedCriterion : Returns S o ↔
    ∀ P, Closed S P → (∃ x, Reach S o x ∧ P x) → P o := by
  constructor
  · rintro back P closed ⟨x,h,p⟩
    exact closed.keep p (back x h)
  · intro all x h
    exact all _ (Reach.closed S x) ⟨x,h,Reach.refl S x⟩

theorem criterion (dec : ∀ x, Reach S o x → Decidable (Reach S x o)) :
    Returns S o ↔ ¬ Trap S o := by
  constructor
  · rintro back ⟨P,hit,closed,off⟩
    exact off (closedCriterion.mp back P closed hit)
  · intro safe x h
    cases dec x h with
    | isTrue back => exact back
    | isFalse stuck =>
      exact False.elim (safe ⟨Reach S x,⟨x,h,Reach.refl S x⟩,Reach.closed S x,stuck⟩)

/-- Append one merge to the existing word. Every previous equality is
preserved, since the same suffix acts on both endpoints. -/
private theorem merge (sync : Sync S o) (xs : List X)
    (live : ∀ x ∈ xs, Reach S o x) :
    ∃ w, ∀ x ∈ xs, run S w x = run S w o := by
  induction xs with
  | nil => exact ⟨[],fun _ h => nomatch h⟩
  | cons x xs ih =>
    obtain ⟨w,eq⟩ := ih (fun y h => live y (List.mem_cons_of_mem x h))
    obtain ⟨v,pair⟩ := sync _ _ ((live x List.mem_cons_self).follow w) ⟨w,rfl⟩
    refine ⟨w ++ v,fun y h => ?_⟩
    rw [append,append]
    rcases List.mem_cons.mp h with rfl | mem
    · exact pair
    · exact congrArg (run S v) (eq y mem)

/-- Only reachable states participate. The final return leg is needed
because a merging word need not send its image to the preparation. -/
theorem resetIff (xs : List X) (listed : ∀ x, x ∈ xs ↔ Reach S o x) :
    Reset S o ↔ Returns S o ∧ Sync S o := by
  constructor
  · rintro ⟨w,h⟩
    exact ⟨fun x hx => ⟨w,h x hx⟩,fun x y hx hy => ⟨w,(h x hx).trans (h y hy).symm⟩⟩
  · rintro ⟨back,sync⟩
    obtain ⟨w,eq⟩ := merge sync xs (fun x => (listed x).mp)
    obtain ⟨v,e⟩ := back _ ⟨w,rfl⟩
    refine ⟨w ++ v,fun x h => ?_⟩
    rw [append,eq x ((listed x).mpr h),e]

section Classes
open ActionReflection (atWord push see)
variable (S o)

def classes : System (ActionReflection.Reach S o) A I Y := ⟨push S o,see S o⟩

theorem classRun (p w : List A) :
    run (classes S o) w (atWord S o p) = atWord S o (p ++ w) := by
  induction w generalizing p with
  | nil => rw [List.append_nil]; rfl
  | cons a w ih =>
    change run (classes S o) w (atWord S o (p ++ [a])) = _
    rw [ih,List.append_assoc]
    rfl

theorem classReturn : Returns (classes S o) (atWord S o []) ↔
    ∀ p, ∃ w, Equivalent S (run S w (run S p o)) o := by
  constructor
  · intro h p
    obtain ⟨w,e⟩ := h (atWord S o p) ⟨p,classRun S o [] p⟩
    rw [classRun] at e
    exact ⟨w,by rw [← append]; exact Quotient.exact e⟩
  · intro h x
    refine Quotient.inductionOn x fun p _ => ?_
    obtain ⟨w,e⟩ := h p
    refine ⟨w,(classRun S o p w).trans ?_⟩
    apply Quotient.sound
    change Equivalent S (run S (p ++ w) o) o
    rw [append]
    exact e

/-- A finite number of observable histories suffices even if the raw
orbit is infinite. No representative is chosen for a quotient class. -/
theorem classResetIff (xs : List (ActionReflection.Reach S o)) (all : ∀ x, x ∈ xs) :
    Reset (classes S o) (atWord S o []) ↔
      Returns (classes S o) (atWord S o []) ∧ Sync (classes S o) (atWord S o []) := by
  apply resetIff xs
  intro x
  exact ⟨fun _ => Quotient.inductionOn x fun p => ⟨p,classRun S o [] p⟩,fun _ => all x⟩

end Classes

def toggle : System Bool Unit Unit Bool := ⟨fun _ b => !b,fun _ b => b⟩

/-- Even with perfect readout, a permutation permits individual return
while keeping the two preparations apart under every common word. -/
theorem toggleGap : Returns toggle false ∧ ¬ Reset toggle false := by
  constructor
  · intro x _
    cases x with
    | false => exact ⟨[],rfl⟩
    | true => exact ⟨[()],rfl⟩
  · rintro ⟨w,h⟩
    have inj (v : List Unit) : Function.Injective (run toggle v) := by
      induction v with
      | nil => exact fun _ _ e => e
      | cons a v ih =>
        intro x y e
        have same : (!x) = (!y) := ih (a₁ := !x) (a₂ := !y) e
        simpa only [Bool.not_not] using congrArg Bool.not same
    exact Bool.false_ne_true (inj w ((h false (Reach.refl _ _)).trans (h true ⟨[()],rfl⟩).symm))

end UHM.ReachReturn

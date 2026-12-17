import ActicaTraps
import ActicaReturnLoop
import ActicaOdd
set_option autoImplicit false

/-! A fixed experiment on one copy. Only the transcript persists.
A word is safe if two different observable futures never become
identical without a recorded distinction. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B : Type} {G : Arena A} {r : A → B} {x y : A}

abbrev Word (A : Type) := List (Option A)
abbrev Same (G : Arena A) (r : A → B) := Feedback G (Trial.Future G r)

def last (G : Arena A) : Word A → A → A
  | [],u => u
  | a::as,u => last G as (step G a u)

/-- Include the reading before each action and at the end. -/
def agrees (G : Arena A) (r : A → B) : Word A → A → A → Prop
  | [],u,v => r u = r v
  | a::as,u,v => r u = r v ∧ agrees G r as (step G a u) (step G a v)

def Safe (G : Arena A) (r : A → B) (w : Word A) :=
  ∀ u v, agrees G r w u v → Same G r (last G w u) (last G w v) → Same G r u v

def fixed : Word A → Plan A B (List B)
  | [] => .done (fun b => [b])
  | a::as => .query (fun _ => a) (fun b => prepend b (fixed as))

theorem execution (w : Word A) :
    answer G r (fixed w) x = answer G r (fixed w) y ↔ agrees G r w x y := by
  induction w generalizing x y with
  | nil => simp only [fixed,answer,agrees,List.cons.injEq,and_true]
  | cons a w ih => rw [fixed,move,move,trace,trace,List.cons.injEq,agrees,ih]

theorem lastAppend (u v : Word A) (x : A) :
    last G (u ++ v) x = last G v (last G u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih _

theorem split (u v : Word A) :
    agrees G r (u ++ v) x y ↔ agrees G r u x y ∧
      agrees G r v (last G u x) (last G u y) := by
  induction u generalizing x y with
  | nil =>
    cases v with
    | nil => exact ⟨fun h => ⟨h,h⟩,And.right⟩
    | cons => exact ⟨fun h => ⟨h.1,h⟩,And.right⟩
  | cons a u ih => rw [List.cons_append,agrees,agrees,ih,last,last,and_assoc]

theorem Safe.join {u v : Word A} (p : Safe G r u) (q : Safe G r v) : Safe G r (u ++ v) := by
  intro x y h t
  obtain ⟨s,k⟩ := (split u v).mp h
  rw [lastAppend,lastAppend] at t
  exact p x y s (q _ _ k t)

theorem safeLeft (a : A) : Safe G r [some a] := by
  intro u v _ tie
  obtain ⟨b,undo⟩ := G.access a
  change Same G r (G.mul a u) (G.mul a v) at tie
  have t := Feedback.left Trial.shift b tie
  rwa [← G.assoc,← G.assoc,undo,G.left,G.left] at t

theorem respectStep (h : Same G r x y) (a : Option A) :
    Same G r (step G a x) (step G a y) := by
  cases a with
  | some a => exact Feedback.left Trial.shift a h
  | none => exact Feedback.compose Trial.eqv Trial.shift h h

theorem unobservable {C : Type} (p : Plan A B C) (h : Same G r x y) :
    answer G r p x = answer G r p y := by
  induction p generalizing x y with
  | done f => exact congrArg f (Trial.now (Feedback.forget h))
  | query c k ih =>
    rw [move,move,Trial.now (Feedback.forget h)]
    exact ih _ (respectStep h _)

/-- Square only has to reflect program equality within a profile of
left readings. It may merge states whose difference is on record. -/
def Guard (G : Arena A) (r : A → B) :=
  ∀ u v, Trial.Future G r u v →
    Same G r (G.mul u u) (G.mul v v) → Same G r u v

theorem guardOfIdle (h : ReturnLoop.AtIdle G r) : Guard G r :=
  fun x y _ => ReturnLoop.idleIffCancels.mp h x y

theorem guardOfOdd (h : OddReturns G) : Guard G r :=
  fun _ _ _ => h.squareIff.mp

variable [DecidableEq A]

def scan (G : Arena A) : List A → Word A
  | [] => []
  | a::as => some a :: some (G.rev a) :: scan G as

theorem reset (xs : List A) (x : A) : last G (scan G xs) x = x := by
  induction xs with
  | nil => rfl
  | cons a xs ih => rw [scan,last,last,step,step,G.cancel,ih]

theorem readings (xs : List A) :
    agrees G r (scan G xs) x y ↔
    r x = r y ∧ ∀ a ∈ xs, r (G.mul a x) = r (G.mul a y) := by
  induction xs with
  | nil => simp [scan,agrees]
  | cons a xs ih =>
    rw [scan,agrees,agrees,step,step,step,step,G.cancel,G.cancel,ih,List.forall_mem_cons]
    exact ⟨fun ⟨h,l,_,k⟩ => ⟨h,l,k⟩,fun ⟨h,l,k⟩ => ⟨h,l,h,k⟩⟩

def probe (G : Arena A) := scan G G.names ++ [none]

theorem guardIff : Guard G r ↔ Safe G r (probe G) := by
  constructor
  · intro guard u v h t
    have k := (readings _).mp ((split _ _).mp h).1
    rw [probe,lastAppend,lastAppend,reset,reset] at t
    exact guard u v (fun a => k.2 a (G.full a)) t
  intro safe u v f h
  apply safe u v
  · rw [probe,split,readings,reset,reset]
    exact ⟨⟨Trial.now f,fun a _ => f a⟩,Trial.now f,Trial.now (Feedback.forget h)⟩
  rw [probe,lastAppend,lastAppend,reset,reset]
  exact h

def guarded (G : Arena A) : A × Option A → Word A
  | (b,none) => [some b]
  | (b,some a) => [some a] ++ probe G ++ [some b]

theorem guardedEnd (u : A) (w : A × Option A) :
    last G (guarded G w) u = Trial.run G u w := by
  rcases w with ⟨b,_|a⟩
  · rfl
  rw [guarded,lastAppend,lastAppend,probe,lastAppend,reset]
  rfl

theorem guardedSafe (h : Guard G r) (w : A × Option A) : Safe G r (guarded G w) := by
  rcases w with ⟨b,_|a⟩
  · exact safeLeft _
  exact ((safeLeft _).join (guardIff.mp h)).join (safeLeft _)

omit [DecidableEq A] in
theorem finalReading {w : Word A} (h : agrees G r w x y) :
    r (last G w x) = r (last G w y) := by
  induction w generalizing x y with
  | nil => exact h
  | cons _ _ ih => exact ih h.2

#print axioms execution
#print axioms guardIff
end OperationalNetwork.Actica.SingleRun.Inquiry

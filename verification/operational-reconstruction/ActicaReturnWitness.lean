import ActicaReachReturn
import ActicaReachableMemory
set_option autoImplicit false

/-! Bounded certificates on a finite cover of the reachable orbit.
Equality and a finite repertoire of moves enter only the search. -/
namespace UHM.ReachReturn
open MathFoundations.Autogeny ActionObservation

variable {X A I Y : Type} {S : System X A I Y} {o x y : X}

/-- Use the identity output on the chosen carrier to compress paths.
This is a proof of equality of endpoints, with no new physical readout. -/
theorem shortPath (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (reached : Reach S o x) (path : Reach S x y) :
    ∃ w, w.length < xs.length ∧ run S w x = y := by
  let D : ReachableMemory.Dynamics X A X := ⟨fun z a => S.step a z,id,x⟩
  have fold (z : X) (w : List A) : w.foldl D.step z = run S w z := by
    induction w generalizing z with
    | nil => rfl
    | cons a w ih => exact ih (S.step a z)
  have all (w : List A) : ReachableMemory.response D w ∈ xs.map (ReachableMemory.future D) := by
    apply List.mem_map_of_mem
    change w.foldl D.step x ∈ xs
    rw [fold]
    exact cover _ (reached.follow w)
  obtain ⟨v,rfl⟩ := path
  obtain ⟨w,len,e⟩ := ReachableMemory.compress _ all v
  rw [List.length_map] at len
  have hit : w.foldl D.step x = v.foldl D.step x := congrFun e []
  exact ⟨w,len,(fold _ _).symm.trans (hit.trans (fold _ _))⟩

theorem shortReturn (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (back : Returns S o) (x : X) (reached : Reach S o x) :
    ∃ w, w.length < xs.length ∧ run S w x = o :=
  shortPath xs cover reached (back x reached)

theorem shortClassReturn (S : System X A I Y) (o : X)
    (xs : List (ActionReflection.Reach S o)) (all : ∀ x, x ∈ xs)
    (back : Returns (classes S o) (ActionReflection.atWord S o [])) (p : List A) :
    ∃ w, w.length < xs.length ∧ Equivalent S (run S w (run S p o)) o := by
  obtain ⟨w,len,e⟩ := shortReturn xs (fun x _ => all x) back (ActionReflection.atWord S o p)
    ⟨p,classRun S o [] p⟩
  rw [classRun] at e
  exact ⟨w,len,by rw [← ActionReflection.append]; exact Quotient.exact e⟩

variable [DecidableEq X]

/-- First try the smaller budget at the same state. A new first action
is needed only after every shorter candidate has failed. -/
def route (S : System X A I Y) (actions : List A) (y : X) : Nat → X → Option (List A)
  | 0, x => if x = y then some [] else none
  | n+1, x =>
    match route S actions y n x with
    | some w => some w
    | none => actions.findSome? fun a => (route S actions y n (S.step a x)).map (a :: ·)

variable {actions : List A} {n : Nat} {w : List A}

theorem routeSound (h : route S actions y n x = some w) :
    w.length ≤ n ∧ run S w x = y := by
  induction n generalizing x w with
  | zero =>
    rw [route] at h
    split at h
    · cases h
      exact ⟨Nat.le_refl _,by assumption⟩
    · contradiction
  | succ n ih =>
    rw [route] at h
    split at h
    · rename_i e
      cases h
      exact ⟨Nat.le_succ_of_le (ih e).1,(ih e).2⟩
    · obtain ⟨a,_,e⟩ := List.exists_of_findSome?_eq_some h
      obtain ⟨v,hv,rfl⟩ := Option.map_eq_some_iff.mp e
      exact ⟨Nat.succ_le_succ (ih hv).1,(ih hv).2⟩

/-- Representatives may depend on the current state. Their effects
need only agree on that state, and the full alphabet may be infinite. -/
def Moves (S : System X A I Y) (o : X) (actions : List A) :=
  ∀ x, Reach S o x → ∀ a, ∃ b ∈ actions, S.step b x = S.step a x

theorem routeComplete (moves : Moves S o actions) (reached : Reach S o x)
    (len : w.length ≤ n) (hit : run S w x = y) : route S actions y n x ≠ none := by
  induction n generalizing x w with
  | zero =>
    have empty := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero len)
    subst w
    change x = y at hit
    rw [route,ite_eq_left hit]
    exact Option.some_ne_none _
  | succ n ih =>
    rw [route]
    split
    · exact Option.some_ne_none _
    · rename_i old
      cases w with
      | nil => exact False.elim (ih reached (Nat.zero_le _) hit old)
      | cons a w =>
        obtain ⟨b,mem,eq⟩ := moves x reached a
        intro fail
        have miss := Option.map_eq_none_iff.mp (List.findSome?_eq_none_iff.mp fail b mem)
        rw [eq] at miss
        exact ih (reached.follow [a]) (Nat.le_of_succ_le_succ len) hit miss

theorem routeLeast (moves : Moves S o actions) (reached : Reach S o x)
    (h : route S actions y n x = some w) (v : List A) (hit : run S v x = y) :
    w.length ≤ v.length := by
  induction n with
  | zero => exact Nat.le_trans (routeSound h).1 (Nat.zero_le _)
  | succ n ih =>
    have bound := (routeSound h).1
    rw [route] at h
    split at h
    · cases h
      exact ih (by assumption)
    · rename_i miss
      exact Nat.le_trans bound (Nat.lt_of_not_ge (fun len => routeComplete moves reached len hit miss))

theorem routeExact (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (moves : Moves S o actions) (reached : Reach S o x) :
    (route S actions y (xs.length-1) x).isSome = true ↔ Reach S x y := by
  constructor
  · intro found
    obtain ⟨w,h⟩ := Option.isSome_iff_exists.mp found
    exact ⟨w,(routeSound h).2⟩
  · intro path
    obtain ⟨w,len,hit⟩ := shortPath xs cover reached path
    exact Option.isSome_iff_ne_none.mpr (routeComplete moves reached (Nat.le_sub_one_of_lt len) hit)

theorem finiteCriterion (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (actions : List A) (moves : Moves S o actions) : Returns S o ↔ ¬ Trap S o := by
  apply criterion
  intro x h
  exact decidable_of_iff _ (routeExact (y := o) xs cover moves h)

/-- Search both directions. A stray entry in the cover must never count
as evidence against return. -/
def obstruction (S : System X A I Y) (o : X) (xs : List X) (actions : List A) : Option X :=
  xs.find? fun x => (route S actions x (xs.length-1) o).isSome &&
    (route S actions o (xs.length-1) x).isNone

theorem obstructionSound (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (moves : Moves S o actions) (h : obstruction S o xs actions = some x) :
    Reach S o x ∧ Closed S (Reach S x) ∧ ¬ Reach S x o := by
  have e := List.find?_some h
  rw [Bool.and_eq_true,Option.isNone_iff_eq_none] at e
  have out := (routeExact xs cover moves (Reach.refl S o)).mp e.1
  exact ⟨out,Reach.closed S x,fun back =>
    Option.isSome_iff_ne_none.mp ((routeExact xs cover moves out).mpr back) e.2⟩

theorem obstructionExact (xs : List X) (cover : ∀ x, Reach S o x → x ∈ xs)
    (moves : Moves S o actions) : obstruction S o xs actions = none ↔ Returns S o := by
  constructor
  · intro h x reached
    apply (routeExact xs cover moves reached).mp
    apply Decidable.byContradiction
    intro miss
    apply List.find?_eq_none.mp h x (cover x reached)
    rw [Bool.and_eq_true,Option.isNone_iff_eq_none]
    exact ⟨(routeExact xs cover moves (Reach.refl S o)).mpr reached,
      Option.not_isSome_iff_eq_none.mp miss⟩
  · intro back
    cases h : obstruction S o xs actions with
    | none => rfl
    | some x =>
      obtain ⟨out,_,miss⟩ := obstructionSound xs cover moves h
      exact False.elim (miss (back x out))

end UHM.ReachReturn

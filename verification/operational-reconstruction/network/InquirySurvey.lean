import InquiryCuts
import ActicaReach
set_option autoImplicit false

/-! Construct directed distances from the finite action table. The
search grows a set of predecessors backwards from the destination,
keeping the current layer only. Repeated points or commands are allowed.
Equality of commands and a supplied distance function are unnecessary. -/
namespace OperationalNetwork.Inquiry.Cuts.Survey
variable {X A : Type}

private theorem effect_eq (step : A → X → X) (w : List A) (x : X) :
    Actica.Bond.effect x step w = run step w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (step a x)

variable [DecidableEq X]
section Search
variable (step : A → X → X) (points : List X) (commands : List A)

private def expand (s : List X) : List X :=
  points.filter fun x => decide (x ∈ s) || commands.any fun a => decide (step a x ∈ s)

private def layer : Nat → List X → List X
  | 0, s => s
  | k+1, s => expand step points commands (layer k s)

private theorem shift (k : Nat) (s : List X) :
    layer step points commands k (expand step points commands s) =
      layer step points commands (k+1) s := by
  induction k with
  | zero => rfl
  | succ k ih => exact congrArg (expand step points commands) ih

private def seek (x : X) : Nat → List X → Option Nat
  | 0, _ => none
  | n+1, s => if x ∈ s then some 0 else
      (seek x n (expand step points commands s)).map Nat.succ

/-- A finite query also works for disconnected directed tables.
A missing path produces none, so it cannot be confused with distance zero. -/
def distance? (x y : X) := seek step points commands x points.length [y]

private theorem found (x : X) (n k : Nat) (s : List X) (lt : k < n)
    (hit : x ∈ layer step points commands k s) :
    (seek step points commands x n s).isSome = true := by
  induction n generalizing k s with
  | zero => exact False.elim (Nat.not_lt_zero _ lt)
  | succ n ih =>
    rw [seek]
    split
    · rfl
    next miss =>
      cases k with
      | zero => exact False.elim (miss hit)
      | succ k =>
        rw [← shift] at hit
        rw [Option.isSome_map]
        exact ih k _ (Nat.lt_of_succ_lt_succ lt) hit

private theorem least (x : X) (n : Nat) (s : List X) {d : Nat}
    (out : seek step points commands x n s = some d) :
    d < n ∧ x ∈ layer step points commands d s ∧
      ∀ k, x ∈ layer step points commands k s → d ≤ k := by
  induction n generalizing s d with
  | zero => cases out
  | succ n ih =>
    rw [seek] at out
    split at out
    next hit =>
      obtain rfl := Option.some.inj out
      exact ⟨Nat.zero_lt_succ _,hit,fun _ _ => Nat.zero_le _⟩
    next miss =>
      cases eq : seek step points commands x n (expand step points commands s) with
      | none => rw [eq] at out; cases out
      | some a =>
        rw [eq,Option.map_some] at out
        obtain rfl := Option.some.inj out
        obtain ⟨lt,hit,best⟩ := ih _ eq
        refine ⟨Nat.succ_lt_succ lt,by rwa [shift] at hit,?_⟩
        rintro (_|k) h
        · exact False.elim (miss h)
        rw [← shift] at h
        exact Nat.succ_le_succ (best k h)

def connected? : Bool :=
  points.all fun x => points.all fun y => (distance? step points commands x y).isSome

end Search

section Correct
variable (step : A → X → X) (points : List X) (allPoints : ∀ x, x ∈ points)
  (commands : List A) (allCommands : ∀ a, a ∈ commands)
include allPoints allCommands

private theorem expand_iff (s : List X) (x : X) :
    x ∈ expand step points commands s ↔ x ∈ s ∨ ∃ a, step a x ∈ s := by
  simp only [expand,List.mem_filter,allPoints x,true_and,Bool.or_eq_true,
    decide_eq_true_iff,List.any_eq_true]
  exact or_congr Iff.rfl ⟨fun ⟨a,_,h⟩ => ⟨a,h⟩,fun ⟨a,h⟩ => ⟨a,allCommands a,h⟩⟩

private theorem layer_iff (x y : X) (k : Nat) :
    x ∈ layer step points commands k [y] ↔
      ∃ w, w.length ≤ k ∧ run step w x = y := by
  induction k generalizing x with
  | zero =>
    rw [layer,List.mem_singleton]
    constructor
    · exact fun eq => ⟨[],Nat.le_refl _,eq⟩
    rintro ⟨w,len,hit⟩
    rw [List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero len)] at hit
    exact hit
  | succ k ih =>
    rw [layer,expand_iff step points allPoints commands allCommands]
    constructor
    · rintro (here|⟨a,after⟩)
      · obtain ⟨w,len,hit⟩ := (ih _).mp here
        exact ⟨w,Nat.le.step len,hit⟩
      obtain ⟨w,len,hit⟩ := (ih _).mp after
      exact ⟨a::w,Nat.succ_le_succ len,hit⟩
    rintro ⟨(_|⟨a,w⟩),len,hit⟩
    · exact .inl ((ih _).mpr ⟨[],Nat.zero_le _,hit⟩)
    exact .inr ⟨a,(ih _).mpr ⟨w,Nat.le_of_succ_le_succ len,hit⟩⟩

/-- Each returned distance is attained and bounds every other path
from below. The finite cutoff is strict even when points repeat. -/
theorem distance_spec (x y : X) {d : Nat} (out : distance? step points commands x y = some d) :
    d < points.length ∧ (∃ w, run step w x = y ∧ w.length = d) ∧
      ∀ w, run step w x = y → d ≤ w.length := by
  obtain ⟨lt,hit,best⟩ := least step points commands x points.length [y] out
  have layerWord := layer_iff step points allPoints commands allCommands x y
  have lower (w : List A) (eq : run step w x = y) : d ≤ w.length :=
    best _ ((layerWord _).mpr ⟨w,Nat.le_refl _,eq⟩)
  obtain ⟨w,len,eq⟩ := (layerWord _).mp hit
  exact ⟨lt,⟨w,eq,Nat.le_antisymm len (lower w eq)⟩,lower⟩

theorem reachable_iff (x y : X) :
    (distance? step points commands x y).isSome = true ↔ ∃ w, run step w x = y := by
  constructor
  · intro h
    obtain ⟨d,out⟩ := Option.isSome_iff_exists.mp h
    obtain ⟨w,hit,_⟩ := (distance_spec step points allPoints commands allCommands x y out).2.1
    exact ⟨w,hit⟩
  rintro ⟨w,hit⟩
  obtain ⟨v,len,eq⟩ := Actica.Bond.shortenStrict allPoints x step w
  rw [effect_eq,effect_eq,hit] at eq
  exact found step points commands x points.length v.length [y] len
    ((layer_iff step points allPoints commands allCommands x y _).mpr ⟨v,Nat.le_refl _,eq⟩)

theorem connected_iff :
    connected? step points commands = true ↔ ∀ x y, ∃ w, run step w x = y := by
  simp only [connected?,List.all_eq_true,reachable_iff step points allPoints commands allCommands]
  exact ⟨fun h x y => h x (allPoints x) y (allPoints y),fun h x _ y _ => h x y⟩

end Correct

/-- Construct the certificate without an oracle for distances. The
connectivity evidence is used solely to justify extracting the result of
the bounded search. No path is selected from the existence proof. -/
def fromTable (step : A → X → X) (points : List X) (allPoints : ∀ x, x ∈ points)
    (commands : List A) (allCommands : ∀ a, a ∈ commands) (base : X)
    (connected : ∀ x y, ∃ w, run step w x = y) : Survey X A := by
  have reach (x y : X) : (distance? step points commands x y).isSome = true :=
    (reachable_iff step points allPoints commands allCommands x y).mpr (connected x y)
  let dist (x y : X) := (distance? step points commands x y).get (reach x y)
  have spec (x y : X) :=
    distance_spec step points allPoints commands allCommands x y (d := dist x y)
      (Option.some_get (reach x y)).symm
  refine {
    step, points, allPoints, commands, allCommands, base
    d := dist
    zero := ?_
    bound := ?_
    descent := ?_ }
  · intro x y
    constructor
    · intro zero
      obtain ⟨w,hit,len⟩ := (spec x y).2.1
      rw [List.length_eq_zero_iff.mp (len.trans zero)] at hit
      exact hit
    rintro rfl
    exact Nat.eq_zero_of_le_zero ((spec x x).2.2 [] rfl)
  · intro x y a
    obtain ⟨w,hit,len⟩ := (spec (step a x) y).2.1
    rw [← len]
    exact (spec x y).2.2 (a::w) hit
  intro x y ne
  obtain ⟨(_|⟨a,w⟩),hit,len⟩ := (spec x y).2.1
  · exact False.elim (ne hit)
  refine ⟨a,?_⟩
  rw [← len,List.length_cons]
  exact Nat.lt_succ_of_le ((spec (step a x) y).2.2 w hit)

/-- A finite connectivity test can discharge the last premise directly
on concrete tables. -/
def checked (step : A → X → X) (points : List X) (allPoints : ∀ x, x ∈ points)
    (commands : List A) (allCommands : ∀ a, a ∈ commands) (base : X)
    (ok : connected? step points commands = true) : Survey X A :=
  fromTable step points allPoints commands allCommands base
    ((connected_iff step points allPoints commands allCommands).mp ok)

theorem fromTable_distance (step : A → X → X) (points : List X)
    (allPoints : ∀ x, x ∈ points) (commands : List A) (allCommands : ∀ a, a ∈ commands)
    (base : X) (connected : ∀ x y, ∃ w, run step w x = y) (x y : X) :
    some ((fromTable step points allPoints commands allCommands base connected).d x y) =
      distance? step points commands x y :=
  Option.some_get ((reachable_iff step points allPoints commands allCommands x y).mpr
    (connected x y))

#print axioms distance_spec
#print axioms reachable_iff
#print axioms connected_iff
#print axioms fromTable
#print axioms checked
#print axioms fromTable_distance
end OperationalNetwork.Inquiry.Cuts.Survey

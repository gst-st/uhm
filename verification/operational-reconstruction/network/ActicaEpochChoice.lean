import ActicaEpoch
set_option autoImplicit false

/-! Derive a common event without supplying a target phase. Compile
all co-occurrences of window codes at the same terminal state into
equality constraints. Only the resulting set of codes is used online. -/
namespace OperationalNetwork.Actica.Temporal.Epoch
open Autonomy
variable {X I R : Type} (O : Opening I X R)

/-- Both a pulse and a pause recur from every starting point.
In particular a detector firing on every reading cannot qualify. -/
def Recurs (event : X → Bool) :=
  ∀ x (v : Bool) t, ∃ n ≥ t, event (run O.step n x) = v

variable [DecidableEq X] [DecidableEq R] (states : List X) (lines : List I)
local notation "N" => bound states
local notation "pts" => pairs states lines

def score (p : X × I) := tag O N p.1 p.2
def finish (p : X × I) := run O.step N p.1
local notation "C" => score O states
local notation "Y" => finish O states

def edge (a b : X × I) : Bond.Rule Nat := ⟨[C a],C b⟩

def links := (pairs pts pts).filterMap fun (a,b) =>
  if Y a = Y b then some (edge O states a b) else none

/-- Use the least realized code as a convention independent of the
enumeration of hidden states and lines. -/
def least := (((pts).map C).min?).getD 0

def component := Bond.saturate (links O states lines) [least O states lines]

def test (c : Nat) := decide (c ∈ component O states lines)

def signal (y : X) := (pts).any fun p => decide (Y p = y) && test O states lines (C p)

variable (full : ∀ x, x ∈ states) (all : ∀ i, i ∈ lines)

private theorem forced (f : Nat → Bool) (agree : ∀ a b, Y a = Y b → f (C a) = f (C b))
    (c : Nat) (mem : c ∈ component O states lines) :
    f c = f (least O states lines) := by
  refine Bond.least (P := fun z => f z = f (least O states lines))
    (fun _ e => congrArg f (List.mem_singleton.mp e)) ?_ mem
  intro r e hit
  obtain ⟨⟨a,b⟩,_,eq⟩ := List.mem_filterMap.mp e
  dsimp only at eq
  split at eq
  next same =>
    cases Option.some.inj eq
    exact (agree a b same).symm.trans (hit _ List.mem_cons_self)
  contradiction

include full all

private theorem propagate (a b : X × I) (same : Y a = Y b)
    (h : C a ∈ component O states lines) : C b ∈ component O states lines := by
  have here : edge O states a b ∈ links O states lines := by
    refine List.mem_filterMap.mpr
      ⟨(a,b),complete (complete full all) (complete full all) _,?_⟩
    exact ite_eq_left same
  exact Bond.closed _ here fun y hy => (List.mem_singleton.mp hy).symm ▸ h

theorem common (a : X × I) : test O states lines (C a) = signal O states lines (Y a) := by
  apply Bool.eq_iff_iff.mpr
  simp only [signal,List.any_eq_true,Bool.and_eq_true,decide_eq_true_iff,test]
  constructor
  · intro yes
    exact ⟨a,complete full all _,rfl,yes⟩
  rintro ⟨p,_,eq,hit⟩
  exact propagate O states lines full all p a eq hit

theorem generated :
    (window (N+1) (test O states lines)).Settles O (signal O states lines) N :=
  implement O _ _ _ fun x i => common O states lines full all (x,i)

omit [DecidableEq X] in
private theorem minimum (x : X) (i : I) : ∃ a, C a = least O states lines := by
  have mem : C (x,i) ∈ (pts).map C := List.mem_map.mpr ⟨_,complete full all _,rfl⟩
  have nz := List.ne_nil_of_mem mem
  letI : Std.MinEqOr Nat := ⟨by intro a b; rw [Nat.min_def]; split <;> simp⟩
  obtain ⟨a,_,e⟩ := List.mem_map.mp (List.min_mem nz)
  exact ⟨a,by rw [least,List.min?_eq_some_min nz]; exact e⟩

/-- Necessity holds even on multiple orbits. The converse uses a
single orbit, so every realized terminal state recurs from every seed. -/
theorem splitNecessary (x : X) (i : I) (event : X → Bool) (live : Recurs O event)
    (sep : Separated O event N) : ∃ a, C a ∉ component O states lines := by
  let f := lookup O event states lines N
  have sound (p : X × I) : f (C p) = event (Y p) :=
    lookupCorrect O event states full lines all _ sep _ _
  have eq (a b : X × I) (m : Y a = Y b) : f (C a) = f (C b) := by rw [sound,sound,m]
  obtain ⟨k,late,h⟩ := live x (!(f (least O states lines))) N
  obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le late
  rw [Nat.add_comm (bound states) n,append] at h
  let a := (run O.step n x,i)
  refine ⟨a,fun hit => ?_⟩
  have bad : f (least O states lines) = !(f (least O states lines)) :=
    (forced O states lines f eq _ hit).symm.trans ((sound a).trans h)
  exact (by decide : ∀ b : Bool, b ≠ !b) _ bad

theorem recurring (x : X) (i : I) (orbit : ∀ u v, Hits O.step u v)
    (split : ∃ a, C a ∉ component O states lines) : Recurs O (signal O states lines) := by
  have existsValue (v : Bool) : ∃ a, test O states lines (C a) = v := by
    cases v with
    | false =>
      obtain ⟨a,h⟩ := split
      exact ⟨a,decide_eq_false h⟩
    | true =>
      obtain ⟨a,e⟩ := minimum O states lines full all x i
      exact ⟨a,decide_eq_true (e.symm ▸ Bond.seedMem List.mem_cons_self)⟩
  intro u v t
  obtain ⟨a,eq⟩ := existsValue v
  obtain ⟨k,h⟩ := orbit (run O.step t u) (Y a)
  exact ⟨t+k,Nat.le_add_right ..,by rw [append,h,← common O states lines full all,eq]⟩

theorem choiceIff (x : X) (i : I) (orbit : ∀ u v, Hits O.step u v) :
    (∃ (event : X → Bool) (M : Type) (D : Detector R M), Recurs O event ∧
        D.Blind ∧ ∃ b, D.Settles O event b) ↔
      ∃ a, C a ∉ component O states lines := by
  constructor
  · rintro ⟨event,M,D,live,blind,b,ok⟩
    exact splitNecessary O states lines full all x i event live
      (obstruction O event states full D blind b ok)
  intro split
  exact ⟨_,List R,_,recurring O states lines full all x i orbit split,
    anonymous _ _,_,generated O states lines full all⟩

#print axioms generated
#print axioms splitNecessary
#print axioms recurring
#print axioms choiceIff
end OperationalNetwork.Actica.Temporal.Epoch

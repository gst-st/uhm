import ActicaRoles
set_option autoImplicit false

/-! The recorder sees only local readouts along one unforced orbit.
The starting state and transition are not inputs to its comparisons. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy Wire
variable {P A R X I : Type}

abbrev Line (P A : Type) := Site ⊕ P ⊕ A
abbrev Tape (I R : Type) := List (I → R)

def entry (t : Tape I R) (i : I) (n : Nat) := t[n]?.map fun a => a i

structure Opening (I X R : Type) where
  step : X → X
  view : X → I → R

namespace Opening
variable (O : Opening I X R) (x : X)

def collect (s : X × Tape I R) : X × Tape I R :=
  (O.step s.1,s.2 ++ [O.view s.1])

def sample (n : Nat) := run O.collect n (x,[])
def trace (i : I) (n : Nat) := O.view (run O.step n x) i

theorem records (n : Nat) :
    (O.sample x n).1 = run O.step n x ∧ (O.sample x n).2.length = n ∧
    ∀ i j, j < n → entry (O.sample x n).2 i j = some (O.trace x i j) := by
  induction n with
  | zero => exact ⟨rfl,rfl,fun _ _ e => False.elim (Nat.not_lt_zero _ e)⟩
  | succ n ih =>
    have add : O.sample x (n+1) = O.collect (O.sample x n) := append _ n 1 _
    rw [add,append]
    refine ⟨congrArg O.step ih.1,by simp only [collect,List.length_append,ih.2.1,
      List.length_cons,List.length_nil],fun i j lt => ?_⟩
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with before|rfl
    · simp only [entry,collect,List.getElem?_append_left (show j < (O.sample x n).2.length by
        rwa [ih.2.1])]
      exact ih.2.2 i j before
    simp only [entry,collect,List.getElem?_append_right (Nat.le_of_eq ih.2.1),ih.2.1,
      Nat.sub_self,ih.1]
    rfl

variable [DecidableEq R]
def key (t : Tape I R) (i : I) := code (entry t i) t.length

private theorem lift (f : Nat → R) (n : Nat) :
    code (fun k => some (f k)) n = code f n :=
  (codeEq ..).mpr (fun _ _ _ _ => Option.some.injEq .. |>.to_iff)

theorem faithful (n : Nat) (i : I) : key (O.sample x n).2 i = code (O.trace x i) n := by
  have recs := O.records x n
  rw [key,recs.2.1,← lift (O.trace x i)]
  apply (codeEq ..).mpr
  intro a b r s
  rw [recs.2.2 i a r,recs.2.2 i b s]

def Different (input : P → I) := ∀ i j, Same (O.trace x (input j)) (O.trace x (input i)) → j = i

theorem exactAt [DecidableEq X] (states : List X) (full : ∀ y, y ∈ states) (input : P → I) :
    Distinct (fun p => key (O.sample x states.length).2 (input p)) ↔ O.Different x input := by
  have eq (i j : P) :
      key (O.sample x states.length).2 (input j) = key (O.sample x states.length).2 (input i)
        ↔ Same (O.trace x (input j)) (O.trace x (input i)) := by
    rw [faithful,faithful]
    exact horizon states full O.step x (fun y => O.view y (input j)) (fun y => O.view y (input i))
  exact ⟨fun d i j t => d i j ((eq ..).mpr t),fun d i j t => d i j ((eq ..).mp t)⟩

theorem finality (n : Nat) (input : P → I)
    (early : Distinct (fun p => key (O.sample x n).2 (input p))) : O.Different x input := by
  intro i j eq
  apply early i j
  dsimp only
  rw [faithful,faithful]
  exact (codeIff ..).mpr eq n

end Opening
open Opening

def grades [DecidableEq R] (t : Tape (Line P A) R) : Keys P A where
  site i := key t (.inl i)
  pulse p := key t (.inr (.inl p))
  action a := key t (.inr (.inr a))

variable (O : Opening (Line P A) X R) (x : X)
def Ordered := O.Different x Sum.inl ∧ O.Different x (fun p => .inr (.inl p)) ∧
  O.Different x (fun a => .inr (.inr a))

theorem clearIff [DecidableEq X] [DecidableEq R] (states : List X) (full : ∀ y, y ∈ states) :
    (∃ n, (grades (O.sample x n).2).Clear) ↔ Ordered O x := by
  constructor
  · rintro ⟨n,a,b,c⟩
    exact ⟨O.finality x n Sum.inl a,O.finality x n (fun p => .inr (.inl p)) b,
      O.finality x n (fun e => .inr (.inr e)) c⟩
  rintro ⟨a,b,c⟩
  exact ⟨states.length,(O.exactAt x states full Sum.inl).mpr a,
    (O.exactAt x states full (fun p => .inr (.inl p))).mpr b,
    (O.exactAt x states full (fun e => .inr (.inr e))).mpr c⟩

#print axioms records
#print axioms faithful
#print axioms clearIff
end OperationalNetwork.Actica.Temporal

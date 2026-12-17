import InquiryOrientation
import ActicaTail
set_option autoImplicit false

/-! No order on the states or ring of edges is given. An active address
may only exchange itself and its image. An idle address can act elsewhere.
The set of self-fixed states is tested for closure as a subalgebra. -/
namespace OperationalNetwork.Inquiry.SelfMotion
open Orientation Routes
variable {X : Type} {m : X → X → X}

def diagonal (m : X → X → X) (x : X) := m x x

/-- Arbitrary externally addressed words can reach every point. -/
def Connected (m : X → X → X) :=
  ∀ x y, ∃ w : List X, w.foldl (fun z a => m a z) x = y

def Stable (m : X → X → X) := ∀ a x, diagonal m a = a → diagonal m x = x →
  diagonal m (m a x) = m a x

def Local (m : X → X → X) := (∀ a, m a (m a a) = a) ∧ ∀ a x, diagonal m a ≠ a → m a x ≠ x →
  x = a ∨ x = diagonal m a

theorem of_swaps [DecidableEq X] (edges : ∀ a, ∃ u v, m a = swap u v) : Local m := by
  constructor
  · intro a
    obtain ⟨u,v,h⟩ := edges a
    rw [h]
    exact swap_twice _ _ _
  intro a x active moved
  obtain ⟨u,v,h⟩ := edges a
  unfold diagonal at *
  rw [h] at moved active ⊢
  by_cases l : a = u
  · rw [l,swap_left]
    by_cases hit : x = u
    · exact .inl hit
    by_cases right : x = v
    · exact .inr right
    exact False.elim (moved (swap_away hit right))
  by_cases k : a = v
  · rw [k,swap_right]
    by_cases hit : x = v
    · exact .inl hit
    by_cases left : x = u
    · exact .inr left
    exact False.elim (moved (swap_away left hit))
  exact False.elim (active (swap_away l k))

private theorem spread {P : X → Prop} (c : Connected m) (closed : ∀ x a, P x → P (m a x))
    {x : X} (start : P x) (y : X) : P y := by
  obtain ⟨w,rfl⟩ := c x y
  induction w generalizing x with
  | nil => exact start
  | cons a w ih => exact ih (closed x a start)

theorem all_or_none [DecidableEq X] (minimal : Local m) (c : Connected m)
    (lossless : Function.Injective (diagonal m)) (stable : Stable m)
    {z : X} (rest : diagonal m z = z) (y : X) : diagonal m y = y := by
  refine spread (P := fun x => diagonal m x = x) c ?_ rest y
  intro x a fixed
  by_cases idle : diagonal m a = a
  · exact stable a x idle fixed
  by_cases quiet : m a x = x
  · rwa [quiet]
  rcases minimal.2 a x idle quiet with h|h
  · exact False.elim (idle (h ▸ fixed))
  · exact False.elim (idle (lossless ((congrArg (diagonal m) h.symm).trans (fixed.trans h))))

private theorem backward [DecidableEq X] (points : List X) (full : ∀ x, x ∈ points)
    {f : X → X} (inj : Function.Injective f) (a : X) : ∃ k, Nat.repeat f k (f a) = a := by
  obtain ⟨i,j,lt,_,hit⟩ := Actica.Tail.repeatVisit points full (fun k => Nat.repeat f k a)
  have cancel (n : Nat) : Function.Injective (Nat.repeat f n) := by
    induction n with
    | zero => exact fun _ _ h => h
    | succ n h => exact fun _ _ e => h (inj e)
  have add (s t : Nat) (x : X) :
      Nat.repeat f (s+t) x = Nat.repeat f t (Nat.repeat f s x) := by
    induction t with
    | zero => rfl
    | succ t h => exact congrArg f h
  refine ⟨j-i-1,cancel i ?_⟩
  change Nat.repeat f i (Nat.repeat f _ (Nat.repeat f 1 a)) = _
  rw [← add,← add,show 1+(j-i-1+i) = j by omega]
  exact hit.symm

theorem circuit_iff [DecidableEq X] (minimal : Local m)
    (points : List X) (full : ∀ x, x ∈ points) (z b : X) (different : z ≠ b) :
    Circuit (diagonal m) ↔ Connected m ∧ Function.Injective (diagonal m) ∧ Stable m ∧
      diagonal m z ≠ z := by
  constructor
  · intro ring
    have idle {x : X} (fixed : diagonal m x = x) (y : X) : y = x := by
      obtain ⟨n,rfl⟩ := ring x y
      induction n with
      | zero => rfl
      | succ n ih => exact (congrArg (diagonal m) ih).trans fixed
    refine ⟨?_,ring.injective,?_,fun h => different (idle h b).symm⟩
    · intro x y
      obtain ⟨n,rfl⟩ := ring x y
      induction n with
      | zero => exact ⟨[],rfl⟩
      | succ n ih =>
        obtain ⟨w,h⟩ := ih
        exact ⟨w ++ [Nat.repeat (diagonal m) n x],by rw [List.foldl_append,h]; rfl⟩
    · intro a _ fixed _
      exact False.elim (different ((idle fixed z).trans (idle fixed b).symm))
  · rintro ⟨c,lossless,stable,seed⟩
    have moves (x : X) : diagonal m x ≠ x := fun h =>
      seed (all_or_none minimal c lossless stable h z)
    intro x y
    let d := diagonal m
    refine spread (P := fun u => ∃ n, Nat.repeat d n x = u) c ?_ ⟨0,rfl⟩ y
    intro u a hu
    by_cases quiet : m a u = u
    · rwa [quiet]
    rcases minimal.2 a u (moves a) quiet with h|h
    · subst u
      obtain ⟨n,hn⟩ := hu
      exact ⟨n+1,congrArg d hn⟩
    · obtain ⟨k,hk⟩ := backward points full lossless a
      obtain ⟨n,hn⟩ := hu
      have reach (j : Nat) : ∃ t, Nat.repeat d t x = Nat.repeat d j u := by
        induction j with
        | zero => exact ⟨n,hn⟩
        | succ j ih =>
          obtain ⟨t,ht⟩ := ih
          exact ⟨t+1,congrArg d ht⟩
      have out : m a u = a := (congrArg (m a) h).trans (minimal.1 a)
      rw [out]
      obtain ⟨t,ht⟩ := reach k
      exact ⟨t,ht.trans ((congrArg (Nat.repeat d k) h).trans hk)⟩

end OperationalNetwork.Inquiry.SelfMotion

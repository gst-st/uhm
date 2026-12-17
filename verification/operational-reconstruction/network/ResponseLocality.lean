import WordGeometry
import ActionLocality
set_option autoImplicit false

/-! Distinguish the support of the scalar response from the support of
the underlying dynamics. In particular an exact overwriting register
cannot carry a nonconstant endpoint response of this order. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int}

/-- The response of the last probe b with and without intervention a.
Under the endpoint test the intervening word and the prior preparation
both disappear. No inverse is required for this part. -/
theorem PairLaw.insert (h : PairLaw q) (l a w b : List A) :
    q (l ++ a ++ w ++ b) - q (l ++ a ++ w) -
    (q (l ++ w ++ b) - q (l ++ w)) = effect q a b := by
  have e := h.left (l ++ a) w b
  rw [h.left l a] at e
  have f := h.left l w b
  unfold effect at *
  omega

def From (U : A → Prop) (x : List A) := ∀ i ∈ x, U i

theorem PairLaw.blocks (h : PairLaw q) (U V : A → Prop) :
    (∀ a b, U a → V b → effect q [a] [b] = 0) ↔
    ∀ x y, From U x → From V y → effect q x y = 0 := by
  constructor
  · intro all x y fromX fromY
    have one (a : A) (ua : U a) : effect q [a] y = 0 := by
      induction y with
      | nil => simp [effect,h.zero]
      | cons b y ih =>
        change effect q [a] ([b] ++ y) = _
        rw [h.right,all _ _ ua (fromY _ (.head _)),Int.zero_add]
        exact ih (fun _ e => fromY _ (.tail _ e))
    induction x with
    | nil => simp [effect,h.zero]
    | cons a x ih =>
      change effect q ([a] ++ x) y = _
      rw [h.left,one _ (fromX _ (.head _)),Int.zero_add]
      exact ih (fun _ e => fromX _ (.tail _ e))
  intro all a b ua vb
  exact all [a] [b] (fun _ e => (List.mem_singleton.mp e).symm ▸ ua)
    (fun _ e => (List.mem_singleton.mp e).symm ▸ vb)

theorem Experiment.singleProbes (h : Experiment q) (x y : List A) :
    (∀ a, effect q x [a] = effect q y [a]) ↔ ∀ z, q (x ++ z) = q (y ++ z) := by
  rw [← h.sameRows]
  constructor
  · intro one t
    induction t with
    | nil => simp [effect,h.zero]
    | cons a t ih =>
      change effect q x ([a] ++ t) = effect q y ([a] ++ t)
      rw [h.right,h.right,one,ih]
  exact fun all a => all [a]

/-- Lower bounded additive functions on a free monoid cannot decrease
from zero. -/
private theorem nonnegativeSum {f : List A → Int} (floor : Int) (safe : ∀ w, floor ≤ f w)
    (add : ∀ x y, f (x ++ y) = f x + f y) (x : List A) : 0 ≤ f x := by
  suffices all : ∀ n : Nat, ∀ w, f w - floor ≤ n → 0 ≤ f x from
    all (f [] - floor).toNat [] (by omega)
  intro n
  induction n with
  | zero =>
    intro w le
    have := safe (x ++ w)
    rw [add] at this
    omega
  | succ n ih =>
    intro w le
    by_cases go : 0 ≤ f x
    · exact go
    exact ih (x ++ w) (by rw [add];omega)

private theorem zeroSum {f : List A → Int} (lo hi : Int) (safe : ∀ w, lo ≤ f w ∧ f w ≤ hi)
    (add : ∀ x y, f (x ++ y) = f x + f y) (x : List A) : f x = 0 := by
  have lower := nonnegativeSum lo (fun w => (safe w).1) add x
  have upper := nonnegativeSum (f := fun t => -f t) (-hi)
    (fun w => by have := (safe w).2; omega) (fun u v => by rw [add]; omega) x
  omega

/-- No eraser or sign assumption. A bounded endpoint instrument cannot
pass the pair law on arbitrarily long repetitions unless it is blind. -/
theorem PairLaw.bounded (h : PairLaw q) (lo hi : Int) (range : ∀ w, lo ≤ q w ∧ q w ≤ hi) :
    ∀ w, q w = 0 := by
  apply zeroSum lo hi range
  intro x y
  have eq := zeroSum (f := effect q x) (lo-q x-hi) (hi-q x-lo)
    (fun w => by have := range (x ++ w); have := range w; unfold effect; constructor <;> omega)
    (h.right x) y
  unfold effect at eq
  omega

/-- An idempotent action is invisible to this response channel in first
position. This conclusion does not need uniform boundedness. -/
theorem PairLaw.idempotent (h : PairLaw q) (a : A) (e : ∀ z, q (a::a::z) = q (a::z))
    (z : List A) : q (a::z) = q z := by
  have drop (w : List A) : effect q [a] w = 0 := by
    have k := h.left [a] [a] w
    simp only [effect,List.cons_append,List.nil_append,e] at k ⊢
    omega
  have first := drop [a]
  have last := drop z
  simp only [effect,List.cons_append,List.nil_append,e] at first last
  omega

open ActionLocality

def endpoint {X I V : Type} (p : Writes X I V) (read : X → Int) (x : X) (w : List (I × V)) :=
  read (play p w x) - read x

theorem writesBlind {X I V : Type} {p : Writes X I V} (laws : Laws p)
    (read : X → Int) (x : X) (pair : PairLaw (endpoint p read x)) (y : X) :
    read y = read x := by
  obtain ⟨w,rfl⟩ := laws.connected x y
  have zero : endpoint p read x w = 0 := by
    induction w with
    | nil => exact pair.zero
    | cons a w ih =>
      obtain ⟨i,v⟩ := a
      exact (pair.idempotent (i,v) (fun z => by simp only [endpoint,play,laws.overwrite]) w).trans ih
  unfold endpoint at zero
  omega

#print axioms PairLaw.blocks
#print axioms Experiment.singleProbes
#print axioms PairLaw.bounded
#print axioms writesBlind
end OperationalNetwork.WordResponse

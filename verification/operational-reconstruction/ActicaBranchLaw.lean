import ActicaBranchCounts
set_option autoImplicit false

/-! The law of the actual two-contact response at every calibrated scale,
including arbitrary nonempty initial reserves and partly drained ports. -/
namespace UHM.BranchLaw
open MathFoundations.Autogeny BranchDriver BranchExecution BranchCounts
open ActionFrequency (Limit hits)
variable (d : Scale) (s : Stock) {k : Nat}

def event (d : Scale) (k : Nat) (z : Int) (s : Stock) : Bool :=
  decide (mixed d k s = some (d.c*z))

theorem test (k : Nat) (z : Int) :
    Realizes k (event d k z) (fun i j => decide (outcome i j = z)) := by
  intro u i j hi hj
  have p : d.c * outcome i j = d.c * z ↔ outcome i j = z :=
    ⟨Int.eq_of_mul_eq_mul_left (Int.ne_of_gt d.pos),congrArg _⟩
  simp [event,reading d k u hi hj,p]

theorem law (ne : s.left ≠ s.right) (hk : k ≤ width s) :
    let h := width s
    Limit tick (event d k 22) s (h-k) (h+h) ∧
    Limit tick (event d k 24) s (k+k) (h+h) ∧
    Limit tick (event d k 26) s (h-k) (h+h) := by
  refine ⟨?_,?_,?_⟩
  · simpa [total,weight,outcome] using probability (test d k 22) s ne hk
  · simpa [total,weight,outcome] using probability (test d k 24) s ne hk
  · simpa [total,weight,outcome] using probability (test d k 26) s ne hk

theorem exactCounts (ne : s.left ≠ s.right) (hk : k ≤ width s) :
    let h := width s
    hits tick (event d k 22) s (h+h) = h-k ∧
    hits tick (event d k 24) s (h+h) = k+k ∧
    hits tick (event d k 26) s (h+h) = h-k := by
  dsimp only
  rw [count (test d k 22) s ne hk,count (test d k 24) s ne hk,count (test d k 26) s ne hk]
  simp [total,weight,outcome]

/-- Every fraction a/p in [0,1] occurs. No search or filtering
of paths or observations is used. -/
theorem allRatios (a p : Nat) (p0 : 0 < p) (bound : a ≤ p) :
    ∃ u : Stock, u.left ≠ u.right ∧ width u = p ∧
      Limit tick (event d a 24) u (a+a) (p+p) := by
  let u : Stock := ⟨p,0,0⟩
  have w : width u = p := by simp [width,u]
  have l := (law d u (by simp [u]; omega) (show a ≤ width u by rwa [w])).2.1
  rw [w] at l
  exact ⟨u,Nat.ne_of_gt p0,w,l⟩

/-- Equal marginal traffic is strictly weaker than independence.
This counts words directly, not calibrated intensity bins. -/
def pairEvent (k : Nat) (i j : Bool) (s : Stock) :=
  decide (pick s = some i ∧ pick (advance k s) = some j)

def portEvent (k : Nat) (b : Bool) (s : Stock) :=
  decide (pick (advance k s) = some b)

theorem marginal (ne : s.left ≠ s.right) (hk : k ≤ width s) (b : Bool) :
    hits tick (portEvent 0 b) s (width s+width s) = width s ∧
    hits tick (portEvent k b) s (width s+width s) = width s := by
  have y : Realizes k (portEvent k b) (fun _ j => decide (j = b)) := by
    intro u i j _ e
    simp [portEvent,e]
  have x : Realizes k (portEvent 0 b) (fun i _ => decide (i = b)) := by
    intro u i j e _
    simp [portEvent,show advance 0 u = u by rfl,e]
  rw [count x s ne hk,count y s ne hk]
  cases b <;> simp [total,weight] <;> (repeat' apply And.intro) <;> omega

theorem joint (ne : s.left ≠ s.right) (hk : k ≤ width s) (i j : Bool) :
    hits tick (pairEvent k i j) s (width s+width s) = if i = j then width s-k else k := by
  have r : Realizes k (pairEvent k i j) (fun x y => decide (x = i ∧ y = j)) := by
    intro u x y e f
    simp [pairEvent,e,f]
  rw [count r s ne hk]
  cases i <;> cases j <;> simp [total,weight]

def Independent (k : Nat) (s : Stock) :=
  let n := width s + width s
  ∀ i j, hits tick (pairEvent k i j) s n * n =
    hits tick (portEvent 0 i) s n * hits tick (portEvent k j) s n

theorem independentIff (ne : s.left ≠ s.right) (hk : k ≤ width s) :
    Independent k s ↔ k+k = width s := by
  have cancel (n : Nat) :
      n*(width s + width s) = width s*width s ↔ n+n = width s := by
    obtain ⟨_,p,_⟩ := phase s ne
    rw [Nat.mul_add,← Nat.add_mul]
    exact ⟨Nat.eq_of_mul_eq_mul_right p,fun e => by rw [e]⟩
  constructor
  · intro ind
    have h := ind true false
    rw [joint s ne hk,(marginal s ne hk true).1,(marginal s ne hk false).2,cancel] at h
    exact h
  · intro e i j
    rw [joint s ne hk,(marginal s ne hk i).1,(marginal s ne hk j).2,cancel]
    split <;> omega

end UHM.BranchLaw

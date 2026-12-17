import CausalGrowth
import CausalRange
import ResponseOrigin
set_option autoImplicit false

/-! Relate an independently run meter to an interaction network.
The network alphabet, meter alphabet, hidden carriers and port type
are independent. A placement must be supplied, not inferred by using
the links themselves as distances. -/
namespace OperationalNetwork.MeasuredCone
open ActionLocality CausalRange WordResponse ResponseOrigin

variable {A B I X Y V : Type} {p : Writes X I V} {f : A → X → X}
  {q : List B → Int} {w : List A} {i j : I}

def CalibratedLinks (p : Writes X I V) (f : A → X → X)
    (τ : A → Nat) (q : List B → Int) (atPort : I → List B) (k : Nat) :=
  ∀ a i j, Link p f a i j → Reached q (k * τ a) (atPort i) (atPort j)

def BoundedFront (p : Writes X I V) (f : A → X → X)
    (τ : A → Nat) (q : List B → Int) (atPort : I → List B) (c : Nat) :=
  ∀ i w j, Signal p f i w j → Near q (c * ticks τ w) (atPort i) (atPort j)

variable {τ : A → Nat} {atPort : I → List B} {k : Nat}

theorem followLinks (links : CalibratedLinks p f τ q atPort k)
    (path : Route p f i w j) :
    Reached q (k * ticks τ w) (atPort i) (atPort j) := by
  induction path with
  | nil => exact ⟨[],Nat.zero_le _,fun z => by rw [List.append_nil]⟩
  | @cons a i j _ w hit _ ih =>
    rw [ticks,List.map_cons,List.sum_cons,Nat.mul_add]
    exact (links a i j hit).join ih

/-- Finite propagation in the measured geometry is equivalent to a
uniform bound on the length of the meter programs for primitive links,
per unit of the independently priced clock. This includes time zero. -/
theorem locality [DecidableEq I] [DecidableEq X] (laws : Laws p)
    (h : WordResponse.Experiment q) (alphabet : List B) (full : ∀ a, a ∈ alphabet)
    (τ : A → Nat) (atPort : I → List B) :
    (∃ k, CalibratedLinks p f τ q atPort k) ↔ (∃ c, BoundedFront p f τ q atPort c) := by
  obtain ⟨v,m,comp⟩ := h.comparison alphabet full
  constructor
  · rintro ⟨K,price⟩
    refine ⟨v*K,?_⟩
    intro i w j signal
    rw [Nat.mul_assoc]
    exact (comp _ _ _).1 (followLinks price (signal_route laws signal))
  rintro ⟨c,front⟩
  refine ⟨m*c,?_⟩
  intro a i j hit
  have one : Signal p f i [a] j := ⟨[([],a)],rfl,hit⟩
  have near := front _ _ _ one
  rw [ticks,List.map_singleton,List.sum_singleton] at near
  rw [Nat.mul_assoc]
  exact (comp _ _ _).2 near

/-- The same source laws predict both growth rates and give the
measurement needed for the locality test. Growth alone supplies no
matching between the two physical systems. -/
theorem reconstruction [DecidableEq I] [DecidableEq X] (laws : Laws p)
    (s : B → Y → Y) (r : Y → Int) (o : Y)
    (back : Returns s r o) (order : Ordered s r o)
    (closed : Closed s r o) (reserve : Storage s r o)
    (alphabet : List B) (full : ∀ a, a ∈ alphabet)
    (τ : A → Nat) (atPort : I → List B) :
    let Q := channel s r o
    ∃ d, d ≤ alphabet.length ∧ Growth Q steps d ∧ Growth Q (ball Q) d ∧
      (∀ e, Growth Q steps e ∨ Growth Q (ball Q) e → e = d) ∧
      ((∃ k, CalibratedLinks p f τ Q atPort k) ↔ (∃ c, BoundedFront p f τ Q atPort c)) := by
  have h := experimentIff.mpr ⟨back,order,closed,reserve⟩
  obtain ⟨bs,_,size,time,dist,unique⟩ := h.dimension alphabet full
  exact ⟨bs.length,size,time,dist,unique,locality laws h alphabet full τ atPort⟩

#print axioms locality
#print axioms reconstruction
end OperationalNetwork.MeasuredCone

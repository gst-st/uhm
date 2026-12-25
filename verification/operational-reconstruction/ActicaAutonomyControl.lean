import ActicaAutonomyPeriod
set_option autoImplicit false

namespace UHM.Autonomy
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open ReceiverFactors
variable {X I Y : Type} (S : System X Unit (Bool × I) Y) (o : X)

/-- Eliminate the lag directly from two observed waits t,u at d,d+1.
The lengths use no periods or hidden states. -/
def code (d t u : Nat) : Bool → Nat
  | false => t + (d+u)*u
  | true => d+1+u + (t+u-1)*(d+t)

theorem learn (live : Active S o) (d t u : Nat)
    (a : Returns S o false (d+t)) (b : Returns S o true t)
    (c : Returns S o false (d+1+u)) (e : Returns S o true u) (i : Bool) :
    Isolates S o i [()] (pulses (code d t u i)) := by
  have pos : 0 < t+u := by
    apply Nat.pos_of_ne_zero
    intro z
    have zt : t = 0 := by omega
    have zu : u = 0 := by omega
    subst t u
    exact live false ((period S o a 1).symm.trans (by rw [Nat.add_comm]; exact c))
  have step : orbit S o i (code d t u i) = orbit S o i 1 ∧
      Returns S o (!i) (code d t u i) := by
    cases i with
    | false =>
      refine ⟨?_,combine S o b (by rw [Nat.mul_comm]; exact again S o e (d+u))⟩
      rw [← period S o c (code d t u false),
        show code d t u false + (d+1+u) = 1+(d+t)+(d+1+u)*u by
          rw [code,show d+1+u=d+u+1 by omega,Nat.succ_mul]; omega]
      exact ((period S o c).multiple u (1+(d+t))).trans (period S o a 1)
    | true =>
      refine ⟨?_,combine S o c (by rw [Nat.mul_comm]; exact again S o a (t+u-1))⟩
      rw [← period S o b (code d t u true),
        show code d t u true+t = 1+u+(t+u)*(d+t) by
          rw [show t+u=(t+u-1)+1 by omega,Nat.succ_mul,code]; omega]
      exact ((period S o (combine S o b e)).multiple (d+t) (1+u)).trans (period S o e 1)
  intro p
  rw [unary p,← cat,show [()] = pulses 1 from rfl,← cat]
  exact ⟨shift S o step.1 _,shift S o step.2 _⟩

/-- Each side can decide from its own current sensor. Whichever
one runs first, the second sees its undisturbed local input. -/
def policy (j : Bool → I) (f : Bool → Y → Bool)
    (len : Bool → Nat) (i : Bool) (p : List Unit) :=
  if f i (S.read (i,j i) (run S p o)) then pulses (len i) else []

theorem feedback (len : Bool → Nat)
    (correct : ∀ i, Isolates S o i [()] (pulses (len i)))
    (j : Bool → I) (f : Bool → Y → Bool) (i : Bool) (p : List Unit) :
    let q := p ++ policy S o j f len i p
    key S o i q = key S o i (if f i (S.read (i,j i) (run S p o)) then p++[()] else p) ∧
      key S o (!i) q = key S o (!i) p ∧
      policy S o j f len (!i) q = policy S o j f len (!i) p := by
  dsimp only [policy]
  cases h : f i (S.read (i,j i) (run S p o))
  · simp only [Bool.false_eq_true,ite_false,List.append_nil]
    exact ⟨trivial,trivial,trivial⟩
  have same : S.read (!i,j (!i)) (run S (p ++ pulses (len i)) o) =
      S.read (!i,j (!i)) (run S p o) := (future S o (!i) _ _).mp (correct i p).2 _ []
  simp only [ite_true,(correct i p).2,same]
  exact ⟨(correct i p).1,trivial,trivial⟩

end UHM.Autonomy

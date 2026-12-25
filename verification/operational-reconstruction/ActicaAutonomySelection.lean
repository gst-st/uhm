import ActicaAutonomyBirth
import ActicaAutonomyControl
set_option autoImplicit false

namespace UHM.AutonomyBirth
open MathFoundations.Autogeny.ActionObservation
open Autonomy ReceiverFactors AutonomyLine
variable {G : Nat → Prop} {k : Nat} {X I Y : Type} [DecidableEq Y]
  (lab : Nat → System X Unit (Bool × I) Y) (o : X) (j : Bool → I) (x : Nat)

/-- Count descendants without postulating a score. -/
theorem four (a b : Lot G k) :
    count (spawn lab o j) x [a,b] = 4 ↔
    contact (lab x) o j (lag a) a.window = true ∧
    contact (lab x) o j (lag b) b.window = true := by
  rw [growth (inherited lab o j)]
  simp only [hits,List.countP_cons,List.countP_nil,success]
  cases contact (lab x) o j (lag a) a.window <;>
    cases contact (lab x) o j (lag b) b.window <;> decide

theorem reveal (a b : Lot G k) (adj : lag b = lag a + 1)
    (det : Detects (lab x) o j) (live : Active (lab x) o)
    (wins : count (spawn lab o j) x [a,b] = 4) :
    Local (lab x) o ∧
    (∃ r, Loop (lab x) o r ∧ Necessity.Size (lab x) o r ∧
      ∀ d, contact (lab x) o j d r = true) ∧
    ∃ t < a.window, ∃ u < b.window,
      stamp (lab x) o j (lag a) a.window = some t ∧
      stamp (lab x) o j (lag b) b.window = some u ∧
      Returns (lab x) o false (lag a+t) ∧ Returns (lab x) o true t ∧
      Returns (lab x) o false (lag b+u) ∧ Returns (lab x) o true u ∧
      ∀ i, Isolates (lab x) o i [()] (pulses (code (lag a) t u i)) := by
  obtain ⟨ha,hb⟩ := (four lab o j x _ _).mp wins
  rw [adj] at hb ⊢
  obtain ⟨loc,r⟩ := emergence _ _ det live ha hb
  obtain ⟨t,p,sa,l,m⟩ := observed _ _ det _ _ ha
  obtain ⟨u,q,sb,n,w⟩ := observed _ _ det _ _ hb
  exact ⟨loc,r,t,p,u,q,sa,sb,l,m,n,w,learn _ _ live _ _ _ l m n w⟩

variable {r : Nat} (det : Detects (lab x) o j) (loop : Loop (lab x) o r)

include det loop in
theorem criterion (a b : Lot G k) (adj : lag b = lag a + 1)
    (ta : r ≤ a.window) (tb : r ≤ b.window) :
    count (spawn lab o j) x [a,b] = 4 ↔ Local (lab x) o := by
  rw [four,adj,within _ _ det loop ta,within _ _ det loop tb,
    ← adjacent _ _ det loop ta (lag a),within _ _ det loop ta,within _ _ det loop ta]

include det loop in
theorem population :
    ∃ g, 0 < g ∧ g ∣ r ∧ (Local (lab x) o ↔ g = 1) ∧
    ∀ es : List (Lot G k), (∀ a ∈ es, r ≤ a.window) →
      count (spawn lab o j) x es = 2 ^ es.countP (fun a => decide (g ∣ lag a)) := by
  obtain ⟨g,p,d,law,loc⟩ := spectrum _ _ det loop
  refine ⟨g,p,d,loc,fun es enough => ?_⟩
  rw [growth (inherited lab o j)]
  apply congrArg (fun v : Nat => 2^v)
  unfold hits
  induction es with
  | nil => rfl
  | cons a es ih =>
    rw [List.countP_cons,List.countP_cons,ih (fun z h => enough z (.tail a h)),success]
    have same : contact (lab x) o j (lag a) a.window = decide (g ∣ lag a) := by
      apply Bool.eq_iff_iff.mpr
      rw [within _ _ det loop (enough a (.head _)),law,decide_eq_true_eq]
    rw [same]

end UHM.AutonomyBirth

import ActicaArrivalDecision
set_option autoImplicit false

/-! Predict a delayed action from a circuit and a return without access
to the launch time. This is an existence theorem for a calibrated writer. -/
namespace UHM.Arrival
open OperationalNetwork.Refinement
variable {X B M R : Type} {T : X → X → Int} {g : TimedNetwork X}

def pair (b c : X) (i : Bool) := if i then b else c
def late [DecidableEq X] (x y : X) (flip : Bool) := if y = x then flip else !flip

theorem swap (T : X → X → Int) (port : B → X) (x y : X) (e : Nat)
    (h : Confusable T port e y x) : Confusable T port e x y := by
  intro i j
  have := h j i
  unfold contrast at *
  omega

theorem two (x y b c : X) (e : Nat) (pos : 0 ≤ contrast T x y b c) :
    Confusable T (pair b c) e x y ↔ contrast T x y b c ≤ 4 * (e : Int) := by
  constructor
  · exact fun h => h true false
  intro h i j
  unfold contrast at *
  cases i <;> cases j <;> simp only [pair,ite_true,ite_false,Bool.false_eq_true] <;> omega

variable [DecidableEq X] [DecidableEq R]

theorem distinguish (x y : X) (ne : y ≠ x) (e : Nat) (hold : M → R)
    (port : B → X) {bs : List B} (full : ∀ i, i ∈ bs) :
    CanAct T port e [x,y] hold (late x) ↔
    ¬ Confusable T port e x y ∧ ∃ i j, hold i ≠ hold j := by
  rw [factor _ _ _ _ _ _ full x]
  constructor
  · rintro ⟨safe,code,read,ok⟩
    have diff : late x x false ≠ late x y false := by simp [late,ne]
    exact ⟨fun h => diff (safe x (by simp) y (by simp) h false), code x,code y,
      fun eq => diff (mustRetain _ _ _ ok x y (by simp) (by simp) eq false)⟩
  rintro ⟨forbid,i,j,distinct⟩
  constructor
  · intro u hu v hv h q
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hu hv
    rcases hu with rfl|rfl <;> rcases hv with rfl|rfl
    · rfl
    · exact False.elim (forbid h)
    · exact False.elim (forbid (swap _ _ _ _ _ h))
    · rfl
  · refine ⟨fun t => if t = x then i else j,fun r q => if r = hold i then q else !q,?_⟩
    intro t _ q
    by_cases h : t = x <;> simp [late,h,Ne.symm distinct]

theorem binary (x y b c : X) (ne : y ≠ x) (e : Nat) (hold : M → R)
    (pos : 0 ≤ contrast T x y b c) :
    CanAct T (pair b c) e [x,y] hold (late x) ↔
    4 * (e : Int) < contrast T x y b c ∧ ∃ i j, hold i ≠ hold j := by
  have full : ∀ i : Bool, i ∈ [true,false] := by decide
  rw [distinguish _ _ ne e hold _ full,two x y b c e pos]
  exact and_congr_left' (by constructor <;> intro h1 <;> omega)

/-- The two calibration trips never use the unknown starting signal of
the test trial. The first departures and the direct return must compose. -/
theorem triangleTest (h : Fits T g) (x y z : X) (ne : y ≠ x) (e : Nat) (hold : M → R) :
    CanAct T (pair y z) e [x,y] hold (late x) ↔
    loop T x z + 4 * (e : Int) < circuit T x y z ∧ ∃ i j, hold i ≠ hold j := by
  obtain ⟨p,k⟩ := predict T x y z
  have pos := nonnegative h x y z
  rw [binary _ _ _ _ ne e hold (by omega), p, k]
  exact and_congr_left' (by constructor <;> intro h1 <;> omega)

theorem endpoints (h : Fits T g) (x y : X) (ne : y ≠ x) (e : Nat) (hold : M → R) :
    CanAct T (pair y x) e [x,y] hold (late x) ↔
    4 * (e : Int) < loop T x y ∧ ∃ i j, hold i ≠ hold j :=
  binary _ _ _ _ ne e hold (geometry h x y x).2.2.1

/-- Independent error bars on the two calibration totals, a sufficient
guarantee even if the errors have unknown correlations. -/
theorem robust (h : Fits T g) (x y z : X) (ne : y ≠ x) (e : Nat) (hold : M → R)
    (lo hi : Int) (low : lo ≤ circuit T x y z - loop T x z)
    (high : circuit T x y z - loop T x z ≤ hi) :
    (4 * (e : Int) < lo → (∃ i j, hold i ≠ hold j) →
       CanAct T (pair y z) e [x,y] hold (late x)) ∧
    (hi ≤ 4 * (e : Int) → ¬ CanAct T (pair y z) e [x,y] hold (late x)) := by
  rw [triangleTest h _ _ _ ne]
  constructor
  · exact fun _ mem => ⟨by omega,mem⟩
  · exact fun _ ok => by have := ok.1; omega

namespace Triangle
def travel (directed : Bool) (i j : Fin 3) : Int :=
  if i = j then 0 else if directed then (if i + 1 = j then 4 else 8) else 6

theorem models (d : Bool) : ∃ g, Fits (travel d) g := by
  rw [reconstruct 0]
  revert d
  decide

theorem indistinguishableReturns :
    (∀ x y, loop (travel false) x y = loop (travel true) x y) ∧
    circuit (travel false) 0 1 2 = 18 ∧ circuit (travel true) 0 1 2 = 12 ∧
    contrast (travel false) 0 1 1 2 = 6 ∧ contrast (travel true) 0 1 1 2 = 0 := by decide

def trial (d : Bool) (z : Fin 3) (e : Nat) (hold : Bool → Bool) :=
  CanAct (travel d) (pair 1 z) e [0,1] hold (late 0)

theorem controls :
    trial false 2 1 id ∧ ¬ trial true 2 0 id ∧ ¬ trial false 2 2 id ∧
    (∀ d, trial d 0 1 id ∧ ¬ trial d 0 1 (fun _ => false)) := by
  have test (d) (z : Fin 3) (e : Nat) (hold : Bool → Bool) :
      trial d z e hold ↔ loop (travel d) 0 z + 4 * (e : Int) < circuit (travel d) 0 1 z ∧
        ∃ i j, hold i ≠ hold j := by
    obtain ⟨g,h⟩ := models d
    exact triangleTest h 0 1 z (by decide) e hold
  simp only [test]
  decide

end Triangle
end UHM.Arrival

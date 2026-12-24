import ActicaPredictCount
import ActicaReachReturn
set_option autoImplicit false

/-! Reproduction with the record of a run, without a finite graph,
a route oracle, a stored initial state or a uniform reset command. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {V : Type} (g : V → V → Bool) (s d : V) [DecidableEq V]

/-- Replay a trace of the propagation of ones, now sending zeros.
Copies whose original source was zero are skipped. -/
def sweep : State V → List (Cmd g) → List (Cmd g)
  | _, [] => []
  | x, .write b :: p => .write false :: sweep (step g s (.write b) x) p
  | x, .copy i j e :: p =>
    let rest := sweep (step g s (.copy i j e) x) p
    if x i then .copy i j e :: rest else rest

theorem cost (p : List (Cmd g)) (x : State V) : (sweep g s x p).length ≤ p.length := by
  induction p generalizing x with
  | nil => exact Nat.le_refl _
  | cons a p ih =>
    have h := ih (step g s a x)
    cases a with
    | write => exact Nat.succ_le_succ h
    | copy i j e =>
      simp only [sweep]
      split
      · exact Nat.succ_le_succ h
      exact Nat.le_succ_of_le h

private theorem disjoint (p : List (Cmd g)) (x y : State V)
    (sep : ∀ i, y i = true → x i = false) (i : V)
    (on : fire g s d (sweep g s x p) y i = true) :
    y i = true ∧ fire g s d p x i = false := by
  induction p generalizing x y with
  | nil => exact ⟨on,sep _ on⟩
  | cons a p ih =>
    have advance (z : State V) (inc : ∀ j, z j = true →
        y j = true ∧ step g s a x j = false)
        (hit : fire g s d (sweep g s (step g s a x) p) z i = true) :
        y i = true ∧ fire g s d p (step g s a x) i = false := by
      obtain ⟨u,v⟩ := ih _ z (fun j h => (inc j h).2) hit
      exact ⟨(inc i u).1,v⟩
    cases a with
    | write b =>
      refine advance (put y s false) ?_ on
      intro j h
      by_cases m : j = s
      · simp [put,m] at h
      simpa only [step,put,ite_eq_right m] using
        (show y j = true ∧ x j = false from ⟨by simpa [put,m] using h,sep _ (by simpa [put,m] using h)⟩)
    | copy u v e =>
      cases b : x u with
      | false =>
        simp only [sweep,b,Bool.false_eq_true,ite_false] at on
        refine advance y ?_ on
        intro j h
        exact ⟨h,by by_cases m : j = v <;> simp [step,put,m,b,sep j h]⟩
      | true =>
        simp only [sweep,b,ite_true] at on
        refine advance (put y v (y u)) ?_ on
        intro j h
        by_cases m : j = v
        · have t : y u = true := by simpa [put,m] using h
          exact False.elim (Bool.false_ne_true ((sep u t).symm.trans b))
        have t : y j = true := by simpa [put,m] using h
        exact ⟨t,by simp [step,put,m,sep _ t]⟩

theorem erase (p : List (Cmd g)) : fire g s d (p ++ sweep g s blank p) blank = blank := by
  unfold fire
  rw [append]
  funext i
  apply Bool.eq_false_iff.mpr
  intro on
  obtain ⟨a,b⟩ := disjoint g s d p blank (fire g s d p blank) (fun _ _ => rfl) i on
  exact Bool.false_ne_true (b.symm.trans a)

theorem returns : ReachReturn.Returns (lab g s d) blank := by
  rintro _ ⟨p,rfl⟩
  exact ⟨sweep g s blank p,(append _ _ _ _).symm.trans (erase g s d p)⟩

theorem classReset :
    ReachReturn.Reset (ReachReturn.classes (lab g s d) blank) (key g s d []) ↔
      Bounded g s d := by
  rw [← finiteIff,resetIff]
  constructor
  · rintro ⟨w,r⟩
    refine ⟨w,fun p => ?_⟩
    exact (ReachReturn.classRun _ _ p w).symm.trans
      (r _ ⟨p,ReachReturn.classRun _ _ [] p⟩)
  rintro ⟨w,r⟩
  exact ⟨w,fun k _ => Quotient.inductionOn k fun p =>
    (ReachReturn.classRun _ _ p w).trans (r p)⟩

end UHM.PredictWire

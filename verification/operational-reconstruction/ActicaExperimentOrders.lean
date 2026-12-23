import ActicaExperimentOrder
import ActicaExperimentSource
set_option autoImplicit false

/-! Sufficient order diversity and the obstruction to replacing it by
simple recurrence of both edges. -/
namespace UHM.SelfExperiment.Order
open ContactTransport OrbitSupport
variable {X : Type} {L : X → X → X} {tape : Nat → Bool}

theorem total (law : Law L) (p : Three X) (w : List Bool) : whole L (play L p w) = whole L p := by
  induction w generalizing p with
  | nil => rfl
  | cons e w ih =>
    change whole L (play L (touch L p e) w) = _
    rw [ih]
    cases e
    · exact (conserved law p).1
    · exact (conserved law p).2

variable [DecidableEq X] {a b : X}

theorem visit (xs : List X) (full : ∀ x, x ∈ xs) (law : Law L) (many : Rich tape)
    (p : Three X) (n : Nat) (w : List Bool) (t : Nat) :
    ∃ u : List Bool, t ≤ u.length ∧ Starts tape (u ++ w) ∧ play L p u = sample L p n := by
  let triples := xs.flatMap fun r => xs.flatMap fun x => xs.map fun z => (r,x,z)
  have cover : ∀ q : Three X, q ∈ triples := by
    rintro ⟨r,x,z⟩
    exact List.mem_flatMap.mpr ⟨r,full _,List.mem_flatMap.mpr
      ⟨x,full _,List.mem_map.mpr ⟨z,full _,rfl⟩⟩⟩
  let pre := (List.replicate (2*n) pass).flatten
  obtain ⟨u,late,hit,eq⟩ := recover law triples cover many p (pre ++ w) t
  exact ⟨u++pre,by simp;omega,by rwa [List.append_assoc],by rw [join,eq]; exact passes _ _ _⟩

/-- Actual four contacts and their following retest, arbitrarily late,
with no designated initial equality or phase in the stream. -/
theorem actualTrial (xs : List X) (full : ∀ x, x ∈ xs) (ne : a ≠ b)
    (obs : ActicaOrbit.Observable L a b) (r : X) (many : Rich tape) (t : Nat) :
    ∃ u : List Bool, t ≤ u.length ∧ Starts tape (u ++ (pass ++ [false])) ∧
      let p := play L (r,a,b) u
      let q := sweep L p
      Gain L p ∧ L (left L q).2.1 ≠ L (L p.2.1 q.1) := by
  obtain ⟨faith,e,_⟩ := (ActicaOrbit.entrance xs full ne).mp obs
  have g : Chain L a b := ⟨e.toLaw,faith,ne,obs.2.2.2.1,obs.2.2.2.2⟩
  obtain ⟨_,_,_,m,_,_,scan⟩ := born xs full ne obs
  obtain ⟨n,_,event⟩ := spontaneous g r (scan r)
  obtain ⟨u,lt,hit,eq⟩ := visit xs full g.law many (r,a,b) n (pass ++ [false]) t
  exact ⟨u,lt,hit,by rw [eq]; exact event⟩

end UHM.SelfExperiment.Order

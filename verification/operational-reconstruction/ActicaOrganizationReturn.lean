import ActicaOrganizationClock
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {t : X} {q d : X × X} {n : Nat}

theorem interchange (h : Flat L) (p q : X × X) (x : X) (i j : Nat) :
    run L p (run L q x j) i = run L q (run L p x i) j := by
  induction i with
  | zero => rfl
  | succ i ih =>
    change effect L p (run L p _ i) = run L q (effect L p (run L p x i)) j
    rw [ih]
    exact playAlong h [p] q _ j

theorem constant (h : Flat L) (v : Visits L d t) {i j : Nat}
    (hit : run L q t i = run L q t j) (x : X) :
    run L q x i = run L q x j := by
  obtain ⟨k,rfl⟩ := v x
  rw [interchange h q d _ i k,interchange h q d _ j k,hit]

theorem synchronize (h : Flat L) (v : Visits L d t)
    (clock : Period L d n) (q : X × X) (x : X) : run L q x n = x := by
  obtain ⟨i,eq⟩ := v (effect L q t)
  have linear (u : X) : effect L q u = run L d u i := by
    obtain ⟨k,rfl⟩ := v u
    rw [interchange h d d t i k,eq]
    exact playAlong h [q] d _ k
  have rep (k : Nat) : run L q x k = run L d x (i*k) := by
    induction k with
    | zero => rw [Nat.mul_zero]; rfl
    | succ k ih =>
      rw [Nat.mul_succ,later d x,← ih]
      exact linear _
  rw [rep,clock.reduce,Nat.mul_mod_left]
  rfl

def bell (L : X → X → X) (lamp : X → Bool) (t : X) (q : X × X) :=
  earliest fun i => lamp (run L q t i)

theorem measure {lamp : X → Bool} (b : Bench L lamp t)
    (h : Flat L) (all : ∀ x, Visits L d x) {fuel : Nat}
    (hit : bell L lamp t q fuel = some n) : Period L q n := by
  have cert := firstResult (fun i => lamp (run L q t i)) fuel
  unfold bell at hit
  rw [hit] at cert
  have back : run L q t n = t := b.single _ _ cert.2.2.1 b.on
  refine ⟨cert.1,constant h (all t) (q := q) (j := 0) back,?_⟩
  intro x i j hi hj eq
  have no (i j : Nat) (lt : i < j) (small : j < n)
      (same : run L q x i = run L q x j) : False := by
    have z : run L q x (j-i) = x := by
      apply ContactTrace.Panel.cancelSteps ((b.law.cancel q.2).comp (b.law.cancel q.1)) i
      change run L q (run L q x (j-i)) i = run L q x i
      rw [← later,Nat.sub_add_cancel (by omega),same]
    have off := cert.2.2.2 (j-i) (by omega) (by omega)
    rw [constant h (all x) (q := q) (j := 0) z t] at off
    exact Bool.noConfusion (b.on.symm.trans off)
  exact Nat.le_antisymm (Nat.le_of_not_gt fun lt => no j i lt hi eq.symm)
    (Nat.le_of_not_gt fun lt => no i j lt hj eq)

theorem audible {lamp : X → Bool} (b : Bench L lamp t) (o : Odd L) (q : X × X) :
    ∃ fuel n, bell L lamp t q fuel = some n := by
  obtain ⟨k,e⟩ := o [q]
  let fuel := 2*k+1
  have cert := firstResult (fun i => lamp (run L q t i)) fuel
  refine ⟨fuel,?_⟩
  unfold bell
  cases hit : earliest (fun i => lamp (run L q t i)) fuel with
  | some i => exact ⟨i,rfl⟩
  | none =>
    rw [hit] at cert
    have off := cert fuel (Nat.succ_pos _) (Nat.le_refl _)
    have eq : run L q t fuel = t := e t
    rw [eq,b.on] at off
    contradiction

end UHM.Organization

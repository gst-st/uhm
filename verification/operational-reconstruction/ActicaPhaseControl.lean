import ActicaPhaseOrigin
set_option autoImplicit false

/-! Rephase the source by forward iteration. A refusal means that no
future starting point can meet the requests, even with unbounded wait. -/
namespace UHM.PhaseControl
open BondTree PhaseRequests PhaseCriterion PhaseOrigin SingleContact
open ControlOrder ControlBit ControlNetwork ContactField

variable {X : Type} {F : X → X} {x : X} {b : X → Bool} {n : Nat}

def Realizes (F : X → X) (b : X → Bool) (q : Samples n) (y : X) :=
  ∀ i, q i = true → b (Nat.repeat F i.val y) = true

def schedule (F : X → X) (x : X) (b : X → Bool) (q : Samples n) :=
  first (read F x b) q

theorem realize (F : X → X) (x : X) (b : X → Bool) (q : Samples n) (t : Nat) :
    Realizes F b q (Nat.repeat F t x) ↔ Below q (row (read F x b) t) := by
  simp only [Realizes,Below,row,PhaseOrigin.read,PhaseOrigin.compose]

theorem execute (q : Samples n) (t : Nat) :
    schedule F x b q = some t ↔ t < n ∧ Realizes F b q (Nat.repeat F t x) ∧
      ∀ j < t, ¬ Realizes F b q (Nat.repeat F j x) := by
  simp only [schedule,earliest,realize]

theorem refusal (h : Returns F x n) (b : X → Bool) (q : Samples n) :
    schedule F x b q = none ↔ ∀ t, ¬ Realizes F b q (Nat.repeat F t x) := by
  have e := complete h.1 (period h b) q
  rw [← not_exists]
  simp only [realize]
  rw [← e]
  simp [allowed,schedule]

/-- Every offset can be served on its own. With a separate starting
point for each request even the all-on demand would pass. -/
theorem separate_starts (h : Returns F x n) (on : 0 < weight n (read F x b)) (i : Fin n) :
    ∃ t < n, b (Nat.repeat F i.val (Nat.repeat F t x)) = true := by
  obtain ⟨t,lt,p⟩ := (admission _ _).mp (single (period h b) on i)
  exact ⟨t,lt,((realize F x b _ t).mpr p) i (by simp [atom])⟩

/-- A pair of input requests differing in just one exterior bit.
Both are individually realizable. Reallocating the same request succeeds
on the first and can never succeed on the second. -/
def Distinction (F : X → X) (x : X) (b : X → Bool) (e : Edge (Fin n))
    (q : Samples n) (k : Fin n) :=
  Outside e k ∧ q k = false ∧
    (∃ t, Realizes F b q (Nat.repeat F t x)) ∧
    (∃ t, Realizes F b (exchange e q) (Nat.repeat F t x)) ∧
    (∃ t, Realizes F b (toggle q k) (Nat.repeat F t x)) ∧
    ∀ t, ¬ Realizes F b (exchange e (toggle q k)) (Nat.repeat F t x)

theorem fork (h : Returns F x n) (b : X → Bool) (e : Edge (Fin n)) (q : Samples n) (k : Fin n) :
    Distinction F x b e q k ↔ Fork (allowed (read F x b)) e q k := by
  have ok (p : Samples n) :
      (∃ t, Realizes F b p (Nat.repeat F t x)) ↔ allowed (read F x b) p = true := by
    simp only [realize,complete h.1 (period h b)]
  rw [Distinction,← not_exists,ok,ok,ok,ok]
  simp [Fork]

theorem boundary (h : Returns F x n) (b : X → Bool) {es : List (Edge (Fin n))}
    (conn : Connected es) :
    (∃ e ∈ es, ∃ q k, Distinction F x b e q k) ↔
      2 ≤ weight n (read F x b) ∧ weight n (read F x b) + 2 ≤ n := by
  simp only [fork h,← PhaseCriterion.criterion h.1 (period h b)]
  constructor
  · rintro ⟨e,mem,q,k,p⟩
    exact (ControlNetwork.edge (List.nodup_finRange n) List.mem_finRange conn).mpr
      ⟨e,mem,toggle q k,p.2.2.2.2.1,p.2.2.2.2.2⟩
  intro mix
  have lo := ((PhaseCriterion.criterion h.1 (period h b)).mp mix).1
  exact (ControlNetwork.criterion (List.nodup_finRange n) List.mem_finRange conn
    (down _) (single (period h b) (Nat.lt_of_lt_of_le (by decide : 0 < 2) lo))).mp mix

end UHM.PhaseControl

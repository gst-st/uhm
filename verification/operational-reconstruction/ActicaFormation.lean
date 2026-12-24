import ActicaRebuilt
set_option autoImplicit false

/-! The seed z evolves on its own. The reference x specifies the mode
to test, never an instruction. Even the start of the test is computed.
The metering assumptions imply predictive completeness. -/
namespace UHM.Formation
open ExistenceLaw Regeneration SelfSupply Rebuilt StockCircuit
variable {d : Nat} {X : Type} (P : Source X d) (M : Meter d) (x z : X)

theorem determined (h : Checked P M) : Complete P := by
  intro u v same
  funext i
  have a := h.balance u i
  rw [same] at a
  exact Nat.add_right_cancel (a.trans (h.balance v i).symm)

theorem finitePrefix (h : Checked P M) (n : Nat) :
    ∃ t, t < stop P z ∧ stock P z t = stock P z n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases early : n < stop P z
    · exact ⟨n,early,rfl⟩
    obtain ⟨k,eq⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_gt early)
    have lt := (found P z).1
    obtain ⟨t,b,e⟩ := ih (start P z + k) (by omega)
    refine ⟨t,b,e.trans ?_⟩
    rw [eq]
    exact transport P z (determined P M h) (by
      have r := returned P z (closed P z (account P M z h))
      rwa [span,Nat.add_sub_of_le (Nat.le_of_lt lt)] at r) k

/-- A finite observation of the freely evolving seed, including one
reference lap after a candidate entry. All transfers are inspected. -/
def test (t : Nat) : Bool :=
  decide (∀ i, stock P z t i = need P M x i) &&
  (List.range (span P x)).all fun k =>
    let s := stock P z (t+k)
    let r := stock P x (start P x+k)
    decide (∀ i j, M.move s i j = M.move r i j) &&
    decide (∀ i, M.leak s i = M.leak r i)

def admits := (List.range (stop P z)).any (test P M x z)

theorem spec (t : Nat) :
    test P M x z t = true ↔ stock P z t = need P M x ∧ Matches P M x z t := by
  simp only [test,Bool.and_eq_true,decide_eq_true_eq,List.all_eq_true,List.mem_range]
  constructor
  · rintro ⟨a,b⟩
    exact ⟨funext a,fun k lt => ⟨funext fun i => funext ((b k lt).1 i),funext (b k lt).2⟩⟩
  · rintro ⟨a,b⟩
    exact ⟨congrFun a,fun k lt =>
      ⟨fun i j => congrFun (congrFun (b k lt).1 i) j,congrFun (b k lt).2⟩⟩

theorem atTime (h : Checked P M) (s : selects P x = true) (t : Nat) :
    test P M x z t = true ↔ Regenerates P M x (state P z t) := by
  rw [spec,criterion P M x _ (determined P M h) h s]
  simp only [Matches,Nat.zero_add,stock,shift P z t]

/-- Finite decision of eventual autonomous formation, even when the
underlying carrier is infinite. No preparability oracle for m. -/
theorem decision (h : Checked P M) (s : selects P x = true) :
    admits P M x z = true ↔ ∃ n, Regenerates P M x (state P z n) := by
  simp only [admits,List.any_eq_true,List.mem_range]
  constructor
  · rintro ⟨t,_,pass⟩
    exact ⟨t,(atTime P M x z h s t).mp pass⟩
  · rintro ⟨n,regen⟩
    obtain ⟨t,b,e⟩ := finitePrefix P M z h n
    obtain ⟨min,lap⟩ := (spec P M x z n).mp ((atTime P M x z h s n).mpr regen)
    refine ⟨t,b,(spec P M x z t).mpr ⟨e.trans min,?_⟩⟩
    intro k lt
    rw [transport P z (determined P M h) e k]
    exact lap k lt

/-- Exact start-up price, counting the initial transient once. -/
theorem price (h : Checked P M) {n : Nat} (hit : test P M x z n = true) :
    sum (need P M x) + sum (waste P M z 0 n) = sum (P.read z) := by
  have a := congrArg sum (funext (ledger P M z h 0 n))
  simp only [Nat.zero_add,sumAdd,(spec P M x z n).mp hit |>.1] at a
  rw [transpose (total P M z 0 n)] at a
  change _ = sum (stock P z 0)
  omega

/-- Every unit required at a previously empty port had to arrive.
A self-transfer counts at both ends and cannot fund this deficit. -/
theorem inflow (h : Checked P M) {n : Nat} (hit : test P M x z n = true)
    (i : Fin d) (empty : P.read z i = 0) :
    sum (fun j => total P M z 0 n j i) =
      need P M x i + sum (total P M z 0 n i) + waste P M z 0 n i := by
  have a := ledger P M z h 0 n i
  have e : stock P z 0 i = 0 := empty
  rw [Nat.zero_add,(spec P M x z n).mp hit |>.1,e,Nat.zero_add] at a
  exact a.symm

/-- A fully renewed mode may emerge in initially empty working
ports. In that case a different port necessarily funded its onset. -/
theorem origin (h : Checked P M) (s : selects P x = true)
    (empty : ∀ i, 0 < need P M x i → P.read z i = 0)
    (formed : ∃ n, Regenerates P M x (state P z n)) :
    (∃ j, 0 < P.read z j ∧ need P M x j = 0) ∧
    ∃ t, 0 < t ∧ t < stop P z ∧
      sum (need P M x) + sum (waste P M z 0 t) = sum (P.read z) ∧
      ∀ i, 0 < need P M x i →
        sum (total P M z 0 t i) < sum (fun j => total P M z 0 t j i) := by
  have ok := (decision P M x z h s).mpr formed
  simp only [admits,List.any_eq_true,List.mem_range] at ok
  obtain ⟨t,lt,pass⟩ := ok
  have cost := price P M x z h pass
  obtain ⟨i,pos⟩ := activeNeed P M x (determined P M h) h s
  constructor
  · by_cases existsStock : ∀ j, P.read z j = 0
    · rw [funext existsStock,sumZero] at cost
      have zero : (fun _ => 0) = need P M x :=
        totalExact (fun _ => Nat.zero_le _) (by rw [sumZero]; omega)
      exact False.elim ((Nat.ne_of_gt pos) (congrFun zero i).symm)
    obtain ⟨j,hj⟩ := Decidable.not_forall.mp existsStock
    exact ⟨j,Nat.pos_of_ne_zero hj,Nat.eq_zero_of_not_pos fun p => hj (empty j p)⟩
  · have late : 0 < t := by
      apply Nat.pos_of_ne_zero
      intro e
      subst t
      have a : P.read z i = need P M x i := congrFun ((spec P M x z 0).mp pass).1 i
      exact (Nat.ne_of_gt pos) (a.symm.trans (empty i pos))
    refine ⟨t,late,lt,cost,fun j p => ?_⟩
    rw [inflow P M x z h pass j (empty j p)]
    omega

end UHM.Formation

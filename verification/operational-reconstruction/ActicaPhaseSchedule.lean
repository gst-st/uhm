import ActicaPhaseWeights
import ActicaReturnPace
import ActicaReturnRepair
set_option autoImplicit false

/-! From a fixed, possibly noisy instrument to actual executable
actions. No oracle for the initial phase. Between checkpoints the
receiver may wait through an unobserved return. -/
namespace UHM.ActicaPhaseSchedule
open OperationalNetwork.Actica.Autonomy
open ContactTransport ActicaReturnControls ActicaReturnRepair ActicaPhaseWeights

variable {X R : Type} {L : X → X → X} {a b : X} {p : Nat}

/-- After a miss, complete the previous whole cycle before aiming
for the next candidate. This realizes any order of test phases. -/
def plan (a : X) (p : Nat) (debt : Nat) : List (Fin (p-1)) → List (List X)
  | [] => []
  | i :: is => List.replicate (debt + (p-(i.val+1))) a :: plan a p (i.val+1) is

theorem length (a : X) (k : Nat) (targets : List (Fin (p-1))) :
    (plan a p k targets).length = targets.length := by
  induction targets generalizing k with
  | nil => rfl
  | cons i is ih => rw [plan,List.length_cons,ih,List.length_cons]

private theorem aimed (law : Law L) (first : First L a b p) (i j : Fin (p-1)) :
    L (run (L a) (i.val+1+(p-(j.val+1))) b) = L b ↔ i = j := by
  have hit : L (run (L a) (j.val+1+(p-(j.val+1))) b) = L b := by
    rw [show j.val+1+(p-(j.val+1)) = p by omega]
    exact first.2.1
  refine ⟨fun eq => ?_,by rintro rfl; exact hit⟩
  apply distinct law first
  apply cancelWord law (List.replicate (p-(j.val+1)) a)
  rw [repeatActor,repeatActor,← append,← append]
  exact eq.trans hit.symm

theorem serves (law : Law L) (first : First L a b p)
    (i : Fin (p-1)) (targets : List (Fin (p-1))) :
    Hits L b (plan a p 0 targets) (run (L a) (i.val+1) b) ↔ i ∈ targets := by
  suffices ∀ t k j : Nat, t+k = p*j →
      (Hits L b (plan a p k targets) (run (L a) (t+(i.val+1)) b) ↔ i ∈ targets) by
    simpa only [Nat.zero_add] using this 0 0 0 (by simp)
  induction targets with
  | nil => simp [plan, Hits]
  | cons z zs ih =>
    intro t k j debt
    rw [plan,Hits,repeatActor,← append,List.mem_cons]
    have e : t+(i.val+1)+(k+(p-(z.val+1))) = p*j+(i.val+1+(p-(z.val+1))) := by omega
    rw [e,ActicaReturnPace.shifted law first,aimed law first]
    have f : p*j+(i.val+1+(p-(z.val+1))) = p*j+(p-(z.val+1))+(i.val+1) := by omega
    rw [f,ih _ _ (j+1) (by rw [Nat.mul_succ]; omega)]
    by_cases h : i = z
    · exact ⟨fun _ => .inl h, fun _ => .inl h⟩
    · have miss := mt (aimed law first i z).mp h
      simp [h,miss]

/-- Every successful subset is bounded for arbitrary words of actors. -/
theorem fit (law : Law L) (first : First L a b p) (ws : List (List X))
    (chosen : List (Fin (p-1))) (nd : chosen.Nodup)
    (hits : ∀ i ∈ chosen, Hits L b ws (run (L a) (i.val+1) b)) :
    chosen.length ≤ ws.length := by
  let R := fun (i : Fin (p-1)) w => L (play L w (run (L a) (i.val+1) b)) = L b
  rw [← count ws]
  exact capacity R (fun _ _ w hi hj =>
    distinct law first (cancelWord law w (hi.trans hj.symm))) chosen _ nd
    (fun i h => covered (hits i h))

/-- Each sensor symbol has its own plan. Even a declaration of just
some of the successes is bounded. The top score itself is obtained
by the schedules below, with exactly the indicated success sets. -/
theorem optimum (law : Law L) (first : First L a b p) (symbols : List R)
    (w : R → Fin (p-1) → Nat) (q : Nat) :
    let all := List.finRange (p-1)
    let bestSet := fun r => select (w r) q all
    (∀ r, (plan a p 0 (bestSet r)).length ≤ q ∧
      ∀ i, Hits L b (plan a p 0 (bestSet r)) (run (L a) (i.val+1) b) ↔ i ∈ bestSet r) ∧
    ∀ (other : R → List (List X)) (good : R → List (Fin (p-1))),
      (∀ r, (other r).length ≤ q ∧ (good r).Nodup ∧
        ∀ i ∈ good r, Hits L b (other r) (run (L a) (i.val+1) b)) →
      mass (fun r => mass (w r) (good r)) symbols ≤ score symbols all w q := by
  intro all bestSet
  constructor
  · intro r
    rw [length]
    exact ⟨(eligible (List.nodup_finRange _) _ _).2.2,fun i => serves law first i _⟩
  · intro other good ok
    apply table symbols w (fun _ => q) good
    intro r
    obtain ⟨size,nd,hits⟩ := ok r
    exact ⟨nd,fun i _ => List.mem_finRange i,Nat.le_trans (fit law first _ _ nd hits) size⟩

end UHM.ActicaPhaseSchedule

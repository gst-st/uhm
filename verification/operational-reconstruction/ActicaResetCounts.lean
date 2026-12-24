import ActicaSharedClock
set_option autoImplicit false

/-! One independent forward test per port, one reverse test for the
whole device. No reserve, discrepancy bound, or debit computed from
the desired proportions is supplied to the count theorem. -/
namespace UHM.SharedClock
open ResetBoundary ResetCircuit DelayPair ContactObservation PhaseFrame BornChannel BornTransfer
open OperationalNetwork.SevenReadout (G sq total sumAdd sumScale sumScaleRight)

variable {L : Type} [DecidableEq L]

theorem tight (ls : List L) (ports : Ports ls) (f g : L → Int)
    (each : ∀ i, f i ≤ g i) (back : total ls g ≤ total ls f) (i : L) : f i = g i := by
  have mono (a b : L → Int) (le : ∀ j, a j ≤ b j) (xs : List L) :
      total xs a ≤ total xs b := by
    induction xs with
    | nil => exact Int.le_refl _
    | cons j ys ih => exact Int.add_le_add (le j) ih
  apply Int.le_antisymm (each i)
  apply Int.le_of_not_gt
  intro strict
  have le (j : L) : f j + (if i = j then 1 else 0) ≤ g j := by
    by_cases e : i = j
    · subst j; rw [ite_eq_left rfl]; omega
    · rw [ite_eq_right e,Int.add_zero]; exact each j
  have q := mono _ _ le ls
  rw [sumAdd,ports] at q
  omega

variable {X I Y : Type} [DecidableEq I] [DecidableEq (I → X)]
    (z : X) (D : X → X → X) (gs : List (Gate X I)) (o : I → X) (loc : Local D)
    (r : Carrier z D gs o × Carrier z D gs o → Int)

local notation "W" => meter z D gs o loc r

theorem born {b : Nat} (B : Bank X I b) (hb : 1 < b) (h : Calibrate z D gs o loc r B)
    (ls : List L) (ports : Ports ls) (a : L → G)
    (s : Recorder Y L) (y : Y) (n : Nat) (pos : 0 < n)
    (each : ∀ i, Service B z D (n * W (a i)) (count s y n i * s.packet))
    (back : Service B z D (n * s.packet) (n * total ls (fun i => W (a i)))) :
    s.packet = total ls (fun i => W (a i)) ∧
    ∀ i, count s y n i * total ls (fun j => sq (a j)) = n * sq (a i) := by
  have t := law z D gs o loc r hb h
  let f := fun i => count s y n i * s.packet
  let g := fun i => (n : Int) * W (a i)
  have sum : total ls f = (n : Int)*s.packet := by
    unfold f
    rw [sumScaleRight,partition s y ls ports]
  have eq := tight ls ports f g (fun i => cost z D loc hb (each i)) (by
    unfold g
    rw [sumScale,sum]
    exact cost z D loc hb back)
  have packet : s.packet = total ls (fun i => W (a i)) := by
    apply Int.eq_of_mul_eq_mul_left (show (n : Int) ≠ 0 by omega)
    rw [← sum,funext eq]
    exact sumScale _ _ _
  refine ⟨packet,fun i => ?_⟩
  have e := eq i
  unfold f g at e
  rw [packet,show (fun j => W (a j)) = (fun j => W unit * sq (a j))
        from funext fun j => square W t (a j),
      sumScale,Int.mul_left_comm,square W t (a i),Int.mul_left_comm (n : Int)] at e
  exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt t.2.1) e

end UHM.SharedClock

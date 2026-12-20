import ActicaTransmission
set_option autoImplicit false

/-! Compare two populations *executed* in the same schedule, one
starting with two neighboring commands and one with equal commands.
Prove the contribution test without a prescribed transmission rate. -/
namespace UHM.Source.Feedback.Transmission
open OperationalNetwork.Inquiry.Brood Stream

structure Trial where
  start : Nat
  visits : Schedule

namespace Trial
variable (e : Trial)

def rate (f : Nat → Visit → Nat) (t : Nat) := rows (e.start+t) (e.visits t) f
abbrev B := e.rate common
abbrev D := e.rate missed
abbrev A := e.rate sent

def cohort := population e.visits e.start (fresh e.start)
def size (t : Nat) := (e.cohort t).length
def kept (t : Nat) := distinct (e.cohort t)
def control (t : Nat) := (population e.visits e.start (e.start,e.start) t).length

theorem balance (t : Nat) :
    e.size (t+1) = e.B t * e.size t + e.D t * e.kept t ∧
    e.kept (t+1) = e.A t * e.kept t :=
  counts (valid _ _ _ _ (show band e.start (fresh e.start) by simp [band,fresh])) _

theorem paired (t : Nat) :
    e.control t = count e.B 0 t ∧
    distinct (population e.visits e.start (e.start,e.start) t) = 0 := by
  induction t with
  | zero => simp [control,count,population,distinct,gain]
  | succ t ih =>
    obtain ⟨h,g⟩ := counts (valid e.visits e.start t _
      (show band e.start (e.start,e.start) by simp [band])) (e.visits t)
    rw [ih.2,Nat.mul_zero,Nat.add_zero] at h
    rw [ih.2,Nat.mul_zero] at g
    refine ⟨?_,g⟩
    rw [count,Nat.zero_add,← ih.1,Nat.mul_comm]
    exact h

theorem kept_count (t : Nat) : e.kept t = count e.A 0 t := by
  induction t with
  | zero => simp [kept,cohort,population,distinct,initial_gain,count]
  | succ t ih => rw [(e.balance t).2,count,Nat.zero_add,ih,Nat.mul_comm]

theorem access (t : Nat) : 0 < e.B t ↔ e.visits t ≠ [] := by
  unfold B rate rows
  cases e.visits t with
  | nil => simp
  | cons v vs => simp [common]; omega

theorem reachable (t : Nat) (h : ∀ i, 0 < e.B i) : 0 < e.size t := by
  induction t with
  | zero => exact Nat.zero_lt_one
  | succ t ih =>
    rw [(e.balance t).1]
    exact Nat.lt_of_lt_of_le (Nat.mul_pos (h t) ih) (Nat.le_add_right _ _)

def ordinary (t : Nat) := e.B t * e.size t
def extraBirths (t : Nat) := e.D t * e.kept t
abbrev Advantage := Prevails e.size e.control

theorem nonempty (win : e.Advantage) (t : Nat) : 0 < e.size t := by
  apply Nat.pos_of_ne_zero
  intro empty
  have stop : e.cohort t = [] := List.length_eq_zero_iff.mp empty
  have dead (u : Nat) (le : t ≤ u) : e.cohort u = [] := by
    induction le with
    | refl => exact stop
    | @step j _ ih =>
      change children (e.start+j) (e.visits j) (e.cohort j) = []
      rw [ih];rfl
  obtain ⟨n,h⟩ := win 0
  have a := h (t+n) (by omega)
  rw [size,dead _ (by omega)] at a
  exact Nat.not_lt_zero _ a

theorem open_room (win : e.Advantage) (t : Nat) : 0 < e.B t := by
  apply (e.access t).mpr
  intro none
  have a := e.nonempty win (t+1)
  rw [(e.balance t).1] at a
  simp [B,D,rate,none,rows] at a

private theorem normalize (t : Nat) :
    count (plus e.ordinary e.extraBirths) 0 t = count e.size 0 t * e.size t ∧
    count e.ordinary 0 t = count e.size 0 t * e.control t := by
  rw [(e.paired t).1]
  induction t with
  | zero => exact ⟨rfl,rfl⟩
  | succ t ih =>
    simp only [count,Nat.zero_add,ih.1,ih.2]
    constructor
    · have h : plus e.ordinary e.extraBirths t = e.size (t+1) := (e.balance t).1.symm
      rw [h]
    unfold ordinary
    ac_rfl

/-- No per-round frequency, uniform mutation rate or recurring partner
assumptions. Each summand is D/B times the fraction still carrying the
original difference. All denominators are cleared in Sustained. -/
theorem criterion :
    e.Advantage ↔ (∀ t, e.visits t ≠ []) ∧ Sustained e.ordinary e.extraBirths := by
  have iffPos (h : ∀ t, 0 < e.B t) :
      e.Advantage ↔ Sustained e.ordinary e.extraBirths := by
    have alive (t : Nat) := e.reachable t h
    rw [← Stream.criterion e.ordinary e.extraBirths (fun t => Nat.mul_pos (h t) (alive t))]
    have point (k t : Nat) :
        k * count e.ordinary 0 t < count (plus e.ordinary e.extraBirths) 0 t ↔
        k * e.control t < e.size t := by
      rw [(e.normalize t).1,(e.normalize t).2,Nat.mul_left_comm]
      exact ⟨fun lt => Nat.lt_of_not_ge fun ge =>
        Nat.not_lt_of_ge (Nat.mul_le_mul_left _ ge) lt,
        fun lt => Nat.mul_lt_mul_of_pos_left lt (positive e.size 0 t alive)⟩
    constructor
    · intro win k
      obtain ⟨t,p⟩ := win k
      exact ⟨t,fun n le => (point k n).mpr (p n le)⟩
    intro win k
    obtain ⟨t,p⟩ := win k
    exact ⟨t,fun n le => (point k n).mp (p n le)⟩
  exact ⟨fun win => ⟨fun t => (e.access t).mp (e.open_room win t),
    (iffPos (e.open_room win)).mp win⟩,
    fun h => (iffPos (fun t => (e.access t).mpr (h.1 t))).mpr h.2⟩

theorem pressure (win : e.Advantage) (i : Nat) :
    ∃ t ≥ i, 0 < e.D t ∧ 0 < e.kept t := by
  obtain ⟨t,le,g⟩ := Stream.recurring _ _
    (fun t => Nat.mul_pos (e.open_room win t) (e.nonempty win t)) (e.criterion.mp win).2 i
  exact ⟨t,le,Nat.pos_of_mul_pos_right g,Nat.pos_of_mul_pos_left g⟩

theorem inheritance (win : e.Advantage) (i : Nat) : 0 < e.A i := by
  obtain ⟨t,le,hit,g⟩ := e.pressure win (i+1)
  apply Nat.pos_of_ne_zero
  intro zero
  have erased : e.kept t = 0 := by
    clear g hit
    induction le with
    | refl => rw [(e.balance i).2,zero,Nat.zero_mul]
    | @step j _ ih => rw [(e.balance j).2,ih,Nat.mul_zero]
  exact Nat.ne_of_gt g erased

end Trial
end UHM.Source.Feedback.Transmission

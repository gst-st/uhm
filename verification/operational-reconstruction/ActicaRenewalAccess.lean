import ActicaRenewalLineage
set_option autoImplicit false

/-! Execute both the feedback experiment and the resource gate on
Autogeny production. Only the calibration fixture has the certified
resource. A founder must supply its own, from a current report. -/
namespace UHM.Source.Feedback
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ActicaSupport SelfTrace

variable {M : AutRealObj} {S : Actica13Sig} {c : Nat → S.C.Obj}
  {C : SelfReproCert M} {x : State M} {m : Table} {B n A : Nat}

/-- A-4 supplies the signal order. The order of the command acts,
retention and recurrence are separate requirements. -/
theorem localDynamics {place : State M → S.C.Obj} (h : Link S c C x m place)
    (ord : OrderedRay S c) (a4 : SatA4 S)
    (keeps : ∀ i j, Arrow S (S.act (c i) (c j)) (c j))
    (names : ∀ i u j, Arrow S (c u) (c i) →
      Arrow S (S.act (c u) (c j)) (S.act (c i) (c j))) :
    Local m := by
  refine ⟨h.sync ord,?_,?_,?_⟩
  · intro i j
    have e := keeps i j
    rwa [h.closed,ord] at e
  · intro i u le j
    have e := names i u j ((ord u i).mpr le)
    rwa [h.closed,h.closed,ord] at e
  intro i j k le
  obtain ⟨f⟩ := (ord k j).mpr le
  apply (ord _ _).mp
  rw [← h.closed,← h.closed,a4,a4]
  exact ⟨(S.eval (S.ρ (c i))).map1 f⟩

def bench (C : SelfReproCert M) (x : State M) (i j : Nat) : Nat → Option M.S
  | 0 => some (history C x i).val
  | t+1 =>
    let v := (history C x (j+t)).val
    (bench C x i j t).bind fun z => M.prod v (M.desc z) (C.witnessRes v)

theorem bench_run (fuel : Cross C x m) (i j t : Nat) :
    bench C x i j t = some (history C x (play m i j t)).val := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [bench,ih]
    exact (fuel _ _ _ (provision C x (j+t))).2

structure Wiring (M : AutRealObj) (n : Nat) where
  read : M.Obs → Fin (n+1)
  supply : Fin (n+1) → M.R

def wired (C : SelfReproCert M) (x : State M) (w : Wiring M n) : Pair n where
  view i := w.read (sensor C x i)
  live i :=
    let v := (history C x i).val
    (M.prod v (M.desc v) (w.supply (w.read (M.obs v)))).isSome

/-- Extra audit obligation. A successful return on the diagonal must be
an admissible production of the intended successor, not an arbitrary state. -/
def Sound (C : SelfReproCert M) (x : State M) :=
  ∀ i r, let v := (history C x i).val
         (M.prod v (M.desc v) r).isSome = true → usable C x i r

theorem working (sound : Sound C x) (w : Wiring M n) :
    Works (wired C x w) ↔ ∀ i, usable C x i (w.supply (w.read (sensor C x i))) := by
  refine ⟨fun ok i => sound i _ (ok i),fun ok i => ?_⟩
  exact Option.isSome_iff_exists.mpr ⟨_,(ok i).2.1⟩

/-- Paired pulses cancel without incrementing the report. A missing
pulse or a failed production is visible as none. -/
def pulses {Y : Type} (advance : Y → Y) (zero : Y) : Nat → Nat → Option Y
  | 0, 0 => some zero
  | 0, _+1 => none
  | u+1, 0 => (pulses advance zero u 0).map advance
  | u+1, t+1 => pulses advance zero u t

theorem cancel {Y : Type} (f : Nat → Y) (advance : Y → Y)
    (step : ∀ i, advance (f i) = f (i+1)) (i t : Nat) :
    pulses advance (f 0) (i+t) t = some (f i) := by
  induction t with
  | zero =>
    induction i with
    | zero => rfl
    | succ i ih =>
      change pulses advance (f 0) (i+1) 0 = _
      rw [Nat.add_zero] at ih
      rw [pulses,ih,Option.map_some,step]
  | succ t ih => exact ih

/-- The lookup table can be implemented with the finitely many first
labels even if their order is scrambled. -/
theorem ticker (h : Motion m B) (lag : Tracks m 0 1) {d : Pair n}
    (comp : LawInterval.Congruent (dyn (effective m B)) (kernel d.view)) :
    ∃ advance : Fin (n+1) → Fin (n+1), ∀ i, advance (d.view i) = d.view (i+1) := by
  obtain ⟨k,_,cut⟩ := finite_shape (h.candidate lag) h.fw _ comp
  have v : Visible d.view k := fun i j => (cut i j).mp
  refine ⟨fun y => d.view (decode d.view y k+1),fun i => ?_⟩
  apply (cut _ _).mpr
  rw [decode_reads v]
  omega

def measured (C : SelfReproCert M) (x : State M) (w : Wiring M n)
    (emit : M.Obs → Nat) (advance : Fin (n+1) → Fin (n+1)) (T i j : Nat) :=
  (bench C x i j (T+1)).bind fun raw =>
    pulses advance ((wired C x w).view 0) (emit (M.obs raw)) T

theorem calibration (h : Motion m B) (fuel : Cross C x m) (w : Wiring M n)
    (emit : M.Obs → Nat) (wire : ∀ i, emit (sensor C x i) = i)
    (advance : Fin (n+1) → Fin (n+1))
    (step : ∀ i, advance ((wired C x w).view i) = (wired C x w).view (i+1))
    (T i j : Nat) (late : B*(i-j+1) ≤ T) :
    measured C x w emit advance T i j = some ((wired C x w).view (effective m B i j)) := by
  rw [measured,bench_run fuel]
  change pulses advance ((wired C x w).view 0) (emit (sensor C x (play m i j (T+1)))) T = _
  rw [wire,h.stable i j T late]
  exact cancel _ advance step _ _

theorem available [DecidableEq M.Obs] (h : Motion m B) (lag : Tracks m 0 1)
    (sound : Sound C x) (width : n ≤ A) :
    (∃ w : Wiring M n,
      LawInterval.Congruent (dyn (effective m B)) (kernel (wired C x w).view) ∧
      Expands (population (effective m B) A (wired C x w))) ↔
    ∃ k, k ≤ n ∧ Visible (sensor C x) k ∧ Serves (usable C x) k ∧ effective m B k 0 < k := by
  have cand := h.candidate lag
  rw [← joint_iff cand h.fw (fun i => C.witnessRes (history C x i).val) (provision C x)]
  constructor
  · rintro ⟨w,comp,growth⟩
    obtain ⟨alive,unique⟩ := (selection cand h.fw width comp).mp growth
    exact ⟨⟨w.read,w.supply,comp,(working sound w).mp alive⟩,unique⟩
  rintro ⟨d,id⟩
  let w : Wiring M n := ⟨d.read,d.supply⟩
  have comp : LawInterval.Congruent (dyn (effective m B)) (kernel (wired C x w).view) := d.compose
  exact ⟨w,comp,(selection cand h.fw width comp).mpr ⟨(working sound w).mpr d.works,id⟩⟩

open OperationalNetwork.Inquiry.Brood Contact

/-- Use the two measured labels directly. Failure of either calibration
is distinct from a successful measurement followed by extinction. -/
def countOnBench (C : SelfReproCert M) (x : State M) (w : Wiring M n)
    (emit : M.Obs → Nat) (advance : Fin (n+1) → Fin (n+1)) (T A t : Nat) : Option Nat := do
  let l ← measured C x w emit advance T A 0
  let r ← measured C x w emit advance T (A+1) 1
  return if (List.range t).all (wired C x w).live then
    pair.total (fun side => if side then r else l) (bank n) t else 0

theorem measured_population (h : Motion m B) (fuel : Cross C x m) (w : Wiring M n)
    (emit : M.Obs → Nat) (wire : ∀ i, emit (sensor C x i) = i)
    (advance : Fin (n+1) → Fin (n+1))
    (step : ∀ i, advance ((wired C x w).view i) = (wired C x w).view (i+1))
    (T A t : Nat) (late : B*(A+1) ≤ T) :
    countOnBench C x w emit advance T A t =
      some (population (effective m B) A (wired C x w) t) := by
  have hit := calibration h fuel w emit wire advance step T
  rw [countOnBench,hit A 0 (by simpa only [Nat.sub_zero] using late),
    hit (A+1) 1 (by simpa using late),population_at]
  have same : (fun side : Bool => if side then (wired C x w).view (effective m B (A+1) 1)
      else (wired C x w).view (effective m B A 0)) = displayAt (effective m B) A (wired C x w) := by
    funext side
    cases side <;> rfl
  simp only [bind, Option.bind, pure, Pure.pure, same, census]

end UHM.Source.Feedback

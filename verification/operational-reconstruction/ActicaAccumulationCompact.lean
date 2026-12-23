import ActicaAccumulationStride
set_option autoImplicit false

/-! Recoding costs time and working space. One retained correction
pair is enough for joint reachability and every previously executable
policy, not for recovering the history or preserving short programs. -/
namespace UHM.Accumulation
open ContactTransport ContactLearning ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {a b t : X} {lamp : X → Bool}
  {ps qs : Path X} {n : Nat}

def compact (L : X → X → X) (lamp : X → Bool) (t : X) (ps : Path X)
    (n : Nat) (d spare : X × X) (age fuel : Nat) : Option (X × X) :=
  let ws := layer L lamp t ps n
  if closed L lamp t ps ws then
    let test := fun i => knows L lamp t ws [stride L d t i]
    (earliest test fuel).map fun i => store L spare t (run L d t i) age
  else none

theorem sameTests (h : Simulates L ps qs) (g : Simulates L qs ps)
    (flatness : Flat L) (d r : X × X) (H : X → X) (x y u v : X) :
    (Knows L d r ps H ↔ Knows L d r qs H) ∧
    (Joint L d r ps x y u v ↔ Joint L d r qs x y u v) := by
  refine ⟨⟨retention h,retention g⟩,?_⟩
  rw [factor flatness,factor flatness]
  exact ⟨fun ⟨i,e,ok⟩ => ⟨i,e,h.mono ok⟩,fun ⟨i,e,ok⟩ => ⟨i,e,g.mono ok⟩⟩

theorem pack [DecidableEq X] (e : Encounter L a b) (g : OrbitSupport.Chain L a b)
    (span : e.frame.Spans a) (bench : Bench L lamp t)
    (ready : closed L lamp t ps (layer L lamp t ps n) = true)
    (spare : X × X) (age : Nat) :
    let action := compact L lamp t ps n (a,b) spare age
    (∃ bound, ∀ fuel, bound ≤ fuel → ∃ p, action fuel = some p) ∧
    ∀ fuel p, action fuel = some p → Simulates L ps [p] ∧ Simulates L [p] ps := by
  let d := (a,b)
  let q := stride L d t 1
  let test := fun i => knows L lamp t (layer L lamp t ps n) [stride L d t i]
  obtain ⟨_,eq,sq⟩ := successor e g span t
  have all (u : X) : Visits L q u := visits eq g.faithful sq u
  have iff (i : Nat) : test i = true ↔ Accessible L t ps (run L q t i) := by
    rw [← track e g span d t t i]
    have h := flat e g.faithful span
    exact (audit bench h (all t) ready (stride L d t i)).trans
      (unchanged h (all t) _ _)
  have expand (fuel : Nat) : compact L lamp t ps n d spare age fuel =
      (earliest test fuel).map (fun i => store L spare t (run L d t i) age) := by
    simp only [compact,ready,ite_true]
    rfl
  dsimp only
  constructor
  · obtain ⟨k,per⟩ := all (effect L q t) t
    have yes := (iff (1+k)).mpr (by rw [later]; exact per.symm ▸ root _ _)
    refine ⟨1+k,fun fuel size => ?_⟩
    rw [expand]
    have cert := firstResult test fuel
    cases s : earliest test fuel with
    | none =>
      rw [s] at cert
      exact absurd yes (by rw [cert (1+k) (by omega) size];decide)
    | some i => exact ⟨_,rfl⟩
  intro fuel p hit
  rw [expand] at hit
  have cert := firstResult test fuel
  cases s : earliest test fuel with
  | none => rw [s] at hit; contradiction
  | some i =>
    rw [s] at hit cert
    cases hit
    apply captures (flat e g.faithful span) (odd e g.faithful span) (all t) cert.1
    · intro x
      rw [kept g.law]
      exact track e g span d t x i
    · intro j pos lt ok
      have err := (iff j).mpr ok
      rw [cert.2.2.2 j pos lt] at err
      contradiction
    exact (iff i).mp cert.2.2.1

end UHM.Accumulation

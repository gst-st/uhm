import InquirySelection
import InquiryRefinement
import InquiryRecurrence
set_option autoImplicit false

namespace OperationalNetwork.Inquiry
open Refinement
variable {W R X A H : Type}

namespace Arena
variable {g : Arena X A} {p : Controller X A} {x : X}

/-- A causal realization of the labels. H can be infinite. Neither H nor
the comparison alternatives W are available to the controller. -/
structure Instrument (g : Arena X A) (H W R : Type) where
  start : X → H
  step : H → X → A → X → H
  read : H → W → R
  valid : X → H → Prop
  begins : ∀ x, valid x (start x)
  finite : ∀ x h, valid x h → FiniteAnswers (read h)
  reflect : ∀ x h, valid x h → ∀ a ∈ g.menu x, ∀ y ∈ g.replies x a,
    valid y (step h x a y) ∧
    (g.keeps x a y = true ↔ Retains (read h) (read (step h x a y))) ∧
    (g.splits x a y = true ↔ Splits (read h) (read (step h x a y)))

namespace Instrument
variable (m : Instrument g H W R) (t : Play g p x)

def state : Nat → H
  | 0 => m.start x
  | i+1 => m.step (state i) (t.mode i) (t.action i) (t.mode (i+1))

def view (i : Nat) := m.read (m.state t i)

theorem soundStep (live : ∀ i, t.legal i) (i : Nat) :
    m.valid (t.mode i) (m.state t i) ∧
    (t.kept i = true ↔ Retains (m.view t i) (m.view t (i+1))) ∧
    (t.fresh i = true ↔ Splits (m.view t i) (m.view t (i+1))) := by
  have reflect (i) (ok : m.valid (t.mode i) (m.state t i)) :=
    m.reflect _ _ ok _ (live i).1 _ ((t.follow i).resolve_right fun bad => (live i).2 bad.1)
  have good (i) : m.valid (t.mode i) (m.state t i) := by
    induction i with
    | zero => rw [t.entry]; exact m.begins _
    | succ i h => exact (reflect i h).1
  exact ⟨good i,(reflect i (good i)).2⟩

theorem transport (live : ∀ i, t.legal i) :
    (∀ i, FiniteAnswers (m.view t i)) ∧
    (t.Intact ↔ Preserves (m.view t)) ∧ (t.Open ↔ Expands (m.view t)) := by
  have e := m.soundStep t live
  refine ⟨fun i => m.finite _ _ (e i).1,⟨fun h i => (e i).2.1.mp (h i).2,
    fun h i => ⟨live i,(e i).2.1.mpr (h i)⟩⟩,?_⟩
  constructor
  · intro claim i
    obtain ⟨j,le,s⟩ := claim i
    exact ⟨j,le,(e j).2.2.mp s⟩
  intro claim i
  obtain ⟨j,le,s⟩ := claim i
  exact ⟨j,le,(e j).2.2.mpr s⟩

variable [DecidableEq X] [DecidableEq R]

theorem physical (x : X) : g.selected x = true ↔
    ∃ p : Controller X A, ∀ t : Play g p x,
      (∀ i, t.legal i) ∧ Preserves (m.view t) ∧ Unbounded (m.view t) := by
  rw [selection]
  constructor
  · rintro ⟨p,works⟩
    refine ⟨p,fun t => ?_⟩
    obtain ⟨ok,openRun⟩ := works t
    have live := fun i => (ok i).1
    obtain ⟨_,keep,split⟩ := m.transport t live
    exact ⟨live,keep.mp ok,unbounded (keep.mp ok) (split.mp openRun)⟩
  rintro ⟨p,unlimited⟩
  refine ⟨p,fun t => ?_⟩
  obtain ⟨live,safe,many⟩ := unlimited t
  obtain ⟨fin,keep,split⟩ := m.transport t live
  exact ⟨keep.mpr safe,split.mpr ((expands_iff_unbounded safe fin).mpr many)⟩

/-- Every finite separated sample can be enlarged k times by a common
deadline on each play, with those same witnesses retained thereafter. -/
theorem deadline {a : A} (win : g.selected x = true)
    (run : Play g (g.direct a) x) (i k : Nat) {l : List W}
    (old : (l.map (m.view run i)).Nodup) :
    ∃ add : List W, add.length = k ∧
      ∀ n ≥ i+k*g.size, ((add ++ l).map (m.view run n)).Nodup := by
  obtain ⟨ok,prompt⟩ := guaranteed win run
  have live := fun j => (ok j).1
  have keep := (m.transport run live).2.1.mp ok
  induction k with
  | zero => exact ⟨[],rfl,fun n h => (keep.later (by simpa using h : i ≤ n)).transport old⟩
  | succ k ih =>
    obtain ⟨add,len,sep⟩ := ih
    obtain ⟨j,le,lt,hit⟩ := prompt (i+k*g.size)
    have hit' := (m.soundStep run live j).2.2.mp hit
    obtain ⟨w,nd⟩ := extend (keep j) hit' (sep j le)
    refine ⟨w :: add,congrArg Nat.succ len,fun n h => ?_⟩
    rw [Nat.succ_mul] at h
    exact (keep.later (by omega : j+1 ≤ n)).transport nd

#print axioms physical
#print axioms deadline
end Instrument
end Arena

theorem passiveIff {G : Passive.Graph X A} {r : Passive.Run G} {k : Nat}
    [DecidableEq R] (s : Nat → W → R) (finite : ∀ i, FiniteAnswers (s i))
    (keep : ∀ i, G.safe (r.mode i) (r.edge i) = true ↔ Retains (s i) (s (i+1)))
    (split : ∀ i, G.progress (r.mode i) (r.edge i) = true ↔ Splits (s i) (s (i+1)))
    (fair : Passive.Fair r) (tail : Passive.Settled r k) :
    Preserves s ∧ Unbounded s ↔ (∀ i < k, G.safe (r.mode i) (r.edge i) = true) ∧
      Passive.Preserves G (Passive.Recurs r) ∧ Passive.Productive G (Passive.Recurs r) := by
  rw [← Passive.criterion fair tail]
  constructor
  · rintro ⟨ok,unlimit⟩
    refine ⟨fun i => (keep i).mpr (ok i),fun i => ?_⟩
    obtain ⟨j,le,h⟩ := (expands_iff_unbounded ok finite).mpr unlimit i
    exact ⟨j,le,(split j).mpr h⟩
  rintro ⟨ok,grow⟩
  have safe : Preserves s := fun i => (keep i).mp (ok i)
  refine ⟨safe,unbounded safe (fun i => ?_)⟩
  obtain ⟨j,le,h⟩ := grow i
  exact ⟨j,le,(split j).mp h⟩

#print axioms passiveIff
end OperationalNetwork.Inquiry

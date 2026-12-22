import ActicaRenewalLift
import PortChart

/-! Visible repertoire under actual reproduction. Two independently
testable conditions are used: completeness after loss of order, and
transport of a physical interaction. Neither names the desired image. -/
set_option autoImplicit false
namespace UHM.ActicaRepertoire
open ActicaCarrier ActicaEffectPair ActicaRenewalLift
open OperationalNetwork.Bell
open OperationalNetwork.Actica.Tail (repeatVisit)
variable {k : Nat} {L : Law k} {F : BitVec k → BitVec k}

private theorem zeroX (x : BitVec k) : 0 ^^^ x = x := BitVec.zero_xor
private theorem xorZ (x : BitVec k) : x ^^^ 0 = x := BitVec.xor_zero

def ports (k : Nat) := (List.finRange (2^k)).map (@BitVec.ofFin k)
theorem cover (x : BitVec k) : x ∈ ports k :=
  List.mem_map.mpr ⟨x.toFin,List.mem_finRange _,BitVec.ofFin_toFin x⟩

/-- Finite reversal by an actual positive return, without choosing an inverse. -/
theorem onto {X : Type} (s : List X) (all : ∀ x, x ∈ s) (f : X → X)
    (inj : Function.Injective f) : Function.Surjective f := by
  intro u
  obtain ⟨i,j,lt,_,hit⟩ := repeatVisit s all (fun n => orbit f n u)
  have cancel (n : Nat) (x y : X) (e : orbit f n x = orbit f n y) : x = y := by
    induction n with
    | zero => exact e
    | succ n ih => exact ih (inj e)
  have eq : orbit f i (orbit f (j-i) u) = orbit f i u := by
    rw [EffectRetention.plus,show j-i+i = j by omega]
    exact hit.symm
  exact ⟨orbit f (j-i-1) u,show orbit f (j-i-1+1) u = u by
    rw [show j-i-1+1 = j-i by omega]
    exact cancel _ _ _ eq⟩

theorem finite : Function.Surjective F ↔ Function.Injective F :=
  ⟨noMerge F,onto (ports k) cover F⟩

/-- A null square is experimentally indistinguishable from idle on
the unordered positive pair at the origin and at the displacement. -/
theorem silent (c : Closed L F) {d : BitVec k} (zero : L.f d d = false) : F d = F 0 := by
  by_cases same : d = 0
  · exact congrArg F same
  apply (criterion L F).mp c
  apply (PairAmbiguity.phase_conflict _ d 0 same).mpr
  refine ⟨0,?_⟩
  rw [Law.measured,zeroX,zeroX,zero,L.seed,L.rest,L.rest]

structure Coherent (L : Law k) (F : BitVec k → BitVec k) : Prop where
  complete : Closed L F
  square : Lawful L F

namespace Coherent
variable (h : Coherent L F)
include h

/-- The null directions form a subgroup because the physical square
forces addition, not because the table was fitted to a quotient. -/
theorem kernel (d : BitVec k) : F d = 0 ↔ L.f d d = false := by
  constructor
  · intro e
    rw [h.square.phase d d,e,L.rest]
  · exact fun e => (silent h.complete e).trans h.square.zero

theorem lost (i j : BitVec k) : F i = F j ↔ L.f (i ^^^ j) (i ^^^ j) = false := by
  rw [← h.kernel,h.square.add]
  constructor
  · intro e
    rw [e,BitVec.xor_self]; rfl
  · intro e
    apply (BitVec.xor_left_inj (F j)).mp
    rw [e,BitVec.xor_self]; rfl

theorem forever (n : Nat) (i j : BitVec k) :
    orbit F (n+1) i = orbit F (n+1) j ↔ F i = F j := by
  induction n with
  | zero => exact Iff.rfl
  | succ n ih =>
    have step (x y : BitVec k) : F (F x) = F (F y) ↔ F x = F y := by
      rw [h.lost (F x) (F y),← h.square.add,← h.square.phase,h.lost]
    exact (step _ _).trans ih

theorem full : Function.Surjective F ↔ ∀ d, d ≠ 0 → L.f d d = true := by
  rw [finite]
  constructor
  · intro inj d ne
    cases e : L.f d d
    · exact False.elim (ne (inj (((h.kernel d).mpr e).trans h.square.zero.symm)))
    · rfl
  · intro all i j same
    by_cases eq : i = j
    · exact eq
    have ne : i ^^^ j ≠ 0 := by
      intro e
      exact eq ((BitVec.xor_left_inj j).mp (e.trans (BitVec.xor_self (x := j)).symm))
    have z := (h.lost i j).mp same
    rw [all _ ne] at z
    contradiction

/-- No other sign is sensitive to a lost displacement on either input. -/
theorem radical (d : BitVec k) : L.f d d = false ↔
    (∀ i x, L.f (d ^^^ i) x = L.f i x) ∧ (∀ i x, L.f i (d ^^^ x) = L.f i x) := by
  constructor
  · intro e
    have zero := (h.kernel d).mpr e
    constructor
    · intro i x
      rw [h.square.phase (d ^^^ i),h.square.add,zero,zeroX,← h.square.phase]
    · intro i x
      rw [h.square.phase i (d ^^^ x),h.square.add,zero,zeroX,← h.square.phase]
  · rintro ⟨left,_⟩
    simpa only [xorZ,L.rest] using left 0 d

/-- One positive witness per direction suffices even when measured far
from the calibration port. A null direction cannot be rescued by context. -/
theorem active : Function.Surjective F ↔
    ∀ d, d ≠ 0 → ∃ a x, L.f a (d ^^^ x) ≠ L.f a x := by
  rw [h.full]
  constructor
  · intro all d ne
    exact ⟨d,0,by rw [xorZ,all d ne,L.seed]; decide⟩
  · intro all d ne
    obtain ⟨a,x,sep⟩ := all d ne
    cases e : L.f d d
    · exact False.elim (sep (((h.radical d).mp e).2 a x))
    · rfl

theorem signed_iff : Function.Surjective F ↔ L.apparatus.Recover := by
  refine ⟨fun r => (renewed L F r).mp h.complete,fun r => h.full.mpr ?_⟩
  intro d ne
  have e := L.apparatus.criterion.mp r d 0 0 ne
  rw [Law.measured,zeroX,zeroX,L.rest,L.rest,L.seed] at e
  cases t : L.f d d
  · rw [t] at e
    exact False.elim (e rfl)
  · rfl

end Coherent
end UHM.ActicaRepertoire

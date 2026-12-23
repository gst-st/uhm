import ActicaExperimentScan
set_option autoImplicit false

/-! The middle carrier is offered as the first operand of an ordinary
pair. A match means the pair leaves a witness fixed. There is no
operation in the contact dynamics that reads this fact as a Boolean. -/
namespace UHM.SelfExperiment
open ContactTransport
variable {X : Type} (L : X → X → X) (p : Three X)

def setting (n : Nat) := (sample L p n).2.1
def pulse (n : Nat) (u t : X) := effect L (setting L p n,u) t

structure Scan (m : Nat) : Prop where
  reset : ∀ n, (sample L p n).1 = p.1
  cycle : ∀ n k, setting L p n = setting L p k ↔ n % m = k % m
  covers : ∀ u, ∃ n, n < m ∧ setting L p n = u
  exactAt : ∀ n u t, pulse L p n u t = t ↔ u = setting L p n

variable {L p} {m : Nat} {c : Int → X}
namespace Chart
variable (h : Chart L m c) (odd : m % 2 = 1) (all : Function.Surjective c)
include h odd

theorem oneAt (x y t : Int) :
    effect L (c x,c y) (c t) = c t ↔ c y = c x := by
  change L _ (L _ _) = _ ↔ _
  rw [h.act,h.act,← h.cancelTwo odd y x,h.congr,h.congr]
  rw [show 2*y-(2*x-t)-t=2*y-2*x by omega]

include all
theorem one (x y t : X) : effect L (x,y) t = t ↔ y = x := by
  obtain ⟨i,rfl⟩ := all x
  obtain ⟨j,rfl⟩ := all y
  obtain ⟨k,rfl⟩ := all t
  exact h.oneAt odd i j k

theorem scan (r d : Int) (gap : 2*d = m+1) :
    Scan L (c r,c 0,c d) m := by
  refine ⟨fun n => ?_,fun i j => ?_,fun y => ?_,fun n u t => h.one odd all _ u t⟩
  · rw [h.clock r d gap]
  · unfold setting
    rw [h.clock r d gap,h.clock r d gap]
    change c (-2*i) = c (-2*j) ↔ _
    rw [h.indices odd,h.eq]
    simp only [← Int.natCast_emod,Int.ofNat_inj]
  obtain ⟨i,rfl⟩ := all y
  obtain ⟨j,hit⟩ := h.half odd i
  let k := (-j % (m : Int)).toNat
  have zero := h.pos
  have pos := Int.emod_nonneg (-j) (show (m : Int) ≠ 0 by omega)
  have lt := Int.emod_lt_of_pos (-j) (show (0 : Int) < m by omega)
  have e : (k : Int) = -j % (m : Int) := Int.toNat_of_nonneg pos
  refine ⟨k,by omega,?_⟩
  unfold setting
  rw [h.clock r d gap]
  change c (-2*k) = _
  rw [← hit,show 2*j = -2*(-j) by omega,h.indices odd,h.eq,e,Int.emod_emod]

end Chart

/-- The comparison is only change versus rest. Richer observations
can distinguish more. Each column is tested on independent replicas. -/
def Tied (L : X → X → X) (p : Three X) (t : X) (n : Nat) (u v : X) :=
  ∀ k, k < n → (pulse L p k u t = t ↔ pulse L p k v t = t)

namespace Scan
variable (s : Scan L p m)
include s

theorem apart {i j : Nat} (hi : i < m) (hj : j < m) :
    setting L p i = setting L p j ↔ i = j := by
  rw [s.cycle,Nat.mod_eq_of_lt hi,Nat.mod_eq_of_lt hj]

theorem gain (t : X) (n : Nat) (later : n+1 < m) :
    ∃ u v, Tied L p t n u v ∧ ¬ Tied L p t (n+1) u v := by
  have hi : n < m := by omega
  refine ⟨setting L p n,setting L p (n+1),?_,?_⟩
  · intro k hk
    rw [s.exactAt,s.exactAt,s.apart hi (by omega),s.apart later (by omega)]
    exact ⟨fun hit => False.elim ((Nat.ne_of_lt hk) hit.symm),
      fun hit => False.elim ((Nat.ne_of_lt (Nat.lt_succ_of_lt hk)) hit.symm)⟩
  intro tied
  have e := tied n (by omega)
  rw [s.exactAt,s.exactAt,s.apart later hi] at e
  exact Nat.succ_ne_self n (e.mp rfl)

theorem complete (t : X) (u v : X) : Tied L p t (m-1) u v ↔ u = v := by
  refine ⟨fun tied => ?_,by rintro rfl; exact fun _ _ => Iff.rfl⟩
  obtain ⟨i,hi,rfl⟩ := s.covers u
  obtain ⟨j,hj,rfl⟩ := s.covers v
  by_cases left : i < m-1
  · have e := tied i left
    rw [s.exactAt,s.exactAt] at e
    exact (e.mp rfl).symm
  by_cases right : j < m-1
  · have e := tied j right
    rw [s.exactAt,s.exactAt] at e
    exact e.mpr rfl
  exact congrArg _ (show i=j by omega)

end Scan
end UHM.SelfExperiment

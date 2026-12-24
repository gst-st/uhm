import ActicaResetCounts
set_option autoImplicit false

/-! Nonvacuity and identifiability. The family of abstract reset
conversions can be realized for every non-increasing request on one
fixed bank. A fit of such conversions is not evidence of physical
coupling between a given sensor and the available reset channels. -/
namespace UHM.ResetWitness
open SharedClock ResetBoundary ResetCircuit PhaseEcho PhaseFrame PhaseWord BornChannel
open ContactAlgebra

variable {b : Nat}
theorem full {Y : Type} (C : Contact Y) (P : Y) (r : Y × Y → Int)
    (nn : ∀ x, 0 ≤ r x) (hb : 1 < b) :
    Checks C P r (Service (dual hb) 0 Int.sub) ↔ Calibrated C P r := by
  have loc : Local Int.sub := by
    intro t x y p
    change x-t = y-t at p
    omega
  rw [← complete]
  constructor
  · exact protocol C P r (fun h => cost 0 Int.sub loc hb h)
  rintro ⟨d,pos,m,n,hn,ref,s,cycles⟩
  have u := ref
  rw [externalLoad] at u
  change Buffered _ (n*(reading C P r unit + reading C P r unit)) at u
  have g := gain _ d pos u
  have make {x y : Y × Y} (h : PhaseMeter.Passive (m*r x) (n*r y)) :=
    available hb (Int.mul_nonneg (Int.le_of_lt hn) (nn y)) ((PhaseMeter.budget _ _).mp h)
  refine ⟨d,pos,m,n,hn,?_,?_⟩
  · intro x y p
    have h : Buffered (m*(reading C P r x + reading C P r y))
        (n*load C r (send C P x) (send C P y)) := by
      rcases p with ⟨rfl,rfl⟩|rfl
      · exact ref
      · exact s x
    have eq := (noLeak _ _).mp h
    have a := Int.mul_nonneg (show 0 ≤ m by omega)
      (Int.add_nonneg (nn (send C P x)) (nn (send C P y)))
    change 0 ≤ m*(reading C P r x + reading C P r y) at a
    have c := a
    rw [eq] at c
    exact ⟨available hb c (Int.le_of_eq eq.symm),available hb a (Int.le_of_eq eq)⟩
  · intro x
    obtain ⟨a,c,f,u⟩ := cycles x
    exact ⟨make a,make c,available hb (nn _) ((PhaseMeter.budget _ _).mp f),
      available hb (nn _) ((PhaseMeter.budget _ _).mp u)⟩

def clock : List (Gate Int Bool) := [⟨false,fun _ => -1⟩]
def origin : Bool → Int := fun _ => 0
def action := run 0 Int.sub clock

theorem injective : Function.Injective (DelayPair.atTick action origin) := by
  have val (i : Nat) : DelayPair.atTick action origin i false = (i : Int) := by
    induction i with
    | zero => rfl
    | succ i ih =>
      change DelayPair.atTick action origin i false - (-1) = _
      omega
  intro i j e
  have f := congrFun e false
  rw [val,val] at f
  exact Int.ofNat_inj.mp f

theorem localRule : Local Int.sub := by
  intro t x y p
  change x-t = y-t at p
  omega

theorem possible [DecidableEq (Bool → Int)] (hb : 1 < b) :
    Calibrate 0 Int.sub clock origin localRule (DelayPair.norm action origin injective) (dual hb) := by
  apply (full _ _ _ _ hb).mpr
  · apply (exactTest _ _ _).mpr
    refine ⟨1,by decide,fun z => ?_⟩
    change reading ((DelayPair.lab action origin).contact (tick 0 Int.sub clock origin localRule))
      (DelayPair.start action origin) (DelayPair.norm action origin injective) z = _
    have f := DelayPair.coordinates action origin injective (tick 0 Int.sub clock origin localRule)
    simp only [reading,send,DelayPair.norm,Int.one_mul]
    rw [f z.re,f z.im]
    rfl
  · intro q
    have p (t : Int) : 0 ≤ t*t := by
      have h := Int.sq_nonneg t
      rw [Int.pow_succ,Int.pow_one] at h
      exact h
    exact Int.add_nonneg (p _) (p _)

end UHM.ResetWitness

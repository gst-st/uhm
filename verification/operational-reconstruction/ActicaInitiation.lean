import ActicaCountermodels
import ActicaEmergence
set_option autoImplicit false

/-! A realization theorem and a non-implication. The 13 conditions
and injectivity permit every projected deterministic transition.
They do not choose an opening, an objective or a controller. -/
namespace UHM.ActicaInitiation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels OperationalNetwork.Actica Wire Autonomy Temporal
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine

variable {D : Type} (T : D → D)

def lift : Table (Option D) where
  idle := none
  apply
    | none,s => s
    | some _,s => s.map T
  rest _ := rfl

local notation "M" => source (lift T)
def fire (x : Nat × Option D) := ((M).eval ((M).ρ x)).obj x

theorem projected (i : Nat) (x : D) (n : Nat) :
    (run (fire T) n (i,some x)).2 = some (run T n x) := by
  induction n generalizing i x with
  | zero => rfl
  | succ n ih => exact ih (i+i) (T x)

/-- The auxiliary depth does not feed the choice. Different active
arguments may even induce identical transformations despite A5_inj. -/
theorem freedom : SatAll13Act M ∧ SatA5_inj M ∧
    (∀ i x n, (run (fire T) n (i,some x)).2 = some (run T n x)) ∧
    ∀ (i : Nat) (a b : D) y,
      ((M).eval ((M).ρ (i,some a))).obj y = ((M).eval ((M).ρ (i,some b))).obj y :=
  ⟨allThirteen _,injective _,projected T,fun _ _ _ _ => rfl⟩

variable {P A K B X R : Type}
    [DecidableEq R] [DecidableEq P] [DecidableEq K] [DecidableEq A] [DecidableEq B]
    (O : Opening (Line P A) X R) (U : Bus P K) (H : Arena A) (f : A → B)
    (x : X) (z : Site → A) (i : Nat)

def live (n : Nat) := (run (fire (evolve O U H f)) n (i,some (rootState x z))).2

theorem criterion [DecidableEq X] (states : List X) (full : ∀ y, y ∈ states) (h : Contrast f) :
    (∃ n s, live O U H f x z i n = some s ∧ verdict s) ↔ Ordered O x ∧ Feasible U H f := by
  rw [← launch O U H f x z states full h]
  simp only [live,projected,Option.some.injEq]
  constructor
  · rintro ⟨n,_,rfl,ok⟩
    exact ⟨n,ok⟩
  rintro ⟨n,ok⟩
  exact ⟨n,_,rfl,ok⟩

/-- The acquired subject and previous record are specified in physical
coordinates, before the first observation. The conclusion follows one
run of evaluation through naming, calibration and recurrent reports. -/
theorem continued (h : Contrast f) (possible : Feasible U H f)
    (n : Nat) (available : (grades (O.sample x n).2).Clear) :
    SatAll13Act (source (lift (evolve O U H f))) ∧ SatA5_inj (source (lift (evolve O U H f))) ∧
    ∃ j ≤ n, let r := grades (O.sample x j).2
      r.Clear ∧ ∃ t d p k,
        live O U H f x z i (j+1+t) = some (.usingKeys r (.active d p)) ∧
        d.G = r.cell H ∧ d.read = f ∧ Correct d k ∧ (r.bus U).ready p.book ∧
        (view p).subject = z (role r.site 0) ∧ (view p).bank = z (role r.site 2) ∧
        ∀ l ≥ t + limit d k, ∃ s, live O U H f x z i (j+1+l) = some (.usingKeys r s) ∧
          (r.bus U).Stream (r.cell H) f k (z (role r.site 0)) d s := by
  obtain ⟨j,lt,clear,link⟩ := getKeys O U H f x z n available
  let r := grades (O.sample x j).2
  have yes := (viable r U H f h).mpr possible
  obtain ⟨t,d,p,k,_,eq,law,read,ok,links,a,b,keep⟩ :=
    (r.bus U).fromCold (r.cell H) f h yes (fun u => z (role r.site u)) (fun _ => 0) 0
  have actual (l : Nat) :
      live O U H f x z i (j+1+l) =
        some (.usingKeys r (run ((r.bus U).next (r.cell H) f) l (hand r z))) :=
    (projected _ _ _ _).trans (congrArg some (onward O U H f x z _ _ _ link l))
  refine ⟨allThirteen _,injective _,j,lt,clear,t,d,p,k,?_,law,read,ok,links,a,b,?_⟩
  · exact (actual t).trans (congrArg (fun y => some (Genesis.usingKeys (X := X) (R := R) r y)) eq)
  intro l late
  exact ⟨_,actual l,keep l late⟩

#print axioms freedom
#print axioms criterion
#print axioms continued
end UHM.ActicaInitiation

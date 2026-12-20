import ActicaSourceBridge
set_option autoImplicit false

/-! One A-8 ray with fixed evaluation, observation and executed history.
Only the resource required to realize each transition varies. -/
namespace UHM.SourceCases
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry Threshold Point
open ActicaSupport SelfTrace Source

abbrev system := Selective.system (LawScale.offset 1)
abbrev ray := stages system high FirstSource.anchor

theorem signature : SatAll13Act system ∧ SatA5_inj system :=
  Selective.signature _

theorem at_cell (i : Nat) : ray i = cell i := by
  induction i with
  | zero => rfl
  | succ i ih => exact congrArg (shift 1) ih

/-- Exhibit the A-8 witnesses for this particular ray. -/
theorem high_ray : system.IsA high ∧ system.IsAnchor FirstSource.anchor ∧
    ∃ step : system.C.Hom1 ((system.eval high).obj FirstSource.anchor) FirstSource.anchor,
      ∀ u, CoOrbitRepEquiv system high FirstSource.anchor step u → False := by
  refine ⟨(fun h => nomatch h),rfl,⟨show (0:Int) ≤ 1 by decide⟩,?_⟩
  intro u rep
  obtain ⟨i,⟨f⟩⟩ := (principal rep u).mpr ⟨system.C.id1 u⟩
  obtain ⟨g⟩ := (principal rep (ray (i+1))).mp ⟨i+1,⟨system.C.id1 _⟩⟩
  have h : arrow (ray i) (ray (i+1)) := (system.C.comp1 f g).down
  rw [at_cell,at_cell] at h
  change ((i+1 : Nat) : Int) ≤ i at h
  omega

theorem ordered : OrderedRay system ray := by
  obtain ⟨_,_,step,noRep⟩ := high_ray
  exact stage_test (chain (show system.C = FirstSource.space from rfl) step noRep)

theorem closed (i j : Nat) : system.act (ray i) (ray j) = ray (leastRule 0 i j) := by
  rw [at_cell,at_cell,at_cell]
  change cell (if (j:Int) < i+1 then (j:Int)+1 else (j:Int)) = cell (leastRule 0 i j)
  unfold leastRule
  apply congrArg cell
  split <;> split <;> omega

theorem survey (t r : Nat) (wide : 1 < t) (phase : r < t) :
    Survey (leastRule 0) t (observe t r) := by
  have sync : Synchronous (leastRule 0) := by
    intro i
    simp [leastRule]
  exact (survey_iff sync).mpr ⟨least_scale 0 wide,r,phase,rfl⟩

theorem miss : Miss system ray := by
  refine ⟨0,1,?_⟩
  rw [closed,ordered]
  decide

theorem retains (i j : Nat) : Arrow system (system.act (ray i) (ray j)) (ray j) := by
  rw [closed,ordered]
  unfold leastRule
  split <;> omega

variable (a : Nat → Nat)

def need : Point → Nat
  | cell i => a i.toNat + 1
  | _ => 1

abbrev machine : AutRealObj :=
  { LawSource.machine (LawScale.offset 1) with
    Admissible := fun x _ r => r = need a x
    prod := fun x p r => if r = need a x then some (system.act p x) else none }

def certificate : SelfReproCert (machine a) where
  witnessRes := need a
  admissible _ _ := rfl
  defined_next s _ := by
    refine ⟨system.act s s,?_,trivial,?_⟩
    · exact ite_eq_left rfl
    change ActicaProduction.organization (system.act s s) = ActicaProduction.organization s
    cases s <;> rfl

def start : State (machine a) := ⟨FirstSource.anchor,trivial⟩
abbrev trace := history (certificate a) (start a)

private theorem step (i : Nat) :
    (trace a (i+1)).val = system.act (trace a i).val (trace a i).val := by
  have h : call (certificate a) (trace a i) =
      some (system.act (trace a i).val (trace a i).val) := ite_eq_left rfl
  exact Option.some.inj ((executes (certificate a) (trace a i)).2.1.symm.trans h)

theorem executed (i : Nat) : (trace a i).val = ray i := by
  induction i with
  | zero => rfl
  | succ i ih => rw [step,ih,closed]; simp [leastRule]

theorem link : Link system ray (certificate a) (start a) (leastRule 0) Subtype.val := by
  refine ⟨executed a,fun i => ?_,closed⟩
  exact (step a i).trans (by rw [executed])

theorem reading (i : Nat) : sensor (certificate a) (start a) i = cell i :=
  (executed a i).trans (at_cell i)

/-- Both slots come from actual production, including off-diagonal trials. -/
theorem trial (i j : Nat) :
    (machine a).ev ((machine a).desc (trace a i).val) (trace a j).val =
      some (trace a (leastRule 0 i j)).val := by
  change some (system.act (trace a i).val (trace a j).val) = _
  rw [executed,executed,executed,closed]

theorem fee (i : Nat) : need a (trace a i).val = a i + 1 := by
  rw [executed,at_cell]
  rfl

theorem production (i j r : Nat) :
    (machine a).prod (trace a j).val ((machine a).desc (trace a i).val) r =
      some (trace a (leastRule 0 i j)).val ↔ r = a j + 1 := by
  change (if r = need a (trace a j).val then
    (machine a).ev ((machine a).desc (trace a i).val) (trace a j).val else none) = _ ↔ _
  rw [fee,trial]
  split <;> simp_all

theorem accepts (i r : Nat) :
    usable (certificate a) (start a) i r ↔ r = a i + 1 := by
  rw [← fee a i]
  constructor
  · exact fun h => h.1
  intro h
  rw [h]
  exact provision (certificate a) (start a) i

abbrev Controller (n : Nat) := Instrument (leastRule 0)
  (sensor (certificate a) (start a)) (usable (certificate a) (start a)) n

/-- The raw observation port is injective along the ray. At capacity
`n+1`, the resource demanded at stage `n` must suffice forever. -/
theorem controller (n : Nat) :
    Nonempty (Controller a n) ↔ ∀ i, n ≤ i → a i = a n := by
  rw [(link a).controller ordered (survey 2 0 (by decide) (by decide)) miss retains n]
  constructor
  · rintro ⟨k,le,_,r,ok⟩ i hi
    have x := (accepts a i r).mp (ok i (Nat.le_trans le hi))
    have y := (accepts a n r).mp (ok n le)
    exact Nat.succ.inj (x.symm.trans y)
  intro fixed
  refine ⟨n,Nat.le_refl _,?_,a n + 1,fun i hi => (accepts a i _).mpr (by rw [fixed i hi])⟩
  intro i j eq
  rw [reading,reading] at eq
  rw [Int.ofNat_inj.mp (cell.inj eq)]

/-- A switch from resource 1 to 2 at stage k needs exactly k+1 statuses. -/
theorem delayed (k n : Nat) :
    Nonempty (Controller (fun i => if i < k then 0 else 1) n) ↔ k ≤ n := by
  rw [controller]
  constructor
  · intro fixed
    exact Nat.le_of_not_gt fun lt => by
      have := fixed k (Nat.le_of_lt lt)
      simp [lt] at this
  intro le i hi
  simp [Nat.not_lt.mpr le,Nat.not_lt.mpr (Nat.le_trans le hi)]

theorem alternating (n : Nat) : ¬ Nonempty (Controller (fun i => i % 2) n) := by
  rw [controller]
  intro fixed
  have := fixed (n+1) (Nat.le_succ n)
  omega

end UHM.SourceCases

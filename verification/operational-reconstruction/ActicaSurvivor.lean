import ActicaRegeneration
import MathFoundations.Autogeny.Autopoiema
set_option autoImplicit false

/-! Validity ranges over arbitrary subfamilies, rather than being set
equal to an intended answer. The observed recurring organization
forgets the starting phase. One unit here counts a call. All material
inputs are inside the state, never an external argument to prod. -/
namespace UHM.Survivor
open ExistenceLaw SelfSupply
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
variable {d : Nat} {X : Type} (P : Source X d)

def recurrent (x : X) (s : Stock d) := ∀ n, ∃ m, n ≤ m ∧ stock P x m = s

theorem inherits (x : X) : recurrent P (tick P x) = recurrent P x := by
  have e (m) : stock P x (1+m) = stock P (tick P x) m := by
    unfold stock
    rw [shift]
    rfl
  funext s
  apply propext
  constructor
  · intro h n
    obtain ⟨m,l,r⟩ := h n
    exact ⟨1+m,by omega,(e m).trans r⟩
  · intro h n
    obtain ⟨m,l,r⟩ := h (1+n)
    refine ⟨m-1,by omega,?_⟩
    rw [← e,show 1+(m-1) = m by omega]
    exact r

abbrev source (K : X → Prop) : AutRealObj where
  S := X
  P := X
  R := Unit
  O := Stock d → Prop
  ev a x := some (P.act a x)
  prod x a _ := some (P.act a x)
  desc x := x
  sem := recurrent P
  Valid := K
  Goal x := P.read x ≠ P.read (tick P x)
  Admissible x a _ := P.read x ≠ P.read (P.act a x)
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Stock d
  obs := P.read
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

theorem correspondence (K : X → Prop) :
    Nonempty (SelfReproCert (source P K)) ↔
      ∀ y, K y → P.read y ≠ P.read (tick P y) ∧ K (tick P y) := by
  constructor
  · rintro ⟨cert⟩ y ky
    obtain ⟨z,eq,ok,_⟩ := cert.defined_next y ky
    have same : tick P y = z := Option.some.inj eq
    exact ⟨cert.admissible y ky,same.symm ▸ ok⟩
  · intro closed
    exact ⟨⟨fun _ => (),fun y k => (closed y k).1,fun y k =>
      ⟨tick P y,rfl,(closed y k).2,inherits P y⟩⟩⟩

/-- The algorithm selects the greatest carrier supporting the specified
Autogeny certificate, without assuming the certificate exists. -/
theorem exactClass (c : Complete P) (M : Meter d) (h : Checked P M) (x : X) :
    selects P x = true ↔ ∃ K : X → Prop, K x ∧ Nonempty (SelfReproCert (source P K)) := by
  rw [maximal P x c (fun z => closed P z (account P M z h))]
  exact ⟨fun ⟨K,k,a⟩ => ⟨K,k,(correspondence P K).mpr a⟩,
    fun ⟨K,k,a⟩ => ⟨K,k,(correspondence P K).mp a⟩⟩

/-- Selection by actual continuation. Among a finite cohort the
surviving labels stabilize after the longest individual decision time.
This gives no frequency bias between two persistent organizations. -/
def running (x : X) (n : Nat) := ∀ i, i < n → Changes P x i

theorem finiteHorizon (c : Complete P) (M : Meter d) (h : Checked P M) (x : X)
    {n : Nat} (l : start P x < n) : running P x n ↔ selects P x = true := by
  constructor
  · intro a
    have ne := a _ l
    simp only [selects,Bool.not_eq_true',decide_eq_false_iff_not]
    exact fun eq => ne (funext eq)
  · intro s i _
    exact (allSteps P x c).mp ((selection P x c (closed P x (account P M x h))).mp s) i

def deadline (xs : List X) := (xs.map (fun x => start P x + 1)).foldr max 0

theorem cohort (c : Complete P) (M : Meter d) (h : Checked P M) (xs : List X)
    {n : Nat} (enough : deadline P xs ≤ n) (x : X) (inList : x ∈ xs) :
    running P x n ↔ selects P x = true := by
  apply finiteHorizon P c M h
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    change max (start P y + 1) (deadline P ys) ≤ n at enough
    rcases List.mem_cons.mp inList with rfl|mem
    · omega
    · exact ih (by omega) mem

end UHM.Survivor

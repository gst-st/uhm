import ActicaPredictEntry
import ActicaSurvivor
set_option autoImplicit false

/-! Two positions on a reflecting ray. The actor emits an inward
command while apart, an outward one while together. The receiver
applies the same local map to both positions. No test of predictive
equivalence, period or distance enters the action. -/
namespace UHM.PredictPair
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open MathFoundations.Autogeny.Autopoiema
variable {x y : Nat × Nat}

def reflect : Nat → Nat
  | 0 => 1
  | n+1 => n

def localStep (a : Bool) (n : Nat) := if a then reflect n else n+1
def move (a : Bool) (x : Nat × Nat) := (localStep a x.1,localStep a x.2)
def together (x : Nat × Nat) := decide (x.1 = x.2)
def read (x : Nat × Nat) := (x.1 % 2,together x)
def lab : System (Nat × Nat) Bool Unit (Nat × Bool) := ⟨move,fun _ => read⟩

def act (a x : Nat × Nat) := move (!together a) x
def source : ExistenceLaw.Source (Nat × Nat) 1 := ⟨act,fun x _ => x.1 % 2⟩
def Aligned (x : Nat × Nat) := x.1 % 2 = x.2 % 2
def Simple (x : Nat × Nat) := x.1 = x.2 ∨ ¬ Aligned x

theorem flip (a : Bool) (i : Nat) : localStep a i % 2 = 1 - i % 2 := by
  cases a
  · change (i+1) % 2 = _
    omega
  cases i with
  | zero => rfl
  | succ i =>
    change i % 2 = 1 - (i+1) % 2
    omega

theorem aligned (a : Bool) (x) : Aligned (move a x) ↔ Aligned x := by
  simp only [Aligned,move,flip]
  constructor <;> intro e <;> omega

theorem after (a : Bool) (h : Simple x) : Simple (move a x) ∧
    read (move a x) = (1 - (read x).1,(read x).2) := by
  have eq : (move a x).1 = (move a x).2 ↔ x.1 = x.2 := by
    refine ⟨fun e => ?_,fun e => congrArg (localStep a) e⟩
    exact h.resolve_right (fun n => n ((aligned a x).mp (congrArg (· % 2) e)))
  constructor
  · unfold Simple
    rwa [eq,aligned]
  exact Prod.ext (flip a _) (by simp only [read,together,eq])

theorem faithful (h : Simple x) (k : Simple y) (e : read x = read y) :
    Equivalent lab x y := by
  rw [equivalent_iff_all_words]
  intro _ w
  induction w generalizing x y with
  | nil => exact e
  | cons a w ih =>
    exact ih (after a h).1 (after a k).1 (by
      change read (move a x) = read (move a y)
      rw [(after a h).2,(after a k).2,e])

theorem two (h : Simple x) :
    atWord lab x [] ≠ atWord lab x [true] ∧
    AccessProfile.Covers lab x [atWord lab x [],atWord lab x [true]] := by
  have shift : (move true x).1 % 2 = 1 - x.1 % 2 := flip true _
  constructor
  · intro e
    have eq : x.1 % 2 = (move true x).1 % 2 := congrArg Prod.fst
      (((AccessProfile.same _ _ _ _).mp e) _ (.seed ()))
    omega
  intro w
  have facts : Simple (run lab w x) ∧ together (run lab w x) = together x := by
    clear shift
    induction w generalizing x with
    | nil => exact ⟨h,rfl⟩
    | cons a w ih =>
      obtain ⟨ok,same⟩ := after a h
      obtain ⟨u,v⟩ := ih ok
      exact ⟨u,v.trans (congrArg Prod.snd same)⟩
  rw [List.mem_cons,List.mem_singleton]
  by_cases t : (run lab w x).1 % 2 = x.1 % 2
  · exact .inl ((AccessProfile.same _ _ _ _).mpr (faithful facts.1 h (Prod.ext t facts.2)))
  refine .inr ((AccessProfile.same _ _ _ _).mpr (faithful facts.1 (after true h).1 ?_))
  change read (run lab w x) = read (move true x)
  rw [(after true h).2]
  exact Prod.ext (show (run lab w x).1 % 2 = 1 - x.1 % 2 from by omega) facts.2

theorem organization :
    FreeLaw.Joint (FreeLaw.lift act) ∧
    Nonempty (SelfReproCert (Survivor.source source (fun _ => True))) := by
  refine ⟨FreeLaw.liftJoint _,(Survivor.correspondence _ _).mpr ?_⟩
  intro z _
  refine ⟨?_,trivial⟩
  intro e
  have eq : z.1 % 2 = localStep (!together z) z.1 % 2 := congrFun e 0
  rw [flip] at eq
  omega

/-- Both commands are actual applications in the same action. -/
def sender : Bool → Nat × Nat
  | true => (0,1)
  | false => (0,0)

theorem intervention (a : Bool) (x : Nat × Nat) :
    (FreeLaw.lift act).act (FreeLaw.embed (sender a)) (FreeLaw.embed x) =
      FreeLaw.embed (lab.step a x) := by
  cases a <;> rfl

end UHM.PredictPair

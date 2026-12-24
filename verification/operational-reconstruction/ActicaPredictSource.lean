import ActicaPredictReplay
import ActicaSurvivor
set_option autoImplicit false

/-! Interpret the same preparations and commands inside a binary action.
On self-application the source writes the opposite input bit. The observer
may be elsewhere. The command alphabet remains an explicit intervention. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open MathFoundations.Autogeny.Autopoiema
open FreeLaw
variable {V : Type} (g : V → V → Bool) (s d : V)

abbrev Body := Cmd g × State V

def pack (x : State V) : Body g := (.write (!(x s)),x)
def Valid (z : Body g) := z = pack g s z.2

variable [DecidableEq V]

def act (a z : Body g) := pack g s (step g s a.1 z.2)
def source : ExistenceLaw.Source (Body g) 1 := ⟨act g s,fun z _ => (z.2 s).toNat⟩

theorem organization :
    Joint (lift (act g s)) ∧ Valid g s (pack g s blank) ∧
    (∀ a z, Valid g s (act g s a z)) ∧
    Nonempty (SelfReproCert (Survivor.source (source g s) (Valid g s))) := by
  refine ⟨liftJoint _,rfl,fun _ _ => rfl,(Survivor.correspondence _ _).mpr ?_⟩
  intro z h
  refine ⟨?_,rfl⟩
  rw [show z = pack g s z.2 from h]
  intro e
  have bad : (z.2 s).toNat = (put z.2 s (!(z.2 s)) s).toNat := congrFun e 0
  simp only [put,ite_true] at bad
  revert bad
  cases z.2 s <;> decide

def instrument : System (Nat × Option (Body g)) (Cmd g) Unit Bool where
  step a := (lift (act g s)).act (embed (a,blank))
  read _ y := match y.2 with
    | none => false
    | some z => z.2 d

def start := embed (pack g s blank)

theorem realize (w : List (Cmd g)) (x : State V) :
    run (instrument g s d) w (embed (pack g s x)) =
    embed (pack g s (fire g s d w x)) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (step g s a x)

theorem reflect (p q : List (Cmd g)) :
    atWord (instrument g s d) (start g s) p = atWord (instrument g s d) (start g s) q ↔
      key g s d p = key g s d q := by
  unfold key start
  rw [AccessProfile.same,AccessProfile.same,equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [realize]
  exact Iff.rfl

theorem selection : PredictClosure.Finite (instrument g s d) (start g s) ↔ Bounded g s d := by
  rw [← finiteIff]
  constructor
  · rintro ⟨xs,h⟩
    obtain ⟨ps,rfl⟩ := PredictClosure.representatives _ _ xs
    refine ⟨ps.map (key g s d),fun w => ?_⟩
    obtain ⟨q,m,e⟩ := List.mem_map.mp (h w)
    exact List.mem_map.mpr ⟨q,m,(reflect g s d _ _).mp e⟩
  rintro ⟨xs,h⟩
  obtain ⟨ps,rfl⟩ := PredictClosure.representatives _ _ xs
  refine ⟨ps.map (atWord _ _),fun w => ?_⟩
  obtain ⟨q,m,e⟩ := List.mem_map.mp (h w)
  exact List.mem_map.mpr ⟨q,m,(reflect g s d _ _).mpr e⟩

end UHM.PredictWire

import ActicaExtension
import ActicaRouting
set_option autoImplicit false

/-! Exact simultaneous realizability of an accessibility order and a
partition by future self-tests. Reach is ordinary forward action, not
replacement of the agent slot, and no spatial metric is assumed. -/
namespace UHM.SelfContext
open MathFoundations.Metatheory.DualActica13
open FreeLaw Routing

variable {X : Type}

def walk (m : X → X → X) : List X → X → X
  | [], x => x
  | a :: w, x => walk m w (m a x)

def reaches (m : X → X → X) (x y : X) := ∃ w, walk m w x = y

theorem replay {m : X → X → X} {R : Setoid X} (h : stable m R)
    (w : List X) {x y : X} (e : R.r x y) : R.r (walk m w x) (walk m w y) := by
  induction w generalizing x y with
  | nil => exact e
  | cons a w ih => exact ih (h.1 a a _ _ (R.iseqv.refl a) e)

/-- Necessity uses the same concrete word. It holds on infinite parts too. -/
theorem necessary {m : X → X → X} {S : Actica13Sig} (p : Part m S) :
    Lift (reaches m) p.view := by
  rintro x y _ e ⟨w,rfl⟩
  exact ⟨_,⟨w,rfl⟩,replay p.respects w e⟩

/-- All of these steps are actual evaluations, including when a previous
result later plays the agent role. -/
theorem execute {m : X → X → X} {S : Actica13Sig} (p : Part m S)
    (sat : SatA4 S) (w : List X) (x : X) :
    (w.map p.point).foldl (fun y a => (S.eval (S.ρ a)).obj y) (p.point x) =
      p.point (walk m w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => rw [List.map_cons,List.foldl_cons,p.actual sat,ih,walk]

namespace Extension
open Cell
variable (m : X → X → X) (R : Setoid X)

/-- A path with arbitrary ambient commands that ends on a base label
can be projected onto a word of base commands. -/
theorem project (w : List (Point R)) (z : Point R) (y : X)
    (e : (walk (world m R).act w z).2 = some (base y)) :
    ∃ x, z.2 = some (base x) ∧ reaches m x y := by
  induction w generalizing z with
  | nil => exact ⟨y,e,[],rfl⟩
  | cons a w ih =>
    obtain ⟨x,step,v,h⟩ := ih _ e
    rcases a with ⟨_,_|a⟩
    · exact ⟨x,step,v,h⟩
    rcases z with ⟨_,_|z⟩
    · contradiction
    cases a <;> cases z <;>
      simp [ActicaRealization.table,op] at step
    rename_i i j
    exact ⟨j,rfl,i :: v,by rw [walk,step,h]⟩

theorem noShortcut (x y : X)
    (e : reaches (world m R).act ((part m R).point x) ((part m R).point y)) :
    reaches m x y := by
  obtain ⟨w,eq⟩ := e
  obtain ⟨a,first,h⟩ := project m R w _ y (congrArg Prod.snd eq)
  have same : x = a := Cell.base.inj (Option.some.inj first)
  exact same.symm ▸ h
end Extension

variable (P : X → X → Prop) (R : Setoid X)

/-- No designated test alphabet outside the definition of self-stability.
The sector must be closed and give exactly the reachability relation,
even if paths through the ambient source are allowed. -/
def Realized : Prop :=
  ∃ (S : Actica13Sig), Joint S ∧ ∃ (m : X → X → X) (p : Part m S),
    (∀ x y, reaches m x y ↔ P x y) ∧
    (∀ x y, reaches S.act (p.point x) (p.point y) → P x y) ∧
    (∀ x y, p.view.r x y ↔ R.r x y)

theorem obstruction (h : Realized P R) : Lift P R := by
  obtain ⟨_,_,_,p,paths,_,views⟩ := h
  intro x y z e path
  obtain ⟨a,u,v⟩ := necessary p x y z ((views _ _).mpr e) ((paths _ _).mpr path)
  exact ⟨a,(paths _ _).mp u,(views _ _).mp v⟩

theorem construct (refl : ∀ x, P x x) (trans : ∀ x y z, P x y → P y z → P x z)
    {m : X → X → X} (step : ∀ a x, P x (m a x))
    (direct : ∀ a x, P x a → m a x = a)
    (cong : ∀ a b x y, R.r a b → R.r x y → R.r (m a x) (m b y)) :
    Realized P R := by
  have st : stable m R := ⟨cong,fun x y _ =>
    ⟨fun _ => direct y y (refl _),fun _ => direct x x (refl _)⟩⟩
  have sound (x y : X) (e : reaches m x y) : P x y := by
    obtain ⟨w,rfl⟩ := e
    induction w generalizing x with
    | nil => exact refl x
    | cons a w ih => exact trans _ _ _ (step a x) (ih _)
  exact ⟨_,liftJoint _,m,Extension.part m R,
    fun x y => ⟨sound x y,fun e => ⟨[y],direct y x e⟩⟩,
    fun x y e => sound x y (Extension.noShortcut _ _ x y e),
    Extension.exactView m R st⟩

/-- On a finite decidable preorder the existential lifting condition
alone suffices to build one common action for every matched transition. -/
theorem classification [DecidableRel P] [DecidableRel R.r]
    (xs : List X) (all : ∀ x, x ∈ xs)
    (refl : ∀ x, P x x) (trans : ∀ x y z, P x y → P y z → P x z) :
    Realized P R ↔ Lift P R := by
  refine ⟨obstruction P R,fun h => ?_⟩
  obtain ⟨_,step,direct,cong⟩ := route P R xs all refl h
  exact construct P R refl trans step direct cong

end UHM.SelfContext

import Std
set_option autoImplicit false

/-! Equivariant selection without choice. Only the laws on the two
actions are used, so different labels may denote the same transport. -/
namespace OperationalNetwork.Inquiry.Symmetry

structure Action (G X Y : Type) where
  onX : G → X → X
  onY : G → Y → Y
  mul : G → G → G
  inv : G → G
  compX : ∀ g h x, onX (mul g h) x = onX g (onX h x)
  compY : ∀ g h y, onY (mul g h) y = onY g (onY h y)
  undoX : ∀ g x, onX (inv g) (onX g x) = x
  redoX : ∀ g x, onX g (onX (inv g) x) = x
  undoY : ∀ g y, onY (inv g) (onY g y) = y
  redoY : ∀ g y, onY g (onY (inv g) y) = y

variable {G X Y I : Type} (a : Action G X Y)

def Good (P : X → Y → Prop) :=
  ∀ g x y, P x y → P (a.onX g x) (a.onY g y)

def Commutes (f : X → Y) :=
  ∀ g x, f (a.onX g x) = a.onY g (f x)

def Fixed (x : X) (y : Y) :=
  ∀ g, a.onX g x = x → a.onY g y = y

/-- Explicit orbit representatives and routes. No selector for
responses or legal outputs is included in the chart. -/
structure Chart (I : Type) where
  rep : I → X
  index : X → I
  route : X → G
  stable : ∀ g x, index (a.onX g x) = index x
  arrive : ∀ x, a.onX (route x) (rep (index x)) = x

theorem isotropy {f : X → Y} (h : Commutes a f) (x : X) : Fixed a x (f x) := by
  intro g eq
  exact (h g x).symm.trans (congrArg f eq)

theorem independent {x : X} {y : Y} (fixed : Fixed a x y)
    (g h : G) (same : a.onX g x = a.onX h x) : a.onY g y = a.onY h y := by
  have loop : a.onX (a.mul (a.inv h) g) x = x := by
    rw [a.compX,same,a.undoX]
  have e := fixed _ loop
  rw [a.compY] at e
  exact (a.redoY h _).symm.trans (congrArg (a.onY h) e)

def extend (chart : Chart a I) (r : I → Y) (x : X) :=
  a.onY (chart.route x) (r (chart.index x))

theorem selection (chart : Chart a I) (P : X → Y → Prop) (good : Good a P) :
    (∃ f, Commutes a f ∧ ∀ x, P x (f x)) ↔
      ∃ r : I → Y, ∀ i, P (chart.rep i) (r i) ∧ Fixed a (chart.rep i) (r i) := by
  constructor
  · rintro ⟨f,h,ok⟩
    exact ⟨fun i => f (chart.rep i),fun i => ⟨ok _,isotropy a h _⟩⟩
  rintro ⟨r,v⟩
  refine ⟨extend a chart r,?_,?_⟩
  · intro g x
    unfold extend
    rw [chart.stable,← a.compY]
    apply independent a (v _).2
    rw [a.compX,chart.arrive,← chart.stable g x,chart.arrive]
  intro x
  have p := good (chart.route x) _ _ (v (chart.index x)).1
  rw [chart.arrive] at p
  exact p

theorem unique_forces (P : X → Y → Prop) (good : Good a P)
    (single : ∀ x u v, P x u → P x v → u = v)
    {f : X → Y} (ok : ∀ x, P x (f x)) : Commutes a f :=
  fun g x => single _ _ _ (ok _) (good g x _ (ok _))

end OperationalNetwork.Inquiry.Symmetry

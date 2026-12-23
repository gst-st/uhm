import ActicaCommonLaw
set_option autoImplicit false

/-! A law may initially use a different program in each experiment.
The free action algebra is an admissible closed part, by liftJoint.
No naturality under changes of carrier is assumed. -/
namespace UHM.Uniform
open FreeLaw SelfContext MathFoundations.Metatheory.DualActica13
variable {I X Y : Type}

abbrev Op (X : Type) := X → X → X
abbrev Rule (I : Type) := (X : Type) → Op X → (I → X) → X

def parallel (m : Op X) (n : Op Y) : Op (X × Y) :=
  fun a b => (m a.1 b.1,n a.2 b.2)

def zip (p : I → X) (q : I → Y) : I → X × Y := fun i => (p i,q i)

def GeneratedHere (m : Op X) (p : I → X) (x : X) :=
  ∃ t, eval m p t = x

def Internal (k : Rule I) : Prop :=
  ∀ X m p, GeneratedHere m p (k X m p)

def Coherent (k : Rule I) : Prop :=
  ∀ (X Y : Type) (m : Op X) (n : Op Y) (p : I → X) (q : I → Y),
    k (X × Y) (parallel m n) (zip p q) = (k X m p,k Y n q)

def program (t : Tree I) : Rule I := fun _ m p => eval m p t

def code (k : Rule I) : Tree I := k (Tree I) Tree.app Tree.var

theorem free (t : Tree I) : eval Tree.app Tree.var t = t := by
  induction t with
  | var => rfl
  | app u v l r => rw [eval,l,r]

theorem split (m : Op X) (n : Op Y) (p : I → X) (q : I → Y) (t : Tree I) :
    eval (parallel m n) (zip p q) t = (eval m p t, eval n q t) := by
  induction t with
  | var => rfl
  | app u v l r => rw [eval,l,r]; rfl

/-- Only products with the free sector are necessary. The conclusion
also entails transport along homomorphisms, a posteriori. -/
theorem graph (m : Op X) (p : I → X) (t : Tree I) (x : X) :
    GeneratedHere (parallel Tree.app m) (zip Tree.var p) (t,x) ↔ eval m p t = x := by
  constructor
  · rintro ⟨s,e⟩
    rw [split,free,Prod.mk.injEq] at e
    exact e.1 ▸ e.2
  · exact fun e => ⟨t,by rw [split,free,e]⟩

theorem universal (k : Rule I) :
    Internal k ∧ Coherent k ↔ k = program (code k) := by
  constructor
  · rintro ⟨inside,pair⟩
    funext X m p
    apply Eq.symm
    apply (graph m p _ _).mp
    unfold code
    rw [← pair]
    exact inside _ _ _
  · intro e
    have any (t : Tree I) : Internal (program t) ∧ Coherent (program t) :=
      ⟨fun _ _ _ => ⟨t,rfl⟩,fun _ _ m n p q => split m n p q t⟩
    exact e.symm ▸ any _

theorem unique (s t : Tree I) (eq : program s = program t) : s = t := by
  have h := congrArg code eq
  change eval Tree.app Tree.var s = eval Tree.app Tree.var t at h
  rwa [free,free] at h

theorem transport {m : Op X} {n : Op Y} (f : X → Y)
    (law : ∀ a b, f (m a b) = n (f a) (f b)) (p : I → X) (t : Tree I) :
    f (eval m p t) = eval n (f ∘ p) t := by
  induction t with
  | var => rfl
  | app u v l r => rw [eval,law,l,r,eval]

theorem records (k : Rule I) (h : Internal k ∧ Coherent k)
    {m : Op X} (R : Setoid X) (ok : stable m R)
    {p q : I → X} (same : ∀ i, R.r (p i) (q i)) :
    R.r (k X m p) (k X m q) := by
  rw [(universal k).mp h]
  unfold program
  induction code k with
  | var i => exact same i
  | app u v l r => exact ok.1 _ _ _ _ l r

/-- Contextual access of an actual surrounding Actica source, not
equivalence under all externally assigned readouts. -/
theorem ambient (k : Rule I) (h : Internal k ∧ Coherent k)
    {m : Op X} {S : Actica13Sig} (part : Part m S)
    {p q : I → X} (same : ∀ i, part.view.r (p i) (q i)) :
    k S.C.Obj S.act (part.point ∘ p) = part.point (k X m p) ∧
    part.view.r (k X m p) (k X m q) := by
  refine ⟨?_,records k h _ part.respects same⟩
  rw [(universal k).mp h]
  exact interpret part p _

/-- Thus even the ambient operation can be reconstructed from the
same tree on every closed part. This makes no assertion that an
arbitrary choice of subalgebra is a physical isolation. -/
theorem insideSource (k : Rule I) (h : Internal k ∧ Coherent k) (m : Op X) (p : I → X) :
    Joint (lift m) ∧ k (lift m).C.Obj (lift m).act (embed ∘ p) = embed (k X m p) := by
  refine ⟨liftJoint m,?_⟩
  rw [(universal k).mp h]
  exact liftEval m p _

end UHM.Uniform

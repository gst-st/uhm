import ActicaSelfContext
set_option autoImplicit false

/-! Exact range of restrictions of the ambient Autogeny relation.
This is an extension theorem, not a law selecting an extension. The
extra contexts are explicit. None changes a product inside the part. -/
namespace UHM.SelfContext
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open FreeLaw

inductive Cell (X Q : Type)
  | base (x : X)
  | ref (a : Q)
  | pair (a b : Q)

namespace Extension
open Cell
variable {X : Type} (m : X → X → X) (R : Setoid X)
abbrev Node := Cell X (Quotient R)
abbrev Point := Nat × Option (Node R)

/-- The only entry from base points into the additional comparisons.
After leaving the base by a left action, no left action can return. -/
def op : Node R → Node R → Node R
  | base a, base x => base (m a x)
  | ref a, base x => pair a (Quotient.mk R x)
  | pair a b, base _ => pair a b
  | _, ref a => ref a
  | _, pair a _ => pair a a

abbrev world := lift (op m R)

def part : Part m (world m R) where
  point x := embed (base x)
  inj := fun _ _ e => Cell.base.inj (Option.some.inj (congrArg Prod.snd e))
  active _ := (ActicaRealization.realized _).2.2.1 _
  acts _ _ := rfl

def shadow : Node R → Cell (Quotient R) (Quotient R)
  | base x => base (Quotient.mk R x)
  | ref a => ref a
  | pair a b => pair a b

def key (x : Point R) := (x.1, x.2.map (shadow R))

def same : Setoid (Point R) :=
  ⟨fun x y => key R x = key R y, fun _ => rfl, Eq.symm, Eq.trans⟩

theorem diagonal (a b : Quotient R) :
    fixed (world m R).act (embed (pair a b)) ↔ a = b := by
  change (embed (pair a a : Node R) = embed (pair a b)) ↔ _
  simp [embed]

/-- The two arguments carry independent but compatible identifications. -/
theorem operand (h : stable m R) (a b x y : Node R)
    (ab : shadow R a = shadow R b) (xy : shadow R x = shadow R y) :
    shadow R (op m R a x) = shadow R (op m R b y) := by
  cases a <;> cases b <;> cases x <;> cases y <;>
    simp only [shadow,op,Cell.base.injEq,Cell.pair.injEq,Cell.ref.injEq,
      and_self] at ab xy ⊢ <;> try contradiction
  all_goals first
    | exact Quotient.sound (h.1 _ _ _ _ (Quotient.exact ab) (Quotient.exact xy))
    | simp_all

theorem self (h : stable m R) (a b : Node R) (ab : shadow R a = shadow R b) :
    op m R a a = a ↔ op m R b b = b := by
  cases a <;> cases b <;> simp [op,shadow] at ab ⊢ <;> try contradiction
  · exact h.2 _ _ (Quotient.exact ab)
  all_goals simp_all

theorem invisible (h : stable m R) : stable (world m R).act (same R) := by
  constructor
  · rintro ⟨n,a⟩ ⟨n',b⟩ ⟨k,x⟩ ⟨k',y⟩ ab xy
    change key R _ = key R _ at ab xy ⊢
    simp only [key,Prod.mk.injEq] at ab xy
    obtain ⟨rfl,ab⟩ := ab
    obtain ⟨rfl,xy⟩ := xy
    cases a <;> cases b <;> cases x <;> cases y <;>
      simp [key,ActicaRealization.table] at ab xy ⊢ <;>
      try contradiction
    all_goals first | exact xy | exact operand m R h _ _ _ _ ab xy
  · rintro ⟨n,a⟩ ⟨k,b⟩ ab
    change key R _ = key R _ at ab
    simp only [key,Prod.mk.injEq] at ab
    obtain ⟨rfl,ab⟩ := ab
    cases a <;> cases b <;> simp only [Option.map,Option.some.injEq] at ab
    · exact Iff.rfl
    · contradiction
    · contradiction
    · change ((n+n,some (op m R _ _)) = (n,some _) ↔
        (n+n,some (op m R _ _)) = (n,some _))
      simp only [Prod.mk.injEq,Option.some.injEq]
      exact and_congr Iff.rfl (self m R h _ _ ab)

theorem exactView (h : stable m R) (x y : X) : (part m R).view.r x y ↔ R.r x y := by
  constructor
  · intro e
    let a := Quotient.mk R x
    have step := equivalent_step (system (world m R).act) e
      (.inl (embed (ref a : Node R)))
    have r := iff_of_eq (step _ (.seed ()))
    change fixed (world m R).act (embed (pair a a)) ↔
      fixed (world m R).act (embed (pair a (Quotient.mk R y))) at r
    rw [diagonal,diagonal] at r
    exact Quotient.exact (r.mp rfl)
  · intro e
    apply maximal _ (same R) (invisible m R h)
    change key R (embed (base x)) = key R (embed (base y))
    simp [key,embed,shadow,Quotient.sound (show R.r x y from e)]

end Extension

/-- The exact interval. All ambient actions in both slots are allowed.
The chosen test is *always* self-stability, including outside the part. -/
theorem range {X : Type} (m : X → X → X) (R : Setoid X) :
    stable m R ↔ ∃ S : Actica13Sig, Joint S ∧
      ∃ p : Part m S, ∀ x y, p.view.r x y ↔ R.r x y := by
  constructor
  · exact fun h => ⟨_,liftJoint _,Extension.part m R,Extension.exactView m R h⟩
  · rintro ⟨S,_,p,e⟩
    exact ⟨fun a b x y ab xy => (e _ _).mp (p.respects.1 a b x y
      ((e _ _).mpr ab) ((e _ _).mpr xy)),fun x y xy => p.respects.2 x y ((e _ _).mpr xy)⟩

end UHM.SelfContext

import ActicaUniformRule
import ActicaRecordOrder
set_option autoImplicit false

/-! When does a proposed recombination of two states determine
complementary coordinates respected by the dynamics? The test uses
only the two binary operations. Existence of a decomposition does
not by itself give an action program that can perform the splice. -/
namespace UHM.RegionLaw
open FreeLaw Uniform
variable {X : Type} {m r : Op X} {l d : X → X}

structure Laws (m r : Op X) : Prop where
  same : ∀ x, r x x = x
  rectangle : ∀ a b c e, r (r a b) (r c e) = r a e
  exchange : ∀ a b c e, m (r a b) (r c e) = r (m a c) (m b e)

/-- Each coordinate must predict its own value after application,
including changes of the acting object. -/
def Stable (m : Op X) (f : X → X) : Prop :=
  ∀ a b c e, f a = f b → f c = f e → f (m a c) = f (m b e)

structure Coordinates (m r : Op X) (l d : X → X) : Prop where
  separate : ∀ x y, l x = l y → d x = d y → x = y
  left : ∀ a b, l (r a b) = l a
  right : ∀ a b, d (r a b) = d b
  stableLeft : Stable m l
  stableRight : Stable m d

/-- No fixed point of m and no choice of representatives is needed.
In particular, m s s need not equal the anchor. -/
theorem anchored (s : X) (h : Laws m r) :
    Coordinates m r (fun x => r x s) (fun x => r s x) := by
  have restore (x : X) : r (r x s) (r s x) = x :=
    (h.rectangle x s s x).trans (h.same x)
  have keepLeft (a b c : X) : r (r a b) c = r a c := by
    have e := h.rectangle a b c c
    rwa [h.same c] at e
  have keepRight (a b c : X) : r a (r b c) = r a c := by
    have e := h.rectangle a a b c
    rwa [h.same a] at e
  refine ⟨?_,fun a b => keepLeft a b s,fun a b => keepRight s a b,?_,?_⟩
  · intro x y left right
    exact (restore x).symm.trans ((congr (congrArg r left) right).trans (restore y))
  · intro a b c e ab ce
    have k : m (r a s) (r c s) = m (r b s) (r e s) := congr (congrArg m ab) ce
    rw [h.exchange,h.exchange] at k
    exact (keepLeft _ (m s s) s).symm.trans
      ((congrArg (fun x => r x s) k).trans (keepLeft _ _ _))
  · intro a b c e ab ce
    have k : m (r s a) (r s c) = m (r s b) (r s e) := congr (congrArg m ab) ce
    rw [h.exchange,h.exchange] at k
    exact (keepRight s (m s s) _).symm.trans
      ((congrArg (r s) k).trans (keepRight _ _ _))

theorem recover (h : Coordinates m r l d) : Laws m r := by
  refine ⟨fun x => h.separate _ _ (h.left x x) (h.right x x),?_,?_⟩
  · intro a b c e
    apply h.separate
    · rw [h.left,h.left,h.left]
    · rw [h.right,h.right,h.right]
  · intro a b c e
    apply h.separate
    · rw [h.left]
      exact h.stableLeft _ _ _ _ (h.left a b) (h.left c e)
    · rw [h.right]
      exact h.stableRight _ _ _ _ (h.right a b) (h.right c e)

theorem classification (s : X) : Laws m r ↔ ∃ l d : X → X, Coordinates m r l d :=
  ⟨fun h => ⟨_,_,anchored s h⟩,fun ⟨_,_,h⟩ => recover h⟩

/-- If the two one-sided preparations are available, a single
application combines them. Their availability is a separate question. -/
theorem assemble (h : Laws m r) (e : X) (left : ∀ x, m e x = x)
    (right : ∀ x, m x e = x) (a b : X) : m (r a e) (r e b) = r a b := by
  rw [h.exchange,right,left]

open RecordOrder

def splice (a b : State) : State := (a.1,b.2)

theorem record : Laws join splice := ⟨fun _ => rfl,fun _ _ _ _ => rfl,fun _ _ _ _ => rfl⟩

theorem prepare (a b : State) :
    join (splice a blank) (splice blank b) = splice a b := by
  have idle (s : Slot) : write none s = s := by cases s <;> rfl
  exact assemble record blank (fun x => Prod.ext (idle x.1) (idle x.2)) single a b

def full (b : Bool) := done b b b b

theorem retainsFull (t : Tree Bool) : ∃ b, eval join full t = full b := by
  induction t with
  | var b => exact ⟨b,rfl⟩
  | app a b _ ih =>
    obtain ⟨v,e⟩ := ih
    exact ⟨v,by rw [eval,e]; rfl⟩

theorem inaccessible : ¬ GeneratedHere join full (splice (full false) (full true)) := by
  rintro ⟨t,e⟩
  obtain ⟨b,h⟩ := retainsFull t
  have bad := h.symm.trans e
  cases b <;> contradiction

open Lean Elab Command in
run_cmd
  for decl in [``anchored,``recover,``classification,``assemble,``record,``prepare,
      ``retainsFull,``inaccessible] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.RegionLaw

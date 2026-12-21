import ActicaFibreCost
import ActicaCorrelationAge
set_option autoImplicit false

/-! A fixed readout of a closed reversible source. The previous display
must be recoverable from the present one alone. Work with inhabited
labels by supplying one representative per display. No choice of a
probability law, time coordinate, alphabet or clearing operation. -/
namespace UHM.RecordLift
open FibreCost
variable {S V : Type} {o : S → V} {P : V → V}

def Retains (o : S → V) (F : S → S) :=
  ∀ x y, o (F x) = o (F y) → o x = o y

def Lifts (o : S → V) (P : V → V) (F : S → S) :=
  ∀ x, P (o (F x)) = o x

def New (o : S → V) (F : S → S) :=
  ∃ x y, o x = o y ∧ o (F x) ≠ o (F y)

theorem retains {F : S → S} (h : Lifts o P F) : Retains o F := by
  intro x y e
  exact (h x).symm.trans ((congrArg P e).trans (h y))

theorem past (D : Shuffle S) (h : Lifts o P D.run) (x : S) :
    P (o x) = o (D.undo x) := by simpa only [D.right] using h (D.undo x)

theorem predecessor (D : Shuffle S) (pick : V → S) (section_ : ∀ v, o (pick v) = v) :
    Retains o D.run ↔ ∃ P, Lifts o P D.run ∧ ∀ Q, Lifts o Q D.run → Q = P := by
  constructor
  · intro h
    refine ⟨fun v => o (D.undo (pick v)),?_,?_⟩
    · intro x
      apply h
      rw [D.right,section_]
    intro Q lift
    funext v
    exact (congrArg Q (section_ v)).symm.trans (past D lift _)
  rintro ⟨_,h,_⟩
  exact retains h

theorem branches (D : Shuffle S) (pick : V → S) (section_ : ∀ v, o (pick v) = v)
    (h : Lifts o P D.run) :
    New o D.run ↔ ∃ u v, P u = P v ∧ u ≠ v := by
  constructor
  · rintro ⟨x,y,e,n⟩
    exact ⟨_,_,(h x).trans (e.trans (h y).symm),n⟩
  rintro ⟨u,v,e,n⟩
  refine ⟨D.undo (pick u),D.undo (pick v),?_,?_⟩
  · rw [← past D h,← past D h,section_,section_,e]
  rwa [D.right,D.right,section_,section_]

theorem allPast {F : S → S} (h : Lifts o P F) (x : S) (n : Nat) :
    Nat.repeat P n (o (Nat.repeat F n x)) = o x := by
  induction n with
  | zero => rfl
  | succ n ih =>
    conv => lhs; arg 2; rw [Nat.add_comm]
    rw [CorrelationAge.join P]
    change Nat.repeat P n (P (o (F (Nat.repeat F n x)))) = _
    rw [h]
    exact ih

/-- A local matching of a parent's microstates with the disjoint
union of all its children's microstates. No equality of fibre sizes
across visible labels is presumed. -/
abbrev Fibre (o : S → V) (v : V) := {x : S // o x = v}

structure Match (o : S → V) (P : V → V) (v : V) where
  distribute : Fibre o v → Fibre (P ∘ o) v
  collect : Fibre (P ∘ o) v → Fibre o v
  recover : ∀ x, collect (distribute x) = x
  cover : ∀ y, distribute (collect y) = y

def localMap (D : Shuffle S) (h : Lifts o P D.run) (v : V) : Match o P v where
  distribute x := ⟨D.run x.val,(h _).trans x.property⟩
  collect y := ⟨D.undo y.val,(past D h _).symm.trans y.property⟩
  recover x := Subtype.ext (D.left x.val)
  cover y := Subtype.ext (D.right y.val)

variable (M : ∀ v, Match o P v)
def send (x : S) := ((M (o x)).distribute ⟨x,rfl⟩).val
def takeBack (x : S) := ((M (P (o x))).collect ⟨x,rfl⟩).val

theorem sendAt (v : V) (x : Fibre o v) : send M x.val = ((M v).distribute x).val := by
  rcases x with ⟨x,rfl⟩
  rfl

theorem takeAt (v : V) (y : Fibre (P ∘ o) v) : takeBack M y.val = ((M v).collect y).val := by
  rcases y with ⟨y,rfl⟩
  rfl

def assemble : Shuffle S where
  run := send M
  undo := takeBack M
  left x := (takeAt M _ ((M (o x)).distribute ⟨x,rfl⟩)).trans
    (congrArg Subtype.val ((M (o x)).recover _))
  right y := (sendAt M _ ((M (P (o y))).collect ⟨y,rfl⟩)).trans
    (congrArg Subtype.val ((M (P (o y))).cover _))

theorem realization : (∃ D : Shuffle S, Lifts o P D.run) ↔ Nonempty (∀ v, Match o P v) := by
  constructor
  · rintro ⟨D,h⟩
    exact ⟨localMap D h⟩
  rintro ⟨family⟩
  exact ⟨assemble family,fun x => ((family (o x)).distribute ⟨x,rfl⟩).property⟩

/-- A list of distinct successors of a display has no more microstates
than the original fibre. This still applies to an infinite ambient set. -/
theorem capacity [DecidableEq S] (D : Shuffle S) (h : Lifts o P D.run)
    (v : V) (stock kids : List S) (full : ∀ x, o x = v → x ∈ stock)
    (once : kids.Nodup) (child : ∀ y ∈ kids, P (o y) = v) :
    kids.length ≤ stock.length := by
  have nd : (kids.map D.undo).Nodup := by
    apply List.pairwise_map.mpr
    exact once.imp (fun {x y} ne e => ne (by simpa only [D.right] using congrArg D.run e))
  have sub : kids.map D.undo ⊆ stock := by
    intro x hx
    obtain ⟨y,hy,rfl⟩ := List.mem_map.mp hx
    exact full _ ((past D h _).symm.trans (child _ hy))
  simpa only [List.length_map] using FibreCost.fit nd sub

end UHM.RecordLift

import ActicaGeometryGap
import MathFoundations.Autogeny.ActionReflection
set_option autoImplicit false

/-! For a common instrument, changing the left setting and reversing
the last right command is a symmetry of the observed process precisely
in the middle geometry. The hidden dynamics need not be symmetric. -/
namespace UHM.GeometrySymmetry
open OperationalNetwork WordResponse Bell GeometryWords FreeLaw
open MathFoundations.Autogeny ActionObservation ActionReflection

inductive Key
  | left (i : Bool)
  | base
  | last (back : Bool)

def mirror : Key → Key
  | .left i => .left (!i)
  | .base => .base
  | .last b => .last (!b)

theorem involution (a) : mirror (mirror a) = a := by
  cases a <;> simp [mirror]

variable {A : Type}
structure Lab (A : Type) where
  q : List A → Int
  a : Bool → List A
  b : Bool → List A
  undo : List A

def Lab.side (L : Lab A) (i : Bool) : Row A := ⟨L.q,L.a i,L.b⟩
def Lab.word (L : Lab A) : Key → List A
  | .left i => L.a i
  | .base => L.b false
  | .last b => if b then L.undo else L.b true

def Lab.Valid (L : Lab A) := Paired (L.side false) (L.side true) ∧
  Undo L.q (L.b true) L.undo

variable (L : Lab A)
def add (a x : List A) := x ++ a
abbrev source (A : Type) := lift (add (A := A))
def system := actual (source A) (embed ∘ L.word)
  (fun (_ : Unit) x => sq L.q (x.2.getD []))
def start (A : Type) : (source A).C.Obj := embed []

theorem realized (A : Type) : Joint (source A) := liftJoint _

theorem trace (w : List Key) (x : List A) :
    run (system L) w (embed x) = embed (x ++ w.flatMap L.word) := by
  induction w generalizing x with
  | nil => rw [List.flatMap_nil,List.append_nil]; rfl
  | cons a w ih =>
    change run (system L) w (embed (x ++ L.word a)) = _
    rw [ih,List.flatMap_cons,List.append_assoc]

theorem reading (w : List Key) : (system L).read () (run (system L) w (start A)) =
    sq L.q (w.flatMap L.word) := by
  rw [start,trace,List.nil_append]
  rfl

theorem kernels (v : L.Valid) (zero : (L.side false).internal = 0) (i j : Key) :
    effect L.q (L.word (mirror i)) (L.word (mirror j)) =
      effect L.q (L.word i) (L.word j) := by
  have p : Experiment L.q := v.1.left.dynamics
  have diag (k) : effect L.q (L.a k) (L.a k) = 12 := by
    cases k
    · exact v.1.left.unitA
    · exact v.1.right.unitA
  have base (k) : effect L.q (L.a k) (L.b false) = 8 := by
    cases k
    · exact v.1.left.joint false
    · exact v.1.right.joint false
  have last (k) : effect L.q (L.a k) (L.b true) = polarity k 8 := by
    cases k
    · exact v.1.left.joint true
    · exact v.1.right.joint true
  have mixed : effect L.q (L.b false) (L.b true) = 0 := zero
  have reverse (k l) : effect L.q (L.b k) (L.a l) = effect L.q (L.a l) (L.b k) :=
    p.symm _ _
  have ab : effect L.q (L.a true) (L.a false) = effect L.q (L.a false) (L.a true) :=
    p.symm _ _
  have ba : effect L.q (L.b true) (L.b false) = 0 := (p.symm _ _).trans mixed
  rcases i with (_|_)|_|(_|_) <;> rcases j with (_|_)|_|(_|_) <;>
    simp [Lab.word,mirror,v.2.first p.toPairLaw,v.2.last p.toPairLaw,reverse,base,last,
      mixed,ba,polarity,diag,ab]

def Observable := ∃ F, Implements (system L) (start A) mirror F ∧
  (∀ x, F (F x) = x) ∧ ∀ G, Implements (system L) (start A) mirror G → G = F

theorem iffZero (v : L.Valid) :
    Observable L ↔ (L.side false).internal = 0 := by
  rw [Observable,← ActionReflection.classification _ _ _ involution]
  have p : Experiment L.q := v.1.left.dynamics
  constructor
  · intro h
    have e := h () [.base,.last false]
    rw [reading,reading] at e
    simp only [List.map_cons,List.map_nil,List.flatMap_cons,List.flatMap_nil,mirror,
      Lab.word,List.append_nil,Bool.not_false,↓reduceIte,Bool.false_eq_true] at e
    have same : sq L.q L.undo = sq L.q (L.b true) := by
      rw [sq,v.2.first p.toPairLaw,v.2.last p.toPairLaw,Int.neg_neg];rfl
    rw [p.plus,p.plus,same,v.2.last p.toPairLaw] at e
    change effect L.q (L.b false) (L.b true) = 0
    omega
  · intro z
    have diag (i) : sq L.q (L.word (mirror i)) = sq L.q (L.word i) := kernels L v z i i
    have test : Small L.q L.q 1 1 (L.word ∘ mirror) L.word := by
      refine ⟨fun i => congrArg (fun x => 1*x) (diag i),?_⟩
      intro i j
      simp only [Function.comp_apply,p.plus,diag,kernels L v z]
    rintro ⟨⟩ w
    rw [reading,reading,List.flatMap_map]
    exact Int.eq_of_mul_eq_mul_left (by decide : (1:Int) ≠ 0) (test.allPairs p p w w)

theorem iffEqual (v : L.Valid) {x y} (a : Gap (L.side false) x) (b : Gap (L.side true) y) :
    Observable L ↔ x = y := by
  rw [iffZero L v]
  have h := (reconstruct v.1 a b).2.1
  constructor <;> intro _ <;> omega

end UHM.GeometrySymmetry

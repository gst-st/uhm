import ActicaGeometrySymmetry
set_option autoImplicit false

/-! A readout need only preserve equality within a row.  Keep the
right-right pair out of the selection protocol. -/
namespace UHM.GeometryWords
open OperationalNetwork WordResponse Bell ResponseChoice
variable {A B : Type} {l : Row A} {r : Row B}

/-- Exact blind sector for comparisons between instruments on a fixed
row. Counts are signed totals, not the supports of the programs. -/
theorem blind {c : Bool → Counts} {D x a b : Int}
    (p : l.Calibrated c D) (q : r.Calibrated c D)
    {u v} (e : Profile l u x a b) (f : Profile r v x a b) :
    sq l.q u = sq r.q v ↔ l.internal = r.internal ∨ a = 0 ∨ b = 0 := by
  rw [value p e,value q f]
  constructor
  · intro z
    by_cases i : a = 0
    · exact .inr (.inl i)
    by_cases j : b = 0
    · exact .inr (.inr j)
    exact .inl (Int.eq_of_mul_eq_mul_left (by decide : (2 : Int) ≠ 0)
      (Int.eq_of_mul_eq_mul_right i (Int.eq_of_mul_eq_mul_right j (Int.add_left_cancel z))))
  · rintro (h|h|h) <;> simp [h]

/-- A trial carries concrete erasers. No numerical property of the
unknown right-right pair enters their specification. -/
structure Trial (l : Row A) (i : Bool) where
  z : List A
  u : List A
  first : Undo l.q (l.b false) z
  last : if i then u = l.b true else Undo l.q (l.b true) u

namespace Trial
variable {i : Bool} (t : Trial l i)
def ref := l.a ++ t.z
def test := t.ref ++ t.u
def Hit := sq l.q (t.test ++ t.test) = sq l.q t.ref

theorem available (p : Experiment l.q) (j : Bool) : Nonempty (Trial l j) := by
  obtain ⟨z,h⟩ := p.inverse (l.b false)
  cases j
  · obtain ⟨u,f⟩ := p.inverse (l.b true)
    exact ⟨⟨z,u,h,f⟩⟩
  · exact ⟨⟨z,l.b true,h,rfl⟩⟩

theorem reference (p : l.Calibrated (panel i) 12) : sq l.q t.ref = 8 := by
  have f : Profile l t.ref 1 1 0 := by
    intro w
    rw [ref,p.dynamics.left,t.first.first p.dynamics.toPairLaw]
    simp [Int.sub_eq_add_neg]
  rw [oriented p f]
  cases i <;> simp [GeometryFloor.energy,polarity]

theorem minimum (p : l.Calibrated (panel i) 12) :
    Reachable l t.test ∧ sq l.q t.test = 4 + 2*polarity i l.internal := by
  have f : Reachable l t.u ∧ ∀ w, effect l.q t.u w =
      -(polarity i 1)*effect l.q (l.b true) w := by
    have h := t.last
    cases i
    · have v : Undo l.q (l.b true) t.u := h
      refine ⟨.erase (.right _) v,fun w => ?_⟩
      rw [v.first p.dynamics.toPairLaw]; simp [polarity]
    · rw [show t.u = l.b true from h]
      exact ⟨.right true,fun w => by simp [polarity]⟩
  have a : Profile l t.test 1 1 (polarity i 1) := by
    intro w
    rw [test,ref,p.dynamics.left,p.dynamics.left,t.first.first p.dynamics.toPairLaw,
      f.2,Int.neg_mul,Int.one_mul,Int.one_mul]
    omega
  refine ⟨.append (.append .first (.erase (.right _) t.first)) f.1,?_⟩
  rw [oriented p a,show polarity i (polarity i 1) = 1 by cases i <;> rfl,GeometryFloor.attains]

theorem detect (p : l.Calibrated (panel i) 12) :
    t.Hit ↔ polarity i l.internal = -1 := by
  rw [Hit,reference t p,p.dynamics.plus,(minimum t p).2,
    show effect l.q t.test t.test = _ from (minimum t p).2]
  constructor <;> intro _ <;> omega

end Trial

theorem decode (p : Paired l r) (s : Trial l false) (t : Trial r true) :
    (s.Hit ↔ l.overlap = 22) ∧ (t.Hit ↔ l.overlap = 26) ∧
    (¬s.Hit ∧ ¬t.Hit ↔ l.overlap = 24) ∧ ¬(s.Hit ∧ t.Hit) := by
  rw [s.detect p.left,t.detect p.right,← p.common]
  have v := (distances l p.left).1
  obtain ⟨lo,hi⟩ := range p
  simp only [polarity,Bool.false_eq_true,↓reduceIte]
  refine ⟨?_,?_,?_,?_⟩
  · constructor <;> intro _ <;> omega
  · constructor <;> intro _ <;> omega
  · constructor
    · rintro ⟨_,_⟩
      omega
    · intro _
      constructor <;> intro _ <;> omega
  · rintro ⟨_,_⟩
    omega

end UHM.GeometryWords

namespace UHM.GeometrySymmetry
open OperationalNetwork WordResponse Bell GeometryWords FreeLaw ResponseChoice

open MathFoundations.Autogeny ActionReflection ActionObservation

/-- Independent prediction from a microscopic implementation. The
calibration is linked by the five individual steps and the current
reading at related states. No mixed reading or invariant trace is an
input. Neither surjectivity nor determinism of the relation is needed. -/
theorem predict {A : Type} (L : Lab A) (v : L.Valid)
    (T : MathFoundations.Metatheory.DualActica13.Actica13Sig)
    (act : MathFoundations.Metatheory.DualActica13.SatA4 T)
    (m : Key → T.C.Obj) (s : T.C.Obj) (read : T.C.Obj → Int)
    (J : T.C.Obj → T.C.Obj)
    (move : ∀ a x, J (T.act (m a) x) = T.act (m (mirror a)) (J x))
    (keep : ∀ x, read (J x) = read x) (ready : J s = s)
    (rel : T.C.Obj → List A → Prop) (init : rel s [])
    (next : ∀ a x u, rel x u → rel (T.act (m a) x) (u ++ L.word a))
    (meter : ∀ x u, rel x u → read x = sq L.q u) :
    (L.side false).overlap = 24 := by
  let S := actual T m (fun (_ : Unit) => read)
  have inv : Invariant S s mirror := fromApplication mirror T m _ act s J move
    (fun _ => keep) (by rw [ready]; exact equivalent_refl _ _)
  have traceRel (w : List Key) (x : T.C.Obj) (u : List A) (e : rel x u) :
      rel (run S w x) (u ++ w.flatMap L.word) := by
    induction w generalizing x u with
    | nil => simpa only [List.flatMap_nil,List.append_nil,run] using e
    | cons a w ih =>
      rw [List.flatMap_cons,← List.append_assoc]
      have f := next a x u e
      rw [act] at f
      exact ih _ _ f
  have agrees (w : List Key) :
      S.read () (run S w s) = sq L.q (w.flatMap L.word) := by
    have e := meter _ _ (traceRel w s [] init)
    rw [List.nil_append] at e
    exact e
  have visible : Observable L := by
    rw [Observable,← classification _ _ _ involution]
    rintro ⟨⟩ w
    rw [reading,reading,← agrees,← agrees]
    exact inv () w
  rw [(distances _ v.1.left).1,(iffZero L v).mp visible]
  rfl

/-- One and the same action and preparation, including a common command
for each erasure. Only the reading changes among the completions. -/
def counter (h : Int) : Lab Command :=
  ⟨q 6 4 h,fun i => (row 6 4 h i).a,(row 6 4 h false).b,[((0,0),(0,-1))]⟩

theorem sameActs (h k : Int) : (system (counter h)).step = (system (counter k)).step := rfl

theorem models (h : Int) (lo : -1 ≤ h) (hi : h ≤ 1) :
    Joint (source Command) ∧ (counter h).Valid ∧
    ((counter h).side false).internal = h ∧ (Observable (counter h) ↔ h = 0) := by
  obtain ⟨p,e⟩ := witness h lo hi
  have v : (counter h).Valid := by
    refine ⟨p,fun x y => ?_⟩
    apply congrArg (cost 6 4 h)
    induction x with
    | nil =>
      simp [counter,row,axis,pos,plus,Plane.add,← Int.add_assoc]
    | cons a x ih => exact congrArg (plus a) ih
  exact ⟨realized _,v,e,(iffZero _ v).trans (by rw [show ((counter h).side false).internal = h from e])⟩

end UHM.GeometrySymmetry

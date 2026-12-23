import ActicaGeometryFloor
import ActicaResponseChoice
set_option autoImplicit false

/-! Signed words on one row of the experiment. No assumed linear
representation of the original device or a bound on word length. -/
namespace UHM.GeometryWords
open OperationalNetwork WordResponse Bell GeometryFloor
variable {A : Type} (r : Row A)

inductive Reachable : List A → Prop
  | empty : Reachable []
  | first : Reachable r.a
  | right (j : Bool) : Reachable (r.b j)
  | append {u v} : Reachable u → Reachable v → Reachable (u ++ v)
  | erase {u v} : Reachable u → Undo r.q u v → Reachable v

def Profile (w : List A) (x a b : Int) :=
  ∀ z, effect r.q w z = x*effect r.q r.a z -
    a*effect r.q (r.b false) z - b*effect r.q (r.b true) z

variable {r}

theorem normal (p : Experiment r.q) {w : List A} (h : Reachable r w) :
    ∃ x a b, Profile r w x a b := by
  induction h with
  | empty => exact ⟨0,0,0,fun z => by simp [effect,p.zero]⟩
  | first => exact ⟨1,0,0,fun z => by simp⟩
  | right j =>
    cases j
    · exact ⟨0,-1,0,fun z => by simp⟩
    · exact ⟨0,0,-1,fun z => by simp⟩
  | append _ _ l t =>
    obtain ⟨x,a,b,u⟩ := l
    obtain ⟨y,c,d,v⟩ := t
    refine ⟨x+y,a+c,b+d,fun z => ?_⟩
    rw [p.left,u,v,Int.add_mul,Int.add_mul,Int.add_mul]
    omega
  | erase _ e ih =>
    obtain ⟨x,a,b,u⟩ := ih
    refine ⟨-x,-a,-b,fun z => ?_⟩
    rw [e.first p.toPairLaw,u,Int.neg_mul,Int.neg_mul,Int.neg_mul]
    omega

theorem multiply (p : Experiment r.q) {w} (e : Reachable r w) (n : Int) :
    ∃ u, Reachable r u ∧ ∀ z, effect r.q u z = n * effect r.q w z := by
  have times (k : Nat) : ∃ u, Reachable r u ∧ ∀ z,
      effect r.q u z = (k : Int) * effect r.q w z := by
    induction k with
    | zero => exact ⟨[],.empty,fun z => by simp [effect,p.zero]⟩
    | succ k ih =>
      obtain ⟨u,a,b⟩ := ih
      refine ⟨u ++ w,.append a e,fun z => ?_⟩
      rw [p.left,b,Int.natCast_succ,Int.add_mul,Int.one_mul]
  cases n with
  | ofNat k => exact times k
  | negSucc k =>
    obtain ⟨u,a,b⟩ := times (k+1)
    obtain ⟨v,c⟩ := p.inverse u
    refine ⟨v,.erase a c,fun z => ?_⟩
    rw [Undo.first c p.toPairLaw,b,show Int.negSucc k = -((↑(k+1 : Nat)) : Int) from rfl,Int.neg_mul]

theorem realize (p : Experiment r.q) (x a b : Int) :
    ∃ w, Reachable r w ∧ Profile r w x a b := by
  obtain ⟨u,e,s⟩ := multiply p .first x
  obtain ⟨v,f,t⟩ := multiply p (.right false) (-a)
  obtain ⟨w,g,h⟩ := multiply p (.right true) (-b)
  refine ⟨_,.append (.append e f) g,fun z => ?_⟩
  rw [p.left,p.left,s,t,h,Int.neg_mul,Int.neg_mul]
  omega

/-- General row identity. The calibration supplies three diagonal
terms and two mixed terms. The remaining term is observable internally. -/
theorem value {c : Bool → Counts} {D x a b : Int} {w : List A}
    (p : r.Calibrated c D) (e : Profile r w x a b) :
    sq r.q w = D*(x*x+a*a+b*b) - 2*x*(a*(c false).cross+b*(c true).cross) +
      2*r.internal*a*b := by
  have f (z : List A) : effect r.q z w = x*effect r.q r.a z -
      a*effect r.q (r.b false) z - b*effect r.q (r.b true) z := by
    rw [p.dynamics.symm,e]
  have u : effect r.q r.a r.a = D := p.unitA
  have v (j) : effect r.q (r.b j) (r.b j) = D := p.unitB j
  have l (j) : effect r.q (r.b j) r.a = (c j).cross := by
    rw [p.dynamics.symm,p.joint]
  have right : effect r.q (r.b true) (r.b false) = r.internal :=
    p.dynamics.symm _ _
  unfold sq
  rw [e,f,f,f,u,l,l,p.joint,p.joint,v,v,right]
  generalize (c false).cross = f₀
  generalize (c true).cross = f₁
  unfold Row.internal
  generalize effect r.q (r.b false) (r.b true) = g
  rw [Int.mul_assoc 2 x,Int.mul_add x,Int.mul_add 2]
  simp only [Int.mul_sub,Int.mul_add,Int.mul_assoc,
    Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

def panel := RecordWeights.weights 5 1 (by decide) (by decide)
def polarity (i : Bool) (b : Int) : Int := if i then -b else b

theorem oriented {i : Bool} (p : r.Calibrated (panel i) 12)
    {w x a b} (e : Profile r w x a b) :
    sq r.q w = energy (polarity i r.internal) x a (polarity i b) := by
  rw [value p e]
  have f : (panel i false).cross = 8 := by cases i <;> rfl
  have t : (panel i true).cross = polarity i 8 := by cases i <;> rfl
  rw [f,t]
  cases i <;> simp only [energy,polarity,↓reduceIte,Bool.false_eq_true,Int.mul_neg,Int.neg_mul,
    Int.neg_neg,Int.mul_add,Int.add_mul,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] <;>
    simp only [← Int.mul_assoc] <;> omega

def Gap (r : Row A) (g : Int) := (∃ w, Reachable r w ∧ sq r.q w = g ∧ 0 < g) ∧
  ∀ w, Reachable r w → 0 < sq r.q w → g ≤ sq r.q w

theorem shortest {i : Bool} (p : r.Calibrated (panel i) 12) (lo : -1 ≤ r.internal)
    (hi : r.internal ≤ 1) : Gap r (4 + 2*polarity i r.internal) := by
  have l : -1 ≤ polarity i r.internal := by cases i <;> simp [polarity] <;> omega
  have u : polarity i r.internal ≤ 1 := by cases i <;> simp [polarity] <;> omega
  constructor
  · obtain ⟨w,t,e⟩ := realize p.dynamics 1 1 (polarity i 1)
    refine ⟨w,t,?_,by omega⟩
    rw [oriented p e,show polarity i (polarity i 1) = 1 by cases i <;> rfl,attains]
  · intro w t q
    obtain ⟨x,a,b,e⟩ := normal p.dynamics t
    rw [oriented p e] at q ⊢
    by_cases nx : x = 0
    · by_cases na : a = 0
      · exact minimum _ _ _ _ l u (.inr (.inr fun nb =>
          (Int.ne_of_gt q) ((zero _ _ _ _ l u).mpr ⟨nx,na,nb⟩)))
      · exact minimum _ _ _ _ l u (.inr (.inl na))
    · exact minimum _ _ _ _ l u (.inl nx)

end UHM.GeometryWords

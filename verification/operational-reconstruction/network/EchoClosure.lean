import EchoFamilies
import EchoRigidity
import EchoUnits
import QuaternionOrbit
set_option autoImplicit false

/-! Classification of the effective device image of the finite source.
Zero devices and redundant labels need no exemptions. No multiplication
table or cardinality requirement is part of the hypotheses. -/
namespace OperationalNetwork.EchoSource.Menu
open QuaternionOrbit
variable {A I : Type} {M : Menu A I} {a b : A}

def Realized (M : Menu A I) (F : (I → Int) → I → Int) := ∃ u, M.run u = F

def Active (F : (I → Int) → I → Int) := ¬ ∀ v i, F v i = 0

theorem Axis.real (x : M.Axis a) :
    M.Realized (M.run a) ∧ M.Realized (neg (M.run a)) :=
  ⟨⟨a,rfl⟩,M.back a,funext fun v => funext (x.flip v)⟩

theorem Axis.scalar (x : M.Axis a) : M.Realized id ∧ M.Realized (neg id) := by
  constructor
  · refine ⟨M.link (M.back a) a,?_⟩
    funext v i
    rw [M.wire,x.flip,x.square,Int.neg_neg]
    rfl
  refine ⟨M.link a a,?_⟩
  funext v i
  rw [M.wire,x.square]
  rfl

theorem Axis.signs (x : M.Axis a) (o : I) :
    Active (M.run a) ∧ Active (neg (M.run a)) := by
  refine ⟨x.notZero o,?_⟩
  intro van
  apply x.notZero o
  intro v i
  have z : -M.run a v i = 0 := van v i
  omega

theorem Classified.cover (d : M.Classified) (o : I)
    (x : M.Axis a) (y : M.Axis b) (z : M.Axis (M.link a b))
    (F : (I → Int) → I → Int) :
    F ∈ orbit (M.run a) (M.run b) ↔ M.Realized F ∧ Active F := by
  have xy : M.run (M.link a b) = M.run a ∘ M.run b := funext (M.wire _ _)
  simp only [orbit,← xy,List.mem_cons,List.not_mem_nil,or_false]
  constructor
  · intro mem
    have idLive : Active (id : (I → Int) → I → Int) := fun e =>
      (by decide : (1 : Int) ≠ 0) (e (ones I) o)
    have negLive : Active (neg (id : (I → Int) → I → Int)) := fun e =>
      (by decide : (-1 : Int) ≠ 0) (e (ones I) o)
    rcases mem with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
    · exact ⟨x.scalar.1,idLive⟩
    · exact ⟨x.scalar.2,negLive⟩
    · exact ⟨x.real.1,(x.signs o).1⟩
    · exact ⟨x.real.2,(x.signs o).2⟩
    · exact ⟨y.real.1,(y.signs o).1⟩
    · exact ⟨y.real.2,(y.signs o).2⟩
    · exact ⟨z.real.1,(z.signs o).1⟩
    · exact ⟨z.real.2,(z.signs o).2⟩
  rintro ⟨⟨c,rfl⟩,live⟩
  rcases d c with ⟨dead,_⟩|⟨pos,_⟩|⟨minus,_⟩|u
  · exact False.elim (live dead)
  · exact .inl (funext pos)
  · exact .inr (.inl (funext fun v => funext (minus v)))
  right; right
  rcases d.pair o x u with (i|j)|⟨_,p⟩
  · exact .inl (funext i)
  · exact .inr (.inl (funext fun v => funext (j v)))
  right; right
  rcases d.pair o y u with (i|j)|⟨_,r⟩
  · exact .inl (funext i)
  · exact .inr (.inl (funext fun v => funext (j v)))
  right; right
  rcases d.third o z u p r with i|j
  · exact .inl (funext i)
  exact .inr (funext fun v => funext (j v))

variable [DecidableEq I]

theorem Source.classify (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels) :
    M.Classified := by
  intro a
  rcases s.norm labels full a with zero|unit
  · left
    refine ⟨zero,?_⟩
    intro v
    funext i
    have t := s.symmetric a v i
    have d : s.diagonal a = 0 := zero _ _
    rw [d,Int.mul_zero,Int.mul_zero,zero] at t
    rw [zero]
    omega
  right
  rcases s.kind a unit with pos|rest
  · left
    exact ⟨pos,fun v => by have e := unit v; rw [pos] at e; rw [pos,e]⟩
  right
  rcases rest with minus|odd
  · left
    refine ⟨minus,?_⟩
    intro v
    funext i
    have e := congrFun (unit v) i
    rw [show M.run a v = (fun j => -v j) from funext (minus v),M.sign] at e
    rw [minus]
    omega
  right
  refine ⟨?_,odd⟩
  intro v i
  have e := congrFun (unit v) i
  rw [odd] at e
  omega

theorem Source.eight (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels)
    (h : 0 < determinant s.bench.q a b) :
    let X := M.run a
    let Y := M.run b
    let image := orbit X Y
    image.length = 8 ∧ image.Nodup ∧
    (∀ F, F ∈ image ↔ M.Realized F ∧ Active F) ∧
    (∀ v i, X (X v) i = -v i) ∧ (∀ v i, Y (Y v) i = -v i) ∧
    (∀ v i, X (Y v) i = -Y (X v) i) := by
  have p : 0 < area s.bench.q [a] [b] := by
    rw [area,s.bench.twice,s.bench.twice,Int.mul_assoc,Int.mul_left_comm (s.bench.q [a]) 2,
      ← Int.mul_assoc]
    rw [determinant,Int.pow_succ,Int.pow_succ,Int.pow_zero,Int.one_mul] at h
    exact h
  have d := s.classify labels full
  obtain ⟨x,y,z,r⟩ := d.generate s.bench p
  exact ⟨rfl,distinct s.port _ _ (M.sign a) (M.sign b) x.square y.square r,
    d.cover s.port x y z,x.square,y.square,r⟩

#print axioms Classified.cover
#print axioms Source.eight
end OperationalNetwork.EchoSource.Menu

import ActicaInternalActivation
import ActicaReturnPort
set_option autoImplicit false

/-! No calendar of credits. A product sees the outlet during contact.
A refusal preserves the source. The returned medium feeds the next call. -/
namespace UHM.Powered
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Inquiry Iteration
open Development ReturnPort

variable {X O V : Type}
abbrev Work (X : Type) := X → Nat → Option X
variable (work : Work X)

def tick (p : X × Body) : X × Body :=
  ((work p.1 (pulse p.2).toNat).getD p.1,cycle p.2)
def block (p : X × Body) := tick work (tick work (tick work (tick work p)))
def history (p : X × Body) : Nat → X × Body
  | 0 => p
  | n+1 => block work (history p n)

variable {work} {P : System X X O V} {R : X → X → Prop} {a : X}
def Wired (work : Work X) (P : System X X O V) :=
  ∀ x, work x 0 = none ∧ work x 1 = some (P.step x x)

local notation "d" => name P.step a
variable (W : Wired work P)
include W

theorem one (s : Body) (i : Nat) :
    tick work (d i,s) = (d (i+(pulse s).toNat),cycle s) := by
  unfold tick
  cases pulse s <;> simp only [Bool.toNat_false,Bool.toNat_true,(W _).1,(W _).2] <;> rfl

theorem run (s : Body) (n : Nat) :
    history work (a,s) n = (d (n*quota s),s) := by
  induction n with
  | zero => rw [Nat.zero_mul]; rfl
  | succ n ih =>
    rw [history,ih,block,one W,one W,one W,one W,reset,Nat.succ_mul]
    simp only [quota,Nat.add_assoc]

/-- A criterion on finite constructions and initial physical occupancies.
The quantifiers on the left concern the executed source at all returns. -/
theorem exact_growth (L : OrderLaw P R) (up : R (P.step a a) a) (s : Body) :
    (∀ i j, R (history work (a,s) i).1 (history work (a,s) j).1 ↔ j ≤ i) ↔
      ¬ Trap P R a ∧ 2 ≤ available s ∧ available s ≤ 4 := by
  simp only [run W]
  constructor
  · intro strict
    have pos : 0 < quota s := by
      apply Nat.pos_of_ne_zero
      intro eq
      apply Nat.not_succ_le_self 0
      apply (strict 0 1).mp
      rw [eq,Nat.mul_zero]
      exact L.refl _
    refine ⟨?_,(covers s).mp pos⟩
    rintro ⟨z,h,base,stop⟩
    obtain ⟨k,hk⟩ := ceiling L up h
    have enough : k ≤ k * quota s := Nat.le_mul_of_pos_right k pos
    apply Nat.not_succ_le_self k
    apply (strict k (k+1)).mp
    exact L.trans (later L up enough) (L.trans hk (confines L base stop (born P a _)))
  rintro ⟨clear,ok⟩ i j
  have pos := (covers s).mpr ok
  refine ((criterion L up).mp clear _ _).trans ⟨?_,fun h => Nat.mul_le_mul_right _ h⟩
  exact fun h => Nat.le_of_not_gt fun lt => Nat.not_lt_of_ge h (Nat.mul_lt_mul_of_pos_right lt pos)

end UHM.Powered

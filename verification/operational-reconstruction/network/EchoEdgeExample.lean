import EchoSplit
set_option autoImplicit false

/-! Off-diagonal cancellation survives splitting a device into two
independent copies. The original four-port device connects every ordered
pair directly, while no pulse crosses the split. -/
namespace OperationalNetwork.EchoSplit
open EchoSource
open OperatorModel (I)

theorem localCancel (a : Command) (i j : Port) (ne : i ≠ j) :
    bank.run a (pulse i) j + bank.run (bank.back a) (pulse i) j = 0 := by
  obtain ⟨s,j⟩ := j
  have zero : pulse i (s,j) = 0 := ite_eq_right (Ne.symm ne)
  cases s <;> simp only [bank,run,Bool.false_eq_true,↓reduceIte,EchoGroup.evenPart,zero,
    Int.mul_zero]

theorem isolated (a : Command) (i j : Port) (ne : i.1 ≠ j.1) :
    bank.run a (pulse i) j = 0 := by
  have zero (k : I) : pulse i (j.1,k) = 0 := by
    apply ite_eq_right
    intro eq
    have e := congrArg Prod.fst eq
    exact ne e.symm
  simp only [bank,run,zero,EchoGroup.run,EchoGroup.read,Int.neg_zero,ite_self]

/-- The label j times the reverse of i carries the pulse with positive sign. -/
theorem route : ∀ i j : I,
    EchoGroup.menu.run (EchoGroup.link (false,j) (EchoGroup.back (false,i))) (pulse i) j = 1 :=
  by decide +kernel

theorem connected (i j : I) (_ : i ≠ j) :
    ∃ a, EchoGroup.menu.run a (pulse i) j ≠ 0 :=
  ⟨_,fun zero => (by decide : (1 : Int) ≠ 0) ((route i j).symm.trans zero)⟩

#print axioms localCancel
#print axioms isolated
#print axioms route
#print axioms connected
end OperationalNetwork.EchoSplit

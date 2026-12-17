import FiniteEcho
set_option autoImplicit false

/-! Two independently addressable banks of the very same devices.
The linked menu is still finite, transposes the pulse table, and
closes under cascades. Forgetting the orientation can now tell the
banks apart. The two ports see incompatible distances. -/
namespace OperationalNetwork.EchoSplit
open EchoSource EchoGroup WordResponse
open OperatorModel (I)
abbrev Port := Bool × I
abbrev Command := A × A

def run (a : Command) (v : Port → Int) (i : Port) :=
  EchoGroup.run (if i.1 then a.2 else a.1) (fun j => v (i.1,j)) i.2

def bank : Menu Command Port where
  run := run
  link a b := (link a.1 b.1,link a.2 b.2)
  back a := (back a.1,back a.2)
  twice a := by simp only [twice]
  reverse a b := by simp only [reverse]
  wire a b v := by
    funext i
    rcases i with ⟨s,i⟩
    cases s <;> simp only [run,Bool.false_eq_true,↓reduceIte,wire]
  add a v w i := by
    unfold run
    exact add _ (fun j => v (i.1,j)) (fun j => w (i.1,j)) _

theorem complete (a : Command) : a ∈ labels.flatMap (fun x => labels.map (Prod.mk x)) := by
  exact List.mem_flatMap.mpr ⟨a.1,full _,List.mem_map.mpr ⟨a.2,full _,rfl⟩⟩

theorem reciprocal : bank.Reciprocal := by
  rintro ⟨a,b⟩ ⟨u,i⟩ ⟨v,j⟩
  have silent (r : A) (k : I) : EchoGroup.run r (fun _ => 0) k = 0 := by
    have e := add r (fun _ => 0) (fun _ => 0) k
    simp only [Int.add_zero] at e
    omega
  cases u <;> cases v <;> simp [bank,run,pulse,silent]
  all_goals exact transpose _ _ _

def left := observe bank.drive (ones Port) (false,0)
def right := observe bank.drive (ones Port) (true,0)
def x : List Command := [(ix,one)]
def y : List Command := [(one,iy)]

theorem readings : left x = 4 ∧ right x = 0 ∧ left y = 0 ∧ right y = 4 ∧
    separation left x [] = 8 ∧ separation right x [] = 0 := by decide +kernel

theorem conflict : ¬ SameGeometry left right := by
  rintro ⟨p,r,pos,_,eq⟩
  have e := eq x []
  rw [readings.2.2.2.2.1,readings.2.2.2.2.2,Int.mul_zero] at e
  omega

theorem addressable (o : Port) : ¬ bank.Unaddressed o := by
  intro h
  have a := bank.copies h x (ones Port) (false,0)
  have b := bank.copies h x (ones Port) (true,0)
  have same : left x = right x := congrArg Neg.neg (a.symm.trans b)
  rw [readings.1,readings.2.1] at same
  contradiction

#print axioms reciprocal
#print axioms conflict
#print axioms addressable
end OperationalNetwork.EchoSplit

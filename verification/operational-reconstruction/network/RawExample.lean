import EchoGroup
import RawDevices
set_option autoImplicit false

/-! The eight signed permutations as raw devices. The transpose test
is finite. The copy test holds for arbitrary integer inputs. -/
namespace OperationalNetwork.EchoGroup
open OperatorModel

def menu : EchoSource.Menu A I where
  run := run
  back := back
  link := link
  twice := twice
  reverse := reverse
  wire := wire
  add := add

def ports : List I := [0,1,2,3]

theorem portsFull : ∀ i, i ∈ ports := by
  simp only [ports,List.mem_cons,List.not_mem_nil]
  decide

theorem transpose : ∀ (a : A) (i j : I),
    run (back a) (fun k => if k = i then (1:Int) else 0) j =
    run a (fun k => if k = j then (1:Int) else 0) i := by
  rintro ⟨s,t⟩
  revert s t
  decide +kernel

/-- Only the two scalar devices have a nonzero even part. -/
theorem evenPart (a : A) (v : Signal) (i : I) :
    run a v i + run (back a) v i =
      (if a.2 = 0 then (if a.1 then -2 else 2) else 0) * v i := by
  have four : ∀ j : I, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by decide
  obtain ⟨s,t⟩ := a
  cases s <;> rcases four t with rfl|rfl|rfl|rfl <;> rcases four i with rfl|rfl|rfl|rfl
  all_goals simp +decide [run,read,back,link,phase] <;> omega

theorem blind (a : A) (v : Signal) (i : I) :
    run a (fun _ => v i) 0 + run (back a) (fun _ => v i) 0 =
      run a v i + run (back a) v i := by
  rw [evenPart,evenPart]

#print axioms menu
#print axioms portsFull
#print axioms transpose
#print axioms evenPart
#print axioms blind

end OperationalNetwork.EchoGroup

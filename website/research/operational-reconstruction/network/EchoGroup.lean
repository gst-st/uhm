import OperatorModel
set_option autoImplicit false

/-!
A finite circuit alphabet. A label consists of a sign bit (true means
negative) and a basis index (scalar, i, j, k). Multiplication fixes the
cyclic orientation ij = k, jk = i, ki = j. The circuit routes four
integer inputs by a signed permutation derived from this same table.
-/
namespace OperationalNetwork.EchoGroup
open OperatorModel TurnModel

abbrev A := Bool × I

def one : A := (false,0)
def minus : A := (true,0)
def ix : A := (false,1)
def iy : A := (false,2)
def iz : A := (false,3)
def nx : A := (true,1)
def ny : A := (true,2)
def nz : A := (true,3)

def labels : List A := [one,minus,ix,iy,iz,nx,ny,nz]

theorem full : ∀ a, a ∈ labels := by
  rintro ⟨s,i⟩
  simp only [labels,List.mem_cons,List.not_mem_nil]
  revert s i
  decide

theorem eight : labels.length = 8 ∧ labels.Nodup := by decide

def phase (i j : I) : Bool :=
  decide (i ≠ 0 ∧ j ≠ 0 ∧ ¬ ((i = 1 ∧ j = 2) ∨ (i = 2 ∧ j = 3) ∨ (i = 3 ∧ j = 1)))

def link (a b : A) : A := (a.1 ^^ b.1 ^^ phase a.2 b.2, a.2 ^^^ b.2)

def back (a : A) : A := (a.1 ^^ decide (a.2 ≠ 0), a.2)

theorem twice : ∀ a, back (back a) = a := by
  rintro ⟨s,i⟩
  revert s i
  decide

theorem reverse : ∀ a b, back (link a b) = link (back b) (back a) := by
  rintro ⟨s,i⟩ ⟨t,j⟩
  revert s i t j
  decide +kernel

theorem assoc : ∀ a b c, link (link a b) c = link a (link b c) := by
  rintro ⟨s,i⟩ ⟨t,j⟩ ⟨u,k⟩
  revert s i t j u k
  decide +kernel

theorem group : ∀ a, link a one = a ∧ link one a = a ∧
    link a (back a) = one ∧ link (back a) a = one := by
  rintro ⟨s,i⟩
  revert s i
  decide

def read (a : A) (v : Signal) := if a.1 then -v a.2 else v a.2

/-- Output i reads the signed input at a⁻¹ i. -/
def run (a : A) (v : Signal) (i : I) := read (link (back a) (false,i)) v

private theorem pull (a b : A) (v : Signal) :
    read b (run a v) = read (link (back a) b) v := by
  obtain ⟨s,i⟩ := b
  cases s <;> simp [read,run,link]
  split <;> simp_all

theorem wire (a b : A) (v : Signal) : run (link a b) v = run a (run b v) := by
  funext i
  rw [run,run,pull,reverse,assoc]

theorem add (a : A) (v w : Signal) (i : I) :
    run a (fun j => v j + w j) i = run a v i + run a w i := by
  simp only [run,read]
  split <;> omega

/-- Project a circuit label to its signed imaginary-axis command.
The two scalar labels both have empty projection. -/
def direction (a : A) : Vec :=
  let n : Int := if a.1 then -1 else 1
  (if a.2 = 1 then n else 0, if a.2 = 2 then n else 0, if a.2 = 3 then n else 0)

def project (a : A) : Word := program (direction a)

theorem projections : project ix = ex ∧ project iy = ey ∧ project iz = ez :=
  ⟨rfl,rfl,rfl⟩

private theorem four : ∀ i : I, i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by decide

theorem difference (a : A) (v : Signal) (i : I) :
    run a v i - run (back a) v i = 2 * D (project a) v i := by
  rw [D,project,realize]
  obtain ⟨s,j⟩ := a
  cases s <;> rcases four j with rfl|rfl|rfl|rfl <;> rcases four i with rfl|rfl|rfl|rfl
  all_goals
    simp +decide [run,read,link,back,phase,left,components,direction]
    <;> omega

#print axioms full
#print axioms eight
#print axioms twice
#print axioms reverse
#print axioms assoc
#print axioms group
#print axioms wire
#print axioms add
#print axioms projections
#print axioms difference

end OperationalNetwork.EchoGroup

import BellPrefix
set_option autoImplicit false

/-! Concrete classical counters for sharpness, not premises of the
upper bound. A setting pair gives four integer outcome masses from
squared sums and differences of the two displacements. -/
namespace OperationalNetwork.Bell.Plane
open WordResponse
abbrev V := Int × Int
def add (x y : V) : V := (x.1+y.1,x.2+y.2)
def sub (x y : V) : V := (x.1-y.1,x.2-y.2)
def energy (x : V) := x.1*x.1 + x.2*x.2
def dot (x y : V) := x.1*y.1 + x.2*y.2
def cost (x : V) := 4 * energy x
def position : List V → V
  | [] => (0,0)
  | x::xs => add x (position xs)
def reading (w : List V) := cost (position w)

theorem sum (x y : List V) : position (x ++ y) = add (position x) (position y) := by
  induction x with
  | nil => simp [position,add]
  | cons a x ih => simp only [List.cons_append,position,ih,add,Int.add_assoc]

theorem positive (x : V) : 0 ≤ energy x := by
  have l := Int.sq_nonneg x.1
  have r := Int.sq_nonneg x.2
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at l r
  exact Int.add_nonneg l r

theorem plus (x y : V) : energy (add x y) = energy x + energy y + 2 * dot x y := by
  simp only [energy,add,dot,Int.mul_add,Int.add_mul,Int.mul_comm]
  omega

theorem minus (x y : V) : energy (sub x y) = energy x + energy y - 2 * dot x y := by
  simp only [energy,sub,dot,Int.mul_sub,Int.mul_comm]
  omega

theorem response (w v : List V) : effect reading w v = 8 * dot (position w) (position v) := by
  unfold effect reading cost
  rw [sum,plus]
  omega

theorem experiment : Experiment reading := by
  refine ⟨⟨rfl,?_⟩,⟨0,fun w => ?_⟩,?_⟩
  · intro a b w
    rw [response]
    simp only [reading,position,sum,cost,add,energy,dot,Int.add_zero,Int.add_mul,Int.mul_add,
      Int.mul_comm]
    omega
  · have := positive (position w)
    unfold reading cost
    omega
  intro a
  have erase (w) : position (a :: (-a.1,-a.2) :: w) = position w := by
    simp only [position,add,← Int.add_assoc,Int.add_right_neg,Int.zero_add]
  exact ⟨[(-a.1,-a.2)],congrArg cost (erase []),
    fun i => congrArg (fun y => cost (add i y)) (erase []),
    fun i => congrArg cost (erase [i])⟩

def counts (x y : V) : Counts :=
  ⟨energy (add x y), energy (sub x y), energy (sub x y), energy (add x y),
    positive _,positive _,positive _,positive _⟩

theorem totals (x y : V) :
    (counts x y).size = 4*(energy x + energy y) ∧
    (counts x y).left = 2*(energy x + energy y) ∧
    (counts x y).right = 2*(energy x + energy y) ∧
    (counts x y).cross = 8*dot x y := by
  simp only [Counts.size,Counts.left,Counts.right,Counts.cross,counts,plus,minus]
  exact ⟨by omega,by omega,by omega,by omega⟩

theorem repeated (w : List V) : sq reading w = 8 * energy (position w) := response w w

def probe (x : V) (b : Bool → V) : Row V := ⟨reading,[x],fun j => [b j]⟩

theorem fit (x : V) (b : Bool → V) (balanced : ∀ j, energy (b j) = energy x) :
    (probe x b).Match (fun j => counts x (b j)) := by
  intro j
  rw [Counts.oneLeft,Counts.oneRight,Counts.together,(totals ..).1]
  simp only [probe,repeated,List.cons_append,List.nil_append,position,add,Int.add_zero,balanced,
    Counts.agree,counts]
  change 8 * energy x = 4 * (energy x + energy x) ∧ _
  exact ⟨by omega,by omega,by omega⟩

def grid (a b : Bool → V) : Box := fun i j => counts (a i) (b j)

theorem valid {a b : Bool → V} {d : Int} (pos : 0 < d)
    (p : ∀ i, energy (a i) = d) (q : ∀ j, energy (b j) = d) :
    Fair (grid a b) (8*d) ∧ NoSignal (grid a b) ∧
    ∀ i, (probe (a i) b).Match (grid a b i) := by
  refine ⟨⟨by omega,fun i j => ?_⟩,⟨fun i => ?_,fun j => ?_⟩,
    fun i => fit (a i) b (fun j => (q j).trans (p i).symm)⟩
  · rw [grid,(totals ..).1,p,q]; omega
  · simp only [grid,(totals ..).2.1,q]
  · simp only [grid,(totals ..).2.2.1,p]

#print axioms experiment
#print axioms valid
end OperationalNetwork.Bell.Plane

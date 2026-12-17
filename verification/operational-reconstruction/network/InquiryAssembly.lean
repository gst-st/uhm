import InquiryLoom
set_option autoImplicit false

/-! A switch that can copy unrelated data. Raw frames have seven
positions, including the entire scratch space. No hardwired Boolean
control predicate is used at any of the three contacts. -/
namespace OperationalNetwork.Inquiry.Assembly

structure Frame where
  data : Bool
  link : Bool
  left : Bool
  right : Bool
  first : Bool
  second : Bool
  third : Bool
  deriving DecidableEq, BEq

def outer (v : Frame) : Frame :=
  let (x,p,a,b) := Product.step (v.data,v.link,v.first,v.second)
  {v with data := x, link := p, first := a, second := b}

def inner (v : Frame) : Frame :=
  let (d,y,z,c) := Product.step (v.first,v.left,v.right,v.third)
  {v with first := c, left := y, right := z, third := d}

def operate (v : Frame) := outer (inner (outer v))

def marks (v : Frame) :=
  v.data.toNat + v.link.toNat + v.left.toNat + v.right.toNat +
    v.first.toNat + v.second.toNat + v.third.toNat

theorem outer_law (v : Frame) : outer (outer v) = v ∧ marks (outer v) = marks v := by
  constructor
  · rcases v with ⟨x,p,u,w,a,b,c⟩
    cases x <;> cases p <;> cases a <;> cases b <;> rfl
  have h := Product.preserves (v.data,v.link,v.first,v.second)
  simp only [outer,marks]
  generalize Product.step (v.data,v.link,v.first,v.second) = q at *
  rcases q with ⟨a,b,c,d⟩
  simp only [Product.weight] at *
  omega

theorem inner_law (v : Frame) : inner (inner v) = v ∧ marks (inner v) = marks v := by
  constructor
  · rcases v with ⟨x,p,u,w,a,b,c⟩
    cases u <;> cases w <;> cases a <;> cases c <;> rfl
  have h := Product.preserves (v.first,v.left,v.right,v.third)
  simp only [inner,marks]
  generalize Product.step (v.first,v.left,v.right,v.third) = q at *
  rcases q with ⟨a,b,c,d⟩
  simp only [Product.weight] at *
  omega

theorem reversible (v : Frame) : operate (operate v) = v ∧ marks (operate v) = marks v := by
  unfold operate
  rw [(outer_law _).1,(inner_law _).1,(outer_law _).1,(outer_law _).2,
    (inner_law _).2,(outer_law _).2]
  exact ⟨rfl,rfl⟩

def rig (x p y : Bool) (r : Bool) : Frame := ⟨x,p,y,!y,r,r,r⟩

/-- The two control wires and all three ancillas are returned, even
with a dirty target. The unused complementary controls need not move. -/
theorem calculate (x p y r : Bool) :
    operate (rig x p y r) = rig x p (y ^^ ((x ^^ r) && (p ^^ r))) r := by
  cases x <;> cases p <;> cases y <;> cases r <;> rfl

/-- No choice of the scratch bits in response to the payload.
Even testing the left output on one target phase suffices. -/
def calibrated (r a b c : Bool) : Prop :=
  ∀ x p : Bool, (operate ⟨x,p,false,true,a,b,c⟩).left = ((x ^^ r) && (p ^^ r))

theorem calibration (r a b c : Bool) : calibrated r a b c ↔ a = r ∧ b = r ∧ c = r := by
  unfold calibrated
  cases r <;> cases a <;> cases b <;> cases c <;> decide

/-- Logical coordinates are used only at the boundary. -/
def run (r p x y : Bool) : Bool :=
  (operate (rig (x ^^ r) (p ^^ r) (y ^^ r) r)).left ^^ r

theorem response (r p x y : Bool) : run r p x y = (y ^^ (x && p)) := by
  rw [run,calculate]
  cases r <;> cases p <;> cases x <;> cases y <;> rfl

theorem distinguish (r p q : Bool) : (∀ x y, run r p x y = run r q x y) ↔ p = q := by
  constructor
  · intro h
    simpa [response] using h true false
  rintro rfl x y
  rfl

#print axioms reversible
#print axioms calculate
#print axioms calibration
#print axioms response
end OperationalNetwork.Inquiry.Assembly

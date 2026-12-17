import InquiryProduct
import InquiryWindows
set_option autoImplicit false

/-! A five-site device with no prepared auxiliary. Neither a logical
blank nor the polarity of the fifth site is supplied by the experimenter.
The word also runs on rows that admit no interpretation as paired rails. -/
namespace OperationalNetwork.Inquiry.CarrierLoop

abbrev Row := Bool × Bool × Bool × Bool × Bool
def split (z : Row) : Product.Four := (z.1,z.2.2.1,z.2.2.2.1,z.2.2.2.2)
def place (q : Product.Four) (b : Bool) : Row := (q.2.1,q.2.2.1,q.2.2.2,b,q.1)
def step (z : Row) : Row := place (Product.step (split z)) z.2.1
def rotate (z : Row) : Row := (z.2.2.1,z.2.1,z.2.2.2.1,z.2.2.2.2,z.1)
def mass (z : Row) := Product.weight (split z) + z.2.1.toNat

def encode (r x y : Bool) : Row := (x ^^ r,!(x ^^ r),y ^^ r,!(y ^^ r),r)
def live (z : Row) : Bool :=
  z.1 != z.2.1 && z.2.2.1 != z.2.2.2.1 && (z.1 != z.2.2.2.2 || z.2.2.1 != z.2.2.2.2)
def eligible (z : Row) := mass z == 2 || mass z == 3

theorem weight (z : Row) : mass (step z) = mass z := by
  have h := Product.preserves (split z)
  simp only [mass,step,split,place,Product.weight] at *
  omega

def undo (z : Row) : Row :=
  let q := Product.step (z.2.2.2.2,z.1,z.2.1,z.2.2.1)
  (q.1,z.2.2.2.1,q.2.1,q.2.2.1,q.2.2.2)

theorem inverse (z : Row) : undo (step z) = z ∧ step (undo z) = z := by
  let f : Product.Four → Row := fun q => (q.1,z.2.1,q.2.1,q.2.2.1,q.2.2.2)
  exact ⟨congrArg f (Product.involutive (split z)),
    congrArg (fun q => place q z.2.2.2.1) (Product.involutive (z.2.2.2.2,z.1,z.2.1,z.2.2.1))⟩

theorem mark (r x y : Bool) :
    step (encode r x y) = encode r (x ^^ y) x := by
  cases r <;> cases x <;> cases y <;> rfl

def twin (r : Bool) := encode r true true
def emptyLeft (r : Bool) := encode r false true
def emptyRight (r : Bool) := encode r true false

theorem renewal (r : Bool) :
    step (twin r) = emptyLeft r ∧ step (emptyLeft r) = emptyRight r ∧
    step (emptyRight r) = twin r := by
  simp [twin,emptyLeft,emptyRight,mark]

theorem productive (z : Row) :
    live z = true ↔ ∃ r, z = twin r ∨ z = emptyLeft r ∨ z = emptyRight r := by
  rcases z with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;>
    simp [live,twin,emptyLeft,emptyRight,encode]

theorem no_capture (z : Row) : live (step z) = live z := by
  rcases z with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> rfl

/-- Try a whole three-tick orbit, then change partners independently
of the signal. At the two usable weights the trial itself restores the
entire row, even on a failed pairing. -/
def trial (z : Row) := step (step (step z))
def round (z : Row) := rotate (trial z)
def visit (z : Row) :=
  live z || live (round z) || live (round (round z)) || live (round (round (round z)))

theorem restored (z : Row) (h : eligible z = true) : trial z = z := by
  rcases z with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> first | rfl | contradiction

theorem visit_iff (z : Row) : visit z = eligible z := by
  rcases z with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> rfl

theorem stable (z : Row) : eligible (round z) = eligible z := by
  have eq : mass (rotate (trial z)) = mass (trial z) := by
    simp only [mass,rotate,Product.weight,split]
    omega
  simp only [eligible,round,eq]
  simp only [trial,weight]

theorem four (z : Row) (h : eligible z = true) :
    round (round (round (round z))) = z := by
  have h1 := (stable z).trans h
  have h2 := (stable _).trans h1
  have h3 := (stable _).trans h2
  rw [round,restored _ h3,round,restored _ h2,round,restored _ h1,round,restored _ h]
  rfl

def rows : List Row :=
  let b := [false,true]
  b.flatMap fun a => b.flatMap fun t => b.flatMap fun c => b.flatMap fun d =>
    b.map fun e => (a,t,c,d,e)

theorem covers (z : Row) : z ∈ rows := by
  rcases z with ⟨a,b,c,d,e⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

theorem census :
    (rows.filter eligible).Nodup ∧ (rows.filter eligible).length = 20 ∧
    (rows.filter live).length = 6 := by decide

/-- Count entry frames, not letters or individual ticks. No sequence of
three fixed injective maps can bring every usable row to a live entry. -/
theorem minimum (frames : List (Row → Row))
    (inj : ∀ f ∈ frames, Function.Injective f)
    (hit : ∀ z, eligible z = true → ∃ f ∈ frames, live (f z) = true) :
    4 ≤ frames.length := by
  have h := Windows.bound (rows.filter eligible) (rows.filter live) frames census.1 inj (by
    intro x hx
    obtain ⟨f,hf,ok⟩ := hit x (List.mem_filter.mp hx).2
    exact ⟨f,hf,List.mem_filter.mpr ⟨covers _,ok⟩⟩)
  rw [census.2.1,census.2.2] at h
  omega

theorem injective : Function.Injective round := by
  have tick : Function.Injective step :=
    fun {x y} h => (inverse x).1.symm.trans ((congrArg undo h).trans (inverse y).1)
  intro x y e
  have e' := congrArg (fun z : Row => (z.2.2.2.2,z.2.1,z.1,z.2.2.1,z.2.2.2.1)) e
  exact tick (tick (tick e'))

#print axioms minimum
#print axioms injective
#print axioms census
#print axioms inverse
#print axioms productive
#print axioms four
#print axioms visit_iff
end OperationalNetwork.Inquiry.CarrierLoop

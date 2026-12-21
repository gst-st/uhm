import Std
set_option autoImplicit false

/-! A local carrier is a token in one of three sockets. Its charge counts
occupied sockets. The contact takes a separate signal bit as control. -/
namespace UHM.CarrierContact

abbrev Cell := Bool × Bool × Bool
def idle : Cell := (true,false,false)
def digit (b : Bool) : Cell := (false,!b,b)
def charge (x : Cell) := x.1.toNat + x.2.1.toNat + x.2.2.toNat
def Valid (x : Cell) := charge x = 1

@[simp] theorem charge_idle : charge idle = 1 := rfl
@[simp] theorem charge_digit (b : Bool) : charge (digit b) = 1 := by cases b <;> rfl
@[simp] theorem digit_inj {a b : Bool} : digit a = digit b ↔ a = b :=
  ⟨congrArg fun x : Cell => x.2.2,congrArg digit⟩
@[simp] theorem digit_ne_idle (b : Bool) : digit b ≠ idle := by decide +revert
@[simp] theorem idle_ne_digit (b : Bool) : idle ≠ digit b := (digit_ne_idle b).symm

theorem valid_iff (x : Cell) :
    Valid x ↔ x = idle ∨ x = digit false ∨ x = digit true := by
  unfold Valid
  obtain ⟨a,b,c⟩ := x
  cases a <;> cases b <;> cases c <;> decide

/-- The two adjacent socket exchanges act on every occupancy pattern. -/
def load (x : Cell) : Cell := (x.2.1,x.1,x.2.2)
def flip (x : Cell) : Cell := (x.1,x.2.2,x.2.1)

@[simp] theorem load_load (x : Cell) : load (load x) = x := rfl
@[simp] theorem flip_flip (x : Cell) : flip (flip x) = x := rfl
@[simp] theorem load_idle : load idle = digit false := rfl
@[simp] theorem load_zero : load (digit false) = idle := rfl
@[simp] theorem load_one : load (digit true) = digit true := rfl
@[simp] theorem flip_idle : flip idle = idle := rfl
@[simp] theorem flip_digit (b : Bool) : flip (digit b) = digit (!b) := by cases b <;> rfl

@[simp] theorem charge_load (x : Cell) : charge (load x) = charge x := by
  simp only [charge,load,Nat.add_comm x.1.toNat x.2.1.toNat]

@[simp] theorem charge_flip (x : Cell) : charge (flip x) = charge x := by
  simp only [charge,flip,Nat.add_assoc,Nat.add_comm x.2.1.toNat x.2.2.toNat]

/-- Conjugating the first exchange by the second selects the other socket. -/
def recruit (b : Bool) (x : Cell) : Cell :=
  if b then flip (load (flip x)) else load x

@[simp] theorem recruit_recruit (b : Bool) (x : Cell) : recruit b (recruit b x) = x := by
  cases b <;> rfl
@[simp] theorem charge_recruit (b : Bool) (x : Cell) : charge (recruit b x) = charge x := by
  cases b <;> simp [recruit]
@[simp] theorem recruit_idle (b : Bool) : recruit b idle = digit b := by cases b <;> rfl
@[simp] theorem recruit_digit (b : Bool) : recruit b (digit b) = idle := by cases b <;> rfl
@[simp] theorem recruit_other (b : Bool) : recruit b (digit (!b)) = digit (!b) := by
  cases b <;> rfl

def contact (p : Bool × Cell) := (p.1,recruit p.1 p.2)

@[simp] theorem contact_idle (b : Bool) : contact (b,idle) = (b,digit b) := by simp [contact]
@[simp] theorem charge_contact (p : Bool × Cell) : charge (contact p).2 = charge p.2 :=
  charge_recruit _ _
@[simp] theorem contact_contact (p : Bool × Cell) : contact (contact p) = p := by
  simp [contact]

/-- With a fixed signal and no other output, at most one initial cell
can yield the requested digit under any injective contact. -/
theorem unique_blank (f : Bool × Cell → Bool × Cell) (rev : Function.Injective f)
    (b : Bool) (writes : f (b,idle) = (b,digit b)) (x : Cell) :
    f (b,x) = (b,digit b) ↔ x = idle :=
  ⟨fun h => congrArg Prod.snd (rev (h.trans writes.symm)),fun h => h ▸ writes⟩

variable {X Q : Type}

def CanRecruit (q : X → Q) (x : X) :=
  ∃ f : Bool → X → X, (∀ b z, f b (f b z) = z) ∧ (∀ b z, q (f b z) = q z) ∧
    (∀ b, f b x ≠ x) ∧ f false x ≠ f true x

theorem carrier : CanRecruit charge idle :=
  ⟨recruit,recruit_recruit,charge_recruit,by simp,by simp⟩

/-- Even an irreversible writer needs three states on the same shell
when both marks must be distinguishable from the idle state. -/
theorem needs_three (q : X → Q) (x : X) (f : Bool → X → X)
    (conserve : ∀ b, q (f b x) = q x) (away : ∀ b, f b x ≠ x)
    (apart : f false x ≠ f true x) :
    ∃ y z, y ≠ x ∧ z ≠ x ∧ y ≠ z ∧ q y = q x ∧ q z = q x :=
  ⟨_,_,away false,away true,apart,conserve false,conserve true⟩

/-- With decidable equality those three states suffice for involutions. -/
theorem shell_iff [DecidableEq X] (q : X → Q) (x : X) :
    CanRecruit q x ↔ ∃ y z, y ≠ x ∧ z ≠ x ∧ y ≠ z ∧ q y = q x ∧ q z = q x := by
  constructor
  · rintro ⟨f,_,conserve,away,apart⟩
    exact needs_three q x f (fun b => conserve b x) away apart
  rintro ⟨y,z,hy,hz,apart,cy,cz⟩
  let d := fun b : Bool => if b then z else y
  have away (b) : d b ≠ x := by cases b <;> assumption
  have same (b) : q (d b) = q x := by cases b <;> assumption
  let f := fun b u => if u = x then d b else if u = d b then x else u
  refine ⟨f,?_,?_,fun b => by simpa [f] using away b,by simpa [f,d] using apart⟩
  · intro b u
    by_cases hx : u = x
    · simp [f,hx,away]
    by_cases hd : u = d b
    · simp [f,hd,away]
    simp [f,hx,hd]
  intro b u
  unfold f
  split
  · next h => exact (same b).trans (congrArg q h.symm)
  split
  · next h => exact (same b).symm.trans (congrArg q h.symm)
  rfl

end UHM.CarrierContact

import InquiryCarrierLoop
import InquiryLift
set_option autoImplicit false

/-! The outlet is part of the state. Observe a transfer during the
contact, return by the same contact, then advance the five-site row.
The pre-contact polarity fixes which kind of transfer we count. -/
namespace UHM.ReturnPort
open OperationalNetwork.Inquiry CarrierLoop

abbrev Body := Row × Bool
def contact (s : Body) : Body :=
  let z := s.1
  let q := Product.step (z.1,z.2.2.1,z.2.2.2.2,s.2)
  ((q.1,z.2.1,q.2.1,z.2.2.2.1,q.2.2.1),q.2.2.2)
def stock (s : Body) := mass s.1 + s.2.toNat
def drive (s : Body) : Body := (step s.1,s.2)
def plain (s : Body) := drive (contact (contact s))
def pulse (s : Body) := (contact s).2 ^^ s.2

theorem returns (s : Body) : contact (contact s) = s := by
  let z := s.1
  let f : Product.Four → Body := fun q =>
    ((q.1,z.2.1,q.2.1,z.2.2.2.1,q.2.2.1),q.2.2.2)
  exact congrArg f (Product.involutive (z.1,z.2.2.1,z.2.2.2.2,s.2))

theorem loan (s : Body) : stock (contact s) = stock s := by
  have h := Product.preserves (s.1.1,s.1.2.2.1,s.1.2.2.2.2,s.2)
  simp only [stock,mass,split,contact,Product.weight] at *
  omega

def mixed (z : Row) := (z.1 ^^ z.2.2.1) || (z.1 ^^ z.2.2.2.2)
abbrev Phase := Bool × Bool × Bool
def phase (s : Body) : Phase :=
  if mixed s.1 then (pulse s,s.1.2.2.2.1 ^^ s.2,s.1.2.1 ^^ s.2)
  else (false,false,false)
def spin (v : Phase) : Phase := (v.2.1,v.2.2,v.1)
def load (v : Phase) := v.1.toNat + v.2.1.toNat + v.2.2.toNat
def supply (s : Body) := load (phase s)
def available (s : Body) := if s.2 then 5 - mass s.1 else mass s.1

/-- A factor of the actual reversible motion. No initial phase chosen. -/
theorem factor (s : Body) :
    (phase s).1 = pulse s ∧ phase (plain s) = spin (phase s) ∧
    supply s = (if mixed s.1 then available s - 1 else 0) := by
  rw [plain,returns]
  rcases s with ⟨⟨a,b,c,d,e⟩,q⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases q <;>
    exact ⟨rfl,rfl,rfl⟩

theorem three (s : Body) :
    (pulse s).toNat + (pulse (plain s)).toNat + (pulse (plain (plain s))).toNat =
      supply s := by
  rw [← (factor s).1,← (factor (plain s)).1,← (factor (plain (plain s))).1,
    (factor (plain s)).2.1,(factor s).2.1]
  rfl

/-- Minimum for a single raw coincidence output on four paired-rail
inputs, using fixed words of middle contacts and rewiring only. -/
def rails (x y : Bool) : Branching.State 5 := fun i =>
  match i.val with
  | 0 => x
  | 1 => !x
  | 2 => y
  | 3 => !y
  | _ => false

private theorem rectangle : ∀ a b : Fin 6, ¬ ∀ x y : Bool,
    (Lift.extend (rails x y) a ^^ !(Lift.extend (rails x y) b)) = (x && y) := by
  decide

theorem five {F} (w : Lift.Word F) (i : Fin 5) :
    ¬ ∀ x y, F (rails x y) i = (x && y) := by
  obtain ⟨p,_,map⟩ := Lift.lift w
  intro hit
  apply rectangle (p i.succ) (p 0)
  intro x y
  have two : Branching.weight (rails x y) = 2 := by cases x <;> cases y <;> decide
  have eq := map _ (Lift.balance _ two)
  rw [Lift.recover] at eq
  exact (congrFun eq i).symm.trans (hit x y)

theorem six (x y : Bool) :
    (contact (encode false x y,false)).2 = (x && y) := by
  cases x <;> cases y <;> rfl

theorem equal_stock :
    let z : Body := (encode false false false,false)
    let w : Body := (emptyRight false,false)
    stock z = stock w ∧ supply z = 0 ∧ supply w = 1 ∧ pulse w = false :=
  ⟨rfl,rfl,rfl,rfl⟩

/-- A single, state-independent motion. In original wire order apply
the contacts omitting d, then b, then take the outputs a,c,e,b,d. -/
def turn (z : Row) : Row :=
  let q := step (step (z.1,z.2.2.2.1,z.2.2.1,z.2.1,z.2.2.2.2))
  (q.2.2.1,q.2.2.2.2,q.1,q.2.2.2.1,q.2.1)

theorem balance (z : Row) : mass (turn z) = mass z := by
  have perm (q : Row) : mass (q.2.2.1,q.2.2.2.2,q.1,q.2.2.2.1,q.2.1) = mass q := by
    simp only [mass,split,Product.weight]
    omega
  rw [turn,perm,weight,weight]
  simp only [mass,split,Product.weight]
  omega

def cycle (s : Body) : Body :=
  let z := contact (contact s)
  (turn z.1,z.2)

theorem reduce (s : Body) : cycle s = (turn s.1,s.2) := by rw [cycle,returns]

theorem conserved (s : Body) : stock (cycle s) = stock s := by
  rw [reduce]
  exact congrArg (· + s.2.toNat) (balance _)

theorem reset (s : Body) : cycle (cycle (cycle (cycle s))) = s := by
  simp only [reduce]
  rcases s with ⟨⟨a,b,c,d,e⟩,q⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;>
    simp [turn,step,place,split,Product.step,Product.weight,Product.flip]

def quota (s : Body) := (pulse s).toNat + (pulse (cycle s)).toNat +
    (pulse (cycle (cycle s))).toNat + (pulse (cycle (cycle (cycle s)))).toNat

theorem covers (s : Body) : 0 < quota s ↔ 2 ≤ available s ∧ available s ≤ 4 := by
  simp only [quota,reduce]
  rcases s with ⟨⟨a,b,c,d,e⟩,q⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases q <;>
    simp [pulse,contact,available,mass,turn,step,place,split,Product.step,Product.weight,Product.flip]

/-- Lower bound in calls to the specified port. Any fixed injective,
weight-preserving preparations are permitted before each call. -/
theorem minimum (frames : List (Row → Row))
    (inj : ∀ f ∈ frames, Function.Injective f)
    (keep : ∀ f ∈ frames, ∀ z, mass (f z) = mass z)
    (hit : ∀ z, mass z = 2 → ∃ f ∈ frames, pulse (f z,false) = true) :
    4 ≤ frames.length := by
  let inputs := rows.filter (fun z => mass z == 2)
  let targets := inputs.filter (fun z => pulse (z,false))
  have nd : inputs.Nodup := by decide
  have h := Windows.bound inputs targets frames nd inj (by
    intro z hz
    have two : mass z = 2 := eq_of_beq (List.mem_filter.mp hz).2
    obtain ⟨f,hf,hp⟩ := hit z two
    refine ⟨f,hf,List.mem_filter.mpr ⟨List.mem_filter.mpr ⟨CarrierLoop.covers _,?_⟩,hp⟩⟩
    exact beq_iff_eq.mpr ((keep f hf z).trans two))
  have total : inputs.length = 10 := by decide
  have ports : targets.length = 3 := by decide
  rw [total,ports] at h
  omega

end UHM.ReturnPort

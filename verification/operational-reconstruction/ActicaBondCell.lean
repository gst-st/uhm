import ActicaCarrierContact
set_option autoImplicit false

/-! On a balanced four-site patch, exactly one of the last three bits
agrees with the first. That agreement locates the carrier. -/
namespace UHM.BondCell
open CarrierContact (Cell idle)

abbrev Patch := Bool × Bool × Bool × Bool

def charge (p : Patch) : Nat :=
  p.1.toNat + p.2.1.toNat + p.2.2.1.toNat + p.2.2.2.toNat

def mode (p : Patch) : Cell :=
  (p.1 == p.2.1, p.1 == p.2.2.1, p.1 == p.2.2.2)

def assemble (b : Bool) (x : Cell) : Patch :=
  (b, b == x.1, b == x.2.1, b == x.2.2)

private theorem agree_twice (b x : Bool) : (b == (b == x)) = x := by
  cases b <;> cases x <;> rfl

@[simp] theorem first_assemble (b : Bool) (x : Cell) : (assemble b x).1 = b := rfl

@[simp] theorem mode_assemble (b : Bool) (x : Cell) : mode (assemble b x) = x := by
  simp only [mode,assemble,agree_twice]

@[simp] theorem assemble_mode (p : Patch) : assemble p.1 (mode p) = p := by
  simp only [assemble,mode,agree_twice]

theorem ext {p q : Patch} (h : p.1 = q.1) (hm : mode p = mode q) : p = q := by
  have e := assemble_mode p
  rw [h,hm,assemble_mode] at e
  exact e.symm

theorem valid_mode_iff (p : Patch) : CarrierContact.Valid (mode p) ↔ charge p = 2 := by
  obtain ⟨a,b,c,d⟩ := p
  unfold CarrierContact.Valid
  cases a <;> cases b <;> cases c <;> cases d <;> decide

@[simp] theorem charge_assemble_iff (b : Bool) (x : Cell) :
    charge (assemble b x) = 2 ↔ CarrierContact.Valid x := by
  rw [← valid_mode_iff,mode_assemble]

theorem assemble_idle (b : Bool) : assemble b idle = (b,b,!b,!b) := by
  cases b <;> rfl

theorem mode_idle_iff (p : Patch) : mode p = idle ↔ p = (p.1,p.1,!p.1,!p.1) := by
  constructor
  · intro h
    have e := assemble_mode p
    rw [h,assemble_idle] at e
    exact e.symm
  intro h
  rw [h,← assemble_idle,mode_assemble]

/-- The first pair can have either common value. -/
theorem idle_iff_pair (p : Patch) : mode p = idle ↔ charge p = 2 ∧ p.1 = p.2.1 := by
  rw [← valid_mode_iff,CarrierContact.valid_iff]
  have pair : p.1 = p.2.1 ↔ (mode p).1 = true := by simp [mode]
  rw [pair]
  constructor
  · intro h
    exact ⟨.inl h,by rw [h]; rfl⟩
  rintro ⟨h,e⟩
  rcases h with h|h|h
  · exact h
  · rw [h] at e; contradiction
  · rw [h] at e; contradiction

def complement (p : Patch) : Patch := (!p.1,!p.2.1,!p.2.2.1,!p.2.2.2)

@[simp] theorem first_complement (p : Patch) : (complement p).1 = !p.1 := rfl

@[simp] theorem complement_ne (p : Patch) : complement p ≠ p := by
  intro h
  have e := congrArg Prod.fst h
  simp at e

@[simp] theorem complement_complement (p : Patch) : complement (complement p) = p := by
  simp [complement]

@[simp] theorem mode_complement (p : Patch) : mode (complement p) = mode p := by
  have agree (b x : Bool) : ((!b) == !x) = (b == x) := by cases b <;> cases x <;> rfl
  simp only [mode,complement,agree]

theorem mode_eq_iff (p q : Patch) : mode p = mode q ↔ p = q ∨ q = complement p := by
  constructor
  · intro h
    by_cases e : p.1 = q.1
    · exact .inl (ext e h)
    exact .inr (ext (Bool.eq_not_of_ne (Ne.symm e)) (h.symm.trans (mode_complement p).symm))
  rintro (rfl|rfl)
  · rfl
  exact (mode_complement p).symm

/-- The two adjacent exchanges leave the reference bit in place. -/
def swapA (p : Patch) : Patch := (p.1,p.2.2.1,p.2.1,p.2.2.2)
def swapB (p : Patch) : Patch := (p.1,p.2.1,p.2.2.2,p.2.2.1)

@[simp] theorem first_swapA (p : Patch) : (swapA p).1 = p.1 := rfl
@[simp] theorem first_swapB (p : Patch) : (swapB p).1 = p.1 := rfl
@[simp] theorem mode_swapA (p : Patch) : mode (swapA p) = CarrierContact.load (mode p) := rfl
@[simp] theorem mode_swapB (p : Patch) : mode (swapB p) = CarrierContact.flip (mode p) := rfl
@[simp] theorem swapA_swapA (p : Patch) : swapA (swapA p) = p := rfl
@[simp] theorem swapB_swapB (p : Patch) : swapB (swapB p) = p := rfl

@[simp] theorem charge_swapA (p : Patch) : charge (swapA p) = charge p := by
  simp only [charge,swapA,Nat.add_assoc,Nat.add_left_comm p.2.1.toNat p.2.2.1.toNat]

@[simp] theorem charge_swapB (p : Patch) : charge (swapB p) = charge p := by
  simp only [charge,swapB,Nat.add_assoc,Nat.add_comm p.2.2.1.toNat p.2.2.2.toNat]

inductive Swap where
  | a | b

def run : List Swap → Patch → Patch
  | [], p => p
  | .a :: w, p => run w (swapA p)
  | .b :: w, p => run w (swapB p)

@[simp] theorem charge_run (w : List Swap) (p : Patch) : charge (run w p) = charge p := by
  induction w generalizing p with
  | nil => rfl
  | cons s w ih => cases s <;> simp [run,ih]

@[simp] theorem first_run (w : List Swap) (p : Patch) : (run w p).1 = p.1 := by
  induction w generalizing p with
  | nil => rfl
  | cons s w ih => cases s <;> simp [run,ih]

theorem run_injective (w : List Swap) : Function.Injective (run w) := by
  induction w with
  | nil => exact fun _ _ h => h
  | cons s w ih =>
    intro p q h
    cases s
    · exact congrArg swapA (@ih (swapA p) (swapA q) h)
    exact congrArg swapB (@ih (swapB p) (swapB q) h)

theorem run_complement (w : List Swap) (p : Patch) :
    run w (complement p) = complement (run w p) := by
  induction w generalizing p with
  | nil => rfl
  | cons s w ih =>
    cases s
    · exact ih (swapA p)
    exact ih (swapB p)

/-- The necessity argument uses polarity symmetry as well as injectivity
and charge conservation. It applies to every fixed permutation of sites. -/
theorem common_idle_necessary {p q : Patch} (hne : p ≠ q) (f : Patch → Patch)
    (inj : Function.Injective f) (mass : ∀ x, charge (f x) = charge x)
    (dual : ∀ x, f (complement x) = complement (f x))
    (hp : mode (f p) = idle) (hq : mode (f q) = idle) :
    charge p = 2 ∧ q = complement p := by
  have opposite := ((mode_eq_iff _ _).mp (hp.trans hq.symm)).resolve_left (fun e => hne (inj e))
  exact ⟨(mass p).symm.trans ((idle_iff_pair _).mp hp).1,inj (opposite.trans (dual p).symm)⟩

theorem to_idle {p : Patch} (h : charge p = 2) :
    ∃ w : List Swap, w.length ≤ 2 ∧ mode (run w p) = idle := by
  rcases (CarrierContact.valid_iff _).mp ((valid_mode_iff _).mpr h) with e|e|e
  · exact ⟨[],by decide,e⟩
  · exact ⟨[.a],by decide,by simp [run,e]⟩
  exact ⟨[.b,.a],by decide,by simp [run,e]⟩

/-- A single word must work for both possible inputs. -/
theorem common_idle_iff {p q : Patch} (hne : p ≠ q) :
    (∃ w : List Swap, mode (run w p) = idle ∧ mode (run w q) = idle) ↔
    charge p = 2 ∧ q = complement p := by
  constructor
  · rintro ⟨w,hp,hq⟩
    exact common_idle_necessary hne (run w) (run_injective w) (charge_run w)
      (run_complement w) hp hq
  rintro ⟨h,rfl⟩
  obtain ⟨w,_,hw⟩ := to_idle h
  exact ⟨w,hw,by rw [run_complement,mode_complement,hw]⟩

end UHM.BondCell

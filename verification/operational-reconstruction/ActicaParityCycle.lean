import ActicaRecordBirth
import ActicaOrientationBias
set_option autoImplicit false

/-! Two preparation parities and a single environmental bit. A fixed
contact converts a hidden three-way relation into pair agreement, then
into a biased environmental bit and back. The contact never reads the
weights. Reading the parities does not append permanent records. -/
namespace UHM.ParityCycle
open OrientationBias

abbrev Site := Bool × Bool × Bool
def diff (z : Site) := z.1 ^^ z.2.1
def bit (z : Site) := z.2.2
def parity (z : Site) := diff z ^^ bit z
def tick (z : Site) : Site := (z.1, z.2.1 ^^ bit z, diff z)
def turn (z : Site) : Site := (z.1, z.1 ^^ bit z, diff z)
def flip (z : Site) : Site := (!z.1, !z.2.1, bit z)

theorem cycle (z : Site) : tick (tick (tick z)) = z := by
  rcases z with ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> rfl

def motion : Motion Site where
  step := tick
  back := tick ∘ tick
  turn := turn
  undo := cycle
  invol := by
    rintro ⟨x,y,e⟩
    cases x <;> cases y <;> cases e <;> rfl
  flip := by
    rintro ⟨x,y,e⟩
    cases x <;> cases y <;> cases e <;> rfl

theorem neutral (z : Site) : tick (flip z) = flip (tick z) := by
  rcases z with ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> rfl

theorem rotate (z : Site) :
    diff (tick z) = parity z ∧ bit (tick z) = diff z ∧ parity (tick z) = bit z := by
  rcases z with ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> decide

/-- Realize the contact on arbitrary cells by toggling just the second
bit of the recipient and keeping the old mismatch in the environment.
The two local traces are read once, after the chosen preparation. -/
theorem recorded {V X : Type} [DecidableEq X] {R : V → X → X → Prop}
    {i j : V} {p : V → Bool} {a b : X} (hp : ArrowAssembly.Valid R p) (ne : a ≠ b)
    (u : RecordBirth.Trace (R i) a b) (v : RecordBirth.Trace (R j) a b)
    (c d : MeetingMemory.Cell) (e : Bool) :
    let z := (RecordBirth.seed c, RecordBirth.seed d, e)
    let d' := (d.1, d.2 ^^ e)
    tick z = (RecordBirth.seed c, RecordBirth.seed d', diff z) ∧
    ((RecordBirth.mark u c ^^ p i) = (RecordBirth.mark v d' ^^ p j) ↔ parity z = false) := by
  dsimp only
  rw [RecordBirth.born hp ne]
  have eq (x y : Bool) : x = y ↔ (x ^^ y) = false := by cases x <;> cases y <;> decide
  refine ⟨by simp only [tick,bit,RecordBirth.seed,Bool.xor_assoc],?_⟩
  rw [eq]
  simp only [parity,diff,bit,RecordBirth.seed,Bool.xor_assoc]

/-- On every nonconstant orbit exactly one of three readings agrees.
An average over phases includes the fixed states with their actual mass. -/
theorem visits (z : Site) :
    (!diff z).toNat + (!diff (tick z)).toNat + (!diff (tick (tick z))).toNat =
      1 + 2 * (decide (tick z = z)).toNat := by
  rcases z with ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> decide

abbrev Table := Site → Nat
def advance (w : Table) (z : Site) := w (motion.back z)
def hidden (a b : Nat) (z : Site) := if parity z then b else a
def paired (a b : Nat) (z : Site) := if diff z then b else a
def ready (a b : Nat) (z : Site) := if bit z then b else a

/-- Fix any two coordinates, then sum over the unobserved one. -/
def Flat (w : Table) (s : Nat) : Prop :=
  ∀ x y : Bool, w (x,y,false) + w (x,y,true) = s ∧
    w (x,false,y) + w (x,true,y) = s ∧ w (false,x,y) + w (true,x,y) = s

theorem proper (a b : Nat) : Flat (hidden a b) (a+b) := by
  intro x y
  cases x <;> cases y <;> simp [hidden,parity,diff,bit,Nat.add_comm]

/-- These exhaust the tables with all two-coordinate marginals flat. -/
theorem classification {w : Table} {s : Nat} (h : Flat w s) :
    ∃ a b, s = a+b ∧ w = hidden a b := by
  refine ⟨w (false,false,false),w (false,false,true),(h false false).1.symm,?_⟩
  have h₀ := h false false
  have h₁ := h false true
  have h₂ := h true false
  have h₃ := h true true
  funext ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> simp [hidden,parity,diff,bit] <;> omega

/-- Pointwise transport, with no reweighting between phases. -/
theorem transport (a b : Nat) :
    advance (hidden a b) = paired a b ∧ advance (paired a b) = ready a b ∧
    advance (ready a b) = hidden a b := by
  refine ⟨?_,?_,?_⟩ <;> funext z <;>
    simp only [advance,motion,Function.comp_apply,hidden,paired,ready,
      (rotate _).1,(rotate _).2.1,(rotate _).2.2]

def sites : List Site :=
  [(false,false,false), (true,true,false),
   (false,false,true), (false,true,false), (false,true,true),
   (true,false,false), (true,false,true), (true,true,true)]

def agreement (w : Table) := mass sites w (fun z => !diff z)
def reset (w : Table) := mass sites w (fun z => !bit z)

/-- Every microscopic weight survives. This suffices for invariance
of every symmetric function of the weights, including joint entropy. -/
theorem microscopic (w : Table) : (sites.map (advance w)).Perm (sites.map w) := by
  have rotateThree (x y z : Site) {l m : List Site} (h : l.Perm m) :
      (z::x::y::l).Perm (x::y::z::m) :=
    (List.Perm.swap x z (y::l)).trans (.cons x
      ((List.Perm.swap y z l).trans (.cons y (.cons z h))))
  have order : (sites.map motion.back).Perm sites := by
    exact .cons (false,false,false) (.cons (true,true,false)
      (rotateThree (false,false,true) (false,true,false) (false,true,true)
        (rotateThree (true,false,false) (true,false,true) (true,true,true) .nil)))
  change (sites.map (w ∘ motion.back)).Perm (sites.map w)
  rw [← List.map_map]
  exact order.map w

/-- Averaging over all phases retains only a dependence on the mass
of the two fixed states. This holds without any marginal hypothesis. -/
theorem phases (w : Table) :
    agreement w + agreement (advance w) + agreement (advance (advance w)) =
      (sites.map w).sum + 2 * (w (false,false,false) + w (true,true,false)) := by
  simp [agreement,mass,sites,restrict,advance,motion,tick,diff,bit]
  omega

theorem counts (a b : Nat) :
    agreement (hidden a b) = 2*(a+b) ∧ agreement (paired a b) = 4*a ∧
    agreement (ready a b) = 2*(a+b) ∧ reset (hidden a b) = 2*(a+b) ∧
    reset (paired a b) = 2*(a+b) ∧ reset (ready a b) = 4*a := by
  simp [agreement,reset,mass,sites,restrict,hidden,paired,ready,parity,diff,bit]
  repeat' apply And.intro
  all_goals omega

/-- Reversal exchanges the disagreement and environmental bit. Only
their parity is even among these three readings. -/
theorem reverse (a b : Nat) (z : Site) :
    hidden a b (turn z) = hidden a b z ∧ paired a b (turn z) = ready a b z ∧
    ready a b (turn z) = paired a b z := by
  rcases z with ⟨x,y,e⟩
  cases x <;> cases y <;> cases e <;> exact ⟨rfl,rfl,rfl⟩

theorem orientation (a b : Nat) :
    surplus sites turn (hidden a b) = 0 ∧
    surplus sites turn (paired a b) = 2 * gap a b ∧
    surplus sites turn (ready a b) = 2 * gap a b ∧
    surplus sites turn (fun z => paired a b z + ready a b z) = 0 := by
  simp [surplus,sites,turn,paired,ready,hidden,parity,diff,bit,gap,Nat.add_comm]
  repeat' apply And.intro
  all_goals omega

def detector (z : Site) := !parity z

/-- A single reversal-invariant test reads agreement one step back
and an environmental zero one step ahead. -/
theorem endpoints : detector ∘ turn = detector ∧
    detector ∘ motion.back = (fun z => !diff z) ∧
    detector ∘ motion.step = (fun z => !bit z) := by
  refine ⟨?_,?_,?_⟩ <;> funext ⟨x,y,e⟩ <;> cases x <;> cases y <;> cases e <;> rfl

theorem attained (a b : Nat) {w : Table}
    (phase : w = hidden a b ∨ w = paired a b ∨ w = ready a b) :
    gap (mass sites w (detector ∘ motion.back)) (mass sites w (detector ∘ motion.step)) =
      surplus sites turn w := by
  rw [endpoints.2.1,endpoints.2.2]
  change gap (agreement w) (reset w) = _
  have h := counts a b
  have t := orientation a b
  unfold gap at t ⊢
  rcases phase with rfl|rfl|rfl <;> omega

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact

/-- The reference parity is preserved. The other two bits participate
in the actual issued update. The choice of this contact is explicit. -/
theorem issued (z : Site) :
    let tag := fun z : Site => z.1
    let R := Rooted.rooted tick z
    let A := Rooted.realization tick tag
    let C := Rooted.certificate tick tag (fun _ => rfl)
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc z) ∧
    (update C (⟨z,trivial⟩ : State A)).val = tick z ∧
    R.act (Loom.loc z) (Loom.loc z) = Loom.loc (tick z) ∧ A.sem (tick z) = A.sem z := by
  have h := bridge tick (fun z => z.1) z (fun _ => 1) (fun _ => rfl) 1
  rw [count] at h
  exact h

end UHM.ParityCycle

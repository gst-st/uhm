import ActicaBondCell
set_option autoImplicit false

/-! Reversible concentration. Three patches, each containing two
isolated dimers before contact. Only neighbours control each other.
No gate compares a raw occupation with a preferred polarity. -/
namespace UHM.BondPress
open BondCell
open CarrierContact (Cell digit idle)

def Paired (p : Patch) := p.1 ≠ p.2.1 ∧ p.2.2.1 ≠ p.2.2.2

theorem paired (p : Patch) :
    Paired p ↔ mode p = digit false ∨ mode p = digit true := by
  obtain ⟨a,b,c,d⟩ := p
  unfold Paired
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem occupancy (p : Patch) : Paired p ↔ charge p = 2 ∧ mode p ≠ idle := by
  rw [paired,← valid_mode_iff,CarrierContact.valid_iff]
  constructor
  · intro h
    refine ⟨.inr h,?_⟩
    rcases h with h|h <;> rw [h] <;> decide
  exact fun h => h.1.resolve_left h.2

abbrev Triple (X : Type) := X × X × X

def view {X Y : Type} (f : X → Y) (p : Triple X) : Triple Y :=
  (f p.1,f p.2.1,f p.2.2)

inductive Link where
  | ab | ba | bc | cb

inductive Exchange where
  | xy | yz | xz

def patchTurn : Exchange → Patch → Patch
  | .xy => swapA
  | .yz => swapB
  | .xz => fun p => swapB (swapA (swapB p))

def modeTurn : Exchange → Cell → Cell
  | .xy => CarrierContact.load
  | .yz => CarrierContact.flip
  | .xz => CarrierContact.recruit true

theorem turn (e : Exchange) (p : Patch) :
    mode (patchTurn e p) = modeTurn e (mode p) := by cases e <;> rfl

theorem twice (e : Exchange) (p : Patch) : patchTurn e (patchTurn e p) = p := by
  cases e <;> rfl

structure Gate where
  link : Link
  signal : Cell
  op : Exchange

variable {X : Type}
def gate (test : X → Cell) (change : Exchange → X → X) (g : Gate)
    (x : Triple X) : Triple X :=
  let act := fun c t => if test c = g.signal then change g.op t else t
  match g.link with
  | .ab => (x.1,act x.1 x.2.1,x.2.2)
  | .ba => (act x.2.1 x.1,x.2.1,x.2.2)
  | .bc => (x.1,x.2.1,act x.2.1 x.2.2)
  | .cb => (x.1,act x.2.2 x.2.1,x.2.2)

theorem inverse (g : Gate) (x : Triple Patch) :
    gate mode patchTurn g (gate mode patchTurn g x) = x := by
  obtain ⟨link,b,e⟩ := g
  cases link <;> simp only [gate] <;> split <;> simp [*,twice]

def applyWord {Z : Type} (test : Z → Cell) (change : Exchange → Z → Z)
    (w : List Gate) (x : Triple Z) := w.foldl (fun y g => gate test change g y) x

abbrev execute := applyWord mode patchTurn

theorem undo (w : List Gate) (x : Triple Patch) :
    execute w.reverse (execute w x) = x := by
  induction w generalizing x with
  | nil => rfl
  | cons g w ih =>
    rw [List.reverse_cons]
    change List.foldl _ _ (_ ++ _) = _
    rw [List.foldl_append]
    exact (congrArg (gate mode patchTurn g) (ih (gate mode patchTurn g x))).trans (inverse g x)

theorem project (w : List Gate) (x : Triple Patch) :
    view mode (execute w x) = applyWord id modeTurn w (view mode x) := by
  have one (g : Gate) (y : Triple Patch) :
      view mode (gate mode patchTurn g y) = gate id modeTurn g (view mode y) := by
    obtain ⟨link,b,e⟩ := g
    cases link <;> simp only [view,gate,id] <;> split <;> simp [*,turn]
  induction w generalizing x with
  | nil => rfl
  | cons g w ih =>
    exact (ih _).trans (congrArg (applyWord id modeTurn w) (one g x))

def inventory (x : Patch) := (x.1,charge x)

theorem preserved (w : List Gate) (x : Triple Patch) :
    view inventory (execute w x) = view inventory x := by
  have rule (e : Exchange) (p : Patch) : inventory (patchTurn e p) = inventory p := by
    cases e <;> simp [inventory,patchTurn]
  induction w generalizing x with
  | nil => rfl
  | cons g w ih =>
    apply (ih (gate mode patchTurn g x)).trans
    obtain ⟨link,b,e⟩ := g
    cases link <;> simp only [view,gate] <;> split <;> simp [rule]

/-- One shortest schedule in the specified nearest-neighbour gate set.
Optimal length is checked separately by finite bidirectional search. -/
def press : List Gate :=
  [⟨.ab,digit true,.xz⟩, ⟨.bc,idle,.xy⟩, ⟨.cb,idle,.xy⟩,
   ⟨.ba,idle,.yz⟩, ⟨.bc,idle,.xz⟩, ⟨.cb,idle,.xz⟩,
   ⟨.ba,digit true,.xy⟩, ⟨.ba,digit false,.xz⟩,
   ⟨.ab,digit false,.xy⟩, ⟨.ba,idle,.xy⟩]

theorem concentrate (a b c : Bool) :
    (applyWord id modeTurn press (digit a,digit b,digit c)).1 = idle := by
  cases a <;> cases b <;> cases c <;> rfl

def Fresh (x : Triple Patch) := Paired x.1 ∧ Paired x.2.1 ∧ Paired x.2.2

theorem release (x : Triple Patch) (h : Fresh x) :
    mode (execute press x).1 = idle := by
  have existsDigit (p : Patch) (e : Paired p) : ∃ a, mode p = digit a :=
    ((paired _).mp e).elim (fun t => ⟨false,t⟩) (fun t => ⟨true,t⟩)
  obtain ⟨a,ha⟩ := existsDigit _ h.1
  obtain ⟨b,hb⟩ := existsDigit _ h.2.1
  obtain ⟨c,hc⟩ := existsDigit _ h.2.2
  change (view mode (execute press x)).1 = _
  rw [project,view,ha,hb,hc]
  exact concentrate a b c

end UHM.BondPress

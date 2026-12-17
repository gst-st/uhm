import Std
set_option autoImplicit false

/-! Exactly three binary positions with a reversible, number-preserving
interaction. The three labels below are ports, not states of the message.
We read out the scattering of one mark and of one vacancy separately. -/
namespace OperationalNetwork.Inquiry.Collision

inductive Port where | a | b | c
  deriving DecidableEq, Repr
open Port

inductive Frame where
  | empty
  | mark (p : Port)
  | hole (p : Port)
  | full
  deriving DecidableEq, Repr
open Frame

abbrev Raw := Bool × Bool × Bool

def pack : Raw → Frame
  | (false,false,false) => empty
  | (true,false,false) => mark a
  | (false,true,false) => mark b
  | (false,false,true) => mark c
  | (false,true,true) => hole a
  | (true,false,true) => hole b
  | (true,true,false) => hole c
  | (true,true,true) => full

def unpack : Frame → Raw
  | empty => (false,false,false)
  | mark a => (true,false,false)
  | mark b => (false,true,false)
  | mark c => (false,false,true)
  | hole a => (false,true,true)
  | hole b => (true,false,true)
  | hole c => (true,true,false)
  | full => (true,true,true)

theorem faithful (r : Raw) : unpack (pack r) = r := by
  rcases r with ⟨x,y,z⟩; cases x <;> cases y <;> cases z <;> rfl

theorem complete (s : Frame) : pack (unpack s) = s := by
  cases s with
  | mark i | hole i => cases i <;> rfl
  | _ => rfl

def weight : Frame → Nat
  | empty => 0
  | mark _ => 1
  | hole _ => 2
  | full => 3

theorem sum (x y z : Bool) :
    weight (pack (x,y,z)) = x.toNat + y.toNat + z.toNat := by
  cases x <;> cases y <;> cases z <;> rfl

structure Law where
  fire : Frame → Frame
  balance : ∀ s, weight (fire s) = weight s
  inj : Function.Injective fire

private def loc : Frame → Port
  | mark i | hole i => i
  | _ => a

def rays (f : Law) (u : Port) := loc (f.fire (mark u))
def pits (f : Law) (u : Port) := loc (f.fire (hole u))

variable (f : Law)

theorem single (i : Port) : f.fire (mark i) = mark (rays f i) := by
  have h := f.balance (mark i)
  unfold rays
  cases e : f.fire (mark i) <;> simp only [e,weight] at h <;> first | rfl | contradiction

theorem vacancy (i : Port) : f.fire (hole i) = hole (pits f i) := by
  have h := f.balance (hole i)
  unfold pits
  cases e : f.fire (hole i) <;> simp only [e,weight] at h <;> first | rfl | contradiction

theorem singleInj : Function.Injective (rays f) := by
  intro i j e
  have k := f.inj (show f.fire (mark i) = f.fire (mark j) by rw [single,e,← single])
  exact Frame.mark.inj k

theorem vacancyInj : Function.Injective (pits f) := by
  intro i j e
  have k := f.inj (show f.fire (hole i) = f.fire (hole j) by rw [vacancy,e,← vacancy])
  exact Frame.hole.inj k

def six {X : Type} (g : X → X) (x : X) := g (g (g (g (g (g x)))))

private theorem cycle (g : Port → Port) (inj : Function.Injective g) (x : Port) :
    six g x = x := by
  unfold six
  by_cases h : g x = x
  · simp only [h]
  by_cases k : g (g x) = x
  · simp only [k]
  have gap : g (g x) ≠ g x := fun e => h (inj e)
  have e : g (g (g x)) = x := by
    have n : g (g (g x)) ≠ g x := fun e => k (inj e)
    have m : g (g (g x)) ≠ g (g x) := fun e => gap (inj e)
    generalize g (g (g x)) = z at *
    generalize g (g x) = y at *
    generalize g x = u at *
    cases x <;> cases u <;> cases y <;> cases z <;> first | rfl | contradiction
  rw [e,e]

/-- The reverse stroke is available by forward motion only. -/
theorem period (s : Frame) : six f.fire s = s := by
  unfold six
  cases s with
  | mark i =>
    simp only [single]
    exact congrArg mark (cycle _ (singleInj f) i)
  | hole i =>
    simp only [vacancy]
    exact congrArg hole (cycle _ (vacancyInj f) i)
  | empty =>
    have k : f.fire empty = empty := by
      have h := f.balance empty
      cases e : f.fire empty <;> simp only [e,weight] at h <;> first | rfl | contradiction
    simp only [k]
  | full =>
    have k : f.fire full = full := by
      have h := f.balance full
      cases e : f.fire full <;> simp only [e,weight] at h <;> first | rfl | contradiction
    simp only [k]

/-- Passive connections only. -/
structure Cable where
  atPort : Port → Port
  unique : Function.Injective atPort

def connect (w : Cable) : Frame → Frame
  | empty => empty
  | full => full
  | mark p => mark (w.atPort p)
  | hole p => hole (w.atPort p)

def wires (w : Cable) : Law where
  fire := connect w
  balance s := by cases s <;> rfl
  inj := by
    intro x y eq
    cases x <;> cases y <;> simp only [connect] at eq <;> first
      | rfl
      | contradiction
      | exact congrArg mark (w.unique (Frame.mark.inj eq))
      | exact congrArg hole (w.unique (Frame.hole.inj eq))

def fit (l r : Cable) : Law where
  fire s := (wires r).fire (f.fire ((wires l).fire s))
  balance s := by rw [Law.balance,Law.balance,Law.balance]
  inj _ _ eq := (wires l).inj (f.inj ((wires r).inj eq))

/-- Choose distinct locations for two probes. The remaining location
carries the as yet unknown input. -/
def third (i j : Port) : Port :=
  if i != a && j != a then a else if i != b && j != b then b else c

def layout (i j : Port) (h : i ≠ j) : Cable where
  atPort
    | a => third i j
    | b => j
    | c => i
  unique := by
    intro x y eq
    cases i <;> cases j <;> cases x <;> cases y <;> first
      | rfl
      | contradiction
      | exact False.elim (absurd eq (by decide))

def outlet (k : Port) : Cable where
  atPort i := if i = k then c else if i = c then k else i
  unique := by
    intro x y eq
    cases k <;> cases x <;> cases y <;> first
      | rfl
      | exact False.elim (absurd eq (by decide))

def run (r : Raw) := unpack (f.fire (pack r))

def Copies := ∀ x : Bool, run f (x,false,true) = (x,x,!x)

def Cross := ∃ i j : Port, i ≠ j ∧ rays f i = pits f j

theorem align {i j : Port} (h : i ≠ j) (e : rays f i = pits f j) :
    Copies (fit f (layout i j h) (outlet (rays f i))) := by
  intro x
  cases x
  · change unpack (connect _ (f.fire (mark i))) = _
    rw [single]; simp [connect,outlet,unpack]
  · change unpack (connect _ (f.fire (hole j))) = _
    rw [vacancy,← e]; simp [connect,outlet,unpack]

theorem criterion : (∃ l r, Copies (fit f l r)) ↔ Cross f := by
  constructor
  · rintro ⟨l,r,copies⟩
    have u := congrArg pack (copies false)
    have v := congrArg pack (copies true)
    unfold run at u v
    rw [complete] at u v
    change connect r (f.fire (mark (l.atPort c))) = mark c at u
    change connect r (f.fire (hole (l.atPort b))) = hole c at v
    rw [single,connect] at u
    rw [vacancy,connect] at v
    exact ⟨l.atPort c,l.atPort b,fun h => (by decide : c ≠ b) (l.unique h),
      r.unique ((Frame.mark.inj u).trans (Frame.hole.inj v).symm)⟩
  rintro ⟨i,j,h,e⟩
  exact ⟨_,_,align _ h e⟩

theorem split : Cross f ↔ ∃ i, rays f i ≠ pits f i := by
  constructor
  · rintro ⟨i,j,h,e⟩
    exact ⟨i,fun k => h (vacancyInj f (k.symm.trans e))⟩
  rintro ⟨i,h⟩
  let p := pits f
  let y := rays f i
  let j := p (p (p (p (p y))))
  have eq : pits f j = rays f i := cycle p (vacancyInj f) y
  exact ⟨i,j,fun e => h (eq.symm.trans (congrArg p e.symm)),eq.symm⟩

#print axioms period
#print axioms criterion
#print axioms split

/-- Even allowing an arbitrary third output and an unspecified common
preparation, conservation forces a complementary pair at both ends. -/
theorem price (u v : Bool) (w : Bool → Bool)
    (ok : ∀ x, run f (x,u,v) = (x,x,w x)) :
    u ≠ v ∧ ∀ x, w x = !x := by
  have bill (x : Bool) : x.toNat + u.toNat + v.toNat = x.toNat + x.toNat + (w x).toNat := by
    rw [← sum,← sum,← f.balance (pack (x,u,v)),← ok x,run,complete]
  have l := bill false
  have r := bill true
  have facts : u ≠ v ∧ w false = true ∧ w true = false := by
    generalize w false = y at *
    generalize w true = z at *
    cases u <;> cases v <;> cases y <;> cases z <;>
      first | decide | exact False.elim (absurd l (by decide)) | exact False.elim (absurd r (by decide))
  exact ⟨facts.1,fun x => by cases x; exact facts.2.1; exact facts.2.2⟩

/-- Recovery is a fixed number of forward pulses, independent of payload. -/
def back {X : Type} (g : X → X) (x : X) := g (g (g (g (g x))))

theorem restore (s : Raw) : back (run f) (run f s) = s := by
  unfold back run
  simp only [complete]
  rw [show f.fire (f.fire (f.fire (f.fire (f.fire (f.fire (pack s)))))) = _ from period f (pack s),
      faithful]

theorem noCopy (w : Cable) : ¬ Cross (wires w) := by
  rintro ⟨i,j,h,e⟩
  exact h (w.unique e)

#print axioms price
#print axioms restore
end OperationalNetwork.Inquiry.Collision

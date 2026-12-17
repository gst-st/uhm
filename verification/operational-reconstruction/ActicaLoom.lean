import ActicaCountermodels
import InquiryPort
import InquiryNucleation
import InquiryRack
import InquiryCircuit
set_option autoImplicit false

/-! A carrier at depth zero is both an operand and an address in the
same Actica source. No branch of evaluation inspects a logical bit
or a success predicate. Option.none is the distinguished idle address. -/
namespace UHM.InquirySource.Loom
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels
open OperationalNetwork.Inquiry
open Descent

def table {A : Type} (f : A → A → A) : Table (Option A) where
  idle := none
  apply
    | none,s => s
    | some p,s => s.map (f p)
  rest _ := rfl

def loc {A : Type} (p : A) : Nat × Option A := (0,some p)
def read {A : Type} (f : A → A → A) (p q : A) :=
  ((source (table f)).eval ((source (table f)).ρ (loc p))).obj (loc q)
def eval {A : Type} (f : A → A → A) (p q : A) :=
  (read f p q).2.get (by exact rfl)

theorem complete {A : Type} (f : A → A → A) :
    SatAll13Act (source (table f)) ∧ SatA5_inj (source (table f)) ∧
    ∀ p q, (source (table f)).IsA (loc p) ∧
      (source (table f)).act (loc p) (loc q) = read f p q ∧
      read f p q = loc (f p q) ∧ eval f p q = f p q :=
  ⟨allThirteen _,injective _,fun _ _ => ⟨(fun h => by cases h),rfl,rfl,rfl⟩⟩

/-- Full symmetry and the Actica conditions admit both the active
contact and id. In the latter model even a favourable flux has no effect. -/
def touch (f : Product.Four → Product.Four) (_ q : Product.Four) := f q
def initial (f : Product.Four → Product.Four) (q : Product.Four) := eval (touch f) q q

theorem alternative :
    (SatAll13Act (source (table (touch id))) ∧ ∀ q, initial id q = q) ∧
    (SatAll13Act (source (table (touch Product.step))) ∧
      ∀ q, Port.toState (initial Product.step q) = Branching.middle (Port.toState q)) :=
  ⟨⟨(complete _).1,fun _ => rfl⟩,⟨(complete _).1,Port.step_middle⟩⟩

/-- Even faithful reversible translations and a passive address do
not force closed composition, or a universal reproductive medium. -/
inductive Coin where
  | idle | left | right
  deriving DecidableEq
open Coin
def turn : Coin → Coin → Coin
  | idle,z => z
  | left,idle => left
  | left,left => idle
  | left,right => right
  | right,idle => idle
  | right,left => right
  | right,right => left

theorem incomplete :
    SatAll13Act (source (table turn)) ∧
    (∀ x y, eval turn x (eval turn x y) = y) ∧
    (∀ x y, (∀ z, eval turn x z = eval turn y z) → x = y) ∧
    OperationalNetwork.Inquiry.Loom.Passive (eval turn) idle ∧
    ¬ OperationalNetwork.Inquiry.Loom.Composes (eval turn) ∧
    ¬ ∃ e, ∀ x, OperationalNetwork.Inquiry.Loom.Replica (eval turn) x e := by
  refine ⟨(complete _).1,?_,?_,fun _ => rfl,?_,?_⟩
  · intro x y
    cases x <;> cases y <;> rfl
  · intro x y h
    have l := h left
    cases x <;> cases y <;> first | rfl | cases l
  · intro h
    have b := h right idle left
    cases b
  rintro ⟨e,h⟩
  have a := h idle left
  have b := h right left
  cases e with
  | idle => cases b
  | left => cases a
  | right => cases a

section Stock
variable {V : Type} [DecidableEq V] (g : Layout V) (r : Bool) (xs : List V)

def wire (p q : Rack.Rails V) : Rack.Rails V :=
  (Rack.scan g ⟨p,q,(r,r,r),Conveyor.blank,Conveyor.blank⟩ xs).target

theorem signature (ok : Rack.Complete xs) :
    SatAll13Act (source (table (wire g r xs))) ∧
    ∀ p q, read (wire g r xs) (Rack.coded r p) (Rack.coded r q) =
      loc (Rack.coded r (build g r p q)) := by
  refine ⟨(complete _).1,fun p q => ?_⟩
  exact congrArg (fun s => loc (Rack.Plant.target s)) (Rack.serial g r p q xs ok)

/-- Physical output alone becomes the actor of the next evaluation. -/
def descendants (p : Rack.Rails V) : Nat → Rack.Rails V
  | 0 => p
  | n+1 => eval (wire g r xs) (descendants p n) (Rack.coded r blank)

theorem chain (ok : Rack.Complete xs) (p : Board V) (n : Nat) :
    descendants g r xs (Rack.coded r p) n = Rack.coded r (generation g r n p) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [descendants,ih]
    exact congrArg Rack.Plant.target (Rack.serial g r _ blank xs ok)

theorem operation (ok : Rack.Complete xs) (p : Board V) (n : Nat) :
    (Rack.line g r xs n (Rack.ready r p blank)).source =
      descendants g r xs (Rack.coded r p) n := by
  rw [chain g r xs ok,Rack.lineage g r p xs ok]
  rfl
end Stock

section Matrix
open Circuit
variable {n m : Nat}

def sense {V : Type} (r : Bool) (q : Rack.Rails V) : Board V := fun i => (q i).1 ^^ r

theorem decode {V : Type} (r : Bool) (p : Board V) : sense r (Rack.coded r p) = p := by
  funext i
  simp [sense,Rack.coded]

theorem matrix (A : Matrix n m) (r : Bool) (k : Nat) (b : Bool) (x : Fin n → Bool) :
    output r (sense r (descendants (layout n m) r (addresses n m)
      (Rack.coded r (install A)) k)) b x = action A x := by
  rw [chain _ _ _ ⟨addresses_nodup _ _,addresses_full⟩,decode]
  exact inherited_action A r k b x
end Matrix

/-! All four initial bits enter one source, with no factory for
complementary control rails. Only the receivers are prepared. -/
inductive Address where
  | pulse
  | panel (q : Rack.Rails Bool)

def split (q : Product.Four) : Rack.Rails Bool := fun i =>
  if i then (q.2.1,q.2.2.2) else (q.1,q.2.2.1)
def merge (s : Rack.Rails Bool) : Product.Four :=
  ((s false).1,(s true).1,(s false).2,(s true).2)

theorem roundtrip (q : Product.Four) (s : Rack.Rails Bool) :
    merge (split q) = q ∧ split (merge s) = s := by
  refine ⟨rfl,funext fun i => ?_⟩
  cases i <;> rfl

def visits := [false,true]
theorem cover : Rack.Complete visits := ⟨by decide, fun i => by cases i <;> decide⟩

def stage : Address → Address → Address
  | _,.pulse => .pulse
  | .pulse,.panel q => .panel (split (Product.step (merge q)))
  | .panel p,.panel q => .panel (wire crossed false visits p q)

def next (v : Address) := eval stage v (.panel (Rack.coded false blank))

def fresh (q : Product.Four) := eval stage .pulse (.panel (split q))

theorem raw (q : Product.Four) :
    next (.panel (split q)) =
    .panel (Rack.coded false (born crossed false (Nucleation.firstTwo q))) := by
  let rear := fun i : Bool => (split q i).2
  have eq : (fun i => (Nucleation.firstTwo q i ^^ false,rear i)) = split q := by
    funext i
    cases i <;> simp [Nucleation.firstTwo,split,rear]
  have h := Rack.raw_serial crossed false rear (Nucleation.firstTwo q) blank visits cover
  unfold Rack.loaded at h
  rw [eq] at h
  exact congrArg (fun s => Address.panel (Rack.Plant.target s)) h

theorem later (p : Board Bool) (k : Nat) :
    Nat.repeat next k (.panel (Rack.coded false p)) =
      .panel (Rack.coded false (generation crossed false k p)) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change next (Nat.repeat next k _) = _
    rw [ih]
    exact congrArg (fun s => Address.panel (Rack.Plant.target s))
      (Rack.serial crossed false _ blank visits cover)

/-- One generation is necessary and sufficient to test propagation
on every subsequent detached board. The first link test is external. -/
def Propagates (v : Address) :=
  ∀ k, Nat.repeat next (k+1) v = .panel (Rack.coded false Descent.full)

theorem trial (q : Product.Four) :
    Propagates (.panel (split q)) ↔ Nucleation.Works false q := by
  rw [Nucleation.test]
  constructor
  · intro h
    have e : next (.panel (split q)) = _ := h 0
    rw [raw] at e
    have ok := congrArg (sense false) (Address.panel.inj e)
    rw [decode,decode] at ok
    have on : born crossed false (Nucleation.firstTwo q) false = true := congrFun ok false
    exact (live crossed false _ false).mp on
  rintro ⟨x,y⟩ k
  have all : Nucleation.firstTwo q = Descent.full := by funext i; cases i <;> simp [Nucleation.firstTwo,x,y,Descent.full]
  have fixed : ∀ n, generation crossed false n Descent.full = Descent.full :=
    fun n => (observation false _ _).mp (two false n).1
  have skip (a : Address) (t : Nat) : Nat.repeat next (t+1) a = Nat.repeat next t (next a) := by
    induction t with
    | zero => rfl
    | succ t ih => exact congrArg next ih
  rw [skip,raw,all,show born crossed false Descent.full = Descent.full from fixed 1,later,fixed]

theorem birth :
    SatAll13Act (source (table stage)) ∧ SatA5_inj (source (table stage)) ∧
    ∀ q, (¬ Propagates (.panel (split q)) ∧ Propagates (fresh q)) ↔ q = Nucleation.incoming := by
  refine ⟨(complete _).1,(complete _).2.1,fun q => ?_⟩
  change (¬ Propagates (.panel (split q)) ∧ Propagates (.panel (split (Product.step q)))) ↔ _
  rw [trial,trial,Nucleation.first]

#print axioms matrix
#print axioms birth
#print axioms alternative
#print axioms incomplete
#print axioms signature
#print axioms chain
#print axioms operation
end UHM.InquirySource.Loom

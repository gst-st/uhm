import ActicaOffspring
import InquiryRotor
import InquiryWorkshop
set_option autoImplicit false

/-! Realize a scattering as one self-evaluation, then carry a finite
response table through it. At no point is the parent function available
to the receiving cell. -/
namespace UHM.InquirySource.Renewal
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels
open OperationalNetwork.Inquiry
open Collision Carrier

def board (f : Law) : Table (Option Raw) where
  idle := none
  apply
    | none, s => s
    | some _, s => s.map (Collision.run f)
  rest _ := rfl

def here (x : Raw) : Nat × Option Raw := (0,some x)
def fire (f : Law) (x : Raw) :=
  ((source (board f)).eval ((source (board f)).ρ (here x))).obj (here x)

theorem signature (f : Law) :
    SatAll13Act (source (board f)) ∧ SatA5_inj (source (board f)) ∧
    ∀ x, (source (board f)).IsA (here x) ∧
      (source (board f)).act (here x) (here x) = fire f x ∧ fire f x = here (Collision.run f x) :=
  ⟨allThirteen _,injective _,fun _ => ⟨(fun h => by cases h),rfl,rfl⟩⟩

/-- Projection defined on the closed occupied sector. -/
def pulse (f : Law) (x : Raw) : Raw :=
  (fire f x).2.get (by exact rfl)

theorem restrict (f : Law) : pulse f = Collision.run f := rfl

theorem independent :
    (SatAll13Act (source (board drift)) ∧ Copies drift) ∧
    (SatAll13Act (source (board (wires turn))) ∧
      ¬ ∃ l r, Copies (fit (wires turn) l r)) :=
  ⟨⟨(signature _).1,duplicate⟩,⟨(signature _).1,
    fun h => noCopy _ ((criterion _).mp h)⟩⟩

/-- Three unforced self-actions on a single occupied triple. -/
theorem orbit (x : Bool) :
    pulse drift (load x false) = load x x ∧
    pulse drift (pulse drift (load x x)) = load x false := by
  cases x <;> exact ⟨rfl,rfl⟩

/-- All entries are transmitted, including the sensor connection.
A leading mark separates every occupied word from a blank rack. -/
def encode : List Nat → List Bool
  | [] => []
  | u::us => List.replicate u true ++ false :: encode us

def unpackTable (n : Nat) : List Bool → Option (List Nat)
  | [] => if n = 0 then some [] else none
  | true::xs => unpackTable (n+1) xs
  | false::xs => (unpackTable 0 xs).map (n :: ·)

theorem numeral (n k : Nat) (xs : List Bool) :
    unpackTable k (List.replicate n true ++ false::xs) =
    (unpackTable 0 xs).map ((k+n) :: ·) := by
  induction n generalizing k with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ,List.cons_append,unpackTable,ih,show k+1+n = k+(n+1) by omega]

theorem decode (xs : List Nat) : unpackTable 0 (encode xs) = some xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => rw [encode,numeral,ih,Nat.zero_add]; rfl

def sense : Block → Option (List Bool)
  | [] => some []
  | (x,y)::ts => if x = y then none else (sense ts).map (x :: ·)

theorem signs (xs : List Bool) : sense (rail xs) = some xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    change sense ((x,!x)::rail xs) = _
    rw [sense,ih]
    cases x <;> rfl

def record (b : Bool) (p : Nat → Nat) (m : Nat) :=
  true :: b :: encode ((List.range (m+1)).map p)

def consult (q : Block) (i w : Nat) : Option Nat := do
  let true::b::ts ← sense q | none
  let cmd ← unpackTable 0 ts
  cmd[Self.read b i w]?

theorem command (b : Bool) (p : Nat → Nat) (m i w : Nat) (h : w ≤ m) :
    consult (rail (record b p m)) i w = some (p (Self.read b i w)) := by
  have lt : Self.read b i w < m+1 := by rw [Self.formula]; omega
  rw [consult,signs]
  change (unpackTable 0 (encode ((List.range (m+1)).map p))).bind (fun cmd => cmd[Self.read b i w]?) = _
  rw [decode,Option.bind_some]
  rw [List.getElem?_map,List.getElem?_eq_getElem (by simpa only [List.length_range] using lt)]
  simp

theorem idle (n i w : Nat) : consult (stock n) i w = none := by
  cases n with
  | zero => rfl
  | succ n =>
    rw [stock,List.replicate_succ,consult,sense]
    cases sense (List.replicate n (false,true)) <;> rfl

#print axioms independent
#print axioms orbit
#print axioms command
#print axioms idle

/-- The socket supplies no code. It only authorizes an attempt.
No event on an incompatible stroke. An unreadable table aborts the trial. -/
def requests (q : Block) (i : Nat) : List Offspring.Site → Option (List Reserve.Event)
  | [] => some []
  | z::zs => do
    let u ← consult q i z.1
    let tail ← requests q i zs
    return if Offspring.latch u z.2 then .copy :: tail else tail

theorem exactDemand (b : Bool) (p : Nat → Nat) (m i : Nat)
    (zs : List Offspring.Site) (h : ∀ z ∈ zs, z.1 ≤ m) :
    requests (rail (record b p m)) i zs =
    some (List.replicate (Offspring.births b p i zs).length Reserve.Event.copy) := by
  induction zs with
  | nil => rfl
  | cons z zs ih =>
    rw [requests,command b p m i z.1 (h z List.mem_cons_self),
      ih (fun w hw => h w (List.mem_cons_of_mem _ hw))]
    simp only [Offspring.births,List.flatMap_cons,Offspring.inherits,Offspring.aligned,
      List.length_append,pure]
    by_cases eq : p (Self.read b i z.1) = z.2
    · simp [eq,Offspring.birthsAt,Nat.one_add,List.replicate_succ]
    simp [eq,Offspring.birthsAt]

def trial (f : Law) (q : Shop) (i : Nat) (zs : List Offspring.Site) : Option Shop :=
  (requests q.parent i zs).bind (operate (pulse f) q)

theorem allocate (r c n : Nat) :
    Reserve.run ⟨r,c⟩ (List.replicate n .copy) =
      if n ≤ r then some ⟨r-n,c+n⟩ else none := by
  induction n generalizing r c with
  | zero => simp [Reserve.run]
  | succ n ih =>
    rw [List.replicate_succ,Reserve.run]
    cases r with
    | zero => simp [Reserve.step]
    | succ r =>
      change Reserve.run ⟨r,c+1⟩ (List.replicate n .copy) = _
      simp only [ih,Nat.succ_le_succ_iff,Nat.succ_sub_succ_eq_sub,show c+1+n=c+(n+1) by omega]

/-- A refinement of the abstract offspring count. All writes are
generated by collisions. A shortfall is reported, never filled. -/
theorem realize {f : Law} (ok : Copies f) (b : Bool) (p : Nat → Nat) (m i r : Nat)
    (zs : List Offspring.Site) (h : ∀ z ∈ zs, z.1 ≤ m) :
    let code := record b p m
    let n := (Offspring.births b p i zs).length
    trial f (fill code ⟨r,0⟩) i zs =
      if n ≤ r then some (fill code ⟨r-n,n⟩) else none := by
  dsimp only
  rw [trial]
  change (requests (rail (record b p m)) i zs).bind _ = _
  rw [exactDemand b p m i zs h,Option.bind_some,restrict,correspondence ok,allocate,Nat.zero_add]
  split <;> rfl

/-- Re-use a transmitted word as the next transmitter. Both generations
answer correctly at every deadline and all preparations within range. -/
theorem inherit {f : Law} (ok : Copies f) (b : Bool) (p : Nat → Nat) (m : Nat) :
    let code := record b p m
    ∃ child next,
      issue (pulse f) (rail code) (stock code.length) = some (rail code,child) ∧
      issue (pulse f) child (stock code.length) = some (child,next) ∧
      recycle (pulse f) child next = some (child,stock code.length) ∧
      ∀ i w, w ≤ m → consult next i w = some (p (Self.read b i w)) := by
  intro code
  exact ⟨rail code,rail code,transmit f ok _,transmit f ok _,reclaim f ok _,command b p m⟩

theorem circulation {f : Law} (ok : Copies f) (xs : List Bool) (x : Reserve.State)
    (es : List Reserve.Event) (closed : Reserve.inflow es = 0) :
    (∀ n, ∃ q, operate (pulse f) (fill xs x) (Reserve.cycles es n) = some q) ↔
      operate (pulse f) (fill xs x) es = some (fill xs x) :=
  Carrier.cycle ok xs x es closed

#print axioms exactDemand
#print axioms allocate
#print axioms realize
#print axioms inherit
#print axioms circulation
end UHM.InquirySource.Renewal

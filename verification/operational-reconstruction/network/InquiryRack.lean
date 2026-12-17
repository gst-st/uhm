import InquiryDescent
import InquiryConveyor
set_option autoImplicit false

/-! Realize a finite board literally as one serial device. The order of
addresses is open-loop. Every parent wire, both target rails, the three
scratch wires and the companion frames have explicit next states. -/
namespace OperationalNetwork.Inquiry.Rack
open Assembly Descent
variable {V : Type} [DecidableEq V]

abbrev Rails (V : Type) := V → Bool × Bool

structure Plant (V : Type) where
  source : Rails V
  target : Rails V
  spare : Bool × Bool × Bool
  wait : Frame × Frame

def coded (r : Bool) (p : Board V) : Rails V := fun i => (p i ^^ r,!(p i ^^ r))
def loaded (r : Bool) (rear p q : Board V) : Plant V :=
  ⟨fun i => (p i ^^ r,rear i),coded r q,(r,r,r),Conveyor.blank,Conveyor.blank⟩
def ready (r : Bool) (p q : Board V) := loaded r (fun i => !(p i ^^ r)) p q

variable (g : Layout V)
def pass (i : V) (s : Plant V) : Plant V :=
  let j := g.feed i
  let v : Frame := ⟨(s.source i).1,(s.source j).1,(s.target i).1,(s.target i).2,
    s.spare.1,s.spare.2.1,s.spare.2.2⟩
  let (out,rest) := Conveyor.ticks 3 (v,s.wait)
  { source := fun k =>
      if k = i then (out.data,(s.source i).2)
      else if k = j then (out.link,(s.source j).2) else s.source k
    target := fun k => if k = i then (out.left,out.right) else s.target k
    spare := (out.first,out.second,out.third)
    wait := rest }

def scan (s : Plant V) : List V → Plant V
  | [] => s
  | i::is => scan (pass g i s) is

variable (r : Bool)

def write (p q : Board V) (i : V) : Board V :=
  fun k => if k = i then build g r p q i else q k

theorem one (rear p q : Board V) (i : V) :
    pass g i (loaded r rear p q) = loaded r rear p (write g r p q i) := by
  have h := Conveyor.rig_boundary (p i ^^ r) (p (g.feed i) ^^ r) (q i ^^ r) r
  have ret : ((q i ^^ r) ^^ (((p i ^^ r) ^^ r) && ((p (g.feed i) ^^ r) ^^ r))) =
      (build g r p q i ^^ r) := by
    rw [readout]
    cases p i <;> cases p (g.feed i) <;> cases q i <;> cases r <;> rfl
  rw [ret] at h
  unfold rig at h
  simp only [pass,loaded,coded,h]
  congr 1
  · funext k
    by_cases e : k = i
    · simp [e]
    by_cases f : k = g.feed i
    · simp [f,g.separate i]
    simp [e,f]
  funext k
  by_cases e : k = i <;> simp [e,write,coded]

def partialBoard (p q : Board V) (xs : List V) : Board V :=
  fun i => if i ∈ xs then build g r p q i else q i

theorem prefix_scan (rear p q : Board V) (xs : List V) (once : xs.Nodup) :
    scan g (loaded r rear p q) xs = loaded r rear p (partialBoard g r p q xs) := by
  induction xs generalizing q with
  | nil =>
    rw [scan]
    apply congrArg (loaded r rear p)
    funext i
    simp [partialBoard]
  | cons i xs ih =>
    obtain ⟨absent,tail⟩ := List.nodup_cons.mp once
    rw [scan,one,ih _ tail]
    apply congrArg (loaded r rear p)
    funext j
    by_cases eq : j = i
    · subst j
      simp [partialBoard,absent,write]
    simp [partialBoard,eq,readout,write]

def Complete (xs : List V) := xs.Nodup ∧ ∀ i, i ∈ xs

theorem raw_serial (rear p q : Board V) (xs : List V) (ok : Complete xs) :
    scan g (loaded r rear p q) xs = loaded r rear p (build g r p q) := by
  rw [prefix_scan g r rear p q xs ok.1]
  apply congrArg (loaded r rear p)
  funext i
  simp [partialBoard,ok.2 i]

theorem serial (p q : Board V) (xs : List V) (ok : Complete xs) :
    scan g (ready r p q) xs = ready r p (build g r p q) :=
  raw_serial g r _ p q xs ok

/-- The new source is exactly the target wires of the last scan.
The receiver stock is specified, and the workspace is carried forward. -/
def advance (s : Plant V) (xs : List V) : Plant V :=
  let u := scan g s xs
  {u with source := u.target, target := coded r blank}

def line (xs : List V) : Nat → Plant V → Plant V
  | 0, s => s
  | n+1, s => advance g r (line xs n s) xs

theorem lineage (p : Board V) (xs : List V) (ok : Complete xs) (n : Nat) :
    line g r xs n (ready r p blank) = ready r (generation g r n p) blank := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [line,ih,advance,serial g r _ _ xs ok]
    rfl

theorem order {n : Nat} : Complete (List.finRange n) :=
  ⟨List.nodup_finRange n,fun _ => List.mem_finRange _⟩

#print axioms one
#print axioms serial
#print axioms lineage
end OperationalNetwork.Inquiry.Rack

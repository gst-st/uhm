import InquiryPolarity
import InquiryCarrierLoop
import InquiryTurnover
set_option autoImplicit false

/-! One physical reference shared by two arbitrary finite banks. A
single tick is the same contact on each addressed pair of complementary
rails. The reference is read back from the output, never reinitialized. -/
namespace OperationalNetwork.Inquiry.Bus
open Descent CarrierLoop

variable {V A : Type}

structure Device (V : Type) where
  left : Rack.Rails V
  right : Rack.Rails V
  ref : Bool

def loaded (r : Bool) (p q : Board V) : Device V :=
  ⟨Rack.coded r p,Rack.coded r q,r⟩

def feed (s : Device V) (i : V) : Row :=
  ((s.left i).1,(s.left i).2,(s.right i).1,(s.right i).2,s.ref)

theorem recover (r : Bool) (p q : Board V) (i : V) :
    feed (loaded r p q) i = encode r (p i) (q i) := rfl

variable [DecidableEq V]

def pass (i : V) (s : Device V) : Device V :=
  let z := step (feed s i)
  ⟨fun j => if j = i then (z.1,z.2.1) else s.left j,
   fun j => if j = i then (z.2.2.1,z.2.2.2.1) else s.right j,z.2.2.2.2⟩

def change (i : V) (p : Board V) (b : Bool) : Board V := fun j => if j = i then b else p j

theorem one (r : Bool) (p q : Board V) (i : V) :
    pass i (loaded r p q) = loaded r (change i p (p i ^^ q i)) (change i q (p i)) := by
  simp only [pass,recover,mark]
  simp only [encode,loaded,Device.mk.injEq]
  refine ⟨?_,?_,trivial⟩ <;> funext j <;> by_cases h : j = i <;> simp [Rack.coded,change,h]

def scan (s : Device V) (xs : List V) := xs.foldl (fun z i => pass i z) s

theorem partial_scan (r : Bool) (p q : Board V) (xs : List V) (once : xs.Nodup) :
    scan (loaded r p q) xs =
    loaded r (fun i => if i ∈ xs then p i ^^ q i else p i)
      (fun i => if i ∈ xs then p i else q i) := by
  induction xs generalizing p q with
  | nil => simp [scan]
  | cons i xs ih =>
    obtain ⟨miss,h⟩ := List.nodup_cons.mp once
    change scan (pass i _) xs = _
    rw [one,ih _ _ h]
    congr 1 <;> funext j <;> by_cases e : j = i <;> simp [change,e,miss]

theorem update (r : Bool) (p q : Board V) (xs : List V) (ok : Rack.Complete xs) :
    scan (loaded r p q) xs = loaded r (fun i => p i ^^ q i) p := by
  rw [partial_scan r p q xs ok.1]
  simp [ok.2]

theorem restore (r : Bool) (p q : Board V) (xs : List V) (ok : Rack.Complete xs) :
    scan (scan (scan (loaded r p q) xs) xs) xs = loaded r p q := by
  rw [update _ _ _ _ ok,update _ _ _ _ ok,update _ _ _ _ ok]
  congr 1 <;> funext i <;> cases p i <;> cases q i <;> rfl

theorem same_matrix {n m : Nat} (r : Bool) (P Q : Circuit.Matrix n m)
    (xs : List (Circuit.Address n m)) (ok : Rack.Complete xs) :
    let out := scan (loaded r (Circuit.install P) (Circuit.install Q)) xs
    let rack := Turnover.strike (Circuit.layout n m) xs
      (Rack.ready r (Circuit.install P) (Circuit.install Q))
    out.left = rack.source ∧ out.right = rack.target ∧ out.ref = r := by
  simp only [update _ _ _ _ ok,Turnover.installed_hit _ _ _ _ ok]
  exact ⟨rfl,rfl,rfl⟩

/-- Filling every pair in both banks with the same two inputs leaves no
position of unchanged polarity. The other pairs cannot replace the reference
if the update must work for every pair of banks. -/
abbrev Slot (V : Type) := V × Bool × Bool
def equalSignals (x y : Bool) : Polarity.Field (Slot V) :=
  fun s => ((if s.2.1 then y else x) ^^ s.2.2)

theorem no_reference {act : A → Polarity.Field (Slot V) → Polarity.Field (Slot V)}
    {w : List A} (ok : ∀ a ∈ w, Polarity.Letter (act a)) (i : V) :
    ¬ ∀ x y, Routes.run act w (equalSignals x y) (i,false,false) = (x ^^ y) := by
  apply (Polarity.word ok).no_xor
  funext ⟨_,bank,line⟩
  cases bank <;> cases line <;> rfl

#print axioms restore
#print axioms same_matrix
#print axioms no_reference
end OperationalNetwork.Inquiry.Bus

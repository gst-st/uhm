import ActicaReadyOrder
import ActicaRecordBirth
set_option autoImplicit false

/-! A contact acts on a disagreement and two environmental bits.
It exchanges exactly two microstates. It never inspects their weights.
The pair distribution need not be a product of two one-bit distributions. -/
namespace UHM.PairRenewal
open OrientationBias ReadyOrder

abbrev Pair := Bool × Bool
abbrev Site := Bool × Pair
abbrev Counts := Nat × Nat

def ports : List Pair := [(false,false),(false,true),(true,false),(true,true)]
def all : List Site := ports.map (false,·) ++ ports.map (true,·)
def ready (s : Site) := !s.1
def gate : Site → Site := FibreCost.exchange (true,false,false) (false,true,true)

theorem undo : ∀ s, gate (gate s) = s := by
  rintro ⟨x,y,z⟩; cases x <;> cases y <;> cases z <;> decide
theorem reads : ∀ s, (gate s).1 = BinaryContact.majority s.1 s.2.1 s.2.2 := by
  rintro ⟨x,y,z⟩; cases x <;> cases y <;> cases z <;> decide

theorem exchange (w : Site → Nat) :
    Closed all gate ∧ mass all w (ready ∘ gate) + w (false,true,true) =
      mass all w ready + w (true,false,false) :=
  swapGain (by decide) (by rintro ⟨x,y,z⟩; cases x <;> cases y <;> cases z <;> decide) _ _ rfl rfl w

/-- A local orientation is a relative bit. The first seed may have
either sign. The auxiliary bits and the updated second parity are retained. -/
def update (u v : Bool) (h : Pair) : Bool × Pair :=
  let t := gate (u ^^ v,h)
  (u ^^ t.1,t.2)

theorem reversible : ∀ u v h, update u (update u v h).1 (update u v h).2 = (v,h) := by
  rintro u v ⟨x,y⟩; cases x <;> cases y <;> cases u <;> cases v <;> decide

open RecordBirth ArrowAssembly
theorem observed {V X : Type} [DecidableEq X] {R : V → X → X → Prop}
    {p : V → Bool} {i j : V} {a b : X} (hp : Valid R p) (ne : a ≠ b)
    (l : Trace (R i) a b) (r : Trace (R j) a b) (u v : Bool) (h : Pair) :
    (mark l (false,u) ^^ p i) = (mark r (false,(update u v h).1) ^^ p j) ↔
      ready (gate (u ^^ v,h)) = true := by
  rw [born hp ne]
  change seed (false,u) = seed (false,(update u v h).1) ↔ _
  cases u <;> cases v <;> rcases h with ⟨s,t⟩ <;> cases s <;> cases t <;> decide

structure Pool where
  a : Nat
  c : Nat
  b : Nat

def Pool.weight (P : Pool) (h : Pair) :=
  if h.1 = h.2 then (if h.1 then P.b else P.a) else P.c

def Pool.total (P : Pool) := P.a + (P.c + P.c) + P.b
def Pool.ordered (P : Pool) := P.b ≤ P.c ∧ P.c ≤ P.a

def joint (P : Pool) (s : Counts) (x : Site) :=
  (if x.1 then s.2 else s.1) * P.weight x.2

def advance (P : Pool) (s : Counts) : Counts :=
  ((s.1+s.2) * P.a + s.1 * (P.c+P.c), (s.1+s.2) * P.b + s.2 * (P.c+P.c))

variable (P : Pool) (s : Counts)
theorem before : mass all (joint P s) ready = s.1 * P.total := by
  simp [mass,restrict,all,ports,ready,joint,Pool.weight,Pool.total,Nat.mul_add,Nat.add_assoc]

theorem gain :
    mass all (joint P s) (ready ∘ gate) + s.1 * P.b =
      s.1 * P.total + s.2 * P.a := by
  simpa only [before,joint,Pool.weight,ite_true,ite_false,Bool.false_eq_true]
    using (exchange (joint P s)).2

theorem forward : mass all (joint P s) (ready ∘ gate) = (advance P s).1 := by
  apply Nat.add_right_cancel (m := s.1 * P.b)
  rw [gain]
  simp only [advance,Pool.total,Nat.mul_add,Nat.add_mul]
  ac_rfl

theorem improves : mass all (joint P s) ready < mass all (joint P s) (ready ∘ gate) ↔
    s.1 * P.b < s.2 * P.a := by
  rw [before]
  rw [← Nat.add_lt_add_iff_right (k := s.1 * P.b), gain, Nat.add_lt_add_iff_left]

private theorem rest (ord : P.ordered) (h : Pair) :
    P.b ≤ P.weight h ∧ P.weight h ≤ P.a := by
  obtain ⟨bc,ca⟩ := ord
  rcases h with ⟨x,y⟩
  cases x <;> cases y <;> simp [Pool.weight,bc,ca,Nat.le_trans bc ca]

/-- On the passive side even an arbitrary nonlocal bijection of all
eight states cannot increase the probability of agreement. -/
theorem passive (ord : P.ordered) (stop : s.2 * P.a ≤ s.1 * P.b) :
    Sorted (joint P s) ready := by
  rintro ⟨x,h⟩ ⟨y,k⟩
  cases x <;> cases y <;> simp [ready,joint]
  exact Nat.le_trans (Nat.mul_le_mul_left _ (rest P ord h).2)
    (Nat.le_trans stop (Nat.mul_le_mul_left _ (rest P ord k).1))

/-- If a gain exists and readiness already has at least half the mass,
the one swap attains the global maximum. -/
theorem active (ord : P.ordered) (initial : s.2 ≤ s.1)
    (go : s.1 * P.b ≤ s.2 * P.a) : Sorted (joint P s) (ready ∘ gate) := by
  have bc := ord.1
  have ca := ord.2
  have ba := Nat.le_trans bc ca
  have cutLow (x : Site) (hx : (ready ∘ gate) x = false) :
      joint P s x ≤ s.1 * P.c ∧ joint P s x ≤ s.2 * P.a := by
    rcases x with ⟨d,u,v⟩
    cases d <;> cases u <;> cases v <;> first
      | contradiction
      | exact ⟨Nat.mul_le_mul_left _ bc,go⟩
      | exact ⟨Nat.mul_le_mul_right _ initial,Nat.mul_le_mul_left _ ca⟩
      | exact ⟨Nat.mul_le_mul initial bc,Nat.mul_le_mul_left _ ba⟩
  rintro x ⟨d,u,v⟩ hx hy
  have low := cutLow x hx
  cases d <;> cases u <;> cases v <;> first
    | contradiction
    | exact low.1
    | exact low.2
    | exact Nat.le_trans low.1 (Nat.mul_le_mul_left _ ca)

theorem best (ord : P.ordered) (initial : s.2 ≤ s.1)
    (T : Site → Site) (perm : Closed all T) :
    mass all (joint P s) (ready ∘ T) ≤ max (s.1 * P.total) (advance P s).1 := by
  rw [← before,← forward]
  rcases Nat.le_total (s.1 * P.b) (s.2 * P.a) with go|stop
  · exact Nat.le_trans (bound (active P s ord initial go) ready (by decide) T perm)
      (Nat.le_max_right _ _)
  exact Nat.le_trans (bound (passive P s ord stop) ready rfl T perm) (Nat.le_max_left _ _)

end UHM.PairRenewal

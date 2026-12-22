import Std

/-! Binary coordinates obtained from a finite list of ports and a
four-step test on their switches. No initial labels or multiplication
table on binary addresses are supplied. -/
set_option autoImplicit false

namespace UHM.PortChart

universe u
variable {P : Type u} {o : P} {S : P → P → P}

/-- The observed action at the origin labels the switches.
The four steps are tested at every port, including the origin. -/
structure Laws (o : P) (S : P → P → P) : Prop where
  start : ∀ x, S x o = x
  idle : ∀ z, S o z = z
  four : ∀ x y z, S x (S y (S x (S y z))) = z

namespace Laws
variable (h : Laws o S)
include h

theorem involution (x z : P) : S x (S x z) = z := by
  simpa only [h.idle] using h.four x o z

theorem commute (x y z : P) : S x (S y z) = S y (S x z) := by
  simpa only [h.involution] using h.four x y (S y (S x z))

theorem swap (x y : P) : S x y = S y x := by
  simpa only [h.start] using h.commute x y o

theorem square (x : P) : S x x = o := by
  simpa only [h.start] using h.involution x o

/-- Closure of switches under composition follows from the tests. -/
theorem compose (x y z : P) : S (S x y) z = S x (S y z) := by
  rw [h.swap (S x y) z, h.commute z x y, h.swap z y]

theorem injective (x : P) : Function.Injective (S x) := by
  intro y z e
  simpa only [h.involution] using congrArg (S x) e

end Laws

/-- An intermediate chart distinguishes its addresses. Its image may
be only a part of the full set of physical ports. -/
structure Chart (o : P) (S : P → P → P) where
  width : Nat
  port : BitVec width → P
  origin : port 0 = o
  independent : Function.Injective port
  xor : ∀ i j, port (i ^^^ j) = S (port i) (port j)

namespace Chart

def seed (h : Laws o S) : Chart o S where
  width := 0
  port _ := o
  origin := rfl
  independent := fun {i j} _ => (BitVec.eq_nil i).trans (BitVec.eq_nil j).symm
  xor _ _ := (h.idle o).symm

variable (C : Chart o S)

def Contains (x : P) : Prop := ∃ i, C.port i = x

private def half (x : P) (b : Bool) (i : BitVec C.width) : P :=
  if b then S x (C.port i) else C.port i

/-- An intersection of the two halves would express the new switch
using two old ports and hence place it inside the old image. -/
private theorem separate (h : Laws o S) {x : P} (fresh : ¬C.Contains x)
    (i j : BitVec C.width) : S x (C.port i) ≠ C.port j := by
  intro e
  apply fresh
  refine ⟨i ^^^ j, ?_⟩
  rw [C.xor, ← e, h.commute, h.square, h.start]

private theorem halves (h : Laws o S) {x : P} (fresh : ¬C.Contains x)
    (a b : Bool) (i j : BitVec C.width) (e : C.half x a i = C.half x b j) :
    a = b ∧ i = j := by
  cases a <;> cases b
  · exact ⟨rfl, C.independent e⟩
  · exact False.elim (C.separate h fresh j i e.symm)
  · exact False.elim (C.separate h fresh i j e)
  · exact ⟨rfl, C.independent (h.injective x e)⟩

private theorem half_xor (h : Laws o S) (x : P) (a b : Bool) (i j : BitVec C.width) :
    C.half x (a ^^ b) (i ^^^ j) = S (C.half x a i) (C.half x b j) := by
  cases a <;> cases b
  · exact C.xor i j
  · exact (congrArg (S x) (C.xor i j)).trans (h.commute x _ _)
  · exact (congrArg (S x) (C.xor i j)).trans (h.compose x _ _).symm
  · change C.port (i ^^^ j) = S (S x (C.port i)) (S x (C.port j))
    rw [h.compose, h.commute (C.port i) x, h.involution, C.xor]

/-- Add one most significant bit for a port outside the image. -/
def double (h : Laws o S) (x : P) (fresh : ¬C.Contains x) : Chart o S where
  width := C.width + 1
  port v := C.half x v.msb (v.setWidth C.width)
  origin := by
    change C.half x (0#(C.width + 1)).msb ((0#(C.width + 1)).setWidth C.width) = o
    rw [BitVec.msb_zero, BitVec.setWidth_zero]
    exact C.origin
  independent := by
    intro v w e
    obtain ⟨hi,lo⟩ := C.halves h fresh _ _ _ _ e
    rw [← BitVec.cons_msb_setWidth v, ← BitVec.cons_msb_setWidth w, hi, lo]
  xor := by
    intro v w
    rw [BitVec.msb_xor, BitVec.setWidth_xor]
    exact C.half_xor h x _ _ _ _

private theorem top {k : Nat} (b : Bool) (i : BitVec k) :
    (BitVec.cons b i).msb = b := by
  rw [BitVec.msb_eq_getLsbD_last, Nat.add_sub_cancel, BitVec.getLsbD_cons, ite_eq_left rfl]

theorem double_port (h : Laws o S) (x : P) (fresh : ¬C.Contains x)
    (b : Bool) (i : BitVec C.width) :
    (C.double h x fresh).port (BitVec.cons b i) =
      if b then S x (C.port i) else C.port i := by
  simp only [double, half, top, BitVec.setWidth_cons]

theorem retains (h : Laws o S) (x : P) (fresh : ¬C.Contains x) {y : P}
    (hy : C.Contains y) : (C.double h x fresh).Contains y := by
  obtain ⟨i,rfl⟩ := hy
  exact ⟨BitVec.cons false i, C.double_port h x fresh false i⟩

theorem adds (h : Laws o S) (x : P) (fresh : ¬C.Contains x) :
    (C.double h x fresh).Contains x := by
  refine ⟨BitVec.cons true (0 : BitVec C.width), ?_⟩
  rw [C.double_port, C.origin, h.start]
  rfl

variable [DecidableEq P]

/-- A finite search over addresses already built. An absent port
has no address here and is eligible for a new bit. -/
def locate (x : P) : Option (BitVec C.width) :=
  ((List.finRange (2^C.width)).map BitVec.ofFin).find?
    (fun i => decide (C.port i = x))

theorem locate_none (x : P) : C.locate x = none ↔ ¬C.Contains x := by
  unfold locate
  rw [List.find?_eq_none]
  constructor
  · rintro fail ⟨i,eq⟩
    exact fail i (List.mem_map.mpr ⟨i.toFin, List.mem_finRange _, BitVec.ofFin_toFin i⟩)
      (decide_eq_true eq)
  · intro miss i _ eq
    exact miss ⟨i, of_decide_eq_true eq⟩

theorem locate_some (x : P) (i : BitVec C.width) :
    C.locate x = some i ↔ C.port i = x := by
  constructor
  · intro e
    exact of_decide_eq_true (List.find?_some (p := fun r => decide (C.port r = x)) e)
  · intro e
    cases hit : C.locate x with
    | none => exact False.elim ((C.locate_none x).mp hit ⟨i,e⟩)
    | some j =>
      have eq : C.port j = x := of_decide_eq_true (List.find?_some (p := fun r => decide (C.port r = x)) hit)
      exact congrArg some (C.independent (eq.trans e.symm))

def adjoin (h : Laws o S) (x : P) : Chart o S :=
  if miss : C.locate x = none then C.double h x ((C.locate_none x).mp miss) else C

theorem adjoin_contains (h : Laws o S) (x y : P) (hy : y = x ∨ C.Contains y) :
    (C.adjoin h x).Contains y := by
  unfold adjoin
  split
  · rcases hy with rfl | old
    · exact C.adds h _ _
    · exact C.retains h _ _ old
  · rename_i hit
    rcases hy with rfl | old
    · cases eq : C.locate y with
      | none => exact False.elim (hit eq)
      | some i => exact ⟨i, (C.locate_some _ i).mp eq⟩
    · exact old

/-- Process the physical enumeration in order. Repeated ports are
allowed, as are ports already generated by several earlier switches. -/
def scan (h : Laws o S) (xs : List P) : Chart o S :=
  xs.foldl (fun c x => c.adjoin h x) C

theorem scan_contains (h : Laws o S) (xs : List P) (y : P)
    (hy : y ∈ xs ∨ C.Contains y) : (C.scan h xs).Contains y := by
  induction xs generalizing C with
  | nil => exact hy.resolve_left (List.not_mem_nil)
  | cons x xs ih =>
    apply ih (C.adjoin h x)
    rcases hy with seen | old
    · rcases List.mem_cons.mp seen with eq | rest
      · exact .inr (C.adjoin_contains h x y (.inl eq))
      · exact .inl rest
    · exact .inr (C.adjoin_contains h x y (.inr old))

end Chart

variable [DecidableEq P]

def build (h : Laws o S) (ports : List P) : Chart o S :=
  (Chart.seed h).scan h ports

theorem covers (h : Laws o S) (ports : List P) (complete : ∀ x, x ∈ ports) :
    Function.Surjective (build h ports).port :=
  fun x => (Chart.seed h).scan_contains h ports x (.inl (complete x))

section Inverse

variable (h : Laws o S) (ports : List P) (complete : ∀ x, x ∈ ports)

/-- The complete list ensures that search succeeds for every physical
port. The proof supplies the bound for Option.get without picking an
address by choice or returning a default address on failure. -/
def address (x : P) : BitVec (build h ports).width :=
  ((build h ports).locate x).get (by
    obtain ⟨i,e⟩ := covers h ports complete x
    exact Option.isSome_iff_exists.mpr ⟨i, ((build h ports).locate_some x i).mpr e⟩)

theorem port_address (x : P) :
    (build h ports).port (address h ports complete x) = x :=
  ((build h ports).locate_some x _).mp (Option.some_get _).symm

theorem address_port (i : BitVec (build h ports).width) :
    address h ports complete ((build h ports).port i) = i :=
  (build h ports).independent (port_address h ports complete _)

theorem address_origin : address h ports complete o = 0 :=
  (build h ports).independent
    ((port_address h ports complete o).trans (build h ports).origin.symm)

theorem address_switch (x y : P) :
    address h ports complete (S x y) =
      address h ports complete x ^^^ address h ports complete y := by
  apply (build h ports).independent
  rw [Chart.xor, port_address, port_address, port_address]

end Inverse

/-- Only the switches, the origin and an exhaustive list of ports
are input. In particular the bit width is an output of the scan. -/
theorem binaryChart (origin : ∀ x, S x o = x) (idle : ∀ z, S o z = z)
    (four : ∀ x y z, S x (S y (S x (S y z))) = z)
    (ports : List P) (complete : ∀ x, x ∈ ports) :
    ∃ k : Nat, ∃ e : BitVec k → P, Function.Injective e ∧ Function.Surjective e ∧
      e 0 = o ∧ ∀ i j, e (i ^^^ j) = S (e i) (e j) := by
  let h : Laws o S := ⟨origin, idle, four⟩
  let c := build h ports
  exact ⟨c.width, c.port, c.independent, covers h ports complete, c.origin, c.xor⟩

end UHM.PortChart

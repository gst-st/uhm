import TripleInstrument
import TripleInvert

/-! A numerical left inverse from two measured covariance matrices. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]

def input (a : Fin 7 → Int) (i : Fin 7) : F := (a i : F) / 28

def read (r : F) (p : Fin 7 → F) (k : Fin 7 → Fin 7 → F) (e : Fin 21) : F :=
  k (pair e).1 (pair e).2 / (r * (p (pair e).1 * p (pair e).2)) + 1

def factor (b : Fin 35) : F :=
  28 * mass (input first : Fin 7 → F) b * mass (input second : Fin 7 → F) b

def reconstruct (r : F) (k l : Fin 7 → Fin 7 → F) (b : Fin 35) : F :=
  factor b * decodeTwo (read r (input first) k) (read r (input second) l) b

private theorem coded_mass [IsCharP F 0] (a : Fin 7 → Int) (b : Fin 35) :
    ((mass a b : Int) : F) = 28 * mass (input a : Fin 7 → F) b := by
  have nz28 : (28 : F) ≠ 0 := by rw [← natCast_eq_ofNat 28]; exact char_nz 28 (by decide)
  unfold mass input
  rw [Ring.intCast_add, Ring.intCast_add, left_distrib, left_distrib,
    div_out _ nz28, div_out _ nz28, div_out _ nz28]

private theorem sum_int {n : Nat} (f : Fin n → Int) :
    total (fun i => (f i : F)) = ((total f : Int) : F) := by
  induction n with
  | zero => exact Ring.intCast_zero.symm
  | succ n ih =>
    rw [step, ih (fun i => f i.succ)]
    unfold total
    rw [Fin.foldr_succ (n := n)]
    exact (Ring.intCast_add (α := F) (f 0) (total (fun i : Fin n => f i.succ))).symm

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

private theorem input_prepared (a : Fin 7 → Int) (pos : ∀ i, 0 < a i) (norm : total a = 28) :
    Prepared (input a : Fin 7 → F) := by
  have pos28 : (0 : F) < 28 := by rw [← natCast_eq_ofNat 28]; exact OrderedRing.pos_natCast_of_pos 28 (by decide)
  constructor
  · intro i
    have p : (0 : F) < (a i : F) := by
      have h := pos i
      rw [← Int.toNat_of_nonneg (Int.le_of_lt h), Ring.intCast_natCast]
      exact OrderedRing.pos_natCast_of_pos _ (by omega)
    unfold input
    rw [Field.div_eq_mul_inv]
    exact OrderedRing.mul_pos p (pos_inv pos28)
  · apply cancel (nz pos28)
    rw [mul_one, ← sum_mul]
    simp only [input, div_out _ (nz pos28)]
    rw [sum_int, norm]
    exact (Ring.intCast_natCast (α := F) 28).trans (natCast_eq_ofNat 28)

theorem first_prepared : Prepared (input first : Fin 7 → F) :=
  input_prepared first (by decide) (by decide)

theorem second_prepared : Prepared (input second : Fin 7 → F) :=
  input_prepared second (by decide) (by decide)

variable {p : Fin 7 → F} {w v : Fin 35 → F} {r : F}

theorem read_correct (hr : 0 < r) (hp : Prepared p) (hw : Cover w) :
    read r p (covariance r p w) = table p w := by
  funext e
  unfold read
  have nonzero := nz (OrderedRing.mul_pos hr
    (OrderedRing.mul_pos (hp.1 (pair e).1) (hp.1 (pair e).2)))
  rw [edge_formula r hp hw, Field.div_eq_mul_inv, mul_comm (r * _),
    mul_assoc, Field.mul_inv_cancel nonzero, mul_one, AddCommGroup.sub_add_cancel]

theorem reconstruct_correct [IsCharP F 0] (hr : 0 < r) (hw : Cover w) :
    reconstruct r (covariance r (input first) w) (covariance r (input second) w) = w := by
  let p : Fin 7 → F := input first
  let q : Fin 7 → F := input second
  let z := fun b => w b / factor b
  have fz (b : Fin 35) : factor b * z b = w b :=
    div_out _ (nz (OrderedRing.mul_pos (OrderedRing.mul_pos
      (by rw [← natCast_eq_ofNat 28]; exact OrderedRing.pos_natCast_of_pos 28 (by decide)) (mass_pos first_prepared b))
      (mass_pos second_prepared b)))
  have ha : table p w = pairSum (fun b => ((mass second b : Int) : F) * z b) := by
    apply congrArg pairSum
    funext b
    apply cancel (nz (mass_pos (p := p) first_prepared b))
    rw [div_out _ (nz (mass_pos first_prepared _)), coded_mass, ← mul_assoc,
      ← mul_assoc, mul_comm (mass p b) 28]
    exact (fz b).symm
  have hb : table q w = pairSum (fun b => ((mass first b : Int) : F) * z b) := by
    apply congrArg pairSum
    funext b
    apply cancel (nz (mass_pos (p := q) second_prepared b))
    rw [div_out _ (nz (mass_pos second_prepared _)), coded_mass, ← mul_assoc,
      mul_comm (mass q b) (28 * _)]
    exact (fz b).symm
  funext b
  unfold reconstruct
  rw [read_correct hr first_prepared hw, read_correct hr second_prepared hw]
  change factor b * decodeTwo (table p w) (table q w) b = _
  rw [ha, hb, decodeTwo_correct, fz]

theorem two_identify [IsCharP F 0] (hr : 0 < r) (hw : Cover w) (hv : Cover v)
    (ha : covariance r (input first) w = covariance r (input first) v)
    (hb : covariance r (input second) w = covariance r (input second) v) : w = v := by
  calc
    w = _ := (reconstruct_correct hr hw).symm
    _ = _ := by rw [ha, hb]
    _ = v := reconstruct_correct hr hv

end UHM.Triples

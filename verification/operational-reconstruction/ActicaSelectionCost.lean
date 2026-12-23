import ActicaRecordWeights
import BellControl
set_option autoImplicit false

/-! How much of a record table can come from one common list of
local responses? The upper bound uses only the four correlations
of the proposed part. The sharpness witness realizes every cell. -/
namespace UHM.SelectionCost
open OperationalNetwork.Bell RecordWeights

def Below (B C : Box) :=
  ∀ i j a b, count (B i j) a b ≤ count (C i j) a b

def LocalPortion (C : Box) (H : Int) :=
  ∃ B : Box, (∀ i j, (B i j).size = H) ∧ Local B H ∧ Below B C

variable {C B : Box} {D H : Int}

theorem residual (fair : Fair C D) (size : ∀ i j, (B i j).size = H)
    (part : Below B C) (i j : Bool) :
    -(D-H) ≤ (C i j).cross - (B i j).cross ∧ (C i j).cross - (B i j).cross ≤ D-H := by
  have a : (B i j).pp ≤ (C i j).pp := part i j false false
  have b : (B i j).pm ≤ (C i j).pm := part i j false true
  have c : (B i j).mp ≤ (C i j).mp := part i j true false
  have d : (B i j).mm ≤ (C i j).mm := part i j true true
  have e := fair.2 i j
  have f := size i j
  unfold Counts.size at e f
  unfold Counts.cross
  constructor <;> omega

theorem bound (fair : Fair C D) (part : LocalPortion C H) :
    ((score C).natAbs : Int) ≤ 4*D - 2*H := by
  obtain ⟨B,size,h,sub⟩ := part
  have a := residual fair size sub false false
  have b := residual fair size sub false true
  have c := residual fair size sub true false
  have d := residual fair size sub true true
  have e := OperationalNetwork.Bell.classical h
  have f := Int.natAbs_eq (score C)
  unfold score at e f ⊢
  omega

abbrev Strategy := (Bool → Bool) × (Bool → Bool)

/-- Both responses are local. The missed context (i,j) and the
common flip s are parameters of the strategy, fixed before x and y. -/
def strategy (i j s : Bool) : Strategy :=
  (fun x => (x && !j) ^^ s, fun y => (y && !i) ^^ (!i && !j) ^^ s)

theorem missed (i j s x y : Bool) :
    (((strategy i j s).1 x ^^ (strategy i j s).2 y) != (x && y)) =
      ((x == i) && (y == j)) := by
  revert i j s x y
  decide

def block : List Strategy :=
  [false,true].flatMap fun i =>
    [false,true].flatMap fun j => [strategy i j false, strategy i j true]

def tickets : Nat → List Strategy
  | 0 => []
  | n+1 => block ++ tickets n

def hits (l : List Strategy) (i j a b : Bool) :=
  l.countP fun t => (t.1 i == a) && (t.2 j == b)

def Realizes (l : List Strategy) (B : Box) :=
  ∀ i j a b, (hits l i j a b : Int) = count (B i j) a b

theorem length (n : Nat) : (tickets n).length = 8*n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [tickets,List.length_append,ih,show block.length = 8 from rfl]
    omega

theorem histogram (n : Nat) (i j a b : Bool) :
    hits (tickets n) i j a b = n * (if (a ^^ b) == (i && j) then 3 else 1) := by
  have unit : hits block i j a b = (if (a ^^ b) == (i && j) then 3 else 1) := by
    revert i j a b
    decide
  induction n with
  | zero => simp [tickets,hits]
  | succ n ih =>
    unfold hits at unit ih ⊢
    rw [tickets,List.countP_append,unit,ih,Nat.succ_mul,Nat.add_comm]

theorem masses (v : Int) (pos : 0 < v) :
    Realizes (tickets v.toNat) (weights (3*v) v (by omega) pos) := by
  intro i j a b
  rw [histogram,Int.natCast_mul,Int.toNat_of_nonneg (Int.le_of_lt pos)]
  cases i <;> cases j <;> cases a <;> cases b <;> simp [weights,count] <;> omega

private theorem signed (l : List Strategy) (i j : Bool) :
    (l.map fun t => sign (t.1 i)*sign (t.2 j)).sum =
      (hits l i j false false : Int) - hits l i j false true -
        hits l i j true false + hits l i j true true := by
  induction l with
  | nil => rfl
  | cons t l ih =>
    unfold hits at ih ⊢
    rw [List.map_cons,List.sum_cons,ih]
    simp only [List.countP_cons,Int.natCast_add]
    cases p : t.1 i <;> cases q : t.2 j <;> simp [sign] <;> omega

theorem weaken {l : List Strategy} (full : Realizes l B) (size : (l.length : Int) = H) :
    Local B H := by
  refine ⟨l,size,fun i j => ?_⟩
  rw [signed,full,full,full,full]
  rfl

/-- The very same ticket list realizes every entry in each of the
four contexts, including invariance under reversal of both signs. -/
theorem witness (u v : Int) (pos : 0 < v) (high : 3*v ≤ u) :
    let B := weights (3*v) v (by omega) pos
    let l := tickets v.toNat
    Fits B (8*v) ∧ (l.length : Int) = 8*v ∧ Realizes l B ∧
      Below B (weights u v (by omega) pos) := by
  have ok := (family (3*v) v (by omega) pos).1
  rw [show 2*(3*v+v) = 8*v by omega] at ok
  refine ⟨ok,?_,masses v pos,?_⟩
  · rw [length,Int.natCast_mul,Int.toNat_of_nonneg (Int.le_of_lt pos)]
    rfl
  · intro i j a b
    cases i <;> cases j <;> cases a <;> cases b <;>
      first | exact high | exact Int.le_refl v

theorem attain (u v : Int) (pos : 0 < v) (high : 3*v ≤ u) :
    LocalPortion (weights u v (by omega) pos) (8*v) := by
  obtain ⟨ok,n,cert,sub⟩ := witness u v pos high
  exact ⟨_,ok.1.2,weaken cert n,sub⟩

/-- The bound is attained with exact local cell counts, even though
the upper bound allows the weaker correlation-only interpretation. -/
theorem optimal (u v : Int) (pos : 0 < v) (high : 3*v ≤ u) :
    let C := weights u v (by omega) pos
    let D := 2*(u+v)
    Fits C D ∧ LocalPortion C (8*v) ∧ ((score C).natAbs : Int) = 4*D - 2*(8*v) ∧
      ∀ H, LocalPortion C H → H ≤ 8*v := by
  obtain ⟨ok,eq⟩ := family u v (by omega) pos
  have top : ((score (weights u v (by omega) pos)).natAbs : Int) =
      4*(2*(u+v))-2*(8*v) := by
    rw [eq,Int.natAbs_of_nonneg (by omega)]
    omega
  refine ⟨ok,attain u v pos high,top,fun _ h => ?_⟩
  have low := bound ok.1 h
  rw [top] at low
  omega

open Lean Elab Command in
run_cmd
  for decl in [``residual,``bound,``missed,``length,``histogram,``masses,``weaken,
      ``witness,``attain,``optimal] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.SelectionCost

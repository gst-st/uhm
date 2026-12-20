import ActicaPairWord
set_option autoImplicit false

/-! The apparatus reads unordered pairs. No sign, weight or charge
conservation is supplied to the table. Calibrate away from vacancy. -/
namespace UHM.Neutral
open PairWord Letter

inductive Cell where
  | vv | ab | va | vb | aa | bb
  deriving DecidableEq
open Cell

def flip : Cell → Cell
  | vv => vv
  | ab => ab
  | va => vb
  | vb => va
  | aa => bb
  | bb => aa

def readout : Letter → Letter → Cell
  | v,v => vv
  | a,b | b,a => ab
  | v,a | a,v => va
  | v,b | b,v => vb
  | a,a => aa
  | b,b => bb

def pair : Cell → Cell
  | vv => ab
  | ab => vv
  | x => x

def meter (i j : Int) : Cell → Int
  | vv => 0
  | ab => i+j
  | va => i
  | vb => j
  | aa => i+i
  | bb => j+j

def Sym (F : Cell → Cell) := ∀ x, F (flip x) = flip (F x)
def Keeps (F : Cell → Cell) (i j : Int) := ∀ x, meter i j (F x) = meter i j x
def Undo (F : Cell → Cell) := ∀ x, F (F x) = x

theorem apparatus : Undo pair ∧ Sym pair ∧ flip vv = vv ∧ flip ab = ab :=
  ⟨by intro x; cases x <;> rfl,by intro x; cases x <;> rfl,rfl,rfl⟩

private theorem stable {x} (h : flip x = x) : x = vv ∨ x = ab := by
  cases x <;> simp_all [flip]

variable {F : Cell → Cell}

/-- The annihilation test predicts the blank output for an injective
response. Neither time reversal nor a charge equation is required. -/
theorem missing (sym : Sym F) (inj : Function.Injective F) :
    F vv ≠ vv ↔ F ab = vv := by
  have va0 := stable (sym vv).symm
  have ab0 := stable (sym ab).symm
  constructor
  · intro depart
    exact ab0.resolve_right fun stay =>
      (show vv ≠ ab by decide) (inj ((va0.resolve_left depart).trans stay.symm))
  intro hit stay
  exact (show vv ≠ ab by decide) (inj (stay.trans hit.symm))

theorem predict (sym : Sym F) (inj : Function.Injective F) (hit : F ab = vv) :
    F vv = ab := (stable (sym vv).symm).resolve_left ((missing sym inj).mpr hit)

/-- With signs still unknown, a nonzero integer reading has four
distinct nonzero two-slot levels. -/
private theorem unique_level (i : Int) (nz : i ≠ 0) (x y : Cell)
    (notEmpty : y ≠ vv) (notPair : y ≠ ab)
    (eq : meter i (-i) x = meter i (-i) y) : x = y := by
  cases x <;> cases y <;> first
    | rfl
    | exact False.elim (notEmpty rfl)
    | exact False.elim (notPair rfl)
    | simp only [meter] at eq; exact False.elim (by omega)

/-- Complete classification conditional on the independently testable
absorption of a mixed pair. Zero is always a legal reading. -/
theorem classify (sym : Sym F) (inj : Function.Injective F)
    (hit : F ab = vv) (i j : Int) :
    Keeps F i j ↔ (i = 0 ∧ j = 0) ∨ (F = pair ∧ j = -i) := by
  constructor
  · intro h
    have e := h ab
    rw [hit] at e
    simp only [meter] at e
    have neg : j = -i := by omega
    subst j
    rcases Decidable.em (i = 0) with z|nz
    · exact .inl ⟨z,by omega⟩
    right
    refine ⟨?_,rfl⟩
    funext x
    cases x with
    | vv => exact predict sym inj hit
    | ab => exact hit
    | va | vb | aa | bb => exact unique_level _ nz _ _ (by decide) (by decide) (h _)
  rintro (⟨rfl,rfl⟩|⟨rfl,rfl⟩) x
  · cases F x <;> cases x <;> rfl
  cases x <;> simp [pair,meter] <;> omega

theorem calibrate (sym : Sym F) (inj : Function.Injective F) :
    F = pair ↔ F ab = vv ∧ F va = va ∧ F aa = aa := by
  refine ⟨fun eq => by subst F; exact ⟨rfl,rfl,rfl⟩,?_⟩
  rintro ⟨z,one,two⟩
  funext x
  cases x with
  | vv => exact predict sym inj z
  | ab => exact z
  | va => exact one
  | vb => exact (sym va).trans (congrArg flip one)
  | aa => exact two
  | bb => exact (sym aa).trans (congrArg flip two)

/-- Fixed points form a single block. Each other block is a two-point orbit. -/
def mate : Cell → Cell
  | vv => ab
  | ab => vv
  | x => flip x

/-- Omitting any whole block allows a different reversible response. -/
def other (p : Cell) (x : Cell) :=
  if x = p ∨ x = mate p then
    (if x = flip x then x else flip x)
  else pair x

theorem necessary (p : Cell) :
    Undo (other p) ∧ Sym (other p) ∧ other p ≠ pair ∧
    ∀ x, x ≠ p → x ≠ mate p → other p x = pair x := by
  refine ⟨?_,?_,?_,fun x h g => ite_eq_right (fun e => e.elim h g)⟩
  · intro x; cases p <;> cases x <;> rfl
  · intro x; cases p <;> cases x <;> rfl
  have non : other p p ≠ pair p := by cases p <;> decide
  exact fun eq => non (congrFun eq p)

theorem no_positive (i j : Int) (hi : 0 ≤ i) (hj : 0 ≤ j)
    (hit : F ab = vv) (h : Keeps F i j) : i = 0 ∧ j = 0 := by
  have e := h ab
  rw [hit] at e
  simp only [meter] at e
  exact ⟨by omega,by omega⟩

/-- On labelled wires even wire exchange alone forbids deterministic
production of an unlike pair from equal inputs. -/
theorem no_lift (G : Letter × Letter → Letter × Letter)
    (sym : ∀ p, G p.swap = (G p).swap) :
    readout (G (v,v)).1 (G (v,v)).2 ≠ pair vv := by
  have eq : (G (v,v)).1 = (G (v,v)).2 := congrArg Prod.fst (sym (v,v))
  rw [eq]
  cases (G (v,v)).2 <;> decide

end UHM.Neutral

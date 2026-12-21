import ActicaCorrelationFront
import ActicaEntropyLedger
set_option autoImplicit false

/-! Count the occupied histories of the reversible scan. Product weights
between cells are a preparation, not a dynamical assertion. -/
namespace UHM.RecordLaw
open CorrelationFront ParityCycle EntropyLedger

/-- This table concerns the two original inputs conditioned on the
new mark. It is not the unconditional table of the two outgoing bits. -/
def selected (a b : Nat) (d x y : Bool) :=
  let cell := fun e => if bit (tick (x,y,e)) = d then ready a b (x,y,e) else 0
  cell false + cell true

theorem mark (a b : Nat) (d x y : Bool) :
    selected a b d x y = if (x ^^ y) = d then a+b else 0 := by
  cases d <;> cases x <;> cases y <;> simp [selected,tick,bit,diff,ready]

theorem conditional (a b : Nat) (pos : 0 < a+b) (d : Bool) :
    marginal bits bits (selected a b d) < joint bits bits (selected a b d) := by
  rw [binary_strict,mark,mark,mark,mark]
  cases d <;> simp <;> have := Nat.mul_pos pos pos <;> omega

/-- Outgoing dependence across the cut x | (y',e') follows from
a nonzero minor, even though all three pair marginals are flat. -/
def after (a b : Nat) (x : Bool) (p : Bool × Bool) := advance (ready a b) (x,p)

theorem invisible (a b : Nat) :
    Flat (advance (ready a b)) (a+b) ∧
    (after a b false (false,false) * after a b true (true,false) ≠
      after a b true (false,false) * after a b false (true,false) ↔ a ≠ b) ∧
    (a = b → ∀ z, advance (ready a b) z = a) := by
  unfold after
  rw [(transport a b).2.2]
  refine ⟨proper _ _,?_,?_⟩
  · change a*a ≠ b*b ↔ a ≠ b
    constructor
    · rintro h rfl
      exact h rfl
    intro ne eq
    rcases Nat.lt_or_gt_of_ne ne with lt|lt
    · exact Nat.ne_of_lt (Nat.mul_self_lt_mul_self lt) eq
    exact Nat.ne_of_lt (Nat.mul_self_lt_mul_self lt) eq.symm
  rintro rfl z
  simp [hidden]

def roll (q : Bank) (z : Site) := pack (tick z) q
def showLast (q : Bank) := q.2.2

theorem ground (l : List Site) (p q : Bank) :
    read (Nat.repeat step l.length (l.foldr pack p,q)) = showLast (l.foldl roll q) := by
  rw [scan]; rfl

def words (w : Table) : Nat → (List Site → Nat) → Nat
  | 0, g => g []
  | n+1, g => (sites.map fun z => w z * words w n (fun l => g (z::l))).sum

/-- Sum the actual product weights of words with a given final reading.
The recursion expands the first input, leaving the remaining cells free. -/
def histogram (w : Table) : Nat → Bank → Nat → Nat
  | 0, q, v => if v = showLast q then 1 else 0
  | n+1, q, v => (sites.map fun z => w z * histogram w n (roll q z) v).sum

theorem measured (w : Table) (n : Nat) (p q : Bank) (v : Nat) :
    words w n (fun l => if v = read (Nat.repeat step l.length (l.foldr pack p,q))
                         then 1 else 0) = histogram w n q v := by
  simp only [ground]
  induction n generalizing q with
  | zero => rfl
  | succ n ih =>
    simp only [words,List.foldl_cons,histogram]
    exact congrArg List.sum (List.map_congr_left fun z _ =>
      congrArg (fun t => w z * t) (ih (roll q z)))

def countBit (w : Table) (b : Bool) :=
  (sites.map fun z => if diff z = b then w z else 0).sum

def likelihood (w : Table) : Nat → Nat → Nat
  | 0, _ => 1
  | n+1, v => likelihood w n v * countBit w (lo (Nat.repeat prev n v))

theorem factorization (w : Table) (n : Nat) (q : Bank) (v : Nat) :
    histogram w n q v = if Nat.repeat prev n v = showLast q then likelihood w n v else 0 := by
  induction n generalizing q with
  | zero => rfl
  | succ n ih =>
    let r := Nat.repeat prev n v
    have decode (z : Site) :
        Nat.repeat prev n v = showLast (roll q z) ↔ prev r = showLast q ∧ diff z = lo r := by
      change r = push (diff z) (showLast q) ↔ r/2 = showLast q ∧ diff z = lo r
      constructor
      · intro h
        rw [h,pop,low]
        exact ⟨rfl,rfl⟩
      rintro ⟨a,b⟩
      rw [← a,b,recover]
    rw [histogram,likelihood]
    change _ = if prev r = showLast q then likelihood w n v * countBit w (lo r) else 0
    by_cases h : prev r = showLast q
    · rw [ite_eq_left h,countBit]
      generalize sites = l
      induction l with
      | nil => simp
      | cons z l rec =>
        rw [List.map_cons,List.sum_cons,List.map_cons,List.sum_cons,Nat.mul_add,rec,ih]
        by_cases b : diff z = lo r
        · rw [ite_eq_left ((decode z).mpr ⟨h,b⟩),ite_eq_left b,Nat.mul_comm (w z)]
        rw [ite_eq_right (fun t => b ((decode z).mp t).2),ite_eq_right b,Nat.mul_zero,Nat.mul_zero]
    rw [ite_eq_right h]
    generalize sites = l
    induction l with
    | nil => rfl
    | cons z l rec =>
      rw [List.map_cons,List.sum_cons,rec,ih,ite_eq_right (fun a => h ((decode z).mp a).1),Nat.mul_zero,Nat.add_zero]

theorem fair (a b : Nat) (d : Bool) : countBit (ready a b) d = 2*(a+b) := by
  cases d <;> simp [countBit,ready,sites,bit,diff] <;> omega

theorem balanced (a b n : Nat) (q : Bank) (v : Nat) :
    histogram (ready a b) n q v =
      if Nat.repeat prev n v = showLast q then (2*(a+b))^n else 0 := by
  have eq : likelihood (ready a b) n v = (2*(a+b))^n := by
    induction n with
    | zero => rfl
    | succ n ih => rw [likelihood,ih,fair,Nat.pow_succ]
  rw [factorization,eq]

end UHM.RecordLaw

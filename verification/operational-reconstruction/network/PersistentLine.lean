import LineSchedule

/-! A persistent fault flips a line in the stored report. Every visit
to that line therefore reads the same bit, including repeated visits.
The goal can include the fault location or just the table. -/
set_option autoImplicit false
namespace UHM.PersistentLine

open SignRigidity ReportCode

abbrev Line := Fin 7

-- Use decidable equality directly, independently of the ordering package.
local instance : BEq Line := instBEqOfDecidableEq
local instance : LawfulBEq Line where
  rfl := by decide
  eq_of_beq := by decide

def clean : Fault := (false,false,false)

def location (i : Line) : Fault :=
  let n := i.val + 1
  (n.testBit 0, n.testBit 1, n.testBit 2)

abbrev bit := LineSchedule.coordinate

def flip (y : Report) (i : Line) : Report := perturb y (location i)

def Agree (xs : List Line) (y z : Report) : Prop := ∀ i ∈ xs, bit y i = bit z i

/-- The path may depend on the answers. A report agreeing at every
visited line must give the same output. No bound on repetitions is assumed. -/
structure Strategy (β : Type) where
  visits : Report → List Line
  output : Report → β
  consistent : ∀ y z, Agree (visits y) y z → output y = output z

variable {β : Type}

/-- In a deterministic decision tree the questions themselves also
agree. Only the table-only bound summed over faults needs this property. -/
def Stable (s : Strategy β) : Prop :=
  ∀ y z, Agree (s.visits y) y z → s.visits y = s.visits z

def Correct (s : Strategy β) (goal : Table → Fault → β) : Prop :=
  ∀ f, Valid f → ∀ j, s.output (perturb (read f) j) = goal f j

def joint (f : Table) (j : Fault) := (f,j)
def tableOnly (f : Table) (_ : Fault) := f

def truth (y : Report) := encode (recover y)

/-- Each of the 128 strings arises from a valid table and a fault state. -/
theorem realized (y : Report) : Valid (truth y) ∧ perturb (read (truth y)) (syndrome y) = y :=
  (reconstruction y _ _).mpr ⟨rfl,rfl⟩

theorem output_on {s : Strategy β} {goal : Table → Fault → β}
    (h : Correct s goal) (y : Report) : s.output y = goal (truth y) (syndrome y) := by
  have eq := h _ (realized y).1 (syndrome y)
  rwa [(realized y).2] at eq

private theorem indices : ∀ i : Line,
    i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 := by decide

private theorem nonzero : ∀ i, location i ≠ clean := by decide
private theorem unique : ∀ i j, location i = location j → i = j := by decide

theorem bit_fault (y : Report) (j : Fault) (i : Line) :
    bit (perturb y j) i = if j = location i then !(bit y i) else bit y i := by
  rcases j with ⟨a,b,c⟩
  rcases indices i with rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    cases a <;> cases b <;> cases c <;> rfl

private theorem changed (y : Report) (i : Line) : y ≠ flip y i := by
  intro eq
  have bad := congrArg (fun z => bit z i) eq
  simp only [flip, bit_fault, ite_true, Bool.eq_not_self] at bad

private theorem hidden {xs : List Line} (y : Report) {i : Line} (hi : i ∉ xs) :
    Agree xs y (flip y i) := by
  intro k hk
  have diff : location i ≠ location k := fun e => hi ((unique _ _ e).symm ▸ hk)
  simp only [flip, bit_fault, ite_eq_right diff]

/-- Even a single omitted line would leave two realizable reports
with the same result, contradicting joint identification. -/
theorem every_line {s : Strategy (Table × Fault)} (h : Correct s joint)
    (y : Report) (i : Line) : i ∈ s.visits y := by
  apply Decidable.byContradiction
  intro omitted
  have eq := s.consistent _ _ (hidden y omitted)
  rw [output_on h, output_on h] at eq
  have pair := congrArg (fun t => perturb (read t.1) t.2) eq
  simp only [joint, (realized y).2, (realized (flip y i)).2] at pair
  exact changed y i pair

private theorem fit {xs ys : List Line} (hx : xs.Nodup) (sub : xs ⊆ ys) :
    xs.length ≤ ys.length ∧ (ys.length ≤ xs.length → ys.Perm xs) := by
  induction xs generalizing ys with
  | nil =>
    refine ⟨Nat.zero_le _, fun h => ?_⟩
    have eq := List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero h)
    rw [eq]
  | cons x xs ih =>
    obtain ⟨fresh, rest⟩ := List.nodup_cons.mp hx
    obtain ⟨left, right, rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    have tail : xs ⊆ left ++ right := by
      intro y hy
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem x hy)) with h | h
      · exact Or.inl h
      · exact Or.inr ((List.mem_cons.mp h).resolve_left (fun eq => fresh (eq ▸ hy)))
    obtain ⟨le,perm⟩ := ih rest tail
    rw [List.length_cons, List.length_append, List.length_cons]
    rw [List.length_append] at le perm
    refine ⟨by omega, fun short => ?_⟩
    exact List.perm_middle.trans ((perm (by omega)).cons x)

private theorem full {xs : List Line} (all : ∀ i, i ∈ xs) :
    7 ≤ xs.length ∧ (xs.length ≤ 7 → xs.Perm (List.finRange 7)) := by
  simpa only [List.length_finRange] using fit (List.nodup_finRange 7) (fun i _ => all i)

theorem budget {s : Strategy (Table × Fault)} (h : Correct s joint) (y : Report) :
    7 ≤ (s.visits y).length ∧
    ((s.visits y).length ≤ 7 → (s.visits y).Perm (List.finRange 7)) :=
  full (every_line h y)

theorem exactly_once {s : Strategy (Table × Fault)} (h : Correct s joint)
    (y : Report) (short : (s.visits y).length ≤ 7) (i : Line) :
    (s.visits y).count i = 1 := by
  rw [((budget h y).2 short).count_eq, (List.nodup_finRange 7).count,
    ite_eq_left (List.mem_finRange i)]

/-- Reading all seven entries once attains the joint bound. -/
def fullRead : Strategy (Table × Fault) where
  visits _ := List.finRange 7
  output y := (truth y, syndrome y)
  consistent y z a := by
    have eq (i : Line) := a i (List.mem_finRange i)
    have same : y = z := by
      change (bit y 0,bit y 1,bit y 2,bit y 3,bit y 4,bit y 5,bit y 6) =
        (bit z 0,bit z 1,bit z 2,bit z 3,bit z 4,bit z 5,bit z 6)
      simp only [eq]
    rw [same]

theorem full_correct : Correct fullRead joint := by
  intro f hf j
  obtain ⟨a,b⟩ := (reconstruction (perturb (read f) j) f j).mp ⟨hf,rfl⟩
  exact Prod.ext a.symm b.symm

/-! With only the table as target, at most one line may be omitted.
The two indistinguishable reports must be the clean word and its
single perturbation on that line. -/

private theorem twice (y : Report) (i : Line) : flip (flip y i) i = y := by
  unfold flip
  generalize location i = j
  rcases j with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> simp [perturb]

private theorem other_clean (y : Report) (i : Line) (hi : syndrome y = location i) :
    syndrome (flip y i) = clean := by
  have eq := (realized y).2
  rw [hi] at eq
  have plain : perturb (read (truth y)) clean = flip y i := by
    change read (truth y) = _
    exact (twice (read (truth y)) i).symm.trans (congrArg (fun z => flip z i) eq)
  exact ((reconstruction _ _ _).mp ⟨(realized y).1, plain⟩).2.symm

private theorem alternatives {y : Report} {i : Line} (eq : truth y = truth (flip y i)) :
    (syndrome y = clean ∧ syndrome (flip y i) = location i) ∨
    (syndrome y = location i ∧ syndrome (flip y i) = clean) := by
  by_cases hy : syndrome y = location i
  · exact Or.inr ⟨hy, other_clean y i hy⟩
  by_cases hz : syndrome (flip y i) = location i
  · have a := other_clean _ _ hz
    rw [twice] at a
    exact Or.inl ⟨a,hz⟩
  have a := congrArg (fun r => bit r i) (realized y).2
  have b := congrArg (fun r => bit r i) (realized (flip y i)).2
  simp only [bit_fault, ite_eq_right hy] at a
  simp only [bit_fault, ite_eq_right hz, ← eq] at b
  have bad := a.symm.trans b
  simp only [flip, bit_fault, ite_true, Bool.eq_not_self] at bad

private theorem same_table {s : Strategy Table} (h : Correct s tableOnly)
    {y z : Report} (a : Agree (s.visits y) y z) : truth y = truth z := by
  have eq := s.consistent _ _ a
  rw [output_on h, output_on h] at eq
  exact eq

theorem omitted {s : Strategy Table} (h : Correct s tableOnly)
    {y : Report} {i : Line} (hi : i ∉ s.visits y) :
    (syndrome y = clean ∧ syndrome (flip y i) = location i) ∨
    (syndrome y = location i ∧ syndrome (flip y i) = clean) :=
  alternatives (same_table h (hidden y hi))

theorem only_one {s : Strategy Table} (h : Correct s tableOnly)
    {y : Report} {i j : Line} (hi : i ∉ s.visits y) (hj : j ∉ s.visits y) : i = j := by
  rcases omitted h hi with ⟨_, fault_i⟩ | ⟨fault_y,_⟩
  · have same_i := same_table h (hidden y hi)
    have both : Agree (s.visits y) y (flip (flip y i) j) :=
      fun k hk => (hidden y hi k hk).trans (hidden (flip y i) hj k hk)
    rcases alternatives (same_i.symm.trans (same_table h both)) with ⟨plain,_⟩ | ⟨fault,_⟩
    · exact (nonzero i (fault_i.symm.trans plain)).elim
    exact unique i j (fault_i.symm.trans fault)
  · rcases omitted h hj with ⟨plain,_⟩ | ⟨fault,_⟩
    · exact (nonzero i (fault_y.symm.trans plain)).elim
    exact unique i j (fault_y.symm.trans fault)

theorem at_least_six {s : Strategy Table} (h : Correct s tableOnly) (y : Report) :
    6 ≤ (s.visits y).length := by
  by_cases all : ∀ i : Line, i ∈ s.visits y
  · exact Nat.le_trans (by decide : 6 ≤ 7) (full all).1
  obtain ⟨i, hi⟩ := Decidable.not_forall.mp all
  have covered : ∀ j, j ∈ i :: s.visits y := by
    intro j
    by_cases hj : j ∈ s.visits y
    · exact List.mem_cons_of_mem i hj
    exact List.mem_cons.mpr (Or.inl (only_one h hj hi))
  have le := (full covered).1
  rw [List.length_cons] at le
  omega

/-- A deterministic path skips the faulty line precisely when the
same path would skip that line in the absence of a fault. -/
theorem skip_iff {s : Strategy β} (hs : Stable s) (y : Report) (i : Line) :
    i ∉ s.visits (flip y i) ↔ i ∉ s.visits y := by
  constructor
  · intro miss
    have eq := hs _ _ (hidden (flip y i) miss)
    rw [twice] at eq
    rwa [← eq]
  · intro miss
    rwa [← hs _ _ (hidden y miss)]

/-- For each table, at most one of the seven fault locations can
allow an incomplete path. Each of the other six forces full coverage. -/
theorem six_force_all {s : Strategy Table} (h : Correct s tableOnly) (hs : Stable s)
    (f : Table) (hf : Valid f) :
    ∃ exception : Line, ∀ j, j ≠ exception → ∀ i, i ∈ s.visits (flip (read f) j) := by
  have at_most : ∃ exception : Line, ∀ j, j ≠ exception → j ∈ s.visits (read f) := by
    by_cases all : ∀ j : Line, j ∈ s.visits (read f)
    · exact ⟨0,fun j _ => all j⟩
    obtain ⟨i,hi⟩ := Decidable.not_forall.mp all
    exact ⟨i, fun j ne => Decidable.byContradiction (fun hj => ne (only_one h hj hi))⟩
  obtain ⟨exception, other⟩ := at_most
  refine ⟨exception, fun j ne i => ?_⟩
  apply Decidable.byContradiction
  intro miss
  have fault : location j = syndrome (flip (read f) j) :=
    ((reconstruction _ f (location j)).mp ⟨hf, rfl⟩).2
  rcases omitted h miss with ⟨plain,_⟩ | ⟨bad,_⟩
  · exact nonzero j (fault.trans plain)
  have eq := unique j i (fault.trans bad)
  subst i
  exact (skip_iff hs _ _).mp miss (other j ne)

/-! An explicit stopping rule attains six questions for the clean
case and a fault at the last position. The first six observations
determine both trial completions. -/

def front : List Line := [0,1,2,3,4,5]

def fill (y : Report) (last : Bool) : Report :=
  (bit y 0, bit y 1, bit y 2, bit y 3, bit y 4, bit y 5, last)

def stop (y : Report) : Bool := recover (fill y false) == recover (fill y true)

def path (y : Report) : List Line := front ++ if stop y then [] else [6]

def sampled (y : Report) : Report := if stop y then fill y false else y

private theorem locality (y z : Report) (a : Agree (path y) y z) :
    path y = path z ∧ sampled y = sampled z := by
  have first : Agree front y z :=
    fun i hi => a i (List.mem_append.mpr (Or.inl hi))
  have same (b : Bool) : fill y b = fill z b := by
    unfold fill
    rw [first 0 (by decide), first 1 (by decide), first 2 (by decide),
      first 3 (by decide), first 4 (by decide), first 5 (by decide)]
  have eq : stop y = stop z := by
    unfold stop
    rw [same, same]
  constructor
  · simp only [path, eq]
  · by_cases early : stop y = true
    · simpa only [sampled, ← eq, early, ite_true] using same false
    have last := a 6 (by simp [path, early])
    have yz : y = z := calc
      y = fill y (bit y 6) := rfl
      _ = fill z (bit z 6) := by rw [same, last]
      _ = z := rfl
    rw [yz]

def earlyExit : Strategy Table where
  visits := path
  output := fun y => truth (sampled y)
  consistent y z a := congrArg truth (locality y z a).2

theorem early_stable : Stable earlyExit := fun y z a => (locality y z a).1

theorem early_correct : Correct earlyExit tableOnly := by
  intro f hf j
  let y := perturb (read f) j
  have eq : recover (sampled y) = recover y := by
    unfold sampled
    split
    · next h =>
      have pair : recover (fill y false) = recover (fill y true) := eq_of_beq h
      have endbit : fill y (bit y 6) = y := rfl
      cases b : bit y 6 <;> rw [b] at endbit
      · rw [endbit]
      · rw [pair, endbit]
    · rfl
  change encode (recover (sampled y)) = f
  rw [eq]
  exact ((reconstruction y f j).mp ⟨hf, rfl⟩).1.symm

private theorem stop_iff : ∀ a b c d e f g : Bool,
    let y := (a,b,c,d,e,f,g)
    stop y = true ↔ syndrome y = clean ∨ syndrome y = location 6 := by decide

theorem early_length (f : Table) (hf : Valid f) (j : Fault) :
    (earlyExit.visits (perturb (read f) j)).length =
      if j = clean ∨ j = location 6 then 6 else 7 := by
  let y := perturb (read f) j
  have loc : j = syndrome y := ((reconstruction _ f j).mp ⟨hf, rfl⟩).2
  have condition : stop y = true ↔ j = clean ∨ j = location 6 := by
    rw [loc]
    exact stop_iff y.1 y.2.1 y.2.2.1 y.2.2.2.1 y.2.2.2.2.1 y.2.2.2.2.2.1 y.2.2.2.2.2.2
  change (path y).length = _
  unfold path
  simp only [condition]
  split <;> rfl

private def sumSeven (u : Line → Nat) : Nat :=
  u 0 + u 1 + u 2 + u 3 + u 4 + u 5 + u 6

/-- Total number of questions over the eight possible fault states
for one fixed table. No probability distribution is assumed. -/
def cost (s : Strategy β) (f : Table) : Nat :=
  (s.visits (read f)).length + sumSeven (fun i => (s.visits (flip (read f) i)).length)

private theorem sum_mono {u v : Line → Nat} (le : ∀ i, u i ≤ v i) :
    sumSeven u ≤ sumSeven v := by
  unfold sumSeven
  repeat first | apply Nat.add_le_add | exact le _

theorem cost_lower {s : Strategy Table} (h : Correct s tableOnly) (hs : Stable s)
    (f : Table) (hf : Valid f) : 54 ≤ cost s f := by
  obtain ⟨i, forced⟩ := six_force_all h hs f hf
  have bound : ∀ k : Line, 6 + sumSeven (fun j => if j = k then 6 else 7) = 54 := by decide
  rw [← bound i]
  apply Nat.add_le_add (at_least_six h (read f))
  apply sum_mono
  intro j
  split
  · exact at_least_six h _
  · next ne => exact (full (forced j ne)).1

theorem cost_achieved (f : Table) (hf : Valid f) : cost earlyExit f = 54 := by
  have base : (earlyExit.visits (read f)).length = 6 := early_length f hf clean
  have each (i : Line) : (earlyExit.visits (flip (read f) i)).length =
      if location i = clean ∨ location i = location 6 then 6 else 7 :=
    early_length f hf (location i)
  unfold cost
  simp only [base, each]
  rfl

end UHM.PersistentLine

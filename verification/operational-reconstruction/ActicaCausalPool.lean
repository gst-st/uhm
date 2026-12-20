import ActicaCausalSelection
set_option autoImplicit false

/-! Close partner supply under the same offspring dynamics. Every founder
has both orientations, each with its own inherited multiplicity. All
ordered contacts use fresh copies, including within a lineage. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood
open Stream

abbrev Counts := Rule → Bool → Nat

def partners (xs : List Rule) (c : Counts) : Room :=
  xs.map fun q => (q, c q false + c q true)

/-- Return the population as data, so a partial application shares the
partner list across both orientations and all queries of that round. -/
structure Cohort where
  read : Counts

def evolve (xs : List Rule) (s : Nat) : Nat → Cohort
  | 0 => ⟨fun _ _ => 1⟩
  | t+1 =>
    let c := (evolve xs s t).read
    let room := partners xs c
    ⟨fun r b => c r b * total room (fun q => births r q s b t)⟩

def generation (xs : List Rule) (s t : Nat) : Counts := (evolve xs s t).read

def closed (xs : List Rule) (s : Nat) : World :=
  fun t => partners xs (generation xs s t)

def census (xs : List Rule) (s : Nat) (r : Rule) (t : Nat) :=
  generation xs s t r false + generation xs s t r true

variable {xs : List Rule} {s t : Nat} {r q : Rule}

theorem ancestry (xs : List Rule) (s : Nat) (r : Rule) (b : Bool) (t : Nat) :
    generation xs s t r b = copies (closed xs s) s r b t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [copies,count,Nat.zero_add]
    exact congrArg (fun x => x * rate (closed xs s) s r b t) ih

theorem accounting (xs : List Rule) (s : Nat) (r : Rule) :
    census xs s r = stock (closed xs s) s r := by
  funext t
  rw [census,ancestry,ancestry]
  rfl

private theorem includes (ys : List Rule) (member : r ∈ ys) (c : Counts) (f : Rule → Nat) :
    (c r false + c r true) * f r ≤ total (partners ys c) f := by
  induction ys with
  | nil => cases member
  | cons y ys ih =>
    simp only [total,partners,List.map_cons,List.sum_cons]
    rcases List.mem_cons.mp member with eq|tail
    · subst y;exact Nat.le_add_right _ _
    exact Nat.le_trans (ih tail) (Nat.le_add_left _ _)

private theorem cap (ys : List Rule) (c : Counts) (a : Nat)
    (le : ∀ v, c v false + c v true ≤ 2*a) :
    total (partners ys c) (fun _ => 2) ≤ 4*ys.length*a := by
  induction ys with
  | nil => simp [total,partners]
  | cons y ys ih =>
    change (c y false + c y true) * 2 + total (partners ys c) (fun _ => 2) ≤ _
    rw [List.length_cons,Nat.mul_succ 4 ys.length,Nat.add_mul (4*ys.length) 4 a]
    have := le y
    omega

theorem nonempty (member : r ∈ xs) (s : Nat) (t : Nat) :
    0 < base (closed xs s) s t := by
  have pos (k : Nat) : 0 < generation xs s k r false →
      0 < base (closed xs s) s k := by
    intro live
    apply Nat.lt_of_lt_of_le _ (includes xs member (generation xs s k)
      (fun q => 1 + slot q (s+k) (s+k+1)))
    exact Nat.mul_pos (Nat.lt_of_lt_of_le live (Nat.le_add_right _ _)) (by omega)
  apply pos
  induction t with
  | zero => exact Nat.zero_lt_one
  | succ t ih =>
    exact Nat.mul_pos ih (Nat.lt_of_lt_of_le (pos _ ih)
      (rate_bounds (closed xs s) s r false t).1)

/-- One live distinction at the *next* age already bounds the dilution
of incompatible contacts at the current age. No limiting frequency
or fitness coefficient is supplied to generation. -/
theorem exposure (member : r ∈ xs) (ok : Survives r.act s (t+1)) :
    peak (closed xs s) s t ≤ 4 * xs.length * denial (closed xs s) s t := by
  let w := closed xs s
  have lo : stock w s r t ≤ denial w s t := by
    have a := includes xs member (generation xs s t) (fun q => 1 - slot q (s+t) (s+t+1))
    change census xs s r t * (1 - slot r (s+t) (s+t+1)) ≤ denial w s t at a
    rw [restricts ok,accounting,Nat.sub_zero,Nat.mul_one] at a
    exact a
  have before : Survives r.act s t := by
    rw [apart] at ok ⊢
    exact ok.imp (earlier _ _ _ (Nat.le_succ _)) (earlier _ _ _ (Nat.le_succ _))
  have large := Nat.le_trans (leads w before) lo
  rw [sum_peak]
  apply cap xs (generation xs s t) (denial w s t)
  intro v
  change census xs s v t ≤ _
  rw [accounting]
  exact Nat.le_trans (stock_bounds w s v t).2 (Nat.mul_le_mul_left _ large)

theorem pressure (member : r ∈ xs) (ok : Survives r.act s (t+1)) :
    base (closed xs s) s t ≤ 4 * xs.length * denial (closed xs s) s t :=
  Nat.le_trans (Nat.le_add_right _ _) (exposure member ok)

/-- The graph of strict asymptotic dominance consists exactly of edges
from persistent to merged rules. Equal initial orientation stocks, and
the complete common pool, are parts of the construction. -/
theorem classification (member : r ∈ xs) (other : q ∈ xs) (s : Nat) :
    Prevails (census xs s r) (census xs s q) ↔ Persists r s ∧ Lost q s := by
  rw [accounting,accounting,selection (nonempty other s)]
  refine ⟨fun e => ⟨e.1,e.2.1⟩,fun e => ⟨e.1,e.2,?_⟩⟩
  exact Stream.frequent _ _ (4*xs.length)
    (fun t => ⟨t,Nat.le_refl _,pressure member (e.1 (t+1))⟩)

end UHM.Source.Feedback.Pool

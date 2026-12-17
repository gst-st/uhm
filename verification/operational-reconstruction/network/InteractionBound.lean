import WordGeometry
set_option autoImplicit false

/-! A limit on the number of strong pair effects, allowing dependence
among the probes. No locations, dimension or independence are assumed.
All sums run over occurrences, so duplicating a record also increases
the measured dependence. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int}

def mag (x : Int) := if x < 0 then -x else x

def mass (q : List A → Int) (x : List A) : List (List A) → Int
  | [] => 0
  | y::ys => mag (effect q x y) + mass q x ys

/-- Sum of absolute entries of the probe matrix, using symmetry
and nonnegative diagonals to count each unordered pair twice. -/
def load (q : List A → Int) : List (List A) → Int
  | [] => 0
  | y::ys => sq q y + 2 * mass q y ys + load q ys

/-- Orient every probe towards the tested word by undoing negative
contributions. The resulting aggregate is itself a legal experiment. -/
theorem Experiment.orient (h : Experiment q) (x : List A) (ys : List (List A)) :
    ∃ z, effect q z x = mass q x ys ∧ sq q z ≤ load q ys ∧
      ∀ w, mag (effect q z w) ≤ mass q w ys := by
  induction ys with
  | nil =>
    refine ⟨[],?_,?_,fun w => ?_⟩ <;>
      simp only [effect,h.zero,mass,sq,load,mag,List.nil_append,Int.sub_zero,Int.sub_self] <;> omega
  | cons y ys ih =>
    obtain ⟨z,eq,sz,all⟩ := ih
    let sign : Int := if effect q y x < 0 then -1 else 1
    obtain ⟨u,row⟩ := h.signed y sign
    have len : sq q u = sq q y := by
      rw [h.normMul row]
      unfold sign
      split <;> simp
    have preserve (w : List A) : mag (effect q u w) = mag (effect q y w) := by
      rw [row]
      unfold sign mag
      split <;> simp only [Int.one_mul,Int.neg_mul] <;> omega
    refine ⟨u ++ z,?_,?_,fun w => ?_⟩
    · rw [h.left,eq,row,mass,h.symm x y]
      unfold sign mag
      split <;> simp
    · have e := all y
      rw [h.symm z y,← preserve] at e
      rw [h.plus,len,load]
      unfold mag at e
      omega
    rw [h.left,mass,h.symm w y,← preserve]
    have e := all w
    unfold mag at e ⊢
    omega

theorem Experiment.concentration (h : Experiment q) (x : List A) (ys : List (List A)) :
    mass q x ys * mass q x ys ≤ sq q x * load q ys := by
  obtain ⟨z,eq,sz,_⟩ := h.orient x ys
  have b := h.cauchy x z
  rw [h.symm x z,eq] at b
  exact Int.le_trans b (Int.mul_le_mul_of_nonneg_left sz (h.positive x))

/-- A uniform bound on mean absolute row sum implies a uniform
bound on the number of strong responses. The budget is observed
on the test subfamily, not set by a cutoff on available actions. -/
theorem Experiment.footprint (h : Experiment q) (x : List A) (ys : List (List A))
    (t cap : Int) (pos : 0 < t) (nonneg : 0 ≤ cap)
    (hit : ∀ y ∈ ys, t ≤ mag (effect q x y))
    (spread : load q ys ≤ (ys.length : Int) * cap) :
    (ys.length : Int) * (t*t) ≤ sq q x * cap := by
  have lower (ws : List (List A)) (strong : ∀ y ∈ ws, t ≤ mag (effect q x y)) :
      (ws.length : Int) * t ≤ mass q x ws := by
    induction ws with
    | nil => rw [List.length_nil,Int.natCast_zero,Int.zero_mul,mass]; exact Int.le_refl _
    | cons a l ih =>
      have rest := ih (fun i e => strong i (.tail _ e))
      have first := strong a (.head _)
      rw [mass,List.length_cons,Int.natCast_succ,Int.add_mul,Int.one_mul]
      omega
  have m := lower ys hit
  have p := h.concentration x ys
  have v : 0 ≤ sq q x := h.positive x
  have n : 0 ≤ (ys.length : Int) * t := Int.mul_nonneg (by omega) (by omega)
  have a := Int.mul_le_mul_of_nonneg_left m n
  have b := Int.mul_le_mul_of_nonneg_right m (Int.le_trans n m)
  have c := Int.mul_le_mul_of_nonneg_left spread v
  by_cases empty : (ys.length : Int) = 0
  · rw [empty,Int.zero_mul]
    exact Int.mul_nonneg v nonneg
  apply Int.le_of_mul_le_mul_left _ (show (0:Int) < ys.length by omega)
  have e := Int.le_trans a (Int.le_trans b (Int.le_trans p c))
  rw [show (ys.length : Int) * ((ys.length : Int) * (t*t)) =
    (ys.length : Int) * t * ((ys.length : Int) * t) by ac_rfl,
    show (ys.length : Int) * (sq q x * cap) = sq q x * ((ys.length : Int) * cap) by ac_rfl]
  exact e

theorem Experiment.duplicates (h : Experiment q) (x : List A) (n : Nat) :
    mass q x (List.replicate n x) = (n : Int) * sq q x ∧
    load q (List.replicate n x) = (n : Int) * ((n : Int) * sq q x) := by
  have pos : 0 ≤ effect q x x := h.positive x
  have self : mag (effect q x x) = sq q x := by
    unfold sq mag
    omega
  induction n with
  | zero => simp [mass,load]
  | succ n ih =>
    rw [List.replicate_succ,mass,load,self,ih.1,ih.2,Int.natCast_succ,
        Int.add_mul,Int.one_mul,Int.add_mul,Int.one_mul,Int.mul_add]
    constructor <;> omega

variable {I B : Type} {r : List B → Int} {p t : Int}
  {f : I → List A} {g : I → List B}

private theorem magScale (v : Int) {k : Int} (pos : 0 < k) :
    k * mag v = mag (k*v) := by
  by_cases neg : v < 0
  · have below := Int.mul_neg_of_pos_of_neg pos neg
    rw [mag,ite_eq_left neg,mag,ite_eq_left below,Int.mul_neg]
  have above := Int.mul_nonneg (Int.le_of_lt pos) (Int.le_of_not_gt neg)
  rw [mag,ite_eq_right neg,mag,ite_eq_right (Int.not_lt.mpr above)]

/-- Calibrated observers agree on both measured quantities in the bound
even for probes realized by different composite programs. -/
theorem Small.interactions (c : Small q r p t f g) (h : Experiment q) (k : Experiment r)
    (pp : 0 < p) (pt : 0 < t) (x : List I) (ys : List (List I)) :
    p * mass q (x.flatMap f) (ys.map (List.flatMap f)) =
      t * mass r (x.flatMap g) (ys.map (List.flatMap g)) ∧
    p * load q (ys.map (List.flatMap f)) = t * load r (ys.map (List.flatMap g)) := by
  induction ys generalizing x with
  | nil => simp [load,mass]
  | cons y ys ih =>
    simp only [List.map_cons,mass,load]
    constructor
    · rw [Int.mul_add,Int.mul_add t,magScale _ pp,magScale _ pt,c.allPairs h k,(ih x).1]
    rw [Int.mul_add,Int.mul_add t,(ih y).2,Int.mul_add p,Int.mul_add t,
      Int.mul_left_comm p 2,Int.mul_left_comm t 2,(ih y).1,sq,sq,c.allPairs h k]

#print axioms Experiment.duplicates
#print axioms Small.interactions
#print axioms Experiment.concentration
#print axioms Experiment.footprint
end OperationalNetwork.WordResponse

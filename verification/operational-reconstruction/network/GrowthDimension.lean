import ResponseFrame
set_option autoImplicit false

/-! Count observable classes, not spellings. The lower witness is a
mixed-radix enumeration of executable histories. The upper witness
encodes their measured projections, without picking quotient sections. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {bs : List (List A)}

/-- At least k mutually distinguishable preparations in region P. -/
def Pack (q : List A → Int) (P : List A → Prop) (k : Nat) :=
  ∃ f : Nat → List A, (∀ i, i < k → P (f i)) ∧
    ∀ i j, i < k → j < k → (∀ z, q (f i ++ z) = q (f j ++ z)) → i = j

/-- Uniform two-sided polynomial growth, phrased for integer radii
and allowing a fixed change of scale in either direction. -/
structure Growth (q : List A → Int) (region : Nat → List A → Prop) (d : Nat) : Prop where
  lower : ∃ c : Nat, ∀ n : Nat, Pack q (region (c*n)) ((n+1)^d)
  upper : ∃ k : Nat, ∀ n m : Nat, Pack q (region n) m → m ≤ (k*n+1)^d

def steps (n : Nat) (w : List A) := w.length ≤ n
def ball (q : List A → Int) (n : Nat) (w : List A) := (sq q w).natAbs ≤ n*n

theorem countCodes {m k : Nat} (f : Nat → Nat)
    (bound : ∀ i, i < m → f i < k)
    (inj : ∀ i j, i < m → j < m → f i = f j → i = j) : m ≤ k := by
  induction m generalizing f k with
  | zero => omega
  | succ m ih =>
    have b := bound m (by omega)
    let g (i : Nat) := if f i < f m then f i else f i - 1
    have neq (i : Nat) (p : i < m) : f i ≠ f m :=
      fun e => (Nat.ne_of_lt p) (inj _ _ (by omega) (by omega) e)
    suffices m ≤ k-1 by omega
    apply ih g
    · intro i p
      have := bound i (by omega)
      have := neq i p
      unfold g
      split <;> omega
    intro i j p r e
    have := neq i p
    have := neq j r
    unfold g at e
    apply inj i j (by omega) (by omega)
    split at e <;> split at e <;> omega

private def code (q : List A → Int) (r : Nat) (x : List A) : List (List A) → Nat
  | [] => 0
  | b::ts => (2*r+1) * code q r x ts + (effect q x b + r).toNat

private def FitsBox (q : List A → Int) (r : Nat) (x : List A) (bs : List (List A)) :=
  ∀ b ∈ bs, (effect q x b).natAbs ≤ r

private theorem smallCode {r : Nat} {x : List A} (small : FitsBox q r x bs) :
    code q r x bs < (2*r+1)^bs.length := by
  induction bs with
  | nil => exact Nat.zero_lt_one
  | cons b ts ih =>
    have head := small b (.head _)
    have tail := ih (fun a e => small a (.tail _ e))
    have m := Nat.mul_le_mul_left (2*r+1) tail
    rw [Nat.mul_succ] at m
    rw [code,List.length_cons,Nat.pow_succ,Nat.mul_comm ((2*r+1)^ts.length)]
    omega

private theorem codeTest {r : Nat} {x y : List A} (a : FitsBox q r x bs) (b : FitsBox q r y bs)
    (eq : code q r x bs = code q r y bs) : Agree q bs x y := by
  induction bs with
  | nil => intro _ e; cases e
  | cons v ts ih =>
    have av := a v (.head _)
    have bv := b v (.head _)
    have l : (effect q x v + r).toNat < 2*r+1 := by omega
    have k : (effect q y v + r).toNat < 2*r+1 := by omega
    have rest := congrArg (fun n => n / (2*r+1)) eq
    simp only [code,Nat.mul_add_div (Nat.succ_pos _),Nat.div_eq_of_lt l,Nat.div_eq_of_lt k,
      Nat.add_zero] at rest
    intro w e
    rcases List.mem_cons.mp e with rfl|mem
    · rw [code,code,rest] at eq
      omega
    exact ih (fun i j => a i (.tail _ j)) (fun i j => b i (.tail _ j)) rest w mem

theorem Frame.bound (fr : Frame q bs) {P : List A → Prop} {r m : Nat}
    (small : ∀ x, P x → ∀ b ∈ bs, (effect q x b).natAbs ≤ r)
    (pack : Pack q P m) : m ≤ (2*r+1)^bs.length := by
  obtain ⟨f,loc,uniq⟩ := pack
  exact countCodes (fun i => code q r (f i) bs)
    (fun i pi => smallCode (small _ (loc i pi)))
    (fun i j pi pj e => uniq i j pi pj (fr.separates _ _
      (codeTest (small _ (loc i pi)) (small _ (loc j pj)) e)))

def copiesOf (x : List A) : Nat → List A
  | 0 => []
  | n+1 => x ++ copiesOf x n

def grid (n : Nat) : List (List A) → Nat → List A
  | [],_ => []
  | b::ts,i => copiesOf b (i%(n+1)) ++ grid n ts (i/(n+1))

theorem copiesLength (x : List A) (n : Nat) :
    (copiesOf x n).length = x.length * n := by
  induction n with
  | zero => simp [copiesOf]
  | succ n ih => rw [copiesOf,List.length_append,ih,Nat.mul_succ,Nat.add_comm]

theorem gridCost (n : Nat) (bs : List (List A)) (i : Nat) :
    (grid n bs i).length ≤ bs.flatten.length * n := by
  induction bs generalizing i with
  | nil => simp [grid]
  | cons b ts ih =>
    rw [grid,List.length_append,copiesLength,List.flatten_cons,List.length_append,Nat.add_mul]
    exact Nat.add_le_add (Nat.mul_le_mul_left _ (Nat.le_of_lt_succ
      (Nat.mod_lt _ (Nat.succ_pos n)))) (ih _)

theorem copiesPair (h : Experiment q) (x y : List A) (n : Nat) :
    effect q (copiesOf x n) y = (n : Int) * effect q x y := by
  induction n with
  | zero => rw [copiesOf,h.emptyLeft,Int.natCast_zero,Int.zero_mul]
  | succ n ih => rw [copiesOf,h.left,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]

private theorem perpendicular (h : Experiment q) {b : List A}
    (free : ∀ t ∈ bs, effect q b t = 0) (n i : Nat) :
    effect q (grid n bs i) b = 0 := by
  induction bs generalizing i with
  | nil => exact h.emptyLeft b
  | cons t ts ih =>
    rw [grid,h.left,copiesPair h,h.symm t b,free _ (.head _),Int.mul_zero,Int.zero_add]
    exact ih (fun j m => free j (.tail _ m)) _

theorem Axes.gridDistinct (axes : Axes q bs) (h : Experiment q) (n i j : Nat)
    (pi : i < (n+1)^bs.length) (pj : j < (n+1)^bs.length)
    (eq : Agree q bs (grid n bs i) (grid n bs j)) : i = j := by
  induction bs generalizing i j with
  | nil => simp only [List.length_nil,Nat.pow_zero] at pi pj; omega
  | cons b ts ih =>
    obtain ⟨pos,free,tail⟩ := axes
    rw [List.length_cons,Nat.pow_succ] at pi pj
    have head := eq b (.head _)
    rw [grid,grid,h.left,h.left,copiesPair h,copiesPair h,
        perpendicular h free,perpendicular h free,Int.add_zero,Int.add_zero] at head
    have r : i%(n+1) = j%(n+1) := Int.ofNat_inj.mp
      (Int.le_antisymm (Int.le_of_mul_le_mul_right (Int.le_of_eq head) pos)
        (Int.le_of_mul_le_mul_right (Int.le_of_eq head.symm) pos))
    have e := ih tail (i/(n+1)) (j/(n+1))
      ((Nat.div_lt_iff_lt_mul (Nat.succ_pos n)).mpr pi)
      ((Nat.div_lt_iff_lt_mul (Nat.succ_pos n)).mpr pj)
    have d : i/(n+1) = j/(n+1) := by
      apply e
      intro t m
      have a := eq t (.tail _ m)
      rw [grid,grid,h.left,h.left,r] at a
      exact Int.add_left_cancel a
    exact (Nat.mod_add_div i (n+1)).symm.trans (by rw [d,r,Nat.mod_add_div])

theorem Axes.pack (axes : Axes q bs) (h : Experiment q) (n : Nat) :
    Pack q (steps (bs.flatten.length * n)) ((n+1)^bs.length) :=
  ⟨grid n bs,fun i _ => gridCost n bs i,fun i j pi pj eq =>
    axes.gridDistinct h n i j pi pj (fun t _ => (h.sameRows _ _).mpr eq t)⟩

/-- For an integer instrument, each projection has bounded resolution.
The estimate follows from positivity, even when the two histories have
very different lengths. -/
theorem Experiment.crossBound (h : Experiment q) {r t : Nat} {x y : List A}
    (a : ball q r x) (b : ball q t y) : (effect q x y).natAbs ≤ r*t := by
  have cs := h.cauchy x y
  have z : (0:Int) ≤ effect q x y * effect q x y := by
    by_cases e : 0 ≤ effect q x y
    · exact Int.mul_nonneg e e
    have p : 0 ≤ -effect q x y := by omega
    have u := Int.mul_nonneg p p
    rw [Int.neg_mul_neg] at u
    exact u
  have le : (effect q x y * effect q x y).natAbs ≤ (sq q x * sq q y).natAbs := by omega
  rw [Int.natAbs_mul,Int.natAbs_mul] at le
  apply Nat.mul_self_le_mul_self_iff.mp
  exact Nat.le_trans le (Nat.le_trans (Nat.mul_le_mul a b)
    (Nat.le_of_eq (by ac_rfl)))

theorem menuRadius (q : List A → Int) (bs : List (List A)) :
    ∃ k, ∀ b ∈ bs, ball q k b := by
  induction bs with
  | nil => exact ⟨0,fun _ e => by cases e⟩
  | cons b bs ih =>
    obtain ⟨k,h⟩ := ih
    let r := k + (sq q b).natAbs + 1
    refine ⟨r,?_⟩
    intro x e
    rcases List.mem_cons.mp e with rfl|tail
    · have le : r ≤ r*r := Nat.le_mul_of_pos_left r (by omega)
      unfold ball
      omega
    exact Nat.le_trans (h x tail) (Nat.mul_self_le_mul_self (by omega : k ≤ r))

theorem Experiment.ballAdd (h : Experiment q) {r t : Nat} {x y : List A}
    (a : ball q r x) (b : ball q t y) : ball q (r+t) (x ++ y) := by
  have c := h.crossBound a b
  unfold ball at *
  rw [h.plus,Nat.add_mul,Nat.mul_add,Nat.mul_add,Nat.mul_comm t r]
  omega

theorem Experiment.speed (h : Experiment q) (alphabet : List A)
    (full : ∀ a, a ∈ alphabet) :
    ∃ k : Nat, ∀ n w, steps n w → ball q (k*n) w := by
  obtain ⟨k,hk⟩ := menuRadius q (alphabet.map (fun a => [a]))
  refine ⟨k,?_⟩
  have maxCost (x : List A) : ball q (k*x.length) x := by
    induction x with
    | nil => simp only [ball,sq,h.emptyLeft,List.length_nil,Nat.mul_zero]; decide
    | cons a x ih =>
      rw [List.length_cons,Nat.mul_succ,Nat.add_comm]
      have u : ball q k [a] := hk _ (List.mem_map.mpr ⟨a,full a,rfl⟩)
      exact h.ballAdd u ih
  exact fun n w m => Nat.le_trans (maxCost w)
    (Nat.mul_self_le_mul_self (Nat.mul_le_mul_left _ m))

theorem Frame.growth (fr : Frame q bs) (h : Experiment q)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    Growth q steps bs.length ∧ Growth q (ball q) bs.length := by
  obtain ⟨k,cost⟩ := h.speed alphabet full
  obtain ⟨r,box⟩ := menuRadius q bs
  have upper (n m : Nat) (pack : Pack q (ball q n) m) :
      m ≤ (2*r*n+1)^bs.length := by
    rw [Nat.mul_assoc,Nat.mul_comm r n]
    exact fr.bound (fun _ loc b mem => h.crossBound loc (box b mem)) pack
  have move (n m : Nat) (pack : Pack q (steps n) m) : Pack q (ball q (k*n)) m := by
    obtain ⟨f,loc,inj⟩ := pack
    exact ⟨f,fun i e => cost n _ (loc i e),inj⟩
  constructor
  · refine ⟨⟨_,fr.axes.pack h⟩,⟨2*r*k,?_⟩⟩
    intro n m pack
    rw [Nat.mul_assoc (2*r)]
    exact upper _ _ (move _ _ pack)
  refine ⟨⟨k*bs.flatten.length,?_⟩,⟨2*r,upper⟩⟩
  intro n
  rw [Nat.mul_assoc]
  exact move _ _ (fr.axes.pack h n)

variable {B : Type} {s : List B → Int}
  {P : Nat → List A → Prop} {T : Nat → List B → Prop} {d e : Nat}

/-- One-way transfer may use a different encoding at each radius.
An additive slack in the radius is allowed. -/
def Embeds (q : List A → Int) (P : Nat → List A → Prop)
    (s : List B → Int) (T : Nat → List B → Prop) :=
  ∃ a b : Nat, ∀ r, ∃ f : List A → List B,
    (∀ x, P r x → T (a*r+b) (f x)) ∧
    ∀ x y, P r x → P r y → (∀ z, s (f x ++ z) = s (f y ++ z)) →
      ∀ z, q (x ++ z) = q (y ++ z)

theorem Growth.monotone (g : Growth q P d) (l : Growth s T e) (f : Embeds q P s T) : d ≤ e := by
  obtain ⟨c,lo⟩ := g.lower
  obtain ⟨k,hi⟩ := l.upper
  obtain ⟨a,b,map⟩ := f
  have all (n : Nat) : (n+1)^d ≤ (k*(a*(c*n)+b)+1)^e := by
    obtain ⟨w,loc,distinct⟩ := lo n
    obtain ⟨u,cost,reflect⟩ := map (c*n)
    exact hi _ _ ⟨fun i => u (w i),fun i p => cost _ (loc i p),
      fun i j p t same => distinct i j p t (reflect _ _ (loc i p) (loc j t) same)⟩
  let C := k*a*c + k*b + 1
  let n := C^e
  have scale : k*(a*(c*n)+b)+1 ≤ C*(n+1) := by
    unfold C
    rw [Nat.mul_add k,Nat.mul_succ,Nat.add_mul,Nat.add_mul,
      ← Nat.mul_assoc k a,← Nat.mul_assoc]
    omega
  by_cases le : d ≤ e
  · exact le
  have contra := Nat.le_trans (Nat.pow_le_pow_right (Nat.succ_pos n) (by omega : e+1 ≤ d))
    (Nat.le_trans (all n) (Nat.pow_le_pow_left scale e))
  rw [Nat.pow_succ,Nat.mul_pow,Nat.mul_comm (C^e)] at contra
  have := Nat.le_of_mul_le_mul_left contra (Nat.pow_pos (Nat.succ_pos _))
  omega

theorem Growth.unique (g : Growth q P d) (l : Growth q P e) : d = e := by
  have same : Embeds q P q P :=
    ⟨1,0,fun r => ⟨id,by simp,fun _ _ _ _ a => a⟩⟩
  exact Nat.le_antisymm (g.monotone l same) (l.monotone g same)

/-- A finite set of primitive commands forces one common growth exponent
for operational time and measured radius. Neither rank nor polynomial
growth is included in Experiment. -/
theorem Experiment.dimension (h : Experiment q) (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    ∃ bs, Frame q bs ∧ bs.length ≤ alphabet.length ∧ Growth q steps bs.length ∧
      Growth q (ball q) bs.length ∧
      ∀ d, Growth q steps d ∨ Growth q (ball q) d → d = bs.length := by
  obtain ⟨xs,fr,bound⟩ := h.frame alphabet full
  obtain ⟨time,space⟩ := fr.growth h alphabet full
  refine ⟨xs,fr,bound,time,space,?_⟩
  rintro d (a|b)
  · exact a.unique time
  exact b.unique space

#print axioms Growth.monotone
#print axioms Experiment.dimension

#print axioms Frame.bound
#print axioms Axes.pack
end OperationalNetwork.WordResponse

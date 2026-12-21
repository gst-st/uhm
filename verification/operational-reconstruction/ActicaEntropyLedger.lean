import Std
set_option autoImplicit false

/-! Exact Shannon accounting for finite count tables. For total N > 0,
N^N / weight counts represents exp(N H). The corresponding information
ratio is N^N times the joint weight divided by both marginal weights.
All comparisons use integer cross multiplication. A zero count contributes
0^0 = 1. For the all-zero table the integer identities still hold without
assigning probabilities to it. -/
namespace UHM.EntropyLedger

def weight (ns : List Nat) := (ns.map fun n => n^n).prod

theorem weight_pos (ns : List Nat) : 0 < weight ns := by
  induction ns with
  | nil => exact Nat.zero_lt_one
  | cons n ns ih =>
    apply Nat.mul_pos _ ih
    cases n
    · exact Nat.zero_lt_one
    · exact Nat.pow_pos (Nat.succ_pos _)

private theorem below {b : Nat} (xs : List Nat) (h : xs.sum < xs.length * b) :
    ∃ y ∈ xs, y < b := by
  induction xs with
  | nil => simp at h
  | cons x xs ih =>
    by_cases low : x < b
    · exact ⟨x,List.mem_cons_self,low⟩
    rw [List.sum_cons,List.length_cons,Nat.succ_mul] at h
    obtain ⟨y,m,e⟩ := ih (by omega)
    exact ⟨y,List.mem_cons_of_mem x m,e⟩

private theorem constant {b : Nat} {xs : List Nat} (h : ∀ x ∈ xs, x = b) :
    xs = List.replicate xs.length b := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.length_cons,List.replicate_succ]
    exact congr (congrArg List.cons (h x List.mem_cons_self))
      (ih (fun y m => h y (List.mem_cons_of_mem x m)))

private theorem constantProd {b : Nat} {xs : List Nat} (h : ∀ x ∈ xs, x = b) :
    xs.prod = b^xs.length :=
  (congrArg List.prod (constant h)).trans List.prod_replicate_nat

private theorem bounded {b : Nat} (pos : 0 < b) (xs : List Nat)
    (cap : ∀ x ∈ xs, x ≤ b) (big : b^xs.length ≤ xs.prod) :
    ∀ x ∈ xs, x = b := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.length_cons,Nat.pow_succ,Nat.mul_comm,List.prod_cons] at big
    have le := cap x List.mem_cons_self
    have ge := Nat.le_of_mul_le_mul_left
      (Nat.le_trans big (Nat.mul_le_mul_right _ le)) pos
    have eq := ih (fun y m => cap y (List.mem_cons_of_mem x m)) ge
    rw [constantProd eq] at big
    have e := Nat.le_antisymm le (Nat.le_of_mul_le_mul_right big (Nat.pow_pos pos))
    simpa only [List.mem_cons,forall_eq_or_imp] using And.intro e eq

theorem front {X : Type} {n : X} {l : List X} (mem : n ∈ l) : ∃ t, l.Perm (n::t) := by
  induction l with
  | nil => simp at mem
  | cons x xs ih =>
    rcases List.mem_cons.mp mem with rfl | h
    · exact ⟨xs,List.Perm.refl _⟩
    obtain ⟨t,p⟩ := ih h
    exact ⟨x::t,(List.Perm.cons x p).trans (List.Perm.swap _ _ _)⟩

/-- Integer arithmetic–geometric mean with equality. Replace one entry
above b and one below b by b and the residual. This strictly increases
the pair product and leaves a shorter list after cancellation. -/
private theorem amgm {b : Nat} (pos : 0 < b) (k : Nat) (xs : List Nat) (len : xs.length ≤ k)
    (cap : xs.sum ≤ xs.length*b) (big : b^xs.length ≤ xs.prod) :
    ∀ x ∈ xs, x = b := by
  induction k generalizing xs with
  | zero => simp at len; simp [len]
  | succ k ih =>
      rcases Decidable.em (∃ x ∈ xs, b < x) with over|over
      · obtain ⟨x,m,hx⟩ := over
        obtain ⟨t,p⟩ := front m
        have c := cap
        rw [p.sum_nat,p.length_eq,List.sum_cons,List.length_cons,Nat.succ_mul] at c
        obtain ⟨y,n,hy⟩ := below (b := b) t (by omega)
        obtain ⟨zs,r⟩ := front n
        have q := p.trans (List.Perm.cons x r)
        have s := q.sum_nat
        have l := q.length_eq
        simp only [List.sum_cons,List.length_cons] at s l
        rw [q.prod_nat,l,List.prod_cons,List.prod_cons,Nat.pow_succ,Nat.mul_comm] at big
        let u := x-b+y
        have gain : x*y < b*u := by
          unfold u
          rw [Nat.mul_add,← Nat.sub_add_cancel (Nat.le_of_lt hx),Nat.add_mul,
            Nat.add_sub_cancel]
          rw [Nat.mul_comm b (x-b)]
          exact Nat.add_lt_add_right (Nat.mul_lt_mul_of_pos_left hy (show 0 < x-b by omega)) _
        have zp : 0 < zs.prod :=
          Nat.pos_of_mul_pos_left (Nat.pos_of_mul_pos_left
            (Nat.lt_of_lt_of_le (Nat.mul_pos pos (Nat.pow_pos pos)) big))
        rw [← Nat.mul_assoc x] at big
        have better := Nat.lt_of_le_of_lt big (Nat.mul_lt_mul_of_pos_right gain zp)
        rw [Nat.mul_assoc b u] at better
        have strict : b^(zs.length+1) < u * zs.prod := Nat.lt_of_not_ge fun le =>
          Nat.not_le_of_gt better (Nat.mul_le_mul_left b le)
        have small : (u::zs).sum ≤ (u::zs).length*b := by
          rw [l,Nat.succ_mul,Nat.succ_mul] at cap
          rw [List.sum_cons,List.length_cons,Nat.succ_mul]
          unfold u
          omega
        have all := ih (u::zs) (by rw [List.length_cons]; omega) small (Nat.le_of_lt strict)
        exact False.elim ((Nat.ne_of_gt strict) (constantProd all))
      apply bounded pos xs _ big
      exact fun x m => Nat.le_of_not_gt (fun h => over ⟨x,m,h⟩)

variable {X Y : Type}

/-- One common denominator for every nonempty cell. -/
private theorem covers {n : Nat} {ns : List Nat} (m : n ∈ ns) (p : 0 < n) :
    n ∣ weight ns := by
  induction ns with
  | nil => simp at m
  | cons x xs ih =>
    change n ∣ x^x * weight xs
    rcases List.mem_cons.mp m with e | h
    · subst x
      cases n with
      | zero => omega
      | succ n =>
        rw [Nat.pow_succ,Nat.mul_assoc]
        exact Nat.dvd_trans (Nat.dvd_mul_right _ _) (Nat.dvd_mul_left _ _)
    exact Nat.dvd_trans (ih h) (Nat.dvd_mul_left _ _)

private def ratios (D : Nat) (zs : List X) (p q : X → Nat) :=
  zs.flatMap fun z => List.replicate (p z) (q z * D / p z)

/-- Track length, mass, and product of the replicated ratios. The last
implication handles equality even where the replication count is zero. -/
private theorem stats (D N : Nat) (pos : 0 < D) (zs : List X) (p q : X → Nat)
    (div : ∀ z ∈ zs, 0 < p z → p z ∣ D) :
    let l := ratios D zs p q
    l.length = (zs.map p).sum ∧ l.sum ≤ (zs.map q).sum * D ∧
    l.prod * weight (zs.map p) = (zs.map fun z => q z ^ p z).prod * D^l.length ∧
    (l.sum = (zs.map q).sum * D → (∀ v ∈ l, v = N*D) →
      ∀ z ∈ zs, N * p z = q z) := by
  induction zs with
  | nil => simp [ratios,weight]
  | cons z zs ih =>
    obtain ⟨len,le,pr,full⟩ := ih (fun w m => div w (List.mem_cons_of_mem z m))
    let a := q z * D / p z
    have step : ratios D (z::zs) p q = List.replicate (p z) a ++ ratios D zs p q := rfl
    have eq (h : 0 < p z) : p z * a = q z * D := by
      rw [Nat.mul_comm]
      exact Nat.div_mul_cancel (Nat.dvd_trans (div z List.mem_cons_self h) (Nat.dvd_mul_left _ _))
    have leq : p z * a ≤ q z * D := by
      rcases Nat.eq_zero_or_pos (p z) with h|h
      · simp [h]
      exact Nat.le_of_eq (eq h)
    simp only [step,List.length_append,List.length_replicate,List.map_cons,List.sum_cons,
      List.sum_append,List.sum_replicate_nat,Nat.add_mul,List.prod_append,
      List.prod_replicate_nat,List.prod_cons]
    refine ⟨by rw [len],Nat.add_le_add leq le,?_,?_⟩
    · have pow : a^p z * p z^p z = q z^p z * D^p z := by
        rcases Nat.eq_zero_or_pos (p z) with h|h
        · simp [h]
        rw [Nat.mul_comm,← Nat.mul_pow,eq h,Nat.mul_pow]
      rw [show weight (p z::zs.map p) = p z^p z * weight (zs.map p) by rfl,Nat.pow_add]
      rw [Nat.mul_mul_mul_comm,pr,pow]
      ac_rfl
    intro total all w m
    rcases List.mem_cons.mp m with rfl|m
    · apply Nat.mul_right_cancel pos
      have e : p w * a = q w * D := by omega
      rw [← e,Nat.mul_right_comm,Nat.mul_comm _ (p w)]
      rcases Nat.eq_zero_or_pos (p w) with h|h
      · simp [h]
      rw [all a (List.mem_append_left _ (List.mem_replicate.mpr ⟨Nat.ne_of_gt h,rfl⟩))]
    exact full (by omega) (fun v hv => all v (List.mem_append_right _ hv)) w m

/-- Discrete Gibbs inequality, including the equality condition. The
common denominator D = ∏ p^p is divisible by every positive p. Replicate
qD/p exactly p times. Its mean is bounded by ND, and equality of the
total excludes any omitted q mass on the zero support of p. -/
theorem gibbs {N : Nat} {zs : List X} {p q : X → Nat}
    (mass : (zs.map q).sum = (zs.map p).sum * N)
    (big : N^(zs.map p).sum * weight (zs.map p) ≤ (zs.map fun z => q z ^ p z).prod) :
    ∀ z ∈ zs, N * p z = q z := by
  rcases Nat.eq_zero_or_pos N with zero | pos
  · rw [zero,Nat.mul_zero] at mass
    intro z m
    rw [zero,Nat.zero_mul]
    obtain ⟨t,h⟩ := front (show q z ∈ zs.map q from List.mem_map.mpr ⟨z,m,rfl⟩)
    rw [h.sum_nat,List.sum_cons] at mass
    omega
  let D := weight (zs.map p)
  have dp := weight_pos (zs.map p)
  let l := ratios D zs p q
  obtain ⟨len,le,pr,full⟩ := stats D N dp zs p q
    (fun z m => covers (List.mem_map.mpr ⟨z,m,rfl⟩))
  have cap : (zs.map q).sum * D = l.length * (N*D) := by
    rw [mass,← Nat.mul_assoc,len]
  have ge : (N*D)^l.length ≤ l.prod := by
    apply Nat.le_of_mul_le_mul_right _ dp
    rw [pr,Nat.mul_pow,Nat.mul_right_comm]
    rw [← len] at big
    exact Nat.mul_le_mul_right _ big
  have all := amgm (Nat.mul_pos pos dp) l.length l (Nat.le_refl _)
    (Nat.le_trans le (Nat.le_of_eq cap)) ge
  have total : l.sum = l.length * (N*D) :=
    (congrArg List.sum (constant all)).trans List.sum_replicate_nat
  exact full (total.trans cap.symm) all

/-! The table is indexed by positions in two arbitrary finite lists.
There is no requirement to decide equality on their entry types. -/

def grid (xs : List X) (ys : List Y) := xs.flatMap fun x => ys.map (x,·)
def cells (xs : List X) (ys : List Y) (f : X → Y → Nat) :=
  (grid xs ys).map (fun z => f z.1 z.2)
def row (ys : List Y) (f : X → Y → Nat) (x : X) := (ys.map (f x)).sum
def col (xs : List X) (f : X → Y → Nat) (y : Y) := (xs.map (fun x => f x y)).sum
def rows (xs : List X) (ys : List Y) (f : X → Y → Nat) := xs.map (row ys f)
def cols (xs : List X) (ys : List Y) (f : X → Y → Nat) := ys.map (col xs f)

def marginal (xs : List X) (ys : List Y) (f : X → Y → Nat) :=
  weight (rows xs ys f) * weight (cols xs ys f)
def joint (xs : List X) (ys : List Y) (f : X → Y → Nat) :=
  let ns := cells xs ys f
  ns.sum ^ ns.sum * weight ns

/-- exp(N I) = joint / marginal. With fixed total mass, exp(N Δ(HX+HY))
is the old marginal product divided by the new one. Multiply through by
both denominators to retain the full initial information. -/
theorem balance {xs : List X} {ys : List Y} {f g : X → Y → Nat}
    (p : (cells xs ys f).Perm (cells xs ys g)) :
    (cells xs ys f).sum = (cells xs ys g).sum ∧
    weight (cells xs ys f) = weight (cells xs ys g) ∧
    (joint xs ys g * marginal xs ys f) * marginal xs ys g =
    (joint xs ys f * marginal xs ys g) * marginal xs ys f := by
  have w : weight (cells xs ys f) = weight (cells xs ys g) :=
    (p.map (fun n => n^n)).prod_nat
  refine ⟨p.sum_nat,w,?_⟩
  simp only [joint,p.sum_nat,w]
  ac_rfl

theorem sumRows (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    (cells xs ys f).sum = (rows xs ys f).sum := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [cells,grid,List.flatMap_cons,List.map_append,List.map_map,
      Function.comp_def,List.sum_append,rows,List.map_cons,List.sum_cons] at ih ⊢
    rw [ih]
    rfl

private theorem rowProd (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    (cells xs ys (fun x y => row ys f x ^ f x y)).prod = weight (rows xs ys f) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [cells,grid,List.flatMap_cons,List.map_append,List.map_map,
      Function.comp_def,List.prod_append,rows,weight,List.map_cons,List.prod_cons] at ih ⊢
    rw [ih]
    congr 1
    have pp (b : Nat) (l : List Y) :
        (l.map fun y => b ^ f x y).prod = b ^ (l.map (f x)).sum := by
      induction l <;> simp_all only [List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,
        List.prod_nil,List.prod_cons,Nat.pow_zero,Nat.pow_add]
    exact pp _ _

private theorem transpose (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    (cells xs ys f).Perm (cells ys xs (fun y x => f x y)) := by
  induction xs with
  | nil =>
    induction ys <;> simp_all [cells,grid]
  | cons x xs ih =>
    have join : (cells ys (x::xs) (fun y x => f x y)).Perm
        ((ys.map (f x)) ++ cells ys xs (fun y x => f x y)) := by
      clear ih
      induction ys with
      | nil => exact .nil
      | cons y ys ih =>
        simp only [cells,grid,List.flatMap_cons,List.map_append,List.map_map,
          Function.comp_def,List.map_cons,List.cons_append] at ih ⊢
        apply List.Perm.cons
        exact ((List.Perm.refl _).append ih).trans
          (by rw [← List.append_assoc,← List.append_assoc (ys.map (f x))]
              exact List.perm_append_comm.append (List.Perm.refl _))
    apply List.Perm.trans _ join.symm
    exact (show (cells (x::xs) ys f) = (ys.map (f x)) ++ cells xs ys f by
      simp [cells,grid,Function.comp_def]) ▸ (List.Perm.refl _).append ih

theorem sumCols (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    (cells xs ys f).sum = (cols xs ys f).sum :=
  (transpose xs ys f).sum_nat.trans (sumRows ys xs (fun y x => f x y))

private theorem tensor (xs : List X) (ys : List Y) (r : X → Nat) (c : Y → Nat) :
    (cells xs ys (fun x y => r x * c y)).sum = (xs.map r).sum * (ys.map c).sum := by
  induction xs with
  | nil => simp [cells,grid]
  | cons x xs ih =>
    simp only [cells,grid,List.flatMap_cons,List.map_append,List.map_map,Function.comp_def,
      List.sum_append,List.map_cons,List.sum_cons,Nat.add_mul] at ih ⊢
    rw [ih]
    clear ih
    congr 1
    induction ys with
    | nil => simp
    | cons y ys ih => rw [List.map_cons,List.sum_cons,ih,List.map_cons,List.sum_cons,Nat.mul_add]

private theorem combine (ns : List X) (f g : X → Nat) :
    (ns.map (fun x => f x * g x)).prod = (ns.map f).prod * (ns.map g).prod := by
  induction ns with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons,List.prod_cons,ih]
    ac_rfl

/-- Each row sum appears once per count in that row, and likewise
for each column. This is the denominator in the information ratio. -/
theorem marginalProd (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    (cells xs ys (fun x y => (row ys f x * col xs f y) ^ f x y)).prod = marginal xs ys f := by
  simp only [Nat.mul_pow]
  have p := (transpose xs ys (fun x y => col xs f y ^ f x y)).prod_nat
  apply Eq.trans (combine (grid xs ys) (fun z => row ys f z.1 ^ f z.1 z.2)
    (fun z => col xs f z.2 ^ f z.1 z.2))
  exact congr (congrArg Nat.mul (rowProd xs ys f)) (p.trans (rowProd ys xs (fun y x => f x y)))

def Independent (xs : List X) (ys : List Y) (f : X → Y → Nat) :=
  ∀ x ∈ xs, ∀ y ∈ ys, (cells xs ys f).sum * f x y = row ys f x * col xs f y

theorem independent {xs : List X} {ys : List Y} {f : X → Y → Nat}
    (h : Independent xs ys f) : joint xs ys f = marginal xs ys f := by
  let N := (cells xs ys f).sum
  have split (ns : List Nat) :
      N^ns.sum * weight ns = (ns.map fun n => (N*n)^n).prod := by
    induction ns with
    | nil => rfl
    | cons n ns ih =>
      simp only [List.sum_cons,Nat.pow_add,weight,List.map_cons,List.prod_cons,Nat.mul_pow] at ih ⊢
      rw [← ih]
      ac_rfl
  unfold joint
  rw [split,← marginalProd]
  have eq : ((cells xs ys f).map fun n => (N*n)^n) =
      cells xs ys (fun x y => (row ys f x * col xs f y) ^ f x y) := by
    unfold cells
    rw [List.map_map]
    apply List.map_congr_left
    rintro ⟨x,y⟩ m
    obtain ⟨a,ma,b⟩ := List.mem_flatMap.mp m
    obtain ⟨c,mc,e⟩ := List.mem_map.mp b
    cases e
    exact congrArg (· ^ f x y) (h x ma y mc)
  rw [eq]

variable {xs : List X} {ys : List Y} {f g : X → Y → Nat}

/-- exp(N I) ≤ 1 forces exact factorization, including all empty cells. -/
theorem factor (h : joint xs ys f ≤ marginal xs ys f) : Independent xs ys f := by
  let p := fun z : X × Y => f z.1 z.2
  let q := fun z : X × Y => row ys f z.1 * col xs f z.2
  have mass : ((grid xs ys).map q).sum = ((grid xs ys).map p).sum * (cells xs ys f).sum := by
    exact (tensor xs ys (row ys f) (col xs f)).trans
      (congr (congrArg Nat.mul (sumRows xs ys f).symm) (sumCols xs ys f).symm)
  rw [← marginalProd] at h
  intro x mx y my
  exact gibbs mass h (x,y) (List.mem_flatMap.mpr ⟨x,mx,List.mem_map.mpr ⟨y,my,rfl⟩⟩)

theorem nonnegative (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    marginal xs ys f ≤ joint xs ys f := by
  rcases Nat.le_total (marginal xs ys f) (joint xs ys f) with h|h
  · exact h
  exact Nat.le_of_eq (independent (factor h)).symm

theorem zero_iff : joint xs ys f = marginal xs ys f ↔ Independent xs ys f :=
  ⟨fun e => factor (Nat.le_of_eq e),independent⟩

theorem strict_iff : marginal xs ys f < joint xs ys f ↔ ¬ Independent xs ys f :=
  ⟨fun h e => Nat.ne_of_lt h (independent e).symm,
    fun h => Nat.lt_of_not_ge (fun ge => h (factor ge))⟩

theorem joint_pos (xs : List X) (ys : List Y) (f : X → Y → Nat) :
    0 < joint xs ys f := by
  apply Nat.lt_of_lt_of_le _ (nonnegative xs ys f)
  exact Nat.mul_pos (weight_pos _) (weight_pos _)

theorem invariant (p : (cells xs ys f).Perm (cells xs ys g)) :
    joint xs ys f = joint xs ys g := by
  rw [joint,joint,p.sum_nat,(balance p).2.1]

/-- With arbitrary initial correlations, a strict rise in the sum of
marginal entropies is equivalent to a strict gain in information.
Apply this to the inverse permutation for a strict fall. -/
theorem change (p : (cells xs ys f).Perm (cells xs ys g)) :
    marginal xs ys g < marginal xs ys f ↔
      joint xs ys f * marginal xs ys g < joint xs ys g * marginal xs ys f := by
  rw [invariant p]
  exact ⟨fun h => Nat.mul_lt_mul_of_pos_left h (joint_pos _ _ _),
    fun h => Nat.lt_of_not_ge (fun le => Nat.not_le_of_gt h (Nat.mul_le_mul_left _ le))⟩

/-- When the initial counts factor, the marginal entropy sum can only
increase. Equality is equivalent to final independence. -/
theorem fromIndependent (p : (cells xs ys f).Perm (cells xs ys g))
    (start : Independent xs ys f) :
    marginal xs ys g ≤ marginal xs ys f ∧
    (marginal xs ys f = marginal xs ys g ↔ Independent xs ys g) ∧
    (marginal xs ys g < marginal xs ys f ↔ ¬ Independent xs ys g) := by
  rw [← independent start,invariant p]
  exact ⟨nonnegative _ _ _,zero_iff,strict_iff⟩

/-- If the first marginal loses entropy from an independent start,
the second must gain at least as much. Strict excess measures precisely
the creation of correlation. -/
theorem transfer (p : (cells xs ys f).Perm (cells xs ys g))
    (start : Independent xs ys f) (drop : weight (rows xs ys f) < weight (rows xs ys g)) :
    weight (cols xs ys g) < weight (cols xs ys f) ∧
    (weight (rows xs ys g) * weight (cols xs ys g) <
      weight (rows xs ys f) * weight (cols xs ys f) ↔ ¬ Independent xs ys g) := by
  obtain ⟨bound,_,strict⟩ := fromIndependent p start
  refine ⟨Nat.lt_of_not_ge (fun le => ?_),strict⟩
  exact Nat.not_le_of_gt (Nat.lt_of_lt_of_le
    (Nat.mul_lt_mul_of_pos_right drop (weight_pos _)) (Nat.mul_le_mul_left _ le)) bound

def bits := [false,true]

theorem binary (w : Bool → Bool → Nat) :
    Independent bits bits w ↔ w false false * w true true = w false true * w true false := by
  constructor
  · intro h
    have e := h false List.mem_cons_self false List.mem_cons_self
    simp only [cells,grid,bits,row,col,List.flatMap_cons,List.flatMap_nil,List.map_cons,
      List.map_nil,List.cons_append,List.nil_append,List.sum_cons,List.sum_nil,Nat.add_zero,
      Nat.mul_add,Nat.mul_comm] at e ⊢
    omega
  intro h x _ y _
  cases x <;> cases y <;>
    simp only [cells,grid,bits,row,col,List.flatMap_cons,List.flatMap_nil,List.map_cons,
      List.map_nil,List.cons_append,List.nil_append,List.sum_cons,List.sum_nil,Nat.add_zero,
      Nat.mul_add,Nat.mul_comm] at h ⊢ <;> omega

theorem binary_strict (w : Bool → Bool → Nat) :
    marginal bits bits w < joint bits bits w ↔
      w false false * w true true ≠ w false true * w true false := by
  rw [strict_iff,binary]

/-- A controlled bit flip turns an initially fixed second bit into an
exact copy. The inverse consumes that same bit of correlation. -/
theorem copy :
    let f := fun (_ y : Bool) => if y then 0 else 1
    let g := fun (x y : Bool) => f x (x ^^ y)
    (cells bits bits f).Perm (cells bits bits g) ∧
    Independent bits bits f ∧ ¬ Independent bits bits g ∧
    rows bits bits f = rows bits bits g ∧
    joint bits bits g = 2^(cells bits bits g).sum * marginal bits bits g ∧
    marginal bits bits g < marginal bits bits f := by
  dsimp only
  refine ⟨.cons 1 (.cons 0 (.swap 0 1 [])),?_,?_,rfl,by decide,by decide⟩
  · rw [binary]
    decide
  rw [binary]
  decide

end UHM.EntropyLedger

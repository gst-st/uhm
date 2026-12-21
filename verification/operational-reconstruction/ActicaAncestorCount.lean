import Std
set_option autoImplicit false

/-! A single uniform sample space of initial binary records. Copying records
along any origin map changes the event being counted, never the sample space. -/
namespace UHM.AncestorCount

variable {V : Type} [DecidableEq V] {vs : List V}

private def write (i : V) (b : Bool) (f : V → Bool) (j : V) :=
  if j = i then b else f j

/-- Branch once per listed site. Unlisted sites are fixed to false. -/
def assignments : List V → List (V → Bool)
  | [] => [fun _ => false]
  | i :: rest =>
    let fs := assignments rest
    fs.map (write i false) ++ fs.map (write i true)

theorem total (vs : List V) : (assignments vs).length = 2 ^ vs.length := by
  induction vs with
  | nil => rfl
  | cons i rest ih =>
    rw [assignments, List.length_append, List.length_map, List.length_map, ih,
      List.length_cons, Nat.pow_succ, Nat.mul_two]

theorem memAssignments (f : V → Bool) :
    f ∈ assignments vs ↔ ∀ i, i ∉ vs → f i = false := by
  induction vs generalizing f with
  | nil =>
    rw [assignments, List.mem_singleton]
    exact ⟨fun e i _ => congrFun e i, fun h => funext fun i => h i (by simp)⟩
  | cons i rest ih =>
    simp only [assignments, List.mem_append, List.mem_map, ih]
    constructor
    · rintro (⟨g, h, rfl⟩ | ⟨g, h, rfl⟩) j hj <;>
        simp only [List.mem_cons, not_or] at hj <;> simp [write, hj.1, h j hj.2]
    · intro h
      let g := write i false f
      have hg : ∀ j, j ∉ rest → g j = false := by
        intro j hj
        by_cases e : j = i
        · simp [g, write, e]
        simp [g, write, e, h j (by simp [e, hj])]
      have e : write i (f i) g = f := by
        funext j
        by_cases eq : j = i <;> simp [g, write, eq]
      cases b : f i with
      | false => exact .inl ⟨g, hg, b ▸ e⟩
      | true => exact .inr ⟨g, hg, b ▸ e⟩

theorem complete (all : ∀ i, i ∈ vs) (f : V → Bool) : f ∈ assignments vs :=
  (memAssignments f).mpr fun i h => False.elim (h (all i))

theorem nodup (nd : vs.Nodup) : (assignments vs).Nodup := by
  induction vs with
  | nil => simp [assignments]
  | cons i rest ih =>
    obtain ⟨fresh, tail⟩ := List.nodup_cons.mp nd
    have branch (b : Bool) : ((assignments rest).map (write i b)).Nodup := by
      apply List.pairwise_map.mpr
      apply List.Pairwise.imp_of_mem _ (ih tail)
      intro f g hf hg ne eq
      apply ne
      funext j
      by_cases e : j = i
      · rw [e, (memAssignments f).mp hf i fresh, (memAssignments g).mp hg i fresh]
      simpa [write, e] using congrFun eq j
    rw [assignments]
    refine List.pairwise_append.mpr ⟨branch false, branch true, ?_⟩
    intro f hf g hg eq
    obtain ⟨_, _, rfl⟩ := List.mem_map.mp hf
    obtain ⟨_, _, rfl⟩ := List.mem_map.mp hg
    simpa [write] using congrFun eq i

def count (vs : List V) (test : (V → Bool) → Bool) :=
  (assignments vs).countP test

theorem countCongr {p q : (V → Bool) → Bool} (h : ∀ f, p f = true ↔ q f = true) :
    count vs p = count vs q :=
  List.countP_congr fun f _ => h f

private theorem countCons (i : V) (rest : List V) (test : (V → Bool) → Bool) :
    count (i :: rest) test =
      count rest (test ∘ write i false) + count rest (test ∘ write i true) := by
  simp only [count, assignments, List.countP_append, List.countP_map]

private def shift (vs : List V) (d f : V → Bool) : V → Bool :=
  fun i => if i ∈ vs then f i ^^ d i else f i

private theorem shiftListed (vs : List V) (d : V → Bool) (test : (V → Bool) → Bool) :
    count vs (test ∘ shift vs d) = count vs test := by
  induction vs generalizing test with
  | nil => unfold shift; simp [Function.comp_def]
  | cons i rest ih =>
    have branch (b : Bool) : count rest ((test ∘ shift (i :: rest) d) ∘ write i b) =
        count rest (test ∘ write i (b ^^ d i)) := by
      rw [← ih (test ∘ write i (b ^^ d i))]
      apply countCongr
      intro f
      have eq : shift (i :: rest) d (write i b f) = write i (b ^^ d i) (shift rest d f) := by
        funext j
        by_cases e : j = i <;> simp [shift, write, e]
      simp only [Function.comp_apply, eq]
    rw [countCons, countCons, branch, branch]
    cases d i with
    | false => rfl
    | true => exact Nat.add_comm _ _

/-- An arbitrary fixed change of sign convention preserves the initial law. -/
theorem countShift (_nd : vs.Nodup) (all : ∀ i, i ∈ vs) (d : V → Bool)
    (test : (V → Bool) → Bool) :
    count vs (fun f => test (fun i => f i ^^ d i)) = count vs test := by
  rw [← shiftListed vs d test]
  unfold shift
  simp [Function.comp_def, all]

private theorem countZero {test : (V → Bool) → Bool} (h : ∀ f, test f ≠ true) :
    count vs test = 0 := by
  unfold count
  induction assignments vs with
  | nil => rfl
  | cons f rest ih => rw [List.countP_cons, ite_eq_right (h f), ih]

/-! A fixed subset of coordinates may be prescribed any pattern. -/

theorem countFixed (nd : vs.Nodup) (p : V → Bool) (g : V → Bool)
    {test : (V → Bool) → Bool}
    (ok : ∀ f, test f = true ↔ ∀ i ∈ vs, p i = true → f i = g i) :
    count vs test = 2 ^ (vs.length - (vs.filter p).length) := by
  induction vs generalizing test with
  | nil =>
    have yes : test (fun _ => false) = true := (ok _).mpr (by simp)
    simp [count, assignments, yes]
  | cons i rest ih =>
    obtain ⟨fresh, tail⟩ := List.nodup_cons.mp nd
    have branch (b : Bool) : count rest (test ∘ write i b) =
        if p i = true → b = g i then 2 ^ (rest.length - (rest.filter p).length)
        else 0 := by
      split
      next good =>
        apply ih tail
        intro f
        rw [Function.comp_apply, ok]
        constructor
        · intro h j hj on
          have ne : j ≠ i := fun e => fresh (e ▸ hj)
          simpa [write, ne] using h j (.tail _ hj) on
        · intro h j hj on
          rcases List.mem_cons.mp hj with rfl | mem
          · simpa [write] using good on
          have ne : j ≠ i := fun e => fresh (e ▸ mem)
          simpa [write, ne] using h j mem on
      next bad =>
        apply countZero
        intro f passes
        apply bad
        intro on
        simpa [write] using (ok _).mp passes i (.head _) on
    rw [countCons, branch, branch, List.length_cons, List.filter_cons]
    cases on : p i with
    | true => cases g i <;> simp
    | false =>
      have le := List.length_filter_le p rest
      have e : rest.length + 1 - (rest.filter p).length =
          (rest.length - (rest.filter p).length) + 1 := by omega
      simp [e, Nat.pow_succ, Nat.mul_two]

/-- Keep a site once if any observation descends from it. -/
def support (vs : List V) (origin : V → V) := vs.filter (vs.map origin).contains

def k (vs : List V) (origin : V → V) := (support vs origin).length

theorem supportNodup (nd : vs.Nodup) (origin : V → V) : (support vs origin).Nodup :=
  List.Pairwise.filter _ nd

theorem memSupport (all : ∀ i, i ∈ vs) (origin : V → V) (i : V) :
    i ∈ support vs origin ↔ ∃ j, origin j = i := by
  simp [support, List.mem_filter, all]

theorem kLe (vs : List V) (origin : V → V) : k vs origin ≤ vs.length :=
  List.length_filter_le _ _

theorem kPos (all : ∀ i, i ∈ vs) (root : V) (origin : V → V) : 0 < k vs origin :=
  List.length_pos_of_mem ((memSupport all origin _).mpr ⟨root, rfl⟩)

def sign (vs : List V) (origin : V → V) (b : Bool) (f : V → Bool) :=
  vs.all fun i => f (origin i) == b

omit [DecidableEq V] in
theorem signIff (all : ∀ i, i ∈ vs) (origin : V → V) (b : Bool) (f : V → Bool) :
    sign vs origin b f = true ↔ ∀ i, f (origin i) = b := by
  simp [sign, List.all_eq_true, all]

theorem countSign (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (origin : V → V) (b : Bool)
    {test : (V → Bool) → Bool} (ok : ∀ f, test f = true ↔ ∀ i, f (origin i) = b) :
    count vs test = 2 ^ (vs.length - k vs origin) := by
  apply countFixed nd (vs.map origin).contains (fun _ => b)
  intro f
  rw [ok]
  constructor
  · intro h i mem on
    obtain ⟨j, rfl⟩ := (memSupport all origin i).mp (List.mem_filter.mpr ⟨mem, on⟩)
    exact h j
  · intro h i
    exact h _ (all _) (List.contains_iff_mem.mpr (List.mem_map.mpr ⟨i, all i, rfl⟩))

theorem signsEqual (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (origin : V → V) :
    count vs (sign vs origin false) = count vs (sign vs origin true) := by
  rw [countSign nd all origin false (signIff all origin false),
      countSign nd all origin true (signIff all origin true)]

def agreement (vs : List V) (origin : V → V) (f : V → Bool) :=
  sign vs origin false f || sign vs origin true f

omit [DecidableEq V] in
theorem agreementIff (all : ∀ i, i ∈ vs) (origin : V → V) (f : V → Bool) :
    agreement vs origin f = true ↔ ∃ b, ∀ i, f (origin i) = b := by
  rw [agreement, Bool.or_eq_true, signIff all, signIff all]
  exact ⟨fun h => h.elim (fun h => ⟨false, h⟩) (fun h => ⟨true, h⟩),
    fun ⟨b, h⟩ => by cases b; exact .inl h; exact .inr h⟩

private theorem countUnion (p q : (V → Bool) → Bool)
    (exclusive : ∀ f, p f = true → q f ≠ true) :
    count vs (fun f => p f || q f) = count vs p + count vs q := by
  unfold count
  induction assignments vs with
  | nil => rfl
  | cons f rest ih =>
    simp only [List.countP_cons, ih]
    cases hp : p f with
    | false => simp [Nat.add_assoc]
    | true => simp [exclusive f hp, Nat.add_right_comm]

/-- Agreement has two disjoint signs when there is at least one observation. -/
theorem countAgreement (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (root : V)
    (origin : V → V) {test : (V → Bool) → Bool}
    (ok : ∀ f, test f = true ↔ ∃ b, ∀ i, f (origin i) = b) :
    count vs test = 2 * 2 ^ (vs.length - k vs origin) := by
  have exclusive (f : V → Bool) (a : sign vs origin false f = true)
      (b : sign vs origin true f = true) : False :=
    Bool.false_ne_true (((signIff all origin false f).mp a root).symm.trans
      ((signIff all origin true f).mp b root))
  rw [countCongr (q := agreement vs origin) fun f => (ok f).trans (agreementIff all origin f).symm]
  unfold agreement
  rw [countUnion _ _ exclusive, signsEqual nd all,
    countSign nd all origin true (signIff all origin true), Nat.two_mul]

/-- Exact fraction of the single initial sample space, with denominators cleared. -/
theorem agreementRate (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (root : V)
    (origin : V → V) {test : (V → Bool) → Bool}
    (ok : ∀ f, test f = true ↔ ∃ b, ∀ i, f (origin i) = b) :
    count vs test * 2 ^ (k vs origin - 1) = (assignments vs).length := by
  have pos := kPos all root origin
  have le := kLe vs origin
  rw [countAgreement nd all root origin ok, total, Nat.mul_assoc,
    ← Nat.pow_add, ← Nat.pow_succ']
  congr 1
  omega

variable {new old : V → V}

theorem supportSublist (all : ∀ i, i ∈ vs) (sub : ∀ i, ∃ j, new i = old j) :
    (support vs new).Sublist (support vs old) := by
  have eq : support vs new = (support vs old).filter (vs.map new).contains := by
    unfold support
    rw [List.filter_filter]
    apply List.filter_congr
    intro x _
    rw [Bool.eq_iff_iff, Bool.and_eq_true, List.contains_iff_mem, List.contains_iff_mem]
    refine ⟨?_, And.left⟩
    intro mem
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp mem
    obtain ⟨j, eq⟩ := sub i
    exact ⟨mem, List.mem_map.mpr ⟨j, all j, eq.symm⟩⟩
  rw [eq]
  exact List.filter_sublist

theorem kMono (_nd : vs.Nodup) (all : ∀ i, i ∈ vs) (sub : ∀ i, ∃ j, new i = old j) :
    k vs new ≤ k vs old :=
  (supportSublist all sub).length_le

theorem kStrict (_nd : vs.Nodup) (all : ∀ i, i ∈ vs) (sub : ∀ i, ∃ j, new i = old j)
    (lost : ∃ i, ∀ j, old i ≠ new j) : k vs new < k vs old := by
  obtain ⟨i, gone⟩ := lost
  apply Nat.lt_of_not_ge
  intro le
  have mem : old i ∈ support vs new := by
    rw [(supportSublist all sub).eq_of_length_le le]
    exact (memSupport all old _).mpr ⟨i, rfl⟩
  obtain ⟨j, eq⟩ := (memSupport all new _).mp mem
  exact gone j eq.symm

theorem twoPowStrict {m n : Nat} (lt : m < n) : 2 ^ m < 2 ^ n := by
  apply Nat.lt_of_lt_of_le _ (Nat.pow_le_pow_right (by decide : 0 < 2) lt)
  rw [Nat.pow_succ, Nat.mul_two]
  exact Nat.lt_add_of_pos_right (Nat.pow_pos (by decide))

theorem agreementMono (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (root : V)
    (sub : ∀ i, ∃ j, new i = old j) {testNew testOld : (V → Bool) → Bool}
    (okNew : ∀ f, testNew f = true ↔ ∃ b, ∀ i, f (new i) = b)
    (okOld : ∀ f, testOld f = true ↔ ∃ b, ∀ i, f (old i) = b) :
    count vs testOld ≤ count vs testNew := by
  rw [countAgreement nd all root new okNew, countAgreement nd all root old okOld]
  exact Nat.mul_le_mul_left 2 (Nat.pow_le_pow_right (by decide)
    (Nat.sub_le_sub_left (kMono nd all sub) _))

theorem agreementStrict (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (root : V)
    (sub : ∀ i, ∃ j, new i = old j) (lost : ∃ i, ∀ j, old i ≠ new j)
    {testNew testOld : (V → Bool) → Bool}
    (okNew : ∀ f, testNew f = true ↔ ∃ b, ∀ i, f (new i) = b)
    (okOld : ∀ f, testOld f = true ↔ ∃ b, ∀ i, f (old i) = b) :
    count vs testOld < count vs testNew := by
  rw [countAgreement nd all root new okNew, countAgreement nd all root old okOld]
  have lt := kStrict nd all sub lost
  exact Nat.mul_lt_mul_of_pos_left
    (twoPowStrict (Nat.sub_lt_sub_left (Nat.lt_of_lt_of_le lt (kLe vs old)) lt)) (by decide)

end UHM.AncestorCount

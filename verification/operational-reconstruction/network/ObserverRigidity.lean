import GrowthDimension
set_option autoImplicit false

/-! Recover a common squared geometry using order comparisons within
each instrument. The two response laws must hold independently. No
unit conversion, simultaneous inverse or shared nonzero reading is
given. The finite comparison bound uses integer resolution. -/

namespace OperationalNetwork.WordResponse

/-- Number of repeats of each target in a bounded comparison. -/
def trials (r : Nat) := (2*r+1)*(r*r)+1

private theorem crossing (p : Nat → Prop) [DecidablePred p] {m : Nat}
    (start : p 0) (stop : ¬ p (m+1)) :
    ∃ k ≤ m, p k ∧ ¬ p (k+1) := by
  induction m with
  | zero => exact ⟨0,Nat.le_refl _,start,stop⟩
  | succ m ih =>
    by_cases test : p (m+1)
    · exact ⟨_,Nat.le_refl _,test,stop⟩
    obtain ⟨k,le,left,right⟩ := ih test
    exact ⟨k,Nat.le.step le,left,right⟩

/-- The gap between adjacent reference squares after clearing the
two reference readings is strictly smaller than one scaled unit. -/
private theorem spacing {b d k r : Nat} (lb : b ≤ r) (ld : d ≤ r)
    (le : k ≤ trials r * r) :
    (k+1)*(k+1)*(b*d) < k*k*(b*d) + trials r * trials r := by
  let n := trials r
  have pos : 0 < n := Nat.succ_pos _
  have width : 2*k+1 ≤ n*(2*r+1) := by
    rw [Nat.mul_add, Nat.mul_one, Nat.mul_left_comm]
    change k ≤ n*r at le
    omega
  have h := Nat.mul_le_mul width (Nat.mul_le_mul lb ld)
  rw [Nat.mul_assoc n] at h
  have gap := Nat.lt_of_le_of_lt h
    (Nat.mul_lt_mul_of_pos_left (Nat.lt_succ_self _) pos)
  have expand : (k+1)*(k+1) = k*k + (2*k+1) := by
    rw [Nat.succ_mul,Nat.mul_succ]
    omega
  rw [expand,Nat.add_mul]
  exact Nat.add_lt_add_left gap _

private theorem compareCross {a b c d k r : Nat} (lb : b ≤ r) (ld : d ≤ r)
    (le : k ≤ trials r * r)
    (upper : trials r * trials r * a < (k+1)*(k+1)*b)
    (lower : k*k*d ≤ trials r * trials r * c) : d*a ≤ b*c := by
  by_cases zero : d = 0
  · rw [zero,Nat.zero_mul]; exact Nat.zero_le _
  have top := Nat.mul_lt_mul_of_pos_right upper (Nat.pos_of_ne_zero zero)
  have bottom := Nat.mul_le_mul_right b lower
  rw [Nat.mul_assoc _ a, Nat.mul_comm a, Nat.mul_assoc _ b] at top
  rw [Nat.mul_assoc _ d, Nat.mul_comm d b, Nat.mul_assoc _ c, Nat.mul_comm c b] at bottom
  have gap := spacing lb ld le
  by_cases ok : d*a ≤ b*c
  · exact ok
  have conflict := Nat.mul_le_mul_left (trials r * trials r) (Nat.lt_of_not_le ok)
  rw [Nat.mul_succ] at conflict
  omega

/-- An exact integer comparison test. Only the first target and both
references need a bound. A silent second reference is detected. -/
private theorem boundedRatio {a b c d r : Nat} (pos : 0 < b)
    (la : a ≤ r) (lb : b ≤ r) (ld : d ≤ r)
    (same : ∀ m ≤ trials r * r + 1,
      m*m*b ≤ trials r * trials r * a ↔ m*m*d ≤ trials r * trials r * c) :
    0 < d ∧ d*a = b*c := by
  let n := trials r
  have stop : ¬ (n*r+1)*(n*r+1)*b ≤ n*n*a := by
    have u := Nat.mul_le_mul_left (n*n)
      (Nat.le_trans la (Nat.le_mul_of_pos_right r (Nat.lt_of_lt_of_le pos lb)))
    rw [show n*n*(r*r) = n*r*(n*r) by ac_rfl] at u
    exact Nat.not_le_of_lt (Nat.lt_of_lt_of_le
      (Nat.lt_of_le_of_lt u (Nat.mul_self_lt_mul_self (Nat.lt_succ_self _)))
      (Nat.le_mul_of_pos_right _ pos))
  obtain ⟨k,le,lo,hi⟩ := crossing (fun i => i*i*b ≤ n*n*a) (by simp) stop
  have lo' := (same k (Nat.le.step le)).mp lo
  have hi' := Nat.lt_of_not_le (fun e => hi ((same _ (Nat.succ_le_succ le)).mpr e))
  refine ⟨?_,Nat.le_antisymm (compareCross lb ld le (Nat.lt_of_not_le hi) lo')
    (compareCross ld lb le hi' lo)⟩
  apply Nat.pos_of_ne_zero
  intro eq
  rw [eq,Nat.mul_zero] at hi'
  exact Nat.not_lt_zero _ hi'

variable {A : Type} {q s : List A → Int} {z x y : List A} {p t : Int} {r : Nat}

def AtScale (q s : List A → Int) (p t : Int) :=
  ∀ x y, p * separation q x y = t * separation s x y

def SameGeometry (q s : List A → Int) :=
  ∃ p t : Int, 0 < p ∧ 0 < t ∧ AtScale q s p t

def SameOrder (q s : List A → Int) :=
  ∀ x y, sq q x ≤ sq q y ↔ sq s x ≤ sq s y

/-- The only comparison performed within an instrument. -/
def Threshold (q : List A → Int) (z x : List A) (m n : Nat) :=
  sq q (copiesOf z m) ≤ sq q (copiesOf x n)

/-- The target is a word of at most two letters before repetition. -/
def ReferenceCuts (q s : List A → Int) (z : List A) :=
  ∀ x : List A, x.length ≤ 2 → ∀ m n, Threshold q z x m n ↔ Threshold s z x m n

def BoundedCuts (q s : List A → Int) (z : List A) (r : Nat) :=
  ∀ x : List A, x.length ≤ 2 → ∀ m ≤ trials r * r + 1,
    Threshold q z x m (trials r) ↔ Threshold s z x m (trials r)

structure Resolution (q s : List A → Int) (z : List A) (r : Nat) : Prop where
  first : sq q z ≤ r
  second : sq s z ≤ r
  targets : ∀ x : List A, x.length ≤ 2 → sq q x ≤ r

theorem AtScale.squares (g : AtScale q s p t) (h : Experiment q) (k : Experiment s)
    (x : List A) : p * sq q x = t * sq s x := by
  simpa [separation,sq,effect,h.zero,k.zero] using g x []

theorem SameGeometry.order (g : SameGeometry q s) (h : Experiment q) (k : Experiment s) :
    SameOrder q s := by
  obtain ⟨p,t,pos,live,e⟩ := g
  intro x y
  rw [← Int.mul_le_mul_left pos,e.squares h k,e.squares h k,Int.mul_le_mul_left live]

theorem SameGeometry.futures (g : SameGeometry q s) (h : Experiment q) (k : Experiment s)
    (x y : List A) :
    (∀ w, q (x ++ w) = q (y ++ w)) ↔ ∀ w, s (x ++ w) = s (y ++ w) := by
  obtain ⟨p,t,pos,live,e⟩ := g
  rw [← h.zeroIff,← k.zeroIff]
  constructor
  · intro zero
    apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt live)
    rw [← e,zero,Int.mul_zero,Int.mul_zero]
  · intro zero
    apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos)
    rw [e,zero,Int.mul_zero,Int.mul_zero]

/-- Cross multiplication identifies the ratio uniquely whenever any
word has a positive square. No division by a null direction. -/
theorem AtScale.unique {u v : Int} (g : AtScale q s p t) (g' : AtScale q s u v)
    (h : Experiment q) (k : Experiment s) (pos : 0 < sq q z) : p*v = u*t := by
  apply Int.eq_of_mul_eq_mul_right (Int.ne_of_gt pos)
  rw [Int.mul_comm p,Int.mul_comm u,Int.mul_assoc,Int.mul_assoc t,g.squares h k,
    g'.squares h k,Int.mul_left_comm]

private theorem short (h : Experiment q) (k : Experiment s)
    (test : ∀ x : List A, x.length ≤ 2 → p * sq q x = t * sq s x) : AtScale q s p t := by
  let letter (a : A) := [a]
  have small : Small q s p t letter letter :=
    ⟨fun i => test [i] (Nat.le_succ _),fun i j => test [i,j] (Nat.le_refl _)⟩
  have expand (x : List A) : x.flatMap letter = x := by
    induction x with
    | nil => rfl
    | cons a x ih => rw [List.flatMap_cons,ih]; rfl
  intro x y
  simpa only [expand] using (sharedIff h k).mp small x y

private theorem repeated (h : Experiment q) (x : List A) (n : Nat) :
    sq q (copiesOf x n) = ((n*n*(sq q x).natAbs : Nat) : Int) := by
  have pos : 0 ≤ sq q x := h.positive x
  rw [h.normMul (x := x) (n := (n : Int)) (fun y => copiesPair h x y n),
    Int.natCast_mul,Int.natCast_mul,Int.natAbs_of_nonneg pos]
  ac_rfl

private theorem compareOne (h : Experiment q) (k : Experiment s)
    (pos : 0 < sq q z) (la : sq q x ≤ r) (lb : sq q z ≤ r) (ld : sq s z ≤ r)
    (same : ∀ m ≤ trials r * r + 1,
      Threshold q z x m (trials r) ↔ Threshold s z x m (trials r)) :
    0 < sq s z ∧ sq s z * sq q x = sq q z * sq s x := by
  have a : 0 ≤ sq q x := h.positive x
  have c : 0 ≤ sq s x := k.positive x
  have d : 0 ≤ sq s z := k.positive z
  simp only [Threshold,repeated h,repeated k,Int.ofNat_le] at same
  obtain ⟨live,eq⟩ := boundedRatio (by omega) (by omega) (by omega) (by omega) same
  refine ⟨by omega,?_⟩
  have cast := congrArg Int.ofNat eq
  simpa only [Int.ofNat_eq_natCast,Int.natCast_mul,Int.natAbs_of_nonneg a,
    Int.natAbs_of_nonneg c,Int.natAbs_of_nonneg d,Int.natAbs_of_nonneg (Int.le_of_lt pos)] using cast

theorem SameOrder.cuts (order : SameOrder q s) (z : List A) : ReferenceCuts q s z :=
  fun _ _ _ _ => order _ _

theorem ReferenceCuts.bounded (cuts : ReferenceCuts q s z) (r : Nat) :
    BoundedCuts q s z r := fun x l m _ => cuts x l m _

/-- One reference, one fixed target multiplicity and a finite interval
of reference multiplicities for each short target. A positive reading
is required only of the first instrument. The two readings of the
reference then supply the exact conversion factors for every pair. -/
theorem bounded_iff (h : Experiment q) (k : Experiment s)
    (pos : 0 < sq q z) (limit : Resolution q s z r) :
    BoundedCuts q s z r ↔ 0 < sq s z ∧ AtScale q s (sq s z) (sq q z) := by
  constructor
  · intro cuts
    have all (x : List A) (l : x.length ≤ 2) :=
      compareOne h k pos (limit.targets x l) limit.first limit.second (cuts x l)
    exact ⟨(all [] (Nat.zero_le _)).1,short h k (fun x l => (all x l).2)⟩
  · rintro ⟨live,g⟩
    have same : SameGeometry q s := ⟨_,_,live,pos,g⟩
    exact ((same.order h k).cuts z).bounded r

/-- No resolution bound and no finite alphabet are needed if all
multiplicities are tested. Each individual disagreement still has
a finite witness by the integer spacing estimate. -/
theorem reference_iff (h : Experiment q) (k : Experiment s) (pos : 0 < sq q z) :
    ReferenceCuts q s z ↔ 0 < sq s z ∧ AtScale q s (sq s z) (sq q z) := by
  constructor
  · intro cuts
    have all (x : List A) (l : x.length ≤ 2) :
        0 < sq s z ∧ sq s z * sq q x = sq q z * sq s x := by
      let R := (sq q x).natAbs + (sq q z).natAbs + (sq s z).natAbs
      exact compareOne (r := R) h k pos (by unfold R; omega)
        (by unfold R; omega) (by unfold R; omega) ((cuts.bounded R) _ l)
    exact ⟨(all [] (Nat.zero_le _)).1,short h k (fun x l => (all x l).2)⟩
  · rintro ⟨live,g⟩
    have same : SameGeometry q s := ⟨_,_,live,pos,g⟩
    exact (same.order h k).cuts z

theorem geometry_iff_reference (h : Experiment q) (k : Experiment s) (pos : 0 < sq q z) :
    SameGeometry q s ↔ ReferenceCuts q s z := by
  refine ⟨fun g => (g.order h k).cuts z,fun cuts => ?_⟩
  obtain ⟨live,g⟩ := (reference_iff h k pos).mp cuts
  exact ⟨_,_,live,pos,g⟩

theorem geometry_iff_bounded (h : Experiment q) (k : Experiment s)
    (pos : 0 < sq q z) (limit : Resolution q s z r) :
    SameGeometry q s ↔ BoundedCuts q s z r := by
  refine ⟨fun g => ((g.order h k).cuts z).bounded r,fun cuts => ?_⟩
  obtain ⟨live,g⟩ := (bounded_iff h k pos limit).mp cuts
  exact ⟨_,_,live,pos,g⟩

private theorem silent (h : Experiment q) (zero : ∀ a, sq q [a] = 0) (x : List A) :
    q x = 0 := by
  induction x with
  | nil => exact h.zero
  | cons a x ih => exact ((h.flat [a]).mp (zero a) x).trans ih

/-- If one instrument is silent on the generators, then agreement
requires silence of the other. In that case every scale works, and
even the raw channels vanish. -/
theorem silent_iff (h : Experiment q) (k : Experiment s) (zero : ∀ a, sq q [a] = 0) :
    SameGeometry q s ↔ (∀ x, q x = 0 ∧ s x = 0) ∧ ∀ p t, AtScale q s p t := by
  constructor
  · rintro ⟨p,t,_,live,g⟩
    have other (a : A) : sq s [a] = 0 := by
      apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt live)
      rw [← g.squares h k,zero,Int.mul_zero,Int.mul_zero]
    refine ⟨fun x => ⟨silent h zero x,silent k other x⟩,?_⟩
    intro u v x y
    simp [separation,sq,effect,silent h zero,silent k other]
  · exact fun all => ⟨1,1,by decide,by decide,all.2 1 1⟩

private theorem anchor (h : Experiment q) (alphabet : List A) :
    (∀ a ∈ alphabet, sq q [a] = 0) ∨ ∃ a ∈ alphabet, 0 < sq q [a] := by
  induction alphabet with
  | nil => exact .inl (fun _ e => by cases e)
  | cons a l ih =>
    by_cases pos : 0 < sq q [a]
    · exact .inr ⟨a,.head _,pos⟩
    rcases ih with rest | ⟨b,mem,live⟩
    · refine .inl ?_
      intro b mem
      rcases List.mem_cons.mp mem with rfl | tail
      · have nonneg : 0 ≤ sq q [b] := h.positive _
        omega
      exact rest b tail
    exact .inr ⟨b,.tail _ mem,live⟩

/-- The complete finite menu is used to find a live reference or
certify total silence, including an empty menu. Generators with null
squares, repeated entries and unshared erasers are permitted. -/
theorem geometry_iff_menu (h : Experiment q) (k : Experiment s)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    SameGeometry q s ↔ ∀ a ∈ alphabet, ReferenceCuts q s [a] := by
  refine ⟨fun g a _ => (g.order h k).cuts [a],fun tests => ?_⟩
  rcases anchor h alphabet with none | ⟨a,mem,live⟩
  · have zero (a : A) := none a (full a)
    have other (a : A) : sq s [a] = 0 := by
      have cmp := tests a (full a) [] (Nat.zero_le _) 1 0
      have base (f : List A → Int) (e : Experiment f) : sq f [] = 0 := e.emptyLeft _
      simp only [Threshold,copiesOf,List.append_nil,zero,base q h,base s k] at cmp
      exact Int.le_antisymm (cmp.mp (Int.le_refl _)) (k.positive _)
    refine ⟨1,1,by decide,by decide,?_⟩
    intro x y
    simp [separation,sq,effect,silent h zero,silent k other]
  exact (geometry_iff_reference h k live).mpr (tests a mem)

theorem geometry_iff_order (h : Experiment q) (k : Experiment s)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    SameGeometry q s ↔ SameOrder q s :=
  ⟨fun g => g.order h k,fun order => (geometry_iff_menu h k alphabet full).mpr
    (fun a _ => order.cuts [a])⟩

#print axioms AtScale.squares
#print axioms SameGeometry.order
#print axioms SameGeometry.futures
#print axioms AtScale.unique
#print axioms SameOrder.cuts
#print axioms ReferenceCuts.bounded
#print axioms bounded_iff
#print axioms reference_iff
#print axioms geometry_iff_reference
#print axioms geometry_iff_bounded
#print axioms silent_iff
#print axioms geometry_iff_menu
#print axioms geometry_iff_order

end OperationalNetwork.WordResponse

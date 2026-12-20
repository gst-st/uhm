import ActicaFirstBoundary
set_option autoImplicit false

namespace UHM.Work.Origin
variable {X : Type} {F : X → X} {x y : X} {n : Nat}

/-- An infinite chain admits an endless past and a unit
payout without external supply. The finite inventory is a real hypothesis. -/
def drift (z : Int) := z + 1
def pay (z : Int) : Nat := if z = 0 then 1 else 0
def left (z : Int) : Nat := if z ≤ 0 then 1 else 0

theorem bilateral :
    past drift 0 ∧ store (book drift pay) left ∧
    value (book drift pay) 1 0 = 1 ∧ ¬ returns drift 0 := by
  refine ⟨⟨fun n => -(n : Int),rfl,fun n => by simp [drift]; omega⟩,?_,rfl,?_⟩
  · intro z e he
    have eq : e = ⟨drift z,pay z,0⟩ := List.mem_singleton.mp he
    subst e
    change pay z + left (z+1) ≤ 0 + left z
    unfold pay left
    rcases Int.lt_trichotomy z 0 with h|h|h
    · rw [ite_eq_right (Int.ne_of_lt h),ite_eq_left (by omega : z+1 ≤ 0),
        ite_eq_left (Int.le_of_lt h)]
      exact Nat.le_refl _
    · subst z; decide
    rw [ite_eq_right (Int.ne_of_gt h),ite_eq_right (by omega : ¬z+1 ≤ 0),
      ite_eq_right (Int.not_le_of_gt h)]
    exact Nat.le_refl _
  rintro ⟨k,h⟩
  have run (n : Nat) : Nat.repeat drift n 0 = (n : Int) := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg drift ih
  rw [run] at h
  omega

variable [DecidableEq X] {xs : List X}

/-- H is a structural count, not a calibrated energy. -/
def height (F : X → X) (xs : List X) := reserve F (mark F xs) xs

theorem fresh (full : ∀ z, z ∈ xs) :
    0 < height F xs x ↔ ¬ returns F x := by
  have safe := (maximal (F := F) full).1
  constructor
  · intro h r
    exact Nat.ne_of_gt h (dry safe r _)
  intro h
  unfold height
  rw [balance full safe,(mark_iff full).mpr h]
  omega

theorem countdown (full : ∀ z, z ∈ xs) (h : ¬ returns F x) :
    height F xs x = 1 + height F xs (F x) := by
  unfold height
  rw [balance full (maximal full).1,(mark_iff full).mpr h]

theorem dominant (full : ∀ z, z ∈ xs) {p : X → Nat} (safe : passive (book F p))
    (unit : ∀ z, p z ≤ 1) (x : X) : reserve F p xs x ≤ height F xs x := by
  apply least
  intro z e he
  have eq : e = ⟨F z,p z,0⟩ := List.mem_singleton.mp he
  subst e
  change p z + reserve F (mark F xs) xs (F z) ≤ 0 + reserve F (mark F xs) xs z
  rw [Nat.zero_add,balance full (maximal full).1 z]
  exact Nat.add_le_add_right ((maximal full).2 p safe unit z) _

/-- The maximum normalized reserve counts precisely how many
transient departures remain. -/
theorem lifetime (full : ∀ z, z ∈ xs) (n : Nat) (x : X) :
    height F xs (Nat.repeat F n x) = height F xs x - n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    let z := Nat.repeat F n x
    change height F xs (F z) = _
    have safe := (maximal (F := F) full).1
    have eq : height F xs z = mark F xs z + height F xs (F z) := balance full safe z
    rcases Nat.eq_zero_or_pos (height F xs z) with zero|yes
    · change height F xs z = _ at ih
      omega
    have one : mark F xs z = 1 := (mark_iff full).mpr ((fresh full).mp yes)
    change height F xs z = _ at ih
    omega

/-- For every previous state the whole elapsed length plus the
remaining transient length must fit inside one acyclic segment. -/
theorem age (full : ∀ z, z ∈ xs) (h : ¬ returns F x)
    (path : Nat.repeat F n y = x) :
    height F xs y = n + height F xs x ∧ n + height F xs x < xs.length := by
  have eq : height F xs y = n + height F xs x := by
    induction n generalizing x with
    | zero => change y = x at path; rw [path,Nat.zero_add]
    | succ n ih =>
      change F (Nat.repeat F n y) = x at path
      subst x
      have prior : ¬ returns F (Nat.repeat F n y) := fun r => h (forward r)
      have old := ih prior rfl
      have step := countdown full prior
      omega
  have b : height F xs y ≤ xs.length-1 := unit_bound F _ (binary F xs) y _
  have := List.length_pos_of_mem (full x)
  exact ⟨eq, by omega⟩


/-- Any finite prehistory of a transient state can be extended to
one starting at an actual boundary (no predecessor in the table). -/
theorem root (full : ∀ z, z ∈ xs) (h : ¬ returns F x) :
    ∃ a n, first F a ∧ F a ≠ a ∧ Nat.repeat F n a = x ∧
      n + height F xs x < xs.length := by
  suffices find : ∀ k u, ¬ returns F u → xs.length ≤ height F xs u + k →
      ∃ a n, first F a ∧ Nat.repeat F n a = u by
    obtain ⟨a,n,base,walk⟩ := find xs.length x h (Nat.le_add_left _ _)
    exact ⟨a,n,base,base _,walk,(age full h walk).2⟩
  intro k
  induction k with
  | zero =>
    intro u _ high
    have b : height F xs u ≤ xs.length-1 := unit_bound F _ (binary F xs) u _
    have := List.length_pos_of_mem (full u)
    exact False.elim (by omega)
  | succ k ih =>
    intro u hu high
    rcases Decidable.em (xs.any (fun y => F y == u) = true) with hit|miss
    · obtain ⟨v,_,eq⟩ := List.any_eq_true.mp hit
      have link : F v = u := eq_of_beq eq
      subst u
      have hv : ¬ returns F v := fun r => hu (forward r)
      have step := countdown full hv
      obtain ⟨a,n,base,walk⟩ := ih v hv (by omega)
      exact ⟨a,n+1,base,congrArg F walk⟩
    exact ⟨u,0,fun y eq => miss (List.any_eq_true.mpr ⟨y,full y,beq_iff_eq.mpr eq⟩),rfl⟩

omit [DecidableEq X] in
theorem account (full : ∀ z, z ∈ xs) {p : X → Nat} (safe : passive (book F p))
    (path : Nat.repeat F n y = x) :
    reserve F p xs y = value (book F p) n y + reserve F p xs x := by
  subst x
  induction n generalizing y with
  | zero => exact (Nat.zero_add _).symm
  | succ j ih =>
    rw [next,show Nat.repeat F (j+1) y = Nat.repeat F j (F y) from (commute F y j).symm,
      Nat.add_assoc,← ih]
    exact balance full safe _

omit [DecidableEq X] in
/-- Equality of original stocks can be recovered exactly when the
two recorded discharges to a common present agree. -/
theorem identify (full : ∀ z, z ∈ xs) {p : X → Nat} (safe : passive (book F p))
    {z : X} {m : Nat} (a : Nat.repeat F n y = x) (b : Nat.repeat F m z = x) :
    reserve F p xs y = reserve F p xs z ↔
    value (book F p) n y = value (book F p) m z := by
  rw [account full safe a,account full safe b]
  exact ⟨Nat.add_right_cancel,fun e => congrArg (· + _) e⟩

/-- A finite complete history begins with a compulsory change if
there is any future payout. The meter may be arbitrary, not normalized. -/
theorem witness (full : ∀ z, z ∈ xs) {p : X → Nat} (safe : passive (book F p))
    (release : 0 < reserve F p xs x) :
    ¬ past F x ∧ F x ≠ x ∧
    (∀ b k, Nat.repeat F k b = x → k + height F xs x < xs.length) ∧
    ∃ a n, first F a ∧ F a ≠ a ∧ Nat.repeat F n a = x ∧
      reserve F p xs a = value (book F p) n a + reserve F p xs x := by
  have transient : ¬ returns F x := fun r => Nat.ne_of_gt release (dry safe r _)
  obtain ⟨a,n,base,ne,walk,_⟩ := root full transient
  refine ⟨fun h => transient ((ancient full).mp h),fun eq => transient ⟨0,eq⟩,
    fun b k path => (age full transient path).2,a,n,base,ne,walk,?_⟩
  exact account full safe walk

theorem equivalence (full : ∀ z, z ∈ xs) :
    (¬ past F x) ↔ ∃ p, passive (book F p) ∧ 0 < reserve F p xs x := by
  constructor
  · intro h
    exact ⟨_,(maximal full).1,(fresh full).mpr (fun r => h (forever r))⟩
  rintro ⟨_,safe,h⟩
  exact (witness full safe h).1

end UHM.Work.Origin

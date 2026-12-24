import Std
set_option autoImplicit false

/-! One kind of stock. Elements of Q are the attainable amounts themselves.
The order is defined by an exact remainder, with no numerical coordinates
or distinguished unit. The laws below are hypotheses on a physical reading. -/
namespace UHM.StockScale

variable {Q : Type} [Zero Q] [Add Q]

def Fits (x y : Q) : Prop := ∃ r, y = x + r

def copies (u : Q) : Nat → Q
  | 0 => 0
  | n+1 => u + copies u n

/-- The Archimedean condition concerns repetitions of each fixed portion.
Its bound can depend on that portion. -/
structure Scale (Q : Type) [Zero Q] [Add Q] : Prop where
  live : ∃ x : Q, x ≠ 0
  empty : ∀ x : Q, 0 + x = x
  comm : ∀ x y : Q, x + y = y + x
  assoc : ∀ x y z : Q, (x + y) + z = x + (y + z)
  cancel : ∀ x y z : Q, x + y = x + z → y = z
  zeroTest : ∀ x : Q, x = 0 ∨ x ≠ 0
  compare : ∀ x y : Q, Fits x y ∨ Fits y x
  arch : ∀ u : Q, u ≠ 0 → ∀ x : Q, ∃ n, ¬ Fits (copies u n) x

def Generates (u : Q) : Prop := u ≠ 0 ∧ ∀ x, ∃ n, x = copies u n

def Discrete (Q : Type) [Zero Q] [Add Q] : Prop :=
  ∃ u : Q, Generates u ∧ ∀ v, Generates v → v = u

/-- A complete finite list for one nonempty stock. -/
def FiniteWindow (Q : Type) [Zero Q] [Add Q] : Prop :=
  ∃ x : Q, x ≠ 0 ∧ ∃ xs : List Q, ∀ y, y ∈ xs ↔ y ≠ 0 ∧ Fits y x

/-- One stock and one repetition count that excludes *every* positive
portion. The order of quantifiers differs from Scale.arch. -/
def PackingBound (Q : Type) [Zero Q] [Add Q] : Prop :=
  ∃ x : Q, x ≠ 0 ∧ ∃ n, ∀ u : Q, u ≠ 0 → ¬ Fits (copies u n) x

def Splits (x : Q) : Prop := ∃ a b, a ≠ 0 ∧ b ≠ 0 ∧ x = a + b

/-- Constructively, comparing two known amounts does not decide whether
there exists a proper positive part of a given amount. -/
def SplitTest (Q : Type) [Zero Q] [Add Q] : Prop :=
  ∀ x : Q, x ≠ 0 → Splits x ∨ ¬ Splits x

def ArbitrarilyFine (Q : Type) [Zero Q] [Add Q] : Prop :=
  ∀ x : Q, x ≠ 0 → ∀ n, ∃ u : Q, u ≠ 0 ∧ Fits (copies u n) x

namespace Scale

variable (s : Scale Q) {u x y z : Q}
include s

theorem rightEmpty (x : Q) : x + 0 = x :=
  (s.comm x 0).trans (s.empty x)

theorem refl (x : Q) : Fits x x := ⟨0,(s.rightEmpty x).symm⟩

theorem trans (a : Fits x y) (b : Fits y z) : Fits x z := by
  obtain ⟨r,rfl⟩ := a
  obtain ⟨t,rfl⟩ := b
  exact ⟨r+t,s.assoc _ _ _⟩

theorem add {w : Q} (a : Fits x y) (b : Fits z w) : Fits (x + z) (y + w) := by
  obtain ⟨r,rfl⟩ := a
  obtain ⟨t,rfl⟩ := b
  refine ⟨r+t,?_⟩
  rw [s.assoc x r,← s.assoc r z,s.comm r z,s.assoc z,s.assoc x z]

theorem left (x y : Q) : Fits x (x + y) := by
  have h := s.add (s.refl x) (show Fits 0 y from ⟨y,(s.empty y).symm⟩)
  rw [s.rightEmpty] at h
  exact h

theorem subtract (h : Fits (x + y) (x + z)) : Fits y z := by
  obtain ⟨r,e⟩ := h
  exact ⟨r,s.cancel x _ _ (e.trans (s.assoc _ _ _))⟩

private theorem monotone (h : Fits x y) (n : Nat) : Fits (copies x n) (copies y n) := by
  induction n with
  | zero => exact s.refl 0
  | succ n ih => exact s.add h ih

theorem positive (p : x ≠ 0) (y : Q) : x + y ≠ 0 := by
  intro e
  obtain ⟨n,bad⟩ := s.arch x p 0
  apply bad
  clear bad
  induction n with
  | zero => exact s.refl 0
  | succ n ih =>
    have fit := s.add (show Fits x 0 from ⟨y,e.symm⟩) ih
    rw [s.empty] at fit
    exact fit

theorem antisymm (a : Fits x y) (b : Fits y x) : x = y := by
  obtain ⟨r,rfl⟩ := a
  obtain ⟨t,e⟩ := b
  rcases s.zeroTest r with rfl|p
  · exact (s.rightEmpty x).symm
  exact False.elim (s.positive p t
    (s.cancel x _ _ (((s.assoc _ _ _).symm.trans e.symm).trans (s.rightEmpty x).symm)))

theorem copies_order (p : u ≠ 0) (n m : Nat) :
    Fits (copies u n) (copies u m) ↔ n ≤ m := by
  induction n generalizing m with
  | zero => exact ⟨fun _ => Nat.zero_le _,fun _ => ⟨_,(s.empty _).symm⟩⟩
  | succ n ih =>
    cases m with
    | zero =>
      constructor
      · rintro ⟨r,e⟩
        exact False.elim (s.positive (s.positive p (copies u n)) r e.symm)
      · exact fun h => False.elim (Nat.not_succ_le_zero _ h)
    | succ m =>
      rw [Nat.succ_le_succ_iff,← ih m]
      exact ⟨fun h => s.subtract h,fun h => s.add (s.refl u) h⟩

theorem copies_injective (p : u ≠ 0) : Function.Injective (copies u) := by
  intro n m e
  exact Nat.le_antisymm ((s.copies_order p n m).mp ⟨0,e.symm.trans (s.rightEmpty _).symm⟩)
    ((s.copies_order p m n).mp ⟨0,e.trans (s.rightEmpty _).symm⟩)

omit s in
private theorem least (g : Generates u) (p : x ≠ 0) : Fits u x := by
  obtain ⟨n,rfl⟩ := g.2 x
  cases n with
  | zero => exact False.elim (p rfl)
  | succ n => exact ⟨_,rfl⟩

/-- Repeated subtraction terminates at zero since a positive remainder
would admit one more copy. -/
private theorem generate (p : u ≠ 0) (lo : ∀ x, x ≠ 0 → Fits u x) : Discrete Q := by
  have g : Generates u := by
    refine ⟨p,?_⟩
    intro x
    obtain ⟨n,bound⟩ := s.arch u p x
    induction n generalizing x with
    | zero => exact False.elim (bound ⟨_,(s.empty x).symm⟩)
    | succ n ih =>
      rcases s.zeroTest x with rfl|pos
      · exact ⟨0,rfl⟩
      obtain ⟨r,rfl⟩ := lo x pos
      obtain ⟨m,e⟩ := ih r (fun h => bound (s.add (s.refl u) h))
      exact ⟨m+1,congrArg (u + ·) e⟩
  exact ⟨u,g,fun _ v => s.antisymm (least v p) (lo _ v.1)⟩

private theorem minimum (xs : List Q) (x : Q) (p : x ≠ 0)
    (pos : ∀ y ∈ xs, y ≠ 0) :
    ∃ u, u ≠ 0 ∧ u ∈ x :: xs ∧ ∀ y ∈ x :: xs, Fits u y := by
  induction xs generalizing x with
  | nil =>
    refine ⟨x,p,List.mem_cons_self,?_⟩
    intro y h
    have e : y = x := List.mem_singleton.mp h
    exact e.symm ▸ s.refl x
  | cons a xs ih =>
    obtain ⟨u,pu,mem,lo⟩ := ih a (pos a List.mem_cons_self)
      (fun y m => pos y (List.mem_cons_of_mem _ m))
    rcases s.compare x u with h|h
    · refine ⟨x,p,List.mem_cons_self,?_⟩
      intro y m
      rcases List.mem_cons.mp m with rfl|inTail
      · exact s.refl _
      exact s.trans h (lo _ inTail)
    refine ⟨u,pu,List.mem_cons_of_mem _ mem,?_⟩
    intro y m
    rcases List.mem_cons.mp m with rfl|inTail
    · exact h
    exact lo _ inTail

/-- The local list is enough to recover the unit on the entire scale. -/
theorem finite_iff_discrete : FiniteWindow Q ↔ Discrete Q := by
  constructor
  · rintro ⟨x,p,xs,all⟩
    obtain ⟨u,pu,_,lo⟩ := s.minimum xs x p (fun y h => ((all y).mp h).1)
    apply s.generate pu
    intro y py
    rcases s.compare y x with fit|fit
    · exact lo _ (List.mem_cons_of_mem _ ((all y).mpr ⟨py,fit⟩))
    exact s.trans (lo x List.mem_cons_self) fit
  · rintro ⟨u,g,_⟩
    refine ⟨u,g.1,[u],?_⟩
    intro y
    rw [List.mem_singleton]
    exact ⟨by rintro rfl; exact ⟨g.1,s.refl _⟩,
      fun ⟨p,h⟩ => s.antisymm h (least g p)⟩

theorem finite_intervals (d : Discrete Q) (x : Q) :
    ∃ xs : List Q, ∀ y, y ∈ xs ↔ Fits y x := by
  obtain ⟨u,g,_⟩ := d
  obtain ⟨n,rfl⟩ := g.2 x
  refine ⟨(List.range (n+1)).map (copies u),?_⟩
  intro y
  rw [List.mem_map]
  constructor
  · rintro ⟨m,mem,rfl⟩
    exact (s.copies_order g.1 m n).mpr (Nat.le_of_lt_succ (List.mem_range.mp mem))
  intro h
  obtain ⟨m,rfl⟩ := g.2 y
  exact ⟨m,List.mem_range.mpr (Nat.lt_succ_iff.mpr ((s.copies_order g.1 _ _).mp h)),rfl⟩

private theorem indivisible (p : x ≠ 0) (h : ¬ Splits x) : Discrete Q := by
  apply s.generate p
  intro y py
  rcases s.compare x y with fit|⟨r,e⟩
  · exact fit
  rcases s.zeroTest r with rfl|pr
  · rw [e,s.rightEmpty]
    exact s.refl _
  exact False.elim (h ⟨y,r,py,pr,e⟩)

/-- A proper cut leaves two positive pieces. Either one can supply
the smaller piece, so the smaller fits twice. -/
private theorem twice (h : Splits x) : ∃ u, u ≠ 0 ∧ Fits (u+u) x := by
  obtain ⟨a,b,pa,pb,rfl⟩ := h
  rcases s.compare a b with fit|fit
  · exact ⟨a,pa,s.add (s.refl a) fit⟩
  exact ⟨b,pb,s.add fit (s.refl b)⟩

/-- Arbitrary repeatability inside a fixed nonempty stock follows by
successive cuts. No equal halves are required. -/
theorem fine_iff_splits :
    ArbitrarilyFine Q ↔ ∀ x : Q, x ≠ 0 → Splits x := by
  constructor
  · intro fine x p
    obtain ⟨u,pu,r,e⟩ := fine x p 2
    rw [copies,copies,copies,s.rightEmpty,s.assoc] at e
    exact ⟨u,u+r,pu,s.positive pu r,e⟩
  intro cut x p n
  induction n generalizing x with
  | zero => exact ⟨x,p,x,(s.empty x).symm⟩
  | succ n ih =>
    obtain ⟨a,pa,fit⟩ := s.twice (cut x p)
    obtain ⟨u,pu,h⟩ := ih a pa
    cases n with
    | zero =>
      exact ⟨a,pa,s.trans (s.add (s.refl a) ⟨a,(s.empty a).symm⟩) fit⟩
    | succ n =>
      have small : Fits u a := s.trans ⟨copies u n,rfl⟩ h
      exact ⟨u,pu,s.trans (s.add small h) fit⟩

theorem packing (d : Discrete Q) : PackingBound Q := by
  obtain ⟨u,g,_⟩ := d
  obtain ⟨n,bad⟩ := s.arch u g.1 u
  exact ⟨u,g.1,n,fun _ p h => bad (s.trans (s.monotone (least g p) n) h)⟩

theorem fine_excludes_discrete (fine : ArbitrarilyFine Q) : ¬ Discrete Q := by
  intro d
  obtain ⟨x,p,n,bad⟩ := s.packing d
  obtain ⟨u,pu,h⟩ := fine x p n
  exact bad u pu h

theorem fine_iff_not_discrete (test : SplitTest Q) :
    ArbitrarilyFine Q ↔ ¬ Discrete Q := by
  refine ⟨s.fine_excludes_discrete,?_⟩
  intro no
  apply s.fine_iff_splits.mpr
  intro x p
  rcases test x p with h|h
  · exact h
  exact False.elim (no (s.indivisible p h))

/-- For any prescribed finite challenge either a unit is found or
a positive portion passes the challenge. This needs no global test
of whether some packing bound exists. -/
theorem challenge (test : SplitTest Q) (p : x ≠ 0) (n : Nat) :
    Discrete Q ∨ ∃ u, u ≠ 0 ∧ Fits (copies u n) x := by
  induction n generalizing x with
  | zero => exact .inr ⟨x,p,x,(s.empty x).symm⟩
  | succ n ih =>
    rcases test x p with h|h
    · obtain ⟨a,pa,fit⟩ := s.twice h
      rcases ih pa with d|⟨u,pu,h⟩
      · exact .inl d
      right
      cases n with
      | zero => exact ⟨a,pa,s.trans (s.add (s.refl a) ⟨a,(s.empty a).symm⟩) fit⟩
      | succ n =>
        have small : Fits u a := s.trans ⟨copies u n,rfl⟩ h
        exact ⟨u,pu,s.trans (s.add small h) fit⟩
    exact .inl (s.indivisible p h)

theorem packing_iff_discrete (test : SplitTest Q) :
    PackingBound Q ↔ Discrete Q := by
  refine ⟨?_,s.packing⟩
  rintro ⟨x,p,n,bad⟩
  rcases s.challenge test p n with d|⟨u,pu,h⟩
  · exact d
  exact False.elim (bad u pu h)

end Scale
end UHM.StockScale

import InquiryAssembly
set_option autoImplicit false

/-! Unlike a passive record, each installed switch has two roles. It
gates outside messages at its own port and gates the construction of
another switch. Empty boards do neither. The fixed incidence map is
part of the substrate. It must not identify the two control ports. -/
namespace OperationalNetwork.Inquiry.Descent
open Assembly
variable {V : Type}

abbrev Board (V : Type) := V → Bool

structure Layout (V : Type) where
  feed : V → V
  separate : ∀ i, feed i ≠ i

variable (g : Layout V) (r : Bool)

def Same (p q : Board V) : Prop := ∀ i x y, run r (p i) x y = run r (q i) x y

theorem observation (p q : Board V) : Same r p q ↔ p = q := by
  constructor
  · intro h
    exact funext fun i => (distinguish r _ _).mp (h i)
  rintro rfl i x y
  rfl

/-- Site i is the payload. A distinct switch at feed i enables its
transfer. Data, control and scratch are restored by calculate. -/
def build (p q : Board V) : Board V :=
  fun i => run r (p (g.feed i)) (p i) (q i)

def blank : Board V := fun _ => false

def born (p : Board V) := build g r p blank

theorem readout (p q : Board V) (i : V) :
    build g r p q i = (q i ^^ (p i && p (g.feed i))) := response _ _ _ _

theorem back (p q : Board V) : build g r p (build g r p q) = q := by
  funext i
  rw [readout,readout]
  cases p i <;> cases p (g.feed i) <;> simp

theorem passive (q : Board V) : build g r blank q = q := by
  funext i
  simp [readout,blank]

theorem live (p : Board V) (i : V) :
    born g r p i = true ↔ p i = true ∧ p (g.feed i) = true := by
  simp [born,readout,blank]

def Closed (p : Board V) := ∀ i, p i = true → p (g.feed i) = true

theorem reproduces (p : Board V) : Same r (born g r p) p ↔ Closed g p := by
  rw [observation]
  constructor
  · intro eq i h
    exact ((live g r p i).mp ((congrFun eq i).trans h)).2
  intro cl
  funext i
  exact Bool.eq_iff_iff.mpr ((live g r p i).trans ⟨And.left,fun h => ⟨h,cl i h⟩⟩)

/-- Exact contamination required to counterfeit a perfect descendant.
A functioning stock switch cannot be credited to the parent. -/
theorem residues (p q : Board V) :
    Same r (build g r p q) p ↔ ∀ i, q i = (p i && !(p (g.feed i))) := by
  rw [observation]
  suffices h : ∀ i, build g r p q i = p i ↔ q i = (p i && !(p (g.feed i))) from
    ⟨fun e i => (h i).mp (congrFun e i),fun e => funext fun i => (h i).mpr (e i)⟩
  intro i
  rw [readout]
  cases q i <;> cases p i <;> cases p (g.feed i) <;> decide

/-- Only the new board remains as the next control. -/
def generation : Nat → Board V → Board V
  | 0, p => p
  | n+1, p => born g r (generation n p)

def path : Nat → V → V
  | 0, i => i
  | k+1, i => path k (g.feed i)

theorem cone (p : Board V) (i : V) (n : Nat) :
    generation g r n p i = true ↔ ∀ k ≤ n, p (path g k i) = true := by
  induction n generalizing i with
  | zero => simp [generation,path]
  | succ n ih =>
    rw [generation,live,ih,ih]
    constructor
    · rintro ⟨a,b⟩ (_|k) h
      · exact a 0 (Nat.zero_le _)
      exact b k (Nat.le_of_succ_le_succ h)
    intro h
    exact ⟨fun k hk => h k (Nat.le.step hk),fun k hk => h (k+1) (Nat.succ_le_succ hk)⟩

theorem indefinite (p : Board V) :
    (∀ n, Same r (generation g r n p) p) ↔ Closed g p := by
  constructor
  · intro h
    exact (reproduces g r p).mp (h 1)
  intro cl n
  rw [observation]
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [generation,ih]
    exact (observation r _ _).mp ((reproduces g r p).mpr cl)

/-- Damage at distance d is first visible precisely in generation d. -/
theorem first_loss (p : Board V) (i : V) (d : Nat) :
    (generation g r d p i = false ∧ ∀ n < d, generation g r n p i = true) ↔
    (p (path g d i) = false ∧ ∀ k < d, p (path g k i) = true) := by
  constructor
  · rintro ⟨lost,before⟩
    have ok := fun k (h : k < d) => (cone g r p i k).mp (before k h) k (Nat.le_refl k)
    refine ⟨?_,ok⟩
    cases e : p (path g d i) with
    | false => rfl
    | true =>
      have all := (cone g r p i d).mpr (fun k hk => by
        rcases Nat.eq_or_lt_of_le hk with rfl|lt
        · exact e
        exact ok k lt)
      rw [all] at lost
      cases lost
  rintro ⟨bad,earlier⟩
  refine ⟨?_,fun n hn => (cone g r p i n).mpr (fun k hk => earlier k (Nat.lt_of_le_of_lt hk hn))⟩
  cases e : generation g r d p i with
  | false => rfl
  | true =>
    have yes := (cone g r p i d).mp e d (Nat.le_refl d)
    rw [yes] at bad
    cases bad

/-- A reversible parent/target contact; irreversible loss is possible
only on the projected line of offspring. -/
theorem detached (p : Board V) (cl : Closed g p) (n : Nat) (q : Board V) :
    build g r (generation g r n p) q = build g r p q := by
  rw [(observation r _ _).mp ((indefinite g r p).mpr cl n)]

#print axioms reproduces
#print axioms residues
#print axioms first_loss
#print axioms indefinite
#print axioms detached

/-- Every active site of a self-sustaining board must have at least
one *other* active site. There is a two-site realization. -/
theorem company (p : Board V) (cl : Closed g p) {i : V} (hi : p i = true) :
    ∃ j, j ≠ i ∧ p j = true := ⟨g.feed i,g.separate i,cl i hi⟩

def crossed : Layout Bool := ⟨Bool.not,fun i => by cases i <;> decide⟩

def full : Board V := fun _ => true

theorem two (n : Nat) :
    Same r (generation crossed r n full) full ∧
    ∀ i x, run r (generation crossed r n full i) x false = x := by
  have h := (indefinite crossed r full).mpr (fun _ _ => rfl) n
  refine ⟨h,fun i x => ?_⟩
  rw [h i x false,response]
  simp [full]

theorem extinction {d : Nat} (p : Board V) {j : V} (off : p j = false)
    (reach : ∀ i, ∃ k ≤ d, path g k i = j) : generation g r d p = blank := by
  funext i
  obtain ⟨k,hk,he⟩ := reach i
  cases h : generation g r d p i with
  | false => rfl
  | true =>
    have u := (cone g r p i d).mp h k hk
    rw [he,off] at u
    cases u

/-- Largest closed subboard, computed by intersecting the line of
descendants. This does not require finiteness or excluded middle. -/
def persists (p : Board V) (i : V) := ∀ n, generation g r n p i = true

theorem core (p : Board V) :
    (∀ i, persists g r p i → p i = true ∧ persists g r p (g.feed i)) ∧
    ∀ S : V → Prop, (∀ i, S i → p i = true ∧ S (g.feed i)) →
      ∀ i, S i → persists g r p i := by
  constructor
  · intro i h
    exact ⟨h 0,fun n => ((live g r _ _).mp (h (n+1))).2⟩
  intro S h i hi n
  induction n generalizing i with
  | zero => exact (h i hi).1
  | succ n ih => exact (live g r _ _).mpr ⟨ih i hi,ih _ (h i hi).2⟩

#print axioms two
#print axioms extinction
#print axioms core
end OperationalNetwork.Inquiry.Descent

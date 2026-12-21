import ActicaArrowTransport
import ActicaMeetingPlan
set_option autoImplicit false

/-! Raw local comparisons may be read in either direction. All occurrences
are matched before reconstruction. A common arrow is an executable partial
order, not just a consistent choice of signs. -/
namespace UHM.ArrowAssembly
open EventOrder ArrowTransport MeetingPlan

variable {V X : Type} (R : V → X → X → Prop) {p q : V → Bool}

/-- Two distinct meetings are needed to compare directions. A spurious
self-comparison is ruled out separately by event acyclicity. -/
def overlap (i j : V) (s : Bool) : Prop :=
  ∃ x y, x ≠ y ∧ R i x y ∧ (if s then R j y x else R j x y)

def link (p : V → Bool) (x y : X) : Prop :=
  ∃ i, if p i then R i y x else R i x y

def Valid (p : V → Bool) := Acyclic (link R p)

theorem relative (h : Valid R p) : Fits (overlap R) p := by
  intro i j s
  rintro ⟨x,y,_,a,b⟩
  have block (u v : V) (l : if p u then R u y x else R u x y)
      (r : if p v then R v x y else R v y x) : False :=
    h x ((Before.edge (R := link R p) (y := y) ⟨u,l⟩).trans (.edge ⟨v,r⟩))
  cases s <;> cases hi : p i <;> cases hj : p j <;> first
    | rfl
    | exact False.elim (block i j (by simpa [hi] using a) (by simpa [hj] using b))
    | exact False.elim (block j i (by simpa [hj] using b) (by simpa [hi] using a))

theorem necessary (h : Valid R p) : NoOdd (overlap R) := (relative R h).noOdd

def flip (p : V → Bool) (i : V) := !p i

theorem opposite (h : Valid R p) : Valid R (flip p) := by
  obtain ⟨S,ord,ext⟩ := (acyclic_iff_extension _).mp h
  apply (acyclic_iff_extension _).mpr
  refine ⟨fun a b => S b a,⟨ord.1,fun a b => ord.2 b a⟩,?_⟩
  rintro x y ⟨i,e⟩
  apply ext
  refine ⟨i,?_⟩
  cases d : p i <;> simpa [flip,d] using e

/-- A disconnected comparison graph can still couple choices through
a directed event cycle. Test a shift per component, never a shift per edge. -/
theorem components (base : Fits (overlap R) p) :
    (∃ q, Valid R q) ↔
    ∃ g : V → Bool, (∀ i j s, ArrowTransport.Walk (overlap R) i j s → g i = g j) ∧
      Valid R (fun i => p i ^^ g i) := by
  constructor
  · rintro ⟨q,h⟩
    refine ⟨fun i => p i ^^ q i,(fits_iff_shift base).mp (relative R h),?_⟩
    have e : (fun i => p i ^^ (p i ^^ q i)) = q := by
      funext i; cases p i <;> cases q i <;> rfl
    exact e.symm ▸ h
  rintro ⟨g,_,h⟩
  exact ⟨_,h⟩

variable {root : V}

def Reached (root : V) :=
  ∀ i, ∃ s, ArrowTransport.Walk (overlap R) root i s

theorem pinned (paths : Reached R root) (hp : Valid R p) (hq : Valid R q)
    (eq : p root = q root) : p = q := by
  funext i
  obtain ⟨s,w⟩ := paths i
  have h := (fits_iff_shift (relative R hp)).mp (relative R hq) root i s w
  rw [eq,Bool.xor_self] at h
  cases a : p i <;> cases b : q i <;> simp_all only [Bool.false_xor,Bool.true_xor,
    Bool.not_true,Bool.not_false,Bool.false_eq_true]

theorem two (paths : Reached R root) (hp : Valid R p) :
    Valid R q ↔ q = p ∨ q = flip p := by
  constructor
  · intro hq
    by_cases e : q root = p root
    · exact .inl (pinned R paths hq hp e)
    have inv : q root = flip p root := by
      unfold flip
      cases a : q root <;> cases b : p root <;> simp_all
    exact .inr (pinned R paths hq (opposite R hp) inv)
  rintro (rfl|rfl)
  · exact hp
  exact opposite R hp

/-- Choose ANY signed paths. Every successful orientation is either
their assignment or its global reverse, even before choosing a clock. -/
theorem route (paths : ∀ i, ArrowTransport.Walk (overlap R) root i (p i))
    (hq : Valid R q) : p = q ∨ p = flip q := by
  have eq (i : V) := (relative R hq).walk (paths i)
  cases h : q root with
  | false =>
    left
    funext i
    rw [← eq,h,Bool.false_xor]
  | true =>
    right
    funext i
    rw [← eq,h,Bool.true_xor]
    rfl

theorem criterion (paths : ∀ i, ArrowTransport.Walk (overlap R) root i (p i)) :
    (∃ q, Valid R q) ↔ NoOdd (overlap R) ∧ Acyclic (link R p) := by
  constructor
  · rintro ⟨q,h⟩
    refine ⟨necessary R h,?_⟩
    rcases route R paths h with e|e
    · rw [e]; exact h
    rw [e]; exact opposite R h
  exact fun h => ⟨p,h.2⟩

/-- A single acyclicity computation on the sign assignment obtained
by propagation actually detects both obstructions. -/
theorem execute [DecidableEq X] [∀ q, DecidableRel (link R q)]
    (xs : List X) (nd : xs.Nodup) (all : ∀ x, x ∈ xs)
    (paths : ∀ i, ArrowTransport.Walk (overlap R) root i (p i)) :
    (∃ q w, Plays (link R q) w) ↔ checkOrder (link R p) xs = true := by
  rw [checkOrder_iff _ all]
  constructor
  · rintro ⟨q,w,h⟩
    have valid : Valid R q := (plays_iff _ xs nd all).mp ⟨w,h⟩
    exact ((criterion R paths).mp ⟨q,valid⟩).2
  intro h
  exact ⟨p,(plays_iff _ xs nd all).mpr h⟩

end UHM.ArrowAssembly

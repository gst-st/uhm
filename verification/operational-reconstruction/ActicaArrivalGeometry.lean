import DynamicRefinement
set_option autoImplicit false

/-! First arrivals without synchronized clock origins. The construction
uses nonnegative passage times. A zero-time arc is allowed. -/
namespace UHM.Arrival
open OperationalNetwork OperationalNetwork.Refinement
variable {X : Type}

/-- Arbitrary launch origin per row and stable receiver offset per column. -/
def Fits (T : X → X → Int) (g : TimedNetwork X) : Prop :=
  ∃ s c : X → Int, ∀ x b, T x b = s x + c b + g.first x b

def detour (T : X → X → Int) (x y z : X) : Int :=
  T x y + T y z - T y y - T x z

def contrast (T : X → X → Int) (x y b c : X) : Int :=
  T x b - T y b - (T x c - T y c)

def loop (T : X → X → Int) (x y : X) := contrast T x y y x

def circuit (T : X → X → Int) (x y z : X) : Int :=
  T x y + T y z + T z x - T x x - T y y - T z z

variable {T U : X → X → Int} {g : TimedNetwork X}

theorem readings (h : Fits T g) (x y z : X) :
    detour T x y z = (g.first x y : Int) + g.first y z - g.first x z ∧
    loop T x y = (g.first x y : Int) + g.first y x ∧
    circuit T x y z = (g.first x y : Int) + g.first y z + g.first z x := by
  obtain ⟨s,c,t⟩ := h
  simp only [loop,contrast,circuit,detour,t,firstIdle]
  exact ⟨by omega,by omega,by omega⟩

theorem nonnegative (h : Fits T g) (x y z : X) : 0 ≤ detour T x y z := by
  rw [(readings h x y z).1]
  have := firstRelay g x y z
  omega

/-- A constructive realization. The synthesized links witness
compatibility, not identification of the actual network topology. -/
def complete (d : X → X → Nat) (idle : ∀ x, d x x = 0)
    (relay : ∀ x y z, d x z ≤ d x y + d y z) : TimedNetwork X where
  passage x y t := t = d x y
  first := d
  attained x y := ⟨1, .step (t := d x y) (y := y) rfl (.stay y)⟩
  minimal := by
    intro x y c n path
    induction path with
    | stay i => exact Nat.le_of_eq (idle i)
    | @step x y z t c n edge _ ih =>
      change t = d x y at edge
      rw [edge]
      exact Nat.le_trans (relay x y z) (Nat.add_le_add_left ih _)

/-- No metric is presumed on the event labels. Pick a reference row to
choose a representative of the unobservable clock differences. -/
theorem reconstruct (r : X) :
    (∃ g, Fits T g) ↔ ∀ x y z, 0 ≤ detour T x y z := by
  constructor
  · rintro ⟨g,h⟩
    exact nonnegative h
  intro h
  let d (x y : X) := (detour T r x y).toNat
  have val (x y : X) : (d x y : Int) = detour T r x y := Int.toNat_of_nonneg (h r x y)
  have idle (x : X) : d x x = 0 := by
    have e := val x x
    unfold detour at e
    omega
  have tri (x y z : X) : d x z ≤ d x y + d y z := by
    have a := val x y
    have b := val y z
    have c := val x z
    have t := h x y z
    unfold detour at *
    omega
  refine ⟨complete d idle tri, fun x => T x x - T r x, T r, ?_⟩
  intro x y
  change T x y = T x x - T r x + T r y + (d x y : Int)
  rw [val]
  unfold detour
  omega

/-- With one base point, paired loops and rooted oriented circuits
form a complete test for equality up to launch and receiver offsets. -/
theorem identify (r : X) :
    (∃ s c : X → Int, ∀ x b, U x b = T x b + s x + c b) ↔
    (∀ x, loop T r x = loop U r x) ∧
    (∀ x y, circuit T r x y = circuit U r x y) := by
  constructor
  · rintro ⟨s,c,e⟩
    constructor
    · intro x
      simp only [loop,contrast,e]
      omega
    · intro x y
      simp only [circuit,e]
      omega
  rintro ⟨l,h⟩
  refine ⟨fun x => U x x - T x x - (U r x - T r x),fun b => U r b - T r b,?_⟩
  intro x b
  dsimp only
  have a := h x b
  have t := l b
  unfold circuit at a
  unfold loop contrast at t
  omega

theorem predict (T : X → X → Int) (x y z : X) :
    contrast T x y y z = detour T x y z ∧
    detour T x y z = circuit T x y z - loop T x z := by
  unfold detour circuit loop contrast
  constructor <;> omega

/-- The two losses are exactly the excesses of two relays. -/
theorem deficit (T : X → X → Int) (x y b c : X) :
    loop T x y - contrast T x y b c = detour T x y b + detour T y x c := by
  unfold detour loop contrast
  omega

theorem upper (h : Fits T g) (x y b c : X) : contrast T x y b c ≤ loop T x y := by
  have := deficit T x y b c
  have := nonnegative h x y b
  have := nonnegative h y x c
  omega

theorem lower (h : Fits T g) (x y b c : X) :
    loop T x y ≤ contrast T x y b c + loop T y b + loop T x c := by
  have := deficit T x y b c
  have a := nonnegative h x b y
  have d := nonnegative h y c x
  unfold detour loop contrast at *
  omega

theorem geometry (h : Fits T g) (x y z : X) :
    loop T x x = 0 ∧ loop T x y = loop T y x ∧
    0 ≤ loop T x y ∧ loop T x z ≤ loop T x y + loop T y z := by
  have := nonnegative h x y z
  have := nonnegative h z y x
  have := nonnegative h x y x
  unfold detour loop contrast at *
  refine ⟨by omega,by omega,by omega,by omega⟩

end UHM.Arrival

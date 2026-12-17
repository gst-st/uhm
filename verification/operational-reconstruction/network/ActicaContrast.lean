import ActicaLocal
set_option autoImplicit false

/-!
Compare readings of the same counts in the two orientations. The
underlying counter need only be additive. Its response to padding
need not vanish. Reciprocity tests the resulting unit across ports.
-/
namespace OperationalNetwork.ActicaBalance
variable {f : Counts → Int}

def contrast (f : Counts → Int) (x : Counts) := f x - f (swap x)

theorem contrast_add (h : Additive f) : Additive (contrast f) := by
  intro x y
  unfold contrast
  rw [show swap (add x y) = add (swap x) (swap y) from rfl,h,h]
  omega

theorem contrast_stable (h : Additive f) : Stable (contrast f) := by
  intro x
  change contrast f (add x (1,1)) = _
  rw [contrast_add h]
  change contrast f x + (f (1,1) - f (1,1)) = _
  rw [Int.sub_self,Int.add_zero]

theorem contrast_calibration (h : Additive f) (x : Counts) :
    contrast f x = (f (1,0) - f (0,1)) * balance x :=
  calibration (contrast_add h) (contrast_stable h) x

theorem contrast_detects (h : Additive f) :
    Detects (contrast f) ↔ f (1,0) - f (0,1) ≠ 0 := by
  rw [detects_iff (contrast_add h) (contrast_stable h)]
  change f (1,0) - f (0,1) ≠ f (0,1) - f (1,0) ↔ _
  constructor <;> intro ne <;> omega

/-- The comparison retains precisely the original ability to detect
an exchange, even for a counter that also reports total population. -/
theorem contrast_preserves (h : Additive f) : Detects (contrast f) ↔ Detects f := by
  rw [contrast_detects h]
  constructor
  · intro ne
    exact ⟨(1,0),fun eq => ne (by change f (0,1) = f (1,0) at eq; rw [eq,Int.sub_self])⟩
  rintro ⟨x,ne⟩ zero
  have e := contrast_calibration h x
  rw [zero,Int.zero_mul,contrast] at e
  exact ne (Int.sub_eq_zero.mp e).symm

#print axioms contrast_add
#print axioms contrast_stable
#print axioms contrast_calibration
#print axioms contrast_detects
#print axioms contrast_preserves
end OperationalNetwork.ActicaBalance

namespace OperationalNetwork.Actica.Pairing
open ActicaBalance EchoSource
variable {A I : Type} [DecidableEq A] [DecidableEq I] {G : Arena A} {V : View G I}

theorem units (P : Pairing V) (F : Frame V) (k : I → Int) :
    (∀ a i j, k i * (P.menu F).run (G.rev a) (pulse j) i =
      k j * (P.menu F).run a (pulse i) j) ↔ ∀ i j, k i = k j := by
  constructor
  · intro same i j
    obtain ⟨a,live⟩ := P.reached F i j
    have eq := same a i j
    change k i * (P.menu F).run ((P.menu F).back a) (pulse j) i = _ at eq
    rw [P.reciprocal F a j i] at eq
    exact Int.eq_of_mul_eq_mul_right live eq
  intro same a i j
  rw [same i j]
  exact congrArg (k j * ·) (P.reciprocal F a j i)

omit [DecidableEq A] [DecidableEq I] in
def compared (P : Pairing V) (F : Frame V) (f : I → Counts → Int) (n : A → Nat) (i : I) :=
  contrast (f i) (P.counts n (F.rep i))

/-- The same test on actual populations transported by the raw action.
No choice of a representative preparation for each pulse is needed. -/
theorem measuredUnits (P : Pairing V) (F : Frame V) (f : I → Counts → Int)
    (h : ∀ i, Additive (f i)) :
    (∀ a i j n m, P.read F n = pulse j → P.read F m = pulse i →
      P.compared F f (place (G := G) (G.rev a) n) i =
        P.compared F f (place (G := G) a m) j) ↔
    ∀ i j, f i (1,0) - f i (0,1) = f j (1,0) - f j (0,1) := by
  let k := fun i => f i (1,0) - f i (0,1)
  have transfer (a : A) (i j : I) (n : A → Nat) (start : P.read F n = pulse j) :
      P.compared F f (place (G := G) a n) i = k i * (P.menu F).run a (pulse j) i := by
    rw [compared,contrast_calibration (h i)]
    change k i * P.read F (place (G := G) a n) i = _
    rw [P.records,start]
    rfl
  rw [← P.units F k]
  constructor
  · intro all a i j
    obtain ⟨n,hn⟩ := P.prepares F (pulse j)
    obtain ⟨m,hm⟩ := P.prepares F (pulse i)
    rw [← transfer _ _ _ _ hn,← transfer _ _ _ _ hm]
    exact all a i j n m hn hm
  intro same a i j n m hn hm
  rw [transfer _ _ _ _ hn,transfer _ _ _ _ hm,same]

#print axioms units
#print axioms measuredUnits
end OperationalNetwork.Actica.Pairing

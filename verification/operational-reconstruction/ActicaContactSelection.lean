import ActicaContactCalibration
set_option autoImplicit false

/-! Exact classification of independent, fully observable contact
assignments. The calibration must survive ALL the available runs. -/
namespace UHM.ContactMeter
open MathFoundations.Autogeny ActionDynamics ActionObservation ActionReflection
open OperationalNetwork WordResponse ContactBalance RouteGrid

def Universal (m k c b : Int) (xs : List Int) :=
  ∀ t, Finish step (start b xs) t → Measured m k c t ∧ Whole m k c t

variable {m k c b : Int} {xs : List Int} {t : Plan}

theorem prepared (e : Finish step (start b xs) t) :
    Measured m k c t ↔ Fit m k c (2*b+xs.sum) := by
  have mass : t.left + t.right = 2*b + xs.sum := by
    simpa only [start,Int.two_mul] using (endpoint e).1
  rw [calibration,mass]

theorem allOutcomes :
    Universal m k c b xs ↔ Fit m k c (2*b+xs.sum) ∧ Grid c xs := by
  constructor
  · intro h
    obtain ⟨s,f⟩ := progress step wellFounded offer (start b xs)
    refine ⟨(prepared f).mp (h s f).1,fun d r => ?_⟩
    obtain ⟨u,g,rfl⟩ := (exactRange b xs d).mpr r
    obtain ⟨a,z⟩ := h u g
    exact (wholeIff (calibration.mp a)).mp z
  · rintro ⟨fit,ok⟩ s e
    have u := (prepared e).mpr fit
    exact ⟨u,(wholeIff (calibration.mp u)).mpr
      (ok _ ((exactRange b xs _).mp ⟨s,e,rfl⟩))⟩

/-- In particular, simultaneous independent choices cannot be made
arbitrarily fine while keeping an exact common integer meter. -/
theorem classify (pos : 0 < c) (base : 0 ≤ b) (p : Positive xs) :
    Universal m k c b xs ↔ Fit m k c (2*b+xs.sum) ∧ Shape c xs := by
  rw [allOutcomes]
  exact and_congr_right fun fit => rigidity pos p (by have := reserve fit pos;omega)

theorem terminal (pos : 0 < c) (base : 0 ≤ b) (p : Positive xs)
    (valid : Universal m k c b xs) (e : Finish step (start b xs) t) :
    ∃ h, 2*(t.left-t.right) = c*h ∧
      (∀ w, raw m k t w = c*ResponseChoice.q 6 4 h w) ∧
      (GeometrySymmetry.counter h).Valid ∧
      (GeometrySymmetry.Observable (GeometrySymmetry.counter h) ↔
        Invariant (device m k) (initial t) turn) ∧
      sq (raw m k t) cross = c*(24+2*h) := by
  obtain ⟨l,r⟩ := nonnegative e.1 p base base
  obtain ⟨f,g⟩ := valid _ e
  rw [symmetry]
  exact bridge (calibration.mp f) pos l r g

/-- Prediction in raw units, also for runs outside the common grid.
It is deduced from the internal allocation, without querying the mixed pulse. -/
theorem heldOut (p : Measured m k c t) :
    sq (raw m k t) cross = 24*c + 4*(t.left-t.right) := by
  have e := calibration.mp p
  rw [sq,effect,formula e,formula e,
    show (ResponseChoice.pos (cross++cross)).2.1*(ResponseChoice.pos (cross++cross)).2.2 = 4 by decide,
    show (ResponseChoice.pos cross).2.1*(ResponseChoice.pos cross).2.2 = 1 by decide,
    show ResponseChoice.q 6 4 0 (cross++cross) = 48 by decide,
    show ResponseChoice.q 6 4 0 cross = 12 by decide]
  omega

/-- Breaking vanishes exactly when the two contacts are resolved in
opposite directions. The same first event has two different futures. -/
theorem twoGrants (m k b g : Int) (p : 0 < g) (i j : Bool) :
    let root := start b [g,g]
    let mid := grant i root
    let last := grant j mid
    Invariant (device m k) (initial root) turn ∧
    ¬ Invariant (device m k) (initial mid) turn ∧
    Finish step root last ∧ (Invariant (device m k) (initial last) turn ↔ i ≠ j) := by
  dsimp only
  refine ⟨(symmetry _ _ _).mpr rfl,?_,⟨.next ⟨by simp [start],i,rfl⟩
    (.next ⟨by cases i <;> simp [start,grant],j,rfl⟩ (.here _)),
      (halt _).mpr (by cases i <;> cases j <;> rfl)⟩,?_⟩
  · rw [symmetry]
    cases i <;> simp only [grant,start,Bool.false_eq_true,↓reduceIte] <;> omega
  · rw [symmetry]
    cases i <;> cases j <;> simp [grant,start] <;> omega

end UHM.ContactMeter

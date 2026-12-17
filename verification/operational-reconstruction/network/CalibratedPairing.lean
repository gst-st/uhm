import DistinctionDynamics

/-!
Binary calibration on the actual domain of a partial matching. A probe has
no reading at the formal port. Neither coverage of every pair of sites nor
a finite address or probe set is assumed.
-/
set_option autoImplicit false
namespace OperationalNetwork.CalibratedPairing

universe u
variable {X : Type} {P : Pairing X} {I : Type u}

abbrev Site (P : Pairing X) := {x : X // x ≠ P.hole}

variable (p : Site P → I → Bool)

/-- Joint separation, even when no individual probe separates all sites. -/
def Separates : Prop :=
  ∀ x y : Site P, (∀ i, p x i = p y i) → x = y

/-- Each probe's binary partition is preserved on visible edges of one colour. -/
def Preserves : Prop :=
  ∀ a (x y z w : Site P), P.move a x.val = y.val → P.move a z.val = w.val →
    ∀ i, p x i = p z i → p y i = p w i

/-- Compare only two measured edges, never their fictitious completion. -/
def Uniform : Prop :=
  ∀ a (x y z w : Site P), P.move a x.val = y.val → P.move a z.val = w.val →
    ∀ i, (p x i ^^ p y i) = (p z i ^^ p w i)

private theorem reverseEdge {a : X} {x y : Site P}
    (e : P.move a x.val = y.val) : P.move a y.val = x.val := by
  rw [← e, P.undo]

/-- A pointwise partition test suffices, since every observed edge reverses. -/
theorem preserves_iff_uniform : Preserves p ↔ Uniform p := by
  have bit : ∀ x y z w : Bool, (x = z ↔ y = w) ↔ (x ^^ y) = (z ^^ w) := by decide
  constructor
  · intro h a x y z w xy zw i
    exact (bit _ _ _ _).mp ⟨h a x y z w xy zw i,
      h a y x w z (reverseEdge xy) (reverseEdge zw) i⟩
  · intro h a x y z w xy zw i
    exact ((bit _ _ _ _).mpr (h a x y z w xy zw i)).mp

/-- The index a ranges over colours (including idle), never over readings. -/
def Reads (d : X → I → Bool) : Prop :=
  ∀ a (x y : Site P), P.move a x.val = y.val → ∀ i, p y i = (p x i ^^ d a i)

def Extension (F d : X → I → Bool) : Prop :=
  (∀ (x : Site P) i, F x.val i = p x i) ∧
  (∀ a x i, F (P.move a x) i = (F x i ^^ d a i))

private def cross (a : X) (x : Site P) (h : x.val ≠ a) : Site P :=
  ⟨P.move a x.val, fun e => h (P.miss.mp e)⟩

variable [DecidableEq X]

/-- Two distinct real sites provide a reference edge for every colour. -/
private theorem reference (u v : Site P) (uv : u.val ≠ v.val) :
    ∃ r : X → Site P, ∀ a, (r a).val ≠ a := by
  refine ⟨fun a => if u.val = a then v else u, fun a => ?_⟩
  by_cases e : u.val = a
  · simp only [ite_eq_left e]
    exact fun h => uv (e.trans h.symm)
  · simp only [ite_eq_right e]
    exact e

omit [DecidableEq X] in
private theorem calibrate (unif : Uniform p) (r : X → Site P)
    (hr : ∀ a, (r a).val ≠ a) : ∃ d, Reads p d := by
  let s := fun a => cross a (r a) (hr a)
  refine ⟨fun a i => p (r a) i ^^ p (s a) i, ?_⟩
  intro a x y xy i
  change p y i = (p x i ^^ (p (r a) i ^^ p (s a) i))
  rw [← unif a x y (r a) (s a) xy rfl i]
  exact (show ∀ x y : Bool, y = (x ^^ (x ^^ y)) by decide) _ _

variable {p} {d : X → I → Bool}

/-- Candidate for the missing code, reconstructed separately for each colour. -/
def missing (p : Site P → I → Bool) (d : X → I → Bool) (a : Site P) (i : I) :=
  p a i ^^ d a.val i

/-- A candidate missing code cannot already name a real site. -/
theorem absent (sep : Separates p) (obs : Reads p d) (r : X → Site P)
    (hr : ∀ a, (r a).val ≠ a) (a z : Site P) :
    ¬ (∀ i, p z i = missing p d a i) := by
  intro matchCode
  by_cases e : z.val = a.val
  · have same : z = a := Subtype.ext e
    subst z
    let x := r a.val
    let y := cross a.val x (hr a.val)
    have eq : y = x := by
      apply sep
      intro i
      rw [obs a.val x y rfl i]
      exact (show ∀ u v w : Bool, u = (u ^^ w) → (v ^^ w) = v by decide) _ _ _ (matchCode i)
    exact a.property (P.fixed (congrArg Subtype.val eq))
  · let y := cross a.val z e
    have eq : y = a := by
      apply sep
      intro i
      rw [obs a.val z y rfl i, matchCode i]
      exact (show ∀ u v : Bool, ((u ^^ v) ^^ v) = u by decide) _ _
    have h : P.move a.val z.val = a.val := congrArg Subtype.val eq
    have hh := congrArg (P.move a.val) h
    rw [P.undo, P.self] at hh
    exact z.property hh

/-- The walk b,a,b from a would exhibit a visible missing code unless its
second step ends at b. The first two steps then equate the two candidates. -/
theorem common (sep : Separates p) (obs : Reads p d) (r : X → Site P)
    (hr : ∀ a, (r a).val ≠ a) (a b : Site P) (i : I) :
    missing p d a i = missing p d b i := by
  by_cases e : a.val = b.val
  · rw [show a = b from Subtype.ext e]
  let x := cross b.val a e
  have hx : x.val ≠ a.val := fun h => b.property (P.fixed h)
  let y := cross a.val x hx
  have eq (j : I) : (p y j ^^ d b.val j) = missing p d a j := by
    rw [obs a.val x y rfl j, obs b.val a x rfl j]
    exact (show ∀ u v w : Bool, (((u ^^ w) ^^ v) ^^ w) = (u ^^ v) by decide) _ _ _
  have yb : y = b := by
    by_cases h : y.val = b.val
    · exact Subtype.ext h
    · let z := cross b.val y h
      exact False.elim (absent sep obs r hr a z
        (fun j => (obs b.val y z rfl j).trans (eq j)))
  exact (eq i).symm.trans (congrArg (fun t => p t i ^^ d b.val i) yb)

private def fill (p : Site P → I → Bool) (d : X → I → Bool) (u : Site P)
    (x : X) : I → Bool :=
  if e : x = P.hole then missing p d u else p ⟨x,e⟩

private theorem fill_at (u : Site P) (i : I) :
    fill p d u P.hole i = missing p d u i := by simp [fill]

private theorem fill_on (u x : Site P) (i : I) :
    fill p d u x.val i = p x i := by simp [fill, x.property]

private theorem fill_extends (sep : Separates p) (obs : Reads p d) (r : X → Site P)
    (hr : ∀ a, (r a).val ≠ a) (u : Site P) : Extension p (fill p d u) d := by
  refine ⟨fill_on u, ?_⟩
  intro a x i
  by_cases ha : a = P.hole
  · subst a
    rw [P.idle]
    exact (show ∀ v w b : Bool, v = (v ^^ b) → w = (w ^^ b) by decide) _ _ _
      (obs P.hole u u (P.idle _) i)
  let A : Site P := ⟨a, ha⟩
  by_cases hx : x = P.hole
  · subst x
    rw [P.start, fill_at, common sep obs r hr u A]
    exact (fill_on u A i).trans
      ((show ∀ v b : Bool, v = ((v ^^ b) ^^ b) by decide) _ _)
  let V : Site P := ⟨x, hx⟩
  by_cases e : x = a
  · subst x
    rw [P.self, fill_at, common sep obs r hr u A]
    exact congrArg (fun v => v ^^ d a i) (fill_on u A i).symm
  let W := cross a V e
  exact (fill_on u W i).trans ((obs a V W rfl i).trans
    (congrArg (fun v => v ^^ d a i) (fill_on u V i).symm))

private theorem fill_injective (sep : Separates p) (obs : Reads p d) (r : X → Site P)
    (hr : ∀ a, (r a).val ≠ a) (u : Site P) (x y : X)
    (h : ∀ i, fill p d u x i = fill p d u y i) : x = y := by
  by_cases hx : x = P.hole
  · by_cases hy : y = P.hole
    · exact hx.trans hy.symm
    · subst x
      let V : Site P := ⟨y, hy⟩
      exact False.elim (absent sep obs r hr u V (fun i =>
        (fill_on u V i).symm.trans ((h i).symm.trans (fill_at u i))))
  let U : Site P := ⟨x, hx⟩
  by_cases hy : y = P.hole
  · subst y
    exact False.elim (absent sep obs r hr u U (fun i =>
      (fill_on u U i).symm.trans ((h i).trans (fill_at u i))))
  let V : Site P := ⟨y, hy⟩
  exact congrArg Subtype.val (sep U V (fun i =>
    (fill_on u U i).symm.trans ((h i).trans (fill_on u V i))))

/-- Uniqueness of the completed readings and colour changes follows already
from the measured edges and the involutions, without separation. -/
theorem uniqueExtension {F G e : X → I → Bool} (u v : Site P) (uv : u.val ≠ v.val)
    (hF : Extension p F d) (hG : Extension p G e) : F = G ∧ d = e := by
  obtain ⟨r, hr⟩ := reference u v uv
  have de : d = e := by
    funext a i
    let s := cross a (r a) (hr a)
    have eq : (p (r a) i ^^ d a i) = (p (r a) i ^^ e a i) := by
      calc
        _ = F s.val i := by rw [← hF.1 (r a) i]; exact (hF.2 _ _ _).symm
        _ = G s.val i := (hF.1 s i).trans (hG.1 s i).symm
        _ = _ := by rw [← hG.1 (r a) i]; exact hG.2 _ _ _
    exact (show ∀ x y z : Bool, (x ^^ y) = (x ^^ z) → y = z by decide) _ _ _ eq
  refine ⟨?_, de⟩
  funext x i
  by_cases hx : x = P.hole
  · rw [hx, ← P.self u.val, hF.2, hG.2, hF.1 u, hG.1 u, de]
  · exact (hF.1 ⟨x,hx⟩ i).trans (hG.1 ⟨x,hx⟩ i).symm

/-- With two real ports there is exactly one extension, jointly separating
even at the missing site. Its missing value is computed from any colour. -/
theorem completion (u v : Site P) (uv : u.val ≠ v.val)
    (sep : Separates p) (unif : Uniform p) :
    ∃ F d, Extension p F d ∧
      (∀ x y, (∀ i, F x i = F y i) → x = y) ∧
      (∀ (a : Site P) i, F P.hole i = missing p d a i) ∧
      (∀ G e, Extension p G e → F = G ∧ d = e) := by
  obtain ⟨r, hr⟩ := reference u v uv
  obtain ⟨d, obs⟩ := calibrate p unif r hr
  have ext := fill_extends sep obs r hr u
  exact ⟨fill p d u, d, ext, fill_injective sep obs r hr u,
    fun a i => (fill_at u i).trans (common sep obs r hr u a i),
    fun _ _ h => uniqueExtension u v uv ext h⟩

omit [DecidableEq X] in
/-- The only candidate for a composed colour acts by the sum of the
calibrated changes. This calculation uses the derived extension. -/
theorem addChanges {F : X → I → Bool} (h : Extension p F d) (a b : X) (i : I) :
    d (P.move a b) i = (d b i ^^ d a i) := by
  have eq := h.2 (P.move a b) P.hole i
  have eb := h.2 b P.hole i
  rw [P.start] at eb
  rw [P.start, h.2, eb] at eq
  exact (show ∀ w x y z : Bool,
    ((w ^^ x) ^^ y) = (w ^^ z) → z = (x ^^ y) by decide) _ _ _ _ eq

/-- Every pair of different active colours supplies its own two real
reference sites. Degenerate alphabets need no extra existence hypothesis. -/
theorem visibleLaw (sep : Separates p) (unif : Uniform p) : P.VisibleLaw := by
  apply P.law_iff.mpr
  intro a b x
  by_cases ha : a = P.hole
  · rw [ha, P.idle, P.idle]
  by_cases hb : b = P.hole
  · rw [hb, P.idle, P.start]
  by_cases hab : a = b
  · rw [hab, P.undo, P.self, P.idle]
  obtain ⟨F, d, ext, inj, _, _⟩ := completion ⟨a,ha⟩ ⟨b,hb⟩ hab sep unif
  apply inj
  intro i
  rw [ext.2, ext.2, ext.2, addChanges ext]
  exact (show ∀ v u w : Bool, ((v ^^ u) ^^ w) = (v ^^ (u ^^ w)) by decide) _ _ _

theorem visibleLaw_of_preserves (sep : Separates p) (pres : Preserves p) :
    P.VisibleLaw :=
  visibleLaw sep ((preserves_iff_uniform p).mp pres)

/-- With a separating family and at least two real sites, calibration
is equivalent to a purely local condition on the measured partitions. -/
theorem preserves_iff_extension (u v : Site P) (uv : u.val ≠ v.val)
    (sep : Separates p) : Preserves p ↔ ∃ F d, Extension p F d := by
  constructor
  · intro pres
    obtain ⟨F, d, ext, _⟩ := completion u v uv sep ((preserves_iff_uniform p).mp pres)
    exact ⟨F,d,ext⟩
  · rintro ⟨F,d,ext⟩ a x y z w xy zw i xz
    rw [← ext.1 y, ← ext.1 w, ← xy, ← zw, ext.2, ext.2, ext.1 x, ext.1 z, xz]

/-- The nonclosing schedule already fails at the level of the single-step
partition test, no matter how many binary channels are supplied. -/
theorem scheduleImpossible (q : Site Pairing.schedule → I → Bool) (sep : Separates q) :
    ¬ Preserves q :=
  fun pres => Pairing.scheduleFails (visibleLaw_of_preserves sep pres)

#print axioms preserves_iff_uniform
#print axioms completion
#print axioms addChanges
#print axioms visibleLaw_of_preserves
#print axioms preserves_iff_extension
#print axioms scheduleImpossible

end OperationalNetwork.CalibratedPairing

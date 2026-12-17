import DistinctionDynamics
set_option autoImplicit false

/-!
Coefficient transport for two ports of the observed pairing.

The input is a family of environment marks indexed by *pairs* of visible
sites, equipped with their overlap. For a Schur channel these marks can be
unit Gram vectors. Only the fact that full overlap identifies marks on this
family is used. The scalar u denotes full overlap, so coefficients may be
in scaled integer units. Complete positivity and a rate parametrization are
separate questions. The missing site is not assumed on either input port.
-/
namespace FusionNoise
open OperationalNetwork

variable {X E S : Type} (P : Pairing X)

abbrev Site := {x : X // x ≠ P.hole}
abbrev Ports := Site P × Site P

def fuse (p : Ports P) : X := P.move p.1.val p.2.val

/-- Equal fused addresses retain full mutual coherence. The first port
    with the second held fixed behaves like the one-port instrument. -/
structure Compatible (u : S) (C : Site P → Site P → S) (B : E → E → S)
    (v : Ports P → E) : Prop where
  noLeak : ∀ p q, fuse P p = fuse P q → B (v p) (v q) = u
  first : ∀ a a' b, B (v (a, b)) (v (a', b)) = C a a'

/-- The pair's mark depends only on the fused address. Its overlap on
    *all* addresses is normalized, translation invariant and extends C. -/
structure Extension (u : S) (C : Site P → Site P → S) (B : E → E → S)
    (v : Ports P → E) (w : X → E) : Prop where
  pullsBack : ∀ p, v p = w (fuse P p)
  unit : ∀ x, B (w x) (w x) = u
  invariant : ∀ x y a, B (w (P.move a x)) (w (P.move a y)) = B (w x) (w y)
  restricts : ∀ a a' : Site P, B (w a.val) (w a'.val) = C a a'

private def shift (a : Site P) (x : X) (h : a.val ≠ x) : Site P :=
  ⟨P.move a.val x, fun e => h (P.miss.mp e).symm⟩

variable [DecidableEq X]

/-- Construct one simultaneous representative for each fused address,
    including the hole, by alternating between two visible sites. -/
theorem realization (room : P.Room) :
    ∃ r : X → Ports P, ∀ x, fuse P (r x) = x := by
  obtain ⟨a, ha, _⟩ := room P.hole P.hole
  obtain ⟨b, hb, hba, _⟩ := room a a
  let other : ∀ x : X, {i : Site P // i.val ≠ x} := fun x =>
    if e : a = x then ⟨⟨b, hb⟩, e ▸ hba⟩ else ⟨⟨a, ha⟩, e⟩
  exact ⟨fun x => ((other x).val, shift P (other x).val x (other x).property),
    fun x => P.undo (other x).val.val x⟩

/-- Calibrating just the first port at each fixed spectator transports
    every overlap to a comparison with the hole. Both comparisons are made
    with visible input letters, even when either output is the hole. -/
theorem difference (law : P.VisibleLaw) (room : P.Room) (K : X → X → S)
    (C : Site P → Site P → S)
    (fixed : ∀ a a' b : Site P, K (fuse P (a,b)) (fuse P (a',b)) = C a a')
    (x y : X) : K x y = K P.hole (P.move x y) := by
  obtain ⟨i, hi, hx, hd⟩ := room x (P.move x y)
  let a : Site P := ⟨i,hi⟩
  let c := shift P a (P.move x y) hd
  have h := (fixed a c (shift P a x hx)).trans (fixed a c a).symm
  simp only [fuse, c, shift] at h
  rw [P.undo, P.cancelBoth law, P.comm law (P.move x y) x, P.undo,
      P.self, P.comm law _ a.val, P.undo] at h
  exact h

variable {u : S} {C : Site P → Site P → S} {B : E → E → S}
  {v : Ports P → E} {w : X → E}

theorem reconstruct (law : P.VisibleLaw) (room : P.Room)
    (obs : Compatible P u C B v)
    (separates : ∀ p q, B (v p) (v q) = u → v p = v q) :
    ∃ w, Extension P u C B v w := by
  obtain ⟨r, hr⟩ := realization P room
  let W := fun x => v (r x)
  have desc (p) : v p = W (fuse P p) :=
    separates p _ (obs.noLeak p _ (hr (fuse P p)).symm)
  let K := fun x y => B (W x) (W y)
  have fixed (a a' b : Site P) : K (fuse P (a,b)) (fuse P (a',b)) = C a a' := by
    dsimp only [K]
    rw [← desc, ← desc]
    exact obs.first a a' b
  have inv (x y a : X) : K (P.move a x) (P.move a y) = K x y := by
    rw [difference P law room K C fixed, P.cancelBoth law, ← difference P law room K C fixed x y]
  refine ⟨W, desc, fun _ => obs.noLeak _ _ rfl, inv, ?_⟩
  intro a a'
  have eq := fixed a a' a
  simp only [fuse, P.comm law a'.val a.val] at eq
  exact (inv a.val a'.val a.val).symm.trans eq

variable {P}

theorem Extension.compatible (h : Extension P u C B v w) (law : P.VisibleLaw) :
    Compatible P u C B v where
  noLeak p q same := by rw [h.pullsBack, h.pullsBack q, same, h.unit]
  first a a' b := by
    rw [h.pullsBack, h.pullsBack (a', b)]
    simp only [fuse, P.comm law a.val b.val, P.comm law a'.val b.val]
    exact (h.invariant _ _ b.val).trans (h.restricts a a')

variable (P)

theorem extension_iff (law : P.VisibleLaw) (room : P.Room)
    (separates : ∀ p q, B (v p) (v q) = u → v p = v q) :
    Compatible P u C B v ↔ ∃ w, Extension P u C B v w :=
  ⟨fun obs => reconstruct P law room obs separates, fun ⟨_, h⟩ => h.compatible law⟩

variable {P}
omit [DecidableEq X] in
theorem Extension.difference (h : Extension P u C B v w) (x y : X) :
    B (w x) (w y) = B (w P.hole) (w (P.move x y)) := by
  have eq := (h.invariant x y x).symm
  rwa [P.self] at eq

omit [DecidableEq X] in
/-- The one-port readings fix *all* overlaps, including those involving
    the hole, independently of the space or realization of the marks. -/
theorem Extension.coefficient (h : Extension P u C B v w)
    (x y : X) (a b : Site P) (same : P.move x y = P.move a.val b.val) :
    B (w x) (w y) = C a b := by
  rw [h.difference, same, ← h.difference, h.restricts]

omit [DecidableEq X] in
/-- No further calibration on the second port is needed. -/
theorem Extension.second (h : Extension P u C B v w) (a b b' : Site P) :
    B (v (a,b)) (v (a,b')) = C b b' := by
  rw [h.pullsBack, h.pullsBack (a,b')]
  exact (h.invariant _ _ a.val).trans (h.restricts b b')

theorem Extension.unique (room : P.Room) {z : X → E}
    (h : Extension P u C B v w) (g : Extension P u C B v z) (x : X) : w x = z x := by
  obtain ⟨r,hr⟩ := realization P room
  have eq := (h.pullsBack (r x)).symm.trans (g.pullsBack (r x))
  simpa only [hr] using eq

omit [DecidableEq X] in
/-- Independent identical noise before fusion squares the one-port
    coefficient on the coherence between (a,a) and (b,b), which fuse alike. -/
theorem independent_square [Mul S] [One S] (obs : Compatible P 1 C B v)
    (indep : ∀ a b a' b', B (v (a,b)) (v (a',b')) = C a a' * C b b')
    (a b : Site P) : C a b * C a b = 1 := by
  rw [← indep]
  exact obs.noLeak _ _ (by simp [fuse, P.self])

omit [DecidableEq X] in
/-- Nonnegative rational contractions p/q in integer units:
    the two-port reading is in units of 1/q². -/
theorem independent_no_decay (p : Site P → Site P → Nat) (q : Nat)
    (overlap : Ports P → Ports P → Nat)
    (noLeak : ∀ u v, fuse P u = fuse P v → overlap u v = q * q)
    (indep : ∀ a b a' b', overlap (a,b) (a',b') = p a a' * p b b')
    (a b : Site P) : p a b = q := by
  apply Nat.mul_self_inj.mp
  rw [← indep]
  exact noLeak _ _ (by simp [fuse, P.self])

theorem binary_iff {C : Site Pairing.binary → Site Pairing.binary → S}
    {v : Ports Pairing.binary → E}
    (sep : ∀ p q, B (v p) (v q) = u → v p = v q) :
    Compatible Pairing.binary u C B v ↔ ∃ w, Extension Pairing.binary u C B v w :=
  extension_iff _ Pairing.binaryLaw Pairing.binaryRoom sep

end FusionNoise

namespace FusionNoise
open OperationalNetwork

variable {X : Type} [DecidableEq X] (P : Pairing X)

/-- Classical realization before averaging. The two ports carry local
sign bits. A fused pair has a sign determined by its visible result alone.
The common character and the two constant offsets are derived. -/
theorem sharedCharacter (law : P.VisibleLaw) (room : P.Room)
    (p q : Site P → Bool) (w : X → Bool) :
    (∀ a b, (p a ^^ q b) = w (P.move a.val b.val)) ↔
    ∃ (χ : X → Bool) (l r : Bool),
      (∀ a b, χ (P.move a b) = (χ a ^^ χ b)) ∧
      (∀ a : Site P, p a = (l ^^ χ a.val)) ∧
      (∀ b : Site P, q b = (r ^^ χ b.val)) ∧
      (∀ x, w x = (l ^^ r ^^ χ x)) := by
  constructor
  · intro h
    let χ (x : X) := w x ^^ w P.hole
    have diag (x : Site P) : (p x ^^ q x) = w P.hole := by
      rw [h, P.self]
    have diff (x y : Site P) : χ (P.move x.val y.val) = (p x ^^ p y) := by
      unfold χ
      rw [← h, ← diag y]
      cases p x <;> cases p y <;> cases q y <;> rfl
    have lin (a b : X) : χ (P.move a b) = (χ a ^^ χ b) := by
      obtain ⟨x, hx, hxa, hxab⟩ := room a (P.move a b)
      let u : Site P := ⟨x, hx⟩
      let v : Site P := ⟨P.move x a, fun e => hxa (P.miss.mp e).symm⟩
      let z : Site P := ⟨P.move x (P.move a b), fun e => hxab (P.miss.mp e).symm⟩
      have uv := diff u v
      have uz := diff u z
      have vz := diff v z
      dsimp only [u, v, z] at uv uz vz
      rw [P.undo] at uv uz
      rw [P.cancelBoth law, P.undo] at vz
      rw [uz, uv, vz]
      exact (show ∀ f g k : Bool, (f ^^ k) = ((f ^^ g) ^^ (g ^^ k)) by decide) _ _ _
    obtain ⟨x, hx, _⟩ := room P.hole P.hole
    let u : Site P := ⟨x, hx⟩
    let l := p u ^^ χ x
    have off (a : Site P) : p a = (l ^^ χ a.val) := by
      have e := diff u a
      rw [lin] at e
      unfold l
      exact (show ∀ i j m n : Bool, (m ^^ n) = (i ^^ j) → j = (i ^^ m ^^ n)
        by decide) _ _ _ _ e
    refine ⟨χ, l, l ^^ w P.hole, lin, off, ?_, ?_⟩
    · intro b
      have d := diag b
      rw [off] at d
      exact (show ∀ i j m n : Bool, (i ^^ j ^^ m) = n → m = (i ^^ n ^^ j)
        by decide) _ _ _ _ d
    · intro y
      exact (show ∀ i j m : Bool, i = (j ^^ (j ^^ m) ^^ (i ^^ m)) by decide) _ _ _
  · rintro ⟨χ, l, r, lin, left, right, result⟩ a b
    rw [left, right, result, lin]
    exact (show ∀ i j m n : Bool, ((i ^^ m) ^^ (j ^^ n)) = (i ^^ j ^^ (m ^^ n))
      by decide) _ _ _ _

end FusionNoise

import Std

/-!
Recover composition from observable two-step walks.  No address addition,
associativity, or physical preparation at the auxiliary label is assumed.
-/
set_option autoImplicit false
namespace OperationalNetwork

/-- Each non-idle colour pairs the visible ports except for its namesake.
Adjoining a formal port at the hole gives an involution. Different colours
cannot connect the same ordered pair. The finite case is a near-factorization. -/
structure Pairing (X : Type) where
  hole : X
  move : X → X → X
  idle : ∀ x, move hole x = x
  start : ∀ a, move a hole = a
  undo : ∀ a x, move a (move a x) = x
  unique : ∀ {a b x}, move a x = move b x → a = b

namespace Pairing
variable {X : Type} (P : Pairing X)

theorem self (a : X) : P.move a a = P.hole := by
  simpa only [P.start] using P.undo a P.hole

theorem miss {a x : X} : P.move a x = P.hole ↔ x = a := by
  constructor
  · intro h
    rw [← P.undo a x, h, P.start]
  · intro h
    exact h ▸ P.self a

theorem fixed {a x : X} : P.move a x = x → a = P.hole :=
  fun h => P.unique (h.trans (P.idle x).symm)

/-- A laboratory checks the same closing colour c on all visible walks.
In particular no walk through the formal port supplies evidence. -/
def Closes (a b c : X) : Prop :=
  ∀ x, x ≠ P.hole → P.move a x ≠ P.hole → P.move b (P.move a x) ≠ P.hole →
    P.move b (P.move a x) = P.move c x

def VisibleLaw : Prop := ∀ a b, ∃ c, P.Closes a b c

theorem reverse {a b c : X} (h : P.Closes a b c) : P.Closes b a c := by
  intro x hx hy hz
  have e := h (P.move a (P.move b x)) hz (by rwa [P.undo]) (by rwa [P.undo, P.undo])
  rw [P.undo, P.undo] at e
  exact ((P.undo c _).symm.trans (congrArg (P.move c) e.symm))

variable [DecidableEq X]

/-- Starting at b witnesses a real triangle, so closure cannot be vacuous.
If the walk starting at c were visible, its closing edge would end at the
formal port. Its missing second leg thus identifies c. -/
theorem closingColour {a b c : X} (ha : a ≠ P.hole) (hb : b ≠ P.hole)
    (hab : a ≠ b) (h : P.Closes a b c) : c = P.move a b := by
  have hd : P.move a b ≠ P.hole := fun e => hab ((P.miss.mp e).symm)
  have he : P.move b (P.move a b) ≠ P.hole := fun e => ha (P.fixed (P.miss.mp e))
  have w := h b hb hd he
  have hc : c ≠ P.hole := by
    intro e
    rw [e, P.idle] at w
    have t := congrArg (P.move b) w
    rw [P.undo, P.self] at t
    exact hd t
  have hca : c ≠ a := by
    intro e
    rw [e] at w
    exact hb (P.fixed w)
  have eq : P.move a c = b := by
    by_cases g : P.move a c = b
    · exact g
    · have hz : P.move b (P.move a c) ≠ P.hole := fun e => g (P.miss.mp e)
      exact False.elim (hz ((h c hc (fun e => hca (P.miss.mp e)) hz).trans (P.self c)))
  rw [← eq, P.undo]

theorem comm (law : P.VisibleLaw) (a b : X) : P.move a b = P.move b a := by
  by_cases ha : a = P.hole
  · rw [ha, P.idle, P.start]
  by_cases hb : b = P.hole
  · rw [hb, P.idle, P.start]
  by_cases hab : a = b
  · rw [hab]
  obtain ⟨c, h⟩ := law a b
  exact (P.closingColour ha hb hab h).symm.trans
    (P.closingColour hb ha (Ne.symm hab) (P.reverse h))

theorem assoc (law : P.VisibleLaw) (a b x : X) :
    P.move a (P.move b x) = P.move (P.move a b) x := by
  by_cases ha : a = P.hole
  · rw [ha, P.idle, P.idle]
  by_cases hb : b = P.hole
  · rw [hb, P.idle, P.start]
  by_cases hab : a = b
  · rw [hab, P.undo, P.self, P.idle]
  obtain ⟨c, h⟩ := law b a
  have ec := P.closingColour ha hb hab (P.reverse h)
  by_cases hx : x = P.hole
  · rw [hx, P.start, P.start]
  by_cases hy : P.move b x = P.hole
  · rw [hy, P.start, P.miss.mp hy, P.comm law (P.move a b) b, P.comm law a b, P.undo]
  by_cases hz : P.move a (P.move b x) = P.hole
  · have t := congrArg (P.move b) (P.miss.mp hz)
    rw [P.undo, P.comm law b a] at t
    rw [hz, t, P.self]
  rw [h x hx hy hz, ec]

theorem law_iff : P.VisibleLaw ↔
    ∀ a b x, P.move a (P.move b x) = P.move (P.move a b) x := by
  refine ⟨P.assoc, ?_⟩
  intro h a b
  exact ⟨P.move b a, fun x _ _ _ => h b a x⟩

/-- A simultaneous update T may relabel differences, but must not split
one difference into two. The criterion includes irreversible updates. -/
def Descends (T : X → X) : Prop :=
  ∀ x y u v, P.move x y = P.move u v → P.move (T x) (T y) = P.move (T u) (T v)

def linearPart (T : X → X) (x : X) := P.move (T P.hole) (T x)

theorem cancelBoth (law : P.VisibleLaw) (a x y : X) :
    P.move (P.move a x) (P.move a y) = P.move x y := by
  rw [P.comm law a x, ← P.assoc law, P.undo]

theorem affine_iff (law : P.VisibleLaw) (T : X → X) :
    P.Descends T ↔ ∀ x y, P.linearPart T (P.move x y) =
      P.move (P.linearPart T x) (P.linearPart T y) := by
  unfold linearPart
  simp only [P.cancelBoth law]
  constructor
  · intro h x y
    exact h P.hole _ x y (P.idle _)
  · intro h x y u v e
    rw [← h, e, h]

omit [DecidableEq X] in
theorem reconstruct (T : X → X) (x : X) :
    P.move (T P.hole) (P.linearPart T x) = T x := P.undo _ _

omit [DecidableEq X] in
theorem compose {T U : X → X} (ht : P.Descends T) (hu : P.Descends U) :
    P.Descends (fun x => U (T x)) :=
  fun x y u v e => hu _ _ _ _ (ht x y u v e)

end Pairing
end OperationalNetwork

namespace OperationalNetwork.Pairing
variable {X : Type} (P : Pairing X)

/-- A realized update on differences. Neither the preparation nor the value
of T at the missing port enters this condition. -/
def VisibleUpdate (T g : X → X) : Prop :=
  ∀ x y, x ≠ P.hole → y ≠ P.hole → P.move (T x) (T y) = g (P.move x y)

/-- Four or more addresses suffice: avoid the hole, a, and a+b. -/
def Room : Prop := ∀ a b, ∃ x, x ≠ P.hole ∧ x ≠ a ∧ x ≠ b

variable [DecidableEq X]

theorem triangle (law : P.VisibleLaw) (x y z : X) :
    P.move (P.move x y) (P.move y z) = P.move x z := by
  rw [P.comm law x y, P.cancelBoth law]


/-- Composing two *visible* edges forces additivity on the full set of
differences, even for irreversible T. -/
theorem visibleLinear (law : P.VisibleLaw) (room : P.Room)
    {T g : X → X} (h : P.VisibleUpdate T g) (a b : X) :
    g (P.move a b) = P.move (g a) (g b) := by
  obtain ⟨x, hx, hxa, hxab⟩ := room a (P.move a b)
  have hy : P.move x a ≠ P.hole := fun e => hxa (P.miss.mp e).symm
  have hz : P.move x (P.move a b) ≠ P.hole := fun e => hxab (P.miss.mp e).symm
  have e := P.triangle law (T x) (T (P.move x a)) (T (P.move x (P.move a b)))
  rw [h _ _ hx hy, h _ _ hy hz, h _ _ hx hz, P.cancelBoth law,
      P.undo, P.undo, P.undo] at e
  exact e.symm

theorem visibleAffine (law : P.VisibleLaw) (room : P.Room) (T g : X → X) :
    P.VisibleUpdate T g ↔ (∀ a b, g (P.move a b) = P.move (g a) (g b)) ∧
      ∃ t, ∀ x, x ≠ P.hole → T x = P.move t (g x) := by
  constructor
  · intro h
    have lin := P.visibleLinear law room h
    obtain ⟨u, hu, _⟩ := room P.hole P.hole
    refine ⟨lin, P.move (T u) (g u), ?_⟩
    intro x hx
    rw [← P.assoc law, ← lin, ← h _ _ hu hx, P.undo]
  · rintro ⟨lin, t, aff⟩ x y hx hy
    rw [aff x hx, aff y hy, P.cancelBoth law, lin]

/-- If all visible outputs are reached and none hits the hole, there is no
offset. Otherwise the affine origin's image would have a visible preimage. -/
theorem visibleOnto (law : P.VisibleLaw) (room : P.Room)
    {T g : X → X} (h : P.VisibleUpdate T g)
    (out : ∀ x, x ≠ P.hole → T x ≠ P.hole)
    (onto : ∀ y, y ≠ P.hole → ∃ x, x ≠ P.hole ∧ T x = y)
    (x : X) (hx : x ≠ P.hole) : T x = g x := by
  obtain ⟨lin, t, aff⟩ := (P.visibleAffine law room T g).mp h
  by_cases ht : t = P.hole
  · rw [aff x hx, ht, P.idle]
  obtain ⟨y, hy, hyt, _⟩ := room t t
  obtain ⟨v, hv, ev⟩ := onto y hy
  obtain ⟨w, hw, ew⟩ := onto (P.move t y) (fun e => hyt (P.miss.mp e))
  have hvw : P.move v w ≠ P.hole := by
    intro e
    rw [P.miss.mp e, ev] at ew
    exact ht (P.fixed ew.symm)
  have gt := h v w hv hw
  rw [ev, ew, P.comm law t y, P.undo] at gt
  exact False.elim (out _ hvw (by rw [aff _ hvw, ← gt, P.self]))

/-- All seven colours skip different ports, and each colour is an
involution. This circular tournament schedule still fails composition. -/
private def round (a x : Fin 8) : Fin 8 :=
  if a = 7 then x else if x = 7 then a else if a = x then 7
  else ⟨(2 * a.val + 7 - x.val) % 7, by omega⟩

def schedule : Pairing (Fin 8) where
  hole := 7
  move := round
  idle := by decide
  start := by decide
  undo := by decide
  unique := by decide

theorem scheduleFails : ¬ schedule.VisibleLaw := by
  intro h
  obtain ⟨c, closes⟩ := h 0 1
  have e : c = 2 := schedule.unique (x := 1)
    ((closes 1 (by decide) (by decide) (by decide)).symm.trans (by decide))
  subst c
  exact absurd (closes 2 (by decide) (by decide) (by decide)) (by decide)

def binary : Pairing (Fin 8) where
  hole := 0
  move a x := a ^^^ x
  idle := by decide
  start := by decide
  undo := by decide
  unique := by decide

theorem binaryLaw : binary.VisibleLaw := binary.law_iff.mpr (by decide)
theorem binaryRoom : binary.Room := by unfold Room; decide

end OperationalNetwork.Pairing

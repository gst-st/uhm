import ActicaContext
set_option autoImplicit false

/-! A quadratic table test. Its inputs are preparations, multiplication
and the start. No partition, chosen reversal, signed scale or dimension
is supplied. -/
namespace OperationalNetwork.Actica
variable {A I : Type} [DecidableEq A] {G : Arena A} {V : View G I} {a b : A}
local infixl:70 " ◇ " => G.mul

theorem Finest.transport (h : Finest G V) : Transport G := by
  apply trackIff.mpr
  intro a b
  by_cases eq : a ◇ b = b ◇ a
  · exact .inl eq
  right
  have moves : ¬ Inside G V b := fun r => eq (h.central r a).symm
  have product : ¬ Inside G V (a ◇ b) := by
    intro r
    have t := h.central r b
    rw [← G.assoc b a b] at t
    exact eq (G.sameRight t)
  apply G.sameRight (a := b)
  rw [G.assoc (a ◇ b)]
  exact h.squareLaw _ product _ (V.square b) (h.long moves)

theorem Finest.uniqueReturn (h : Finest G V) (ne : a ◇ b ≠ b ◇ a) : OnlySquare G a := by
  intro t sq
  by_cases e : t = G.e
  · exact .inl e
  have live := h.long (a := a) (fun r => ne (h.central r b))
  exact .inr ((h.involution e sq (V.square a)).resolve_left live).symm

/-- Construct a signed instrument from the tests. Its port set comes
from the actual stable questions of the source. -/
theorem Track.fine (law : Track G) (ne : a ◇ b ≠ b ◇ a)
    (vis : ∃ x, G.point x ≠ G.point G.e) (single : OnlySquare G a) :
    Finest G (G.visible ⟨a,b,ne⟩ vis) := by
  let V := G.visible ⟨a,b,ne⟩ vis
  apply Square.finest
  intro x moved k hidden live
  have fix := (law.quietIff ne k).mp (law.silent k hidden)
  rw [(single k fix).resolve_left live]
  rcases law.squares ne x with q|q
  · rcases single x q.2.2 with e|e
    · exact False.elim (moved (by rw [e]; exact (rfl : V.atPort G.e = V.atPort G.e)))
    exact False.elim (moved (by rw [e]; exact V.square a))
  exact q.2

theorem Track.uniqueIff (law : Track G) (ne : a ◇ b ≠ b ◇ a) :
    OnlySquare G a ↔ Missing G := by
  constructor
  · intro h
    exact (law.fine ne (law.signal ne) h).shared
  intro common t sq
  by_cases e : t = G.e
  · exact .inl e
  obtain ⟨x,y,d,p,q⟩ := common _ _ (blendLoss e sq)
    (blendLoss (law.active ne) (law.fourth ne))
  exact .inr (G.sameLeft ((p.resolve_left d).symm.trans (q.resolve_left d)))

theorem selectIff (ne : a ◇ b ≠ b ◇ a) (vis : ∃ x, G.point x ≠ G.point G.e) :
    Finest G (G.visible ⟨a,b,ne⟩ vis) ↔ Transport G ∧ OnlySquare G a :=
  ⟨fun h => ⟨h.transport,h.uniqueReturn ne⟩,fun h => (trackIff.mp h.1).fine ne vis h.2⟩

def probe (G : Arena A) (a : A) :=
  G.names.all fun x =>
    (decide (G.mul x x ≠ G.e) || decide (x = G.e) || decide (x = G.mul a a)) &&
    G.names.all fun y => decide (G.mul x y = G.mul y x) ||
      decide (G.mul (G.mul x y) x = y)

theorem probeIff (G : Arena A) (a : A) :
    probe G a = true ↔ Transport G ∧ OnlySquare G a := by
  rw [trackIff]
  simp only [probe,List.all_eq_true,Bool.and_eq_true,Bool.or_eq_true,decide_eq_true_iff]
  constructor
  · intro h
    refine ⟨fun x y => (h x (G.full _)).2 y (G.full _),?_⟩
    intro t sq
    rcases (h t (G.full _)).1 with (n|e)|e
    · exact False.elim (n sq)
    · exact .inl e
    exact .inr e
  rintro ⟨law,h⟩ x _
  refine ⟨?_,fun y _ => law x y⟩
  by_cases sq : G.mul x x = G.e
  · exact (h x sq).imp_left Or.inr
  exact .inl (.inl sq)

#print axioms Finest.transport
#print axioms Track.uniqueIff
#print axioms selectIff
#print axioms probeIff
end OperationalNetwork.Actica

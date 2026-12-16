import BellLedger
set_option autoImplicit false

/-! A coarser, independent obstruction. Here all zero branches in
one row are tested for an observable residual. No quadratic law. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A : Type} {q : List A → Int}

/-- The two missing signs act as rest even inside another trial. -/
structure Silent (x y : Port q) : Prop where
  pm : Undo q x.up y.down
  mp : Undo q x.down y.up

namespace Silent
variable {x y : Port q}
theorem forward (h : Silent x y) (l r : List A) :
    q (l ++ y.up ++ r) = q (l ++ x.up ++ r) := by
  have a := x.undo l (y.up ++ r)
  have b := h.mp (l ++ x.up) r
  simp only [List.append_assoc] at a b ⊢
  exact a.symm.trans b

theorem reverse (h : Silent x y) (l r : List A) :
    q (l ++ y.down ++ r) = q (l ++ x.down ++ r) := by
  have a := h.mp l (y.down ++ r)
  have b := h.forward (l ++ x.down) (y.down ++ r)
  have c := h.pm (l ++ x.down) r
  simp only [List.append_assoc] at a b c ⊢
  exact a.symm.trans (b.trans c)

theorem indistinguishable (h : Silent x y) (s : Inventory q) (z : Port q) :
    Port.events s z y = Port.events s z x := by
  have f (l) := h.forward l []
  have g (l) := h.reverse l []
  simp only [List.append_nil] at f g
  simp only [Port.events,f,g]

end Silent

/-- Completeness of the vacancy detector. Only a zero reading must
test as rest, positive numbers need not identify states or add. -/
def Complete (q : List A → Int) :=
  ∀ w, q w = 0 → ∀ l r, q (l ++ w ++ r) = q (l ++ r)

theorem silentOfPeak (s : Inventory q) (c : Complete q) (x y : Port q)
    (peak : (Port.events s x y).cross = (Port.events s x y).size) : Silent x y := by
  have p := s.count (x.up ++ y.down)
  have m := s.count (x.down ++ y.up)
  simp only [Port.events,Counts.cross,Counts.size] at peak
  exact ⟨c _ (by omega),c _ (by omega)⟩

/-- Two perfect agreements with the same anchor force identical
records in every other row. This implication uses only the two silent
branches for each of the two agreements, even on unequal totals. -/
theorem rigidity (s : Inventory q) (c : Complete q) (x y z : Port q)
    (high : (Port.events s x y).cross = (Port.events s x y).size)
    (also : (Port.events s x z).cross = (Port.events s x z).size)
    (t : Port q) : Port.events s t y = Port.events s t z := by
  rw [(silentOfPeak s c x y high).indistinguishable s t,
    (silentOfPeak s c x z also).indistinguishable s t]

namespace Ledger

/-- All three terms use distinct commands of the measured panel. -/
theorem expose :
    let w := (a false).down ++ (b false).up
    let z := (b true).up
    read w = 0 ∧ read (w ++ z) = 0 ∧ read z = 1 ∧
    mixed read (a false).down (b false).up z = 3 ∧
    read (prep ++ (a false).up) + read (prep ++ (a false).down) = 5 ∧
    2*read prep + read (a false).up + read (a false).down = 2 := by decide

theorem incomplete : ¬ Complete read := by
  intro h
  have k := h _ expose.1 [] (b true).up
  exact (by decide : (0:Int) ≠ 1) k

end Ledger
#print axioms rigidity
#print axioms Ledger.incomplete
end OperationalNetwork.Bell

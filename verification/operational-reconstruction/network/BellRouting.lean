import BellReadback
set_option autoImplicit false

/-! A port selects a program or its physical undo. Erase that sign
and compare the number of possible tagged reports in two independent
copies. The copy receiving the port can be changed between trials.
No bilinear law, commutation or sign of a second difference is given. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A : Type} {q : List A → Int}

/-- New reports over a silent start. Numbers count distinguishable
opportunities, not arbitrary signed voltages. -/
structure Inventory (q : List A → Int) : Prop where
  blank : q [] = 0
  count : ∀ w, 0 ≤ q w

/-- Send either x or u to the first copy between l and r. Alternatively
send it to a blank copy. In each run a report chooses one copy. The
label of the copy distinguishes reports, even on equal outputs. -/
def Hidden (q : List A → Int) (x u : List A) :=
  ∀ l r, (q (l ++ x ++ r) + q []) + (q (l ++ u ++ r) + q []) =
    (q (l ++ r) + q x) + (q (l ++ r) + q u)

structure Routing (q : List A → Int) : Prop extends Inventory q where
  port : ∀ x, ∃ u, Undo q x u ∧ Hidden q x u

def mixed (q : List A → Int) (x y z : List A) :=
  q (x ++ y ++ z) - q (x ++ y) - q (x ++ z) - q (y ++ z) + q x + q y + q z

namespace Routing
variable (h : Routing q)
include h

theorem diag {x u : List A} (back : Undo q x u) (test : Hidden q x u) :
    sq q x = q x + q u := by
  have a := back [] []
  have k := test x []
  simp only [List.nil_append,List.append_nil,h.blank] at a k
  unfold sq effect
  omega

theorem sign (x : List A) : 0 ≤ sq q x := by
  obtain ⟨u,d,s⟩ := h.port x
  rw [h.diag d s]
  exact Int.add_nonneg (h.count _) (h.count _)

theorem single (x : List A) : q x ≤ sq q x := by
  obtain ⟨u,d,s⟩ := h.port x
  rw [h.diag d s]
  have := h.count u
  omega

theorem twiceAt (l x r : List A) :
    q (l ++ (x ++ x) ++ r) = 2*q (l ++ x ++ r) - q (l ++ r) + sq q x := by
  obtain ⟨u,d,s⟩ := h.port x
  have k := s (l ++ x) r
  rw [List.append_assoc l x x,List.append_assoc l x u,d,h.blank] at k
  rw [h.diag d s]
  omega

theorem growth (x : List A) : sq q (x ++ x) = 4*sq q x := by
  have a := h.twiceAt x x []
  have b := h.twiceAt (x ++ x) x []
  simp only [List.append_nil,List.append_assoc,sq,effect] at a b ⊢
  omega

theorem joined (x y : List A) : q (x ++ y) ≤ 2*q x + sq q y := by
  obtain ⟨u,d,s⟩ := h.port y
  have k := s x []
  simp only [List.append_nil,h.blank] at k
  have := h.count (x ++ u)
  rw [h.diag d s]
  omega

/-- The three-block residual would grow like eight copies. The
number of reports available to it grows like four copies. -/
theorem amplify (x y z : List A) :
    mixed q (x ++ x) (y ++ y) (z ++ z) = 8*mixed q x y z := by
  have left (a b c : List A) : mixed q (a ++ a) b c = 2*mixed q a b c := by
    have k := h.twiceAt [] a (b ++ c)
    have l := h.twiceAt [] a b
    have m := h.twiceAt [] a c
    simp only [List.nil_append,List.append_assoc,mixed,sq,effect] at k l m ⊢
    omega
  have mid (a b c : List A) : mixed q a (b ++ b) c = 2*mixed q a b c := by
    have k := h.twiceAt a b c
    have l := h.twiceAt a b []
    have m := h.twiceAt [] b c
    simp only [List.nil_append,List.append_nil,mixed,sq,effect] at k l m ⊢
    omega
  have last (a b c : List A) : mixed q a b (c ++ c) = 2*mixed q a b c := by
    have k := h.twiceAt (a ++ b) c []
    have l := h.twiceAt a c []
    have m := h.twiceAt b c []
    simp only [List.append_nil,mixed,sq,effect] at k l m ⊢
    omega
  rw [left,mid,last]
  omega

def budget (q : List A → Int) (x y z : List A) := 6*(sq q x + sq q y + sq q z)

theorem limits (x y z : List A) :
    -budget q x y z ≤ mixed q x y z ∧ mixed q x y z ≤ budget q x y z := by
  have := h.count (x ++ y ++ z)
  have := h.count (x ++ y)
  have := h.count (x ++ z)
  have := h.count (y ++ z)
  have := h.count x
  have := h.count y
  have := h.count z
  have := h.single x
  have := h.single y
  have := h.single z
  have := h.joined x y
  have := h.joined x z
  have := h.joined y z
  have := h.joined (x ++ y) z
  unfold budget mixed
  constructor <;> omega

theorem vanish (x y z : List A) : mixed q x y z = 0 := by
  have all (n : Nat) (u v w : List A) :
      -budget q u v w ≤ (n+1:Int)*mixed q u v w ∧
      (n+1:Int)*mixed q u v w ≤ budget q u v w := by
    induction n generalizing u v w with
    | zero => simpa using h.limits u v w
    | succ n ih =>
      obtain ⟨a,b⟩ := ih (u ++ u) (v ++ v) (w ++ w)
      rw [h.amplify] at a b
      have lo := h.limits u v w
      simp only [budget,h.growth,Int.natCast_succ,Int.mul_left_comm ((n:Int)+1) 8,
        Int.add_mul,Int.one_mul] at a b lo ⊢
      rcases Int.le_total (mixed q u v w) 0 with le|le
      · have s := Int.mul_nonpos_of_nonneg_of_nonpos (Int.natCast_nonneg n) le
        constructor <;> omega
      have s := Int.mul_nonneg (Int.natCast_nonneg n) le
      constructor <;> omega
  have bound := all (budget q x y z).toNat x y z
  have pos : 0 ≤ budget q x y z := by have := h.limits x y z; omega
  rw [Int.toNat_of_nonneg pos] at bound
  rcases Int.lt_trichotomy (mixed q x y z) 0 with lt|eq|gt
  · have le := Int.mul_le_mul_of_nonneg_left (show mixed q x y z ≤ -1 by omega)
      (show 0 ≤ budget q x y z + 1 by omega)
    rw [Int.mul_neg_one] at le
    omega
  · exact eq
  have le := Int.mul_le_mul_of_nonneg_left (show 1 ≤ mixed q x y z by omega)
    (show 0 ≤ budget q x y z + 1 by omega)
  rw [Int.mul_one] at le
  omega

theorem experiment : Experiment q := by
  have pair : PairLaw q := by
    refine ⟨h.blank,fun a b w => ?_⟩
    have e := h.vanish [a] w [b]
    simp only [mixed,List.cons_append,List.nil_append,effect] at e ⊢
    omega
  refine ⟨pair,⟨0,h.count⟩,fun a => ?_⟩
  obtain ⟨u,d,_⟩ := h.port [a]
  exact ⟨u,(pair.check _).mpr d⟩
end Routing

theorem reroute (h : Experiment q) {x u : List A} (d : Undo q x u) :
    Hidden q x u := by
  intro l r
  have k := h.oppositeSum d r
  rw [h.diagonal d] at k
  have a := h.right l x r
  have b := h.right l u r
  rw [d.last h.toPairLaw] at b
  simp only [effect,List.append_assoc,h.zero] at a b ⊢
  have m := d.last h.toPairLaw l
  unfold effect at m
  omega

theorem routingIff (h : Inventory q) : Routing q ↔ Experiment q := by
  refine ⟨Routing.experiment,fun e => ⟨h,fun x => ?_⟩⟩
  obtain ⟨u,d⟩ := e.inverse x
  exact ⟨u,d,reroute e d⟩

#print axioms Routing.sign
#print axioms Routing.vanish
#print axioms routingIff
end OperationalNetwork.Bell

import Std
set_option autoImplicit false

/-! A two-output contact on a set of preparations. Routing before or
after composing two independent batches gives the same output. Only
the left port is calibrated, once and twice. No inverse, linearity over
a field, commutativity or associativity is part of the input. -/
namespace UHM.ContactAlgebra

structure Contact (X : Type) where
  z : X
  op : X → X → X
  h : X → X → X
  f : X → X → X
  left : ∀ x, op z x = x
  right : ∀ x, op x z = x
  routeH : ∀ a b c d, h (op a c) (op b d) = op (h a b) (h c d)
  routeF : ∀ a b c d, f (op a c) (op b d) = op (f a b) (f c d)
  feedH : ∀ x, h x z = x
  feedF : ∀ x, f x z = x
  backH : ∀ x, h (h x z) (f x z) = op x x
  backF : ∀ x, f (h x z) (f x z) = z

namespace Contact
variable {X : Type} (C : Contact X)

theorem dark (x : X) : C.f x x = C.z := by
  simpa only [C.feedH,C.feedF] using C.backF x

/-- The second output provides an actual left cancellation experiment. -/
theorem decode (x y : X) : C.f (C.op x y) x = y := by
  have e := C.routeF x x y C.z
  rw [C.right,C.dark,C.feedF,C.left] at e
  exact e

theorem cancelLeft (x y t : X) (p : C.op x y = C.op x t) : y = t := by
  have e := congrArg (fun u => C.f u x) p
  simpa only [C.decode] using e

theorem other (x : X) : C.h C.z x = x := by
  have e := C.routeH x C.z C.z x
  rw [C.right,C.left,C.feedH] at e
  have r := C.backH x
  rw [C.feedH,C.feedF] at r
  exact C.cancelLeft x _ _ (e.symm.trans r)

theorem sum (x y : X) : C.h x y = C.op x y := by
  simpa only [C.left,C.right,C.feedH,C.other] using C.routeH x C.z C.z y

theorem comm (x y : X) : C.op x y = C.op y x := by
  simpa only [C.sum,C.left,C.right] using C.routeH C.z y x C.z

theorem assoc (x y t : X) : C.op (C.op x y) t = C.op x (C.op y t) := by
  simpa only [C.sum,C.left,C.right] using (C.routeH x y C.z t).symm

def inv (x : X) := C.f C.z x

theorem difference (x y : X) : C.f x y = C.op x (C.inv y) := by
  simpa only [C.right,C.left,C.feedF,inv] using C.routeF x C.z C.z y

theorem cancel (x : X) : C.op x (C.inv x) = C.z :=
  (C.difference x x).symm.trans (C.dark x)

theorem involution (x : X) : C.inv (C.inv x) = x := by
  apply C.cancelLeft (C.inv x)
  rw [C.cancel,C.comm _ x,C.cancel]

theorem restore (x y : X) : C.h y (C.f x y) = x := by
  rw [C.sum,C.difference,C.comm y,C.assoc,C.comm (C.inv y),C.cancel,C.right]

/-- One in-place difference, one in-place merge, one more difference.
Each step preserves the other register. Access to such wiring is separate
from the algebraic calibration of the two-output device. -/
def spin (x y : X) : X × X :=
  let u := C.f x y
  let v := C.h y u
  (C.f u v, v)

theorem quarter (x y : X) : C.spin x y = (C.inv y,x) := by
  dsimp only [spin]
  rw [C.restore,C.difference,C.difference,C.comm x,C.assoc,C.cancel,C.right]

theorem half (x y : X) :
    C.spin (C.spin x y).1 (C.spin x y).2 = (C.inv x,C.inv y) := by
  rw [C.quarter,C.quarter]

/-- A passive reading along the full word cannot decrease anywhere,
since four applications necessarily return to the initial pair. -/
theorem passive (r : X → X → Int)
    (bound : ∀ x y, r (C.spin x y).1 (C.spin x y).2 ≤ r x y) (x y : X) :
    r (C.inv y) x = r x y := by
  have b (u v : X) : r (C.inv v) u ≤ r u v := by
    simpa only [C.quarter] using bound u v
  have one := b x y
  have two := b (C.inv y) x
  have three := b (C.inv x) (C.inv y)
  have four := b y (C.inv x)
  rw [C.involution] at three four
  exact Int.le_antisymm one (Int.le_trans four (Int.le_trans three two))

/-- On a left input, a second pass returns exactly the original pulse
without accounting for duplication only in the silent case. -/
theorem unscaled (x : X) : C.h (C.h x C.z) (C.f x C.z) = x ↔ x = C.z := by
  rw [C.backH]
  exact ⟨fun h => C.cancelLeft x _ _ (h.trans (C.right x).symm),
    fun h => by rw [h,C.left]⟩

/-- The very same given structure suffices in the other direction.
No multiplication by a scalar, divisibility or absence of torsion. -/
def ofGroup (zero : X) (add : X → X → X) (neg : X → X)
    (init : ∀ x, add zero x = x)
    (swap : ∀ x y, add x y = add y x)
    (nest : ∀ x y t, add (add x y) t = add x (add y t))
    (undo : ∀ x, add x (neg x) = zero) : Contact X := by
  have last (x) : add x zero = x := (swap _ _).trans (init x)
  have move (a b c d) : add (add a c) (add b d) = add (add a b) (add c d) := by
    rw [nest,← nest c,swap c b,nest,← nest]
  have unadd (x y) : neg (add x y) = add (neg x) (neg y) := by
    have e : add (add x y) (add (neg x) (neg y)) = zero := by
      rw [move,undo,undo,init]
    calc
      _ = add (neg (add x y)) (add (add x y) (add (neg x) (neg y))) := by rw [e,last]
      _ = _ := by rw [← nest,swap (neg (add x y)),undo,init]
  have invZero : neg zero = zero := (init _).symm.trans (undo zero)
  have first (x) : add x (neg zero) = x := by rw [invZero,last]
  exact ⟨zero,add,add,fun x y => add x (neg y),init,last,move,
    fun a b c d => by rw [unadd,move],last,first,
    fun x => by rw [last,first],fun x => by rw [last,first,undo]⟩

def mix (p : X × X) : X × X := (C.h p.1 p.2,C.f p.1 p.2)

/-- The double-pass response on the entire input space follows from
the tests on the first input alone. -/
theorem twice (p : X × X) :
    C.mix (C.mix p) = (C.op p.1 p.1,C.op p.2 p.2) := by
  obtain ⟨x,y⟩ := p
  dsimp only [mix]
  have e : C.f (C.op x y) (C.f x y) = C.op y y := by
    have k := C.routeF x x y (C.inv y)
    rw [C.dark,C.left,C.difference y,C.involution] at k
    rw [C.difference x y]
    exact k
  have r : C.h (C.op x y) (C.f x y) = C.op x x := by
    rw [C.sum,C.assoc,← C.sum y,C.restore]
  rw [C.sum x y,r,e]

theorem injective :
    (∀ p q, C.mix p = C.mix q → p = q) ↔
    (∀ x y, C.op x x = C.op y y → x = y) := by
  constructor
  · intro inj x y h
    have e : C.mix (C.mix (x,C.z)) = C.mix (C.mix (y,C.z)) := by
      rw [C.twice,C.twice]
      exact Prod.ext h rfl
    exact congrArg Prod.fst (inj _ _ (inj _ _ e))
  · intro inj p q e
    have h := congrArg C.mix e
    rw [C.twice,C.twice] at h
    exact Prod.ext (inj _ _ (congrArg Prod.fst h)) (inj _ _ (congrArg Prod.snd h))

theorem surjective :
    (∀ p, ∃ q, C.mix q = p) ↔ (∀ x, ∃ y, C.op y y = x) := by
  constructor
  · intro cover x
    obtain ⟨p,e⟩ := cover (x,C.z)
    obtain ⟨q,h⟩ := cover p
    exact ⟨q.1,congrArg Prod.fst ((C.twice q).symm.trans ((congrArg C.mix h).trans e))⟩
  · intro cover p
    obtain ⟨x,e⟩ := cover p.1
    obtain ⟨y,h⟩ := cover p.2
    exact ⟨C.mix (x,y),(C.twice _).trans (Prod.ext e h)⟩

/-- Distinct registers and a nonzero pulse do not in general give
four distinct phases. A two-torsion signal is its own opposite. -/
theorem fixedSpin (x y : X) :
    C.spin x y = (x,y) ↔ x = y ∧ C.op x x = C.z := by
  rw [C.quarter]
  constructor
  · intro eq
    have r : x = y := congrArg Prod.snd eq
    have f : C.inv y = x := congrArg Prod.fst eq
    exact ⟨r,by rw [← r] at f; rw [← C.cancel x,f]⟩
  · rintro ⟨rfl,h⟩
    exact Prod.ext (C.cancelLeft x _ _ ((C.cancel x).trans h.symm)) rfl

theorem binary :
    ∃ M : Contact Bool, M.z = false ∧ M.spin true true = (true,true) ∧
      M.mix (true,true) = M.mix (false,false) := by
  exact ⟨ofGroup false Bool.xor id (by decide) (by decide) (by decide) (by decide),
    rfl,rfl,rfl⟩

end Contact
end UHM.ContactAlgebra

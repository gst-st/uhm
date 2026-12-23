import ActicaRuleMass
import ActicaRegionLaw
import BellControl
set_option autoImplicit false

/-! No simultaneous values for alternative settings are assumed in the
data. Derive a single table of local strategies from the selection law
on all actions and a factorisation of the actual sector. -/
namespace UHM.RuleMass
open Uniform FreeLaw RegionLaw OperationalNetwork.Bell
variable {I X : Type} {m r : Op X}

theorem factors (s : Laws m r) (p q : I → X) (t : Tree I) :
    eval m (fun i => r (p i) (q i)) t = r (eval m p t) (eval m q t) := by
  induction t with
  | var => rfl
  | app u v a b => rw [eval,a,b,s.exchange,eval,eval]

def outcome (a d : Bool → X → Bool) (i j : Bool) (x : X) :=
  sign (a i x) * sign (d j x)

def inputs (r : Op X) (p q : Bool → I → X) (i j : Bool) (k : I) :=
  r (p i k) (q j k)

def Measured (b : Batch I) (m r : Op X) (p q : Bool → I → X)
    (a d : Bool → X → Bool) (C : Box) (D : Int) :=
  (freeBatch b).length = D ∧ ∀ i j,
    (C i j).cross = ((b X m (inputs r p q i j)).map (outcome a d i j)).sum

private theorem total {l t : List Int} (h : l.Perm t) : l.sum = t.sum := by
  induction h with
  | nil => rfl
  | cons _ _ e => rw [List.sum_cons,List.sum_cons,e]
  | swap => rw [List.sum_cons,List.sum_cons,List.sum_cons,List.sum_cons,Int.add_left_comm]
  | trans _ _ a b => exact a.trans b

theorem strategies {b : Batch I} (ok : Inside b ∧ Margins b)
    (s : Laws m r) {p q : Bool → I → X} {a d : Bool → X → Bool}
    (l : ∀ i x y, a i (r x y) = a i x) (right : ∀ j x y, d j (r x y) = d j y)
    {C : Box} {D : Int} (obs : Measured b m r p q a d C D) :
    Local C D := by
  let row : Tree I → (Bool → Bool) × (Bool → Bool) := fun t =>
    (fun i => a i (eval m (p i) t),fun j => d j (eval m (q j) t))
  refine ⟨(freeBatch b).map row,by rw [List.length_map]; exact obs.1,?_⟩
  intro i j
  have h := (classification b).mp ok X m (inputs r p q i j)
  rw [obs.2 i j,total (h.map (outcome a d i j)),List.map_map,List.map_map]
  apply congrArg List.sum
  apply List.map_congr_left
  intro t _
  change outcome a d i j (eval m (fun k => r (p i k) (q j k)) t) = _
  rw [factors s]
  unfold outcome
  rw [l,right]
  rfl

theorem limit {b : Batch I} (ok : Inside b ∧ Margins b)
    (s : Laws m r) {p q : Bool → I → X} {a d : Bool → X → Bool}
    (l : ∀ i x y, a i (r x y) = a i x) (right : ∀ j x y, d j (r x y) = d j y)
    {C : Box} {D : Int} (obs : Measured b m r p q a d C D) :
    -(2*D) ≤ score C ∧ score C ≤ 2*D :=
  OperationalNetwork.Bell.classical (strategies ok s l right obs)

end UHM.RuleMass

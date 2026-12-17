import TripleBase
/-!
The support of a limiting optimal design is indexed by the pair left dark.
An alternating contrast tests the sum of the three exposures in a matching.
Equal sums on all matchings force every pair to have the same exposure.
-/
set_option autoImplicit false
namespace UHM.Triples.Exposure
open Lean.Grind AddCommGroup

def apart (i j : Fin 21) : Bool :=
  !((pair i).1.val == (pair j).1.val || (pair i).2.val == (pair j).1.val ||
    (pair i).1.val == (pair j).2.val || (pair i).2.val == (pair j).2.val)

def matching (i j k : Fin 21) : Bool :=
  apart i j && apart i k && apart j k

-- Use a common reference pair only to keep the finite proof small.
private def swap (i j : Fin 21) : Prop :=
  ∃ a b, matching a b i = true ∧ matching a b j = true

private instance (i j : Fin 21) : Decidable (swap i j) := by unfold swap; infer_instance

set_option maxHeartbeats 3000000 in
private theorem chain : ∀ i, ∃ k, swap i k ∧ swap k 0 := by decide +kernel

variable {F : Type} [Field F]

/-- No nonuniform reweighting of the boundary pairs keeps all matching
responses equal. This uses only additivity and cancellation. -/
theorem uniform (w : Fin 21 → F) (s : F)
    (h : ∀ i j k, matching i j k = true → w i + w j + w k = s)
    (i j : Fin 21) : w i = w j := by
  have step : ∀ e f, swap e f → w e = w f := by
    rintro e f ⟨a,b,u,v⟩
    exact (add_right_inj (w a + w b) _ _).mp ((h a b e u).trans (h a b f v).symm)
  have ref : ∀ e, w e = w 0 := by
    intro e
    obtain ⟨k,u,v⟩ := chain e
    exact (step e k u).trans (step k 0 v)
  exact (ref i).trans (ref j).symm

private def sign (b : Fin 35) (i j : Fin 7) : Int :=
  (if has b i then 1 else 0) - (if has b j then 1 else 0)

private def coefficient (low e : Fin 21) (b : Fin 35) : Int :=
  if !apart low e || !hits e b then 0
  else if has b (pair low).1 || has b (pair low).2 then 3 else 2

/-- Reference matching (0,1), (2,3), (4,5). The omitted site is 6.
At five equal populations 1/5, multiply the response by 30. A measured
bright pair gets coefficient 2 for a bright third site and 3 for a dark one. -/
def scaled (low e : Fin 21) : Int :=
  total fun b => coefficient low e b * sign b 0 1 * sign b 2 3 * sign b 4 5

set_option maxHeartbeats 6000000 in
theorem boundary_energy : ∀ low : Fin 21,
    total (fun e => scaled low e * scaled low e) =
      if pair low = (0,1) ∨ pair low = (2,3) ∨ pair low = (4,5) then 0 else 4 := by
  decide +kernel

end UHM.Triples.Exposure

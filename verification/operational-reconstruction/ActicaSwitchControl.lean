import ActicaSwitchAccess
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

variable {u v : List A}

/-- Reference u and its price are fixed across both preparations. This
controller consumes the current state. It needs readings before and
after the reference, without preparing two copies of the unknown state. -/
def bit (q : List A → Int) (u : List A) (before after : Int) :=
  decide (before + q u < after)

def loop (q : List A → Int) (u v x : List A) :=
  let z := x ++ u
  if bit q u (q x) (q z) then z ++ (v ++ v) else z

variable (h : Experiment q)
include h

theorem close (e : Antipodes q u v) (pos : 0 < sq q u) :
    bit q u (q u) (q (u ++ u)) = true ∧ bit q u (q v) (q (v ++ u)) = false ∧
    (∀ z, q (loop q u v u ++ z) = q z) ∧ (∀ z, q (loop q u v v ++ z) = q z) := by
  have k := e u
  have i : bit q u (q u) (q (u ++ u)) = true := by
    unfold sq effect at pos
    simp only [bit,decide_eq_true_eq]
    omega
  have j : bit q u (q v) (q (v ++ u)) = false := by
    unfold sq effect at pos
    unfold effect at k
    simp only [bit,decide_eq_false_iff_not]
    omega
  obtain ⟨_,a,b⟩ := orderProbe h e
  simp only [loop,i,j,ite_true,Bool.false_eq_true,ite_false]
  exact ⟨True.intro, True.intro,(h.flat _).mp b,(h.flat _).mp a⟩

/-- A reference reversed in lockstep with the preparation cannot supply
an absolute orientation. -/
theorem moving {a b : List A} (e : Antipodes q u v) (probe : Antipodes q a b) :
    sq q (u ++ a) = sq q (v ++ b) := by
  rw [h.plus,h.plus,balance h e,balance h probe,e a,h.symm v a,probe v,
    Int.neg_neg,h.symm b v]

/-- A fixed continuation cannot duplicate the observed reversal of order. -/
theorem noAppend (e : Antipodes q u v) (pos : 0 < sq q u) (a b : List A)
    (first : ∀ z, q (u ++ z) = q ((a ++ b) ++ z))
    (last : ∀ z, q (v ++ z) = q ((b ++ a) ++ z)) : False := by
  have same := (h.sameRows u v).mpr
    (fun z => (first z).trans ((h.commute a b z).trans (last z).symm)) u
  have k := e u
  unfold sq at pos
  omega

end UHM.Switch

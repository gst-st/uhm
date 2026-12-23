import ActicaSwitchGeometry
import ActionAccess
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open MathFoundations.Autogeny.ActionObservation
variable {I : Type} {u v : List A}

def reader (q : List A → Int) (port : I → List A) : System (List A) I Unit Int where
  step i x := x ++ port i
  read _ x := sq q x

def Antipodes (q : List A → Int) (u v : List A) :=
  ∀ z, effect q u z = -effect q v z

/-- The same probe is applied to both possible preparations. -/
def Blind (q : List A → Int) (port : I → List A) (u : List A) :=
  ∀ i, effect q u (port i) = 0

theorem appendProbes (q : List A → Int) (port : I → List A) (w : List I) (x : List A) :
    run (reader q port) w x = x ++ w.flatMap port := by
  induction w generalizing x with
  | nil => simp [run]
  | cons i w ih =>
    rw [run,ih]
    simp [reader]

variable (h : Experiment q)
include h

theorem balance (e : Antipodes q u v) : sq q u = sq q v := by
  unfold sq
  rw [e u,h.symm v u,e v,Int.neg_neg]

theorem contrast (e : Antipodes q u v) (z : List A) :
    sq q (u ++ z) - sq q (v ++ z) = 4 * effect q u z := by
  rw [h.plus,h.plus,balance h e,e z]
  omega

theorem blindIff (e : Antipodes q u v) (port : I → List A) :
    Equivalent (reader q port) u v ↔ Blind q port u := by
  rw [equivalent_iff_all_words]
  constructor
  · intro eq i
    have a : sq q (u ++ port i) = sq q (v ++ port i) := eq () [i]
    have := contrast h e (port i)
    omega
  intro same _ w
  rw [appendProbes,appendProbes]
  change sq q _ = sq q _
  have zero : effect q u (w.flatMap port) = 0 := by
    induction w with
    | nil => simp [effect,h.zero]
    | cons i w ih => rw [List.flatMap_cons,h.right,same i,ih,Int.zero_add]
  have := contrast h e (w.flatMap port)
  omega

theorem fixed (e : Antipodes q u v) (z : List A) :
    sq q (u ++ z) + sq q (v ++ z) = 2 * sq q u + 2 * sq q z := by
  rw [h.plus,h.plus,balance h e,e z]
  omega

theorem impossible (e : Antipodes q u v) (z : List A) :
    ¬ (sq q (u ++ z) < sq q u ∧ sq q (v ++ z) < sq q v) := by
  have a := fixed h e z
  have b := balance h e
  have c : 0 ≤ sq q z := h.positive _
  omega

theorem restore (x : List A) : ∃ w, sq q (x ++ w) = 0 := by
  obtain ⟨w,undo⟩ := h.inverse x
  refine ⟨w,(h.flat _).mpr ?_⟩
  exact fun z => undo [] z

/-- An observer has a destructive comparison port and may append
arbitrary correction words. The one retained bit controls its choice.
No label identifying the preparation reaches the controller. -/
def Steer (q : List A → Int) (port : I → List A) (u v : List A) :=
  ∃ (i : I) (bit : Int → Bool) (act : Bool → List A),
    let out := fun x => let y := x ++ port i; sq q (y ++ act (bit (sq q y)))
    out u = 0 ∧ out v = 0

theorem steerIff (e : Antipodes q u v) (pos : 0 < sq q u) (port : I → List A) :
    Steer q port u v ↔ ∃ i, effect q u (port i) ≠ 0 := by
  constructor
  · rintro ⟨i,b,f,ok⟩
    dsimp only at ok
    obtain ⟨l,r⟩ := ok
    refine ⟨i,fun zero => ?_⟩
    have c := contrast h e (port i)
    have same : sq q (v ++ port i) = sq q (u ++ port i) := by omega
    rw [same] at r
    rw [List.append_assoc] at l r
    have := balance h e
    exact impossible h e (port i ++ f (b (sq q (u ++ port i)))) ⟨by omega,by omega⟩
  · rintro ⟨i,ne⟩
    obtain ⟨a,ha⟩ := restore h (u ++ port i)
    obtain ⟨b,hb⟩ := restore h (v ++ port i)
    have c := contrast h e (port i)
    have apart : sq q (v ++ port i) ≠ sq q (u ++ port i) := by omega
    refine ⟨i,fun n => decide (n = sq q (u ++ port i)),fun bit => if bit then a else b,?_⟩
    simp only [decide_eq_true_eq,ite_true,apart,ite_false,ha,hb,and_self]

theorem orderProbe (e : Antipodes q u v) :
    sq q (u ++ u) = 4 * sq q u ∧ sq q (v ++ u) = 0 ∧
    sq q ((u ++ u) ++ (v ++ v)) = 0 := by
  have a := balance h e
  have b : effect q v u = -sq q u := by unfold sq; rw [e u,Int.neg_neg]
  have c : effect q u v = -sq q v := e v
  have d : effect q u u = sq q u := rfl
  have f : effect q v v = sq q v := rfl
  rw [h.plus,h.plus,h.plus,h.plus,h.plus,h.left,h.right]
  exact ⟨by omega,by omega,by omega⟩

end UHM.Switch

import ActicaContactField
import ActicaJointActivation
set_option autoImplicit false

/-! A complete experimental test can use just the elementary square
faces, provided preparations on different occupancy layers are available.
The underlying source may conserve marks during each actual trial. -/
namespace UHM.LocalActivation
open BondTree SingleContact JointActivation ContactField
variable {V : Type} [DecidableEq V] {F : Field V → Field V}

def Faces (F : Field V → Field V) :=
  ∀ x i j, i ≠ j → x i = false → x j = false →
    Rectangle (F x) (F (toggle x i)) (F (toggle x j)) (F (toggle (toggle x j) i))

theorem necessary (h : Linear F) : Faces F := by
  intro x i j ne _ _
  apply h
  intro k
  by_cases a : k = i
  · subst k
    simp [toggle,ne,Nat.add_comm]
  simp [toggle,a]

private def increment (F : Field V → Field V) (i k : V) (z : Field V) : Int :=
  if z i then 0 else ((F (toggle z i) k).toNat : Int) - (F z k).toNat

private theorem side (h : Faces F) (x : Field V) (i k j : V)
    (ne : j ≠ i) (off : x j = false) :
    increment F i k (toggle x j) = increment F i k x := by
  cases e : x i with
  | true => simp [increment,toggle,Ne.symm ne,e]
  | false =>
    have a := h x i j (Ne.symm ne) e off k
    have b : toggle x j i = false := by simp [toggle,Ne.symm ne,e]
    simp only [increment,b,e,Bool.false_eq_true,ite_false]
    omega

theorem marginal (vs : List V) (all : ∀ i, i ∈ vs) (h : Faces F)
    (i k : V) (x y : Field V) (a : x i = false) (b : y i = false) :
    ((F (toggle x i) k).toNat : Int) - (F x k).toNat =
      ((F (toggle y i) k).toNat : Int) - (F y k).toNat := by
  have t : increment F i k x = increment F i k y := by
    apply depends (increment F i k) (fun j => j = i) _ vs
      (fun j ne => ⟨all j,by rintro rfl; exact ne (a.trans b.symm)⟩)
    intro z j ne
    cases e : z j with
    | false => exact side h z i k j ne e
    | true =>
      have r := side h (toggle z j) i k j ne (by simp [toggle,e])
      rw [twice] at r
      exact r.symm
  simpa only [increment,a,b,Bool.false_eq_true,ite_false] using t

private theorem chain (step : ∀ z i, z i = false → Below (F z) (F (toggle z i)))
    (vs : List V) (x y : Field V) (le : Below x y) (diff : ∀ i, x i ≠ y i → i ∈ vs) :
    Below (F x) (F y) := by
  induction vs generalizing x with
  | nil =>
    have eq : x = y := by
      funext i
      by_cases a : x i = y i
      · exact a
      exact False.elim (List.not_mem_nil (diff i a))
    rw [eq]
    exact fun _ t => t
  | cons i vs ih =>
    by_cases a : x i = y i
    · exact ih x le (fun j d =>
        List.mem_of_ne_of_mem (by rintro rfl; contradiction) (diff j d))
    have off : x i = false := by
      cases t : x i with
      | false => rfl
      | true => exact False.elim (a (t.trans (le i t).symm))
    have on : y i = true := by cases t : y i <;> simp_all
    have next : Below (F (toggle x i)) (F y) := by
      apply ih
      · intro j e
        by_cases u : j = i
        · subst j; exact on
        exact le j (by simpa [toggle,u] using e)
      intro j d
      by_cases u : j = i
      · subst j; simp [toggle,off,on] at d
      exact List.mem_of_ne_of_mem u (diff j (by simpa [toggle,u] using d))
    exact fun k p => next k (step x i off k p)

/-- All four inputs of an elementary face can be set before seeing any
output. Under return, the empty baseline plus these tests is complete. -/
theorem criterion (vs : List V) (all : ∀ i, i ∈ vs) (ret : ∀ x, F (F x) = x) :
    SingleContact.Monotone F ↔ F (fun _ => false) = (fun _ => false) ∧ Faces F := by
  constructor
  · intro h
    have t := (JointActivation.criterion ret).mp h
    exact ⟨t.1,necessary t.2⟩
  rintro ⟨zero,faces⟩ x y le
  apply chain _ vs x y le (fun i _ => all i)
  intro z i e k p
  have t := marginal vs all faces i k z (fun _ => false) e rfl
  rw [zero,p] at t
  cases r : F (toggle z i) k with
  | true => rfl
  | false => simp [r] at t

end UHM.LocalActivation

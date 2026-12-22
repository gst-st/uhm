import PulseContact
import PulseMetric
set_option autoImplicit false

/-! A metric test for external control of a two-site contact.
The third site and its polarity are existential conclusions. -/
namespace UHM.PulseSwitch
open PulseMetric PulseContact
variable {I : Type} [DecidableEq I] {F : (I → Bool) → (I → Bool)} {i j k : I}
variable (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)

def Switched (F : (I → Bool) → (I → Bool)) (i j : I) :=
  ∃ k, k ≠ i ∧ k ≠ j ∧ ∃ x on, Controlled F i j k x on

def Gain (vs : List I) (F : (I → Bool) → (I → Bool)) :=
  ∃ x y, dist vs x y = 1 ∧ dist vs (F x) (F y) = 3

include full nd

theorem one (x : I → Bool) (k : I) : dist vs x (PulseContact.flip k x) = 1 := by
  have e : (fun p => x p ^^ PulseContact.flip k x p) = PulseMetric.probe k := by
    funext p
    by_cases eq : p = k
    · subst p; simp [PulseMetric.probe,PulseContact.flip]
    · simp [PulseMetric.probe,PulseContact.flip,eq]
  rw [dist,e,weight_probe vs full nd]

omit [DecidableEq I] in
private theorem balance (h : Laws F i j) (x y : I → Bool) :
    dist vs (F x) (F y) + ((x i ^^ y i).toNat + (x j ^^ y j).toNat) =
    dist vs x y + ((F x i ^^ F y i).toNat + (F x j ^^ F y j).toNat) :=
  difference vs full nd (x := fun p => x p ^^ y p) (y := fun p => F x p ^^ F y p)
    h.distinct (fun p a b => by simp only [h.fixed _ p a b])

theorem isometric (h : Laws F i j) (simple : F = id ∨ F = swap i j) (x y : I → Bool) :
    dist vs (F x) (F y) = dist vs x y := by
  have eq := balance vs full nd h x y
  rcases simple with rfl|rfl
  · rfl
  · simp only [swap,ite_true,ite_eq_right h.distinct.symm] at eq ⊢
    omega

theorem three (h : Laws F i j) (switch : Switched F i j) : Gain vs F := by
  obtain ⟨k,ki,kj,x,on,rule⟩ := switch
  let z := PulseContact.probe i j x
  let w := PulseContact.flip k z
  have off : ∀ p, p ≠ i → p ≠ j → z p = x p := by
    intro p a b
    simp [z,PulseContact.probe,a,b]
  have a := rule z (fun p u v _ => off p u v)
  have b := rule w (fun p u v t => by simp [w,PulseContact.flip,t,off p u v])
  have step : dist vs z w = 1 := one vs full nd _ _
  refine ⟨z,w,step,?_⟩
  have eq := balance vs full nd h z w
  rw [step,a,b] at eq
  have hi : z i = true := by simp [z,PulseContact.probe]
  have hj : z j = false := by simp [z,PulseContact.probe,h.distinct.symm]
  have wi : w i = true := by simp [w,PulseContact.flip,ki.symm,hi]
  have wj : w j = false := by simp [w,PulseContact.flip,kj.symm,hj]
  have wk : w k = !(z k) := by simp [w,PulseContact.flip]
  rw [wk] at eq
  rw [a,b,wk]
  cases e : z k <;> cases on <;>
    simp [swap,e,h.distinct.symm,wi,wj,hi,hj] at eq ⊢ <;> exact eq

/-- A variable selector can be detected without seeing the switch. Even
one distorted distance entails a three-to-one ratio on a one-pulse pair. -/
theorem criterion (h : Laws F i j) :
    Switched F i j ↔ ∃ x y, dist vs (F x) (F y) ≠ dist vs x y := by
  constructor
  · intro s
    obtain ⟨x,y,u,v⟩ := three vs full nd h s
    exact ⟨x,y,by rw [u,v]; decide⟩
  · rintro ⟨x,y,d⟩
    exact (classify h vs full).resolve_left (fun e => d (isometric vs full nd h e x y))

theorem gain_iff (h : Laws F i j) : Gain vs F ↔ Switched F i j := by
  refine ⟨?_,three vs full nd h⟩
  rintro ⟨x,y,u,v⟩
  exact (criterion vs full nd h).mpr ⟨x,y,by rw [u,v]; decide⟩

end UHM.PulseSwitch

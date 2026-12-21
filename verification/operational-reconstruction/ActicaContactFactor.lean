import ActicaContactCuts
import ActicaRecontactTime
set_option autoImplicit false

namespace UHM.ContactCuts
open CarrierNeed Recontact

/-- Observe the larger and smaller loads and the joint response.
This map computes no command for the labelled dynamics. -/
def view (x y : Nat) : Pair :=
  ⟨max x y,min x y,reciprocal (max x y) (min x y)⟩

theorem symmetry (x y : Nat) : view x y = view y x := by
  unfold view
  rw [Nat.max_comm x y,Nat.min_comm x y]

theorem ordered {x y : Nat} (lo : x ≤ y) :
    view x y = ⟨y,x,reciprocal y x⟩ := by
  rw [view,Nat.max_eq_right lo,Nat.min_eq_left lo]

theorem tied (x : Nat) : view x x = ready x := by
  rw [ordered (Nat.le_refl _),(same_level _ _).mpr rfl]
  rfl

theorem apart {x y : Nat} (lo : x < y) :
    view x y = ⟨y,x,false⟩ := by
  rw [ordered (Nat.le_of_lt lo),Bool.eq_false_iff.mpr
    (show ¬ reciprocal y x = true from fun h => Nat.ne_of_gt lo ((same_level _ _).mp h))]

theorem receive {x y : Nat} (le : x ≤ y) :
    view (x+1) y = coupled id (view x y) := by
  rcases Nat.eq_or_lt_of_le le with e|lt
  · subst y
    rw [tied,symmetry,apart (Nat.lt_succ_self _)]
    exact (engage id _).symm
  rw [apart lt,ordered lt]
  exact (reach _ _ le).symm

/-- The autonomous repair cycle is an exact factor of *every* event
order. Its phase bit need not have been furnished to the raw pair. -/
theorem factor {F : Table} (law : UnitLaw F) {a b t x y : Nat}
    (h : Path F a b t x y) :
    view x y = Nat.repeat (coupled id) t (view a b) := by
  induction h with
  | start => rfl
  | left _ ok ih =>
    rw [receive ((law _ _).mp ok),ih]
    rfl
  | @right n i j _ ok ih =>
    rw [symmetry i (j+1),receive ((law _ _).mp ok),symmetry j i,ih]
    rfl

/-- Every state of the repair cycle can be prepared by an actual
ordered pair. Invalid mode/load combinations are excluded. -/
theorem image (z : Pair) :
    (∃ x y, view x y = z) ↔
    (∃ i, z = ready i) ∨ (∃ i r, r ≤ i ∧ z = spent i r) := by
  have sorted (x y : Nat) (lo : x ≤ y) :
      (∃ i, view x y = ready i) ∨ (∃ i r, r ≤ i ∧ view x y = spent i r) := by
    rcases Nat.eq_or_lt_of_le lo with e|lt
    · subst y
      exact .inl ⟨_,tied x⟩
    cases y with
    | zero => exact False.elim (Nat.not_lt_zero x lt)
    | succ n => exact .inr ⟨n,x,Nat.le_of_lt_succ lt,apart lt⟩
  constructor
  · rintro ⟨x,y,rfl⟩
    rcases Nat.le_total x y with lo|hi
    · exact sorted _ _ lo
    rw [symmetry]
    exact sorted _ _ hi
  rintro (⟨i,rfl⟩|⟨i,r,l,rfl⟩)
  · exact ⟨_,_,tied i⟩
  exact ⟨r,i+1,apart (Nat.lt_succ_of_le l)⟩

/-- Unlike the bit in the projection, the physical bit in the autonomous
pair has a causal role. A single erroneous setting cannot self-correct. -/
theorem false_alarm (g : Nat → Nat) (i r : Nat) (lo : r ≤ i) (k : Nat) :
    Nat.repeat (coupled g) k ⟨i+1,r,true⟩ = ⟨i+1,r,true⟩ := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change coupled g (Nat.repeat _ k _) = _
    rw [ih]
    exact stalled g _ _ (by omega)

theorem suppressed (g : Nat → Nat) (i k : Nat) :
    (Nat.repeat (coupled g) k ⟨i+1,i+1,false⟩).awake = false := by
  have eq (n : Nat) : Nat.repeat (coupled g) n (spent i (i+1)) =
      Nat.repeat rearm n (spent i (i+1)) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change coupled g (Nat.repeat _ n _) = rearm (Nat.repeat _ n _)
      obtain ⟨y,_,e⟩ := above i (i+1) n (Nat.lt_succ_self _)
      rw [ih,e]
      rfl
  obtain ⟨y,_,e⟩ := above i (i+1) k (Nat.lt_succ_self _)
  exact congrArg Pair.awake ((eq k).trans e)

end UHM.ContactCuts

import ActicaPredictRenewal
set_option autoImplicit false

/-! A finite predictive regime can be reached even when the full history
space has no finite cover. Exactly what does such an entry cost? -/
namespace UHM.PredictEntry
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open PredictClosure
variable {X A I Y : Type} (S : System X A I Y) (o : X) (p : List A)

def ClosedList (xs : List (Reach S o)) :=
  atWord S o p ∈ xs ∧ ∀ x ∈ xs, ∀ a, push S o a x ∈ xs

theorem rebase (u v : List A) :
    atWord S (run S p o) u = atWord S (run S p o) v ↔
      atWord S o (p++u) = atWord S o (p++v) := by
  rw [AccessProfile.same,AccessProfile.same,append,append]

theorem captured (f : Finite S (run S p o)) : ∃ xs, ClosedList S o p xs := by
  obtain ⟨slots,h⟩ := f
  obtain ⟨ps,rfl⟩ := representatives _ _ slots
  let xs := ps.map (fun w => atWord S o (p++w))
  have hit (w) : atWord S o (p++w) ∈ xs := by
    obtain ⟨v,m,e⟩ := List.mem_map.mp (h w)
    exact List.mem_map.mpr ⟨v,m,(rebase S o p v w).mp e⟩
  refine ⟨xs,by simpa using hit [],?_⟩
  intro x m a
  obtain ⟨w,_,rfl⟩ := List.mem_map.mp m
  change atWord S o ((p++w)++[a]) ∈ xs
  rw [List.append_assoc]
  exact hit _

theorem stays {xs} (c : ClosedList S o p xs) (w : List A) :
    atWord S o (p++w) ∈ xs := by
  have closed : ReachReturn.Closed (ReachReturn.classes S o) (· ∈ xs) :=
    fun x a h => c.2 x h a
  exact closed.keep c.1 ⟨w,ReachReturn.classRun S o p w⟩

/-- No enumeration of commands is needed for the obstruction. Returning
once to the old predictions makes all old experiments available again. -/
theorem cost (unbounded : ¬ Finite S o) (f : Finite S (run S p o)) :
    ¬ ∃ r, atWord S o (p++r) = atWord S o [] := by
  intro r
  obtain ⟨xs,c⟩ := captured S o p f
  apply unbounded
  refine ⟨xs,fun u => ?_⟩
  obtain ⟨w,e⟩ := (restart S o p).mpr r u
  exact e ▸ stays S o p c w

/-- For an exhaustive finite menu, list short representatives of the
part actually reachable after entry. The closed list can contain extras. -/
theorem criterion (actions : List A) (menu : ∀ a, a ∈ actions) :
    Finite S (run S p o) ↔ ∃ xs, ClosedList S o p xs := by
  refine ⟨captured S o p,?_⟩
  rintro ⟨xs,c⟩
  let T := ReachReturn.classes S o
  let x := atWord S o p
  have cover (y) (h : ReachReturn.Reach T x y) : y ∈ xs := by
    obtain ⟨w,rfl⟩ := h
    exact (ReachReturn.classRun S o p w).symm ▸ stays S o p c w
  refine ⟨(AccessDecision.words actions xs.length).map (atWord S (run S p o)),fun w => ?_⟩
  have path : ReachReturn.Reach T x (atWord S o (p++w)) := ⟨w,ReachReturn.classRun S o p w⟩
  obtain ⟨u,lt,e⟩ := ReachReturn.shortPath xs cover (.refl _ _) path
  exact List.mem_map.mpr ⟨u,(AccessDecision.listed _ menu _ _).mpr lt,
    (rebase S o p _ _).mpr ((ReachReturn.classRun _ _ _ _).symm.trans e)⟩

end UHM.PredictEntry

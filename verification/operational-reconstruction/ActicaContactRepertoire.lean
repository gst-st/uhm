import ActicaContactApprentice
set_option autoImplicit false

/-! In the settled observer, equal reports have an exact meaning on
the entire generated orbit. Equality of a carrier label is never used
as a measurement. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a : X}
  {base : List (Device X)} {xs : List X} {p q : X × X} {n : Nat}

theorem questions (L : X → X → X) (lamp : X → Bool) (a : X)
    (base : List (Device X)) (xs : List X) (n : Nat) :
    ∀ t ∈ (learner L lamp a base xs n).questions, Legal (bank L a xs) t.1 := by
  induction n with
  | zero => exact fun _ e => False.elim (List.not_mem_nil e)
  | succ n ih =>
    change ∀ t ∈ (tick L lamp a base xs (learner L lamp a base xs n)).questions, _
    rw [decision]
    split
    · rename_i u found
      intro t mt
      rcases List.mem_cons.mp mt with rfl|m
      · unfold propose ask at found
        obtain ⟨w,hw,m⟩ := List.mem_flatMap.mp (List.mem_of_find?_eq_some found)
        obtain ⟨p,_,rfl⟩ := List.mem_map.mp m
        obtain ⟨k,e⟩ := pathHistory L lamp a base xs n
        rw [e] at hw
        exact (actual hw).1
      exact ih t m
    split <;> exact ih

variable (h : Bench L lamp a)
include h

theorem classified (rest : Rest L lamp a base xs (learner L lamp a base xs n))
    (mp : p ∈ xs.map (capture L a (a,a))) (mq : q ∈ xs.map (capture L a (a,a))) :
    read L lamp a base (learner L lamp a base xs n).questions p =
      read L lamp a base (learner L lamp a base xs n).questions q ↔
    ∀ z, Accessible L a (bank L a xs) z → effect L p z = effect L q z := by
  constructor
  · obtain ⟨k,e⟩ := pathHistory L lamp a base xs n
    obtain ⟨miss,done⟩ := rest
    unfold propose at miss
    rw [e] at miss done
    exact exhausted h done miss mp mq
  intro same
  apply Prod.ext
  · exact congrArg (report L lamp base) (same a ⟨[],fun _ m => False.elim (List.not_mem_nil m),rfl⟩)
  apply List.map_congr_left
  intro t m
  apply Bool.eq_iff_iff.mpr
  rw [observation h,observation h,same _ ⟨_,questions L lamp a base xs n t m,rfl⟩]

def forward (L : X → X → X) (a x z : X) := L x (L a z)
def backward (L : X → X → X) (a x z : X) := L a (L x z)

/-- Normal form for a newly synthesized contact, with no independent
choice of how a compound actor will affect the next probe. -/
theorem compound (x y z : X) :
    forward L a (L x y) z = forward L a x (backward L a y (forward L a x z)) ∧
    backward L a (L x y) z = backward L a x (forward L a y (backward L a x z)) := by
  have row (r : X) : L (L x y) r = L x (L y (L x r)) := by
    have e := h.law.moves x y (L x r)
    rw [h.mirror x] at e
    exact e
  unfold forward backward
  rw [row,row,h.mirror a,h.mirror a]
  exact ⟨rfl,rfl⟩

theorem reverseRead (x z : X) :
    effect L (capture L a (a,a) x).swap z = backward L a x z := by
  let p := capture L a (a,a) x
  have inv : Reversible L p := ⟨h.mirror _,h.mirror _⟩
  apply faithful h.law p
  rw [inv.undo]
  change z = effect L (wait L (capture L a (a,a) x) 0) _
  rw [firstRead h]
  unfold backward
  rw [h.mirror a,h.mirror x]

end UHM.ContactTrace.Panel.Echo

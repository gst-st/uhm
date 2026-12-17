import InquirySelfMotion
set_option autoImplicit false

/-! A sharp order test. Requiring the autonomous step to commute with
each available exchange would rule out every movement on a connected
sector of size at least three. -/
namespace OperationalNetwork.Inquiry.OrderTest
open SelfMotion Routes Orientation
variable {X : Type} [DecidableEq X] {m : X → X → X}

def Commutes (m : X → X → X) :=
  ∀ a x, diagonal m (m a x) = m a (diagonal m x)

private theorem pair_fixed {u v x y : X} (diff : x ≠ y)
    (hx : swap u v x ≠ x) (hy : swap u v y ≠ y) : swap u v x = y := by
  by_cases i : x = u
  · rw [i,swap_left]
    by_cases j : y = v
    · exact j.symm
    exact False.elim (hy (swap_away (fun h => diff (i.trans h.symm)) j))
  by_cases i' : x = v
  · rw [i',swap_right]
    by_cases j : y = u
    · exact j.symm
    exact False.elim (hy (swap_away j (fun h => diff (i'.trans h.symm))))
  exact False.elim (hx (swap_away i i'))

/-- The entire orbit under external commands is trapped inside the
moving pair if every order test agrees. This uses no finiteness and
no injectivity assumption on the autonomous dynamics. -/
theorem pair (edges : ∀ a, ∃ u v, m a = swap u v) (eq : Commutes m)
    (x : X) (moves : diagonal m x ≠ x) (w : List X) :
    let y := w.foldl (fun b a => m a b) x
    y = x ∨ y = diagonal m x := by
  have back : diagonal m (diagonal m x) = x := (eq x x).trans ((of_swaps edges).1 x)
  have hold (a i j : X) (diff : j ≠ i) (f : diagonal m i = j) (g : diagonal m j = i) :
      m a i = i ∨ m a i = j := by
    by_cases fixed : m a i = i
    · exact .inl fixed
    have other : m a j ≠ j := by
      intro e
      exact fixed (by rw [← g,← eq,e])
    obtain ⟨u,v,h⟩ := edges a
    rw [h] at fixed other ⊢
    exact .inr (pair_fixed diff.symm fixed other)
  let inside := fun y => y = x ∨ y = diagonal m x
  suffices ∀ t, inside t → inside (w.foldl (fun b a => m a b) t) from this x (.inl rfl)
  induction w with
  | nil => exact fun _ h => h
  | cons a w ih =>
    intro t h
    apply ih (m a t)
    rcases h with rfl|rfl
    · exact hold a _ _ moves rfl back
    · exact (hold a _ _ moves.symm back rfl).symm

theorem commute_iff (edges : ∀ a, ∃ u v, m a = swap u v) (c : Connected m)
    (outside : ∀ x y : X, x ≠ y → ∃ z, z ≠ x ∧ z ≠ y) :
    Commutes m ↔ ∀ x, diagonal m x = x := by
  constructor
  · intro eq x
    by_cases h : diagonal m x = x
    · exact h
    obtain ⟨z,hx,hy⟩ := outside x _ (Ne.symm h)
    obtain ⟨w,hit⟩ := c x z
    exact False.elim ((pair edges eq x h w).elim
      (fun e => hx (hit.symm.trans e)) (fun e => hy (hit.symm.trans e)))
  intro rest a x
  rw [rest,rest]

theorem circuit_iff_order (edges : ∀ a, ∃ u v, m a = swap u v) (c : Connected m)
    (outside : ∀ x y : X, x ≠ y → ∃ z, z ≠ x ∧ z ≠ y)
    (lossless : Function.Injective (diagonal m)) (stable : Stable m)
    (points : List X) (full : ∀ x, x ∈ points) (z b : X) (different : z ≠ b) :
    Circuit (diagonal m) ↔ ¬ Commutes m := by
  have localLaw := of_swaps edges
  rw [circuit_iff localLaw points full z b different,commute_iff edges c outside]
  exact ⟨fun h quiet => h.2.2.2 (quiet z),fun h =>
    ⟨c,lossless,stable,fun fixed => h (all_or_none localLaw c lossless stable fixed)⟩⟩

theorem two : Connected (fun _ x : Bool => !x) ∧
    (∀ a : Bool, (fun x : Bool => !x) = swap a (!a)) ∧
    Commutes (fun _ x : Bool => !x) ∧
    ∀ x, diagonal (fun _ y : Bool => !y) x ≠ x := by
  refine ⟨?_,?_,fun _ _ => rfl,fun x => by cases x <;> decide⟩
  · intro a b
    cases a <;> cases b <;> first | exact ⟨[],rfl⟩ | exact ⟨[true],rfl⟩
  · intro a
    funext x
    cases a <;> cases x <;> rfl

end OperationalNetwork.Inquiry.OrderTest

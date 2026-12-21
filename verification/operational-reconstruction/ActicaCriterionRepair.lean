import ActicaCriterionSource
set_option autoImplicit false

namespace UHM.Criterion

/-- A real counterexample to substitution in the old profile is
repaired by the next episode. Both tests use fixed coordinates. -/
def repaired (r s : Book) :=
  ∃ p q, can r (p+1) q ∧ ¬ can r p (q+1) ∧ can s p (q+1) ∧
    can s (p+1) q

theorem repair_one {x y : Nat} {t : Book} {d : Bool}
    (ok : valid ((x+1,y)::t)) (dir : directed d (x+1) y t) :
    let r := view d ((x+1,y)::t)
    repaired (view d r) (view d (step r)) := by
  have back (u : Book) : view d (view d u) = u := by
    cases d
    · exact twice u
    rfl
  dsimp only
  rw [advances ok dir,back,back]
  refine ⟨x,y,⟨_,List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩,?_,
    ⟨_,List.mem_cons_self,Nat.le_refl _,Nat.le_succ _⟩,
    ⟨_,List.mem_cons_of_mem _ List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩⟩
  rintro ⟨e,mem,l,k⟩
  rcases List.mem_cons.mp mem with eq|old
  · subst e
    exact Nat.not_succ_le_self _ k
  have sz : x+1+y = t.length := ok.1
  have := earlier ok.2 _ old
  omega

theorem feedback {r : Book} (ok : valid r) (live : 1 < r.length) :
    repaired (view (bit r) r) (view (bit r) (step r)) := by
  cases r with
  | nil => exact False.elim (Nat.not_lt_zero _ live)
  | cons e t =>
    rcases e with ⟨x,y⟩
    have sz : x+y = t.length := ok.1
    rw [List.length_cons] at live
    rw [bit]
    cases sig : up x y t
    · have pos : 0 < y := by
        cases y
        · have a : 0 < x := by omega
          simp [up,a] at sig
        exact Nat.zero_lt_succ _
      cases y with
      | zero => exact False.elim (Nat.lt_irrefl _ pos)
      | succ j =>
        have old : valid ((j+1,x)::mirror t) := mirrored ok
        have dir : directed false (j+1) x (mirror t) := by
          change up x (j+1) (mirror (mirror t)) = false
          rw [twice,sig]
        have eq : view false ((j+1,x)::mirror t) = (x,j+1)::t := twice ((x,j+1)::t)
        have done := repair_one old dir
        dsimp only at done
        rw [eq] at done
        exact done
    have pos := of_decide_eq_true (Bool.and_eq_true_iff.mp sig).1
    cases x with
    | zero => exact False.elim (Nat.lt_irrefl _ pos)
    | succ i => exact repair_one (d:=true) ok sig

/-- Closing admission under the present standard would block every
new episode on every valid history, not just on this orbit. -/
theorem veto {r : Book} (ok : valid r) {e : Nat × Nat}
    (allowed : can r e.1 e.2) : ¬ valid (e::r) := by
  intro next
  have eq : e.1 + e.2 = r.length := next.1
  obtain ⟨z,inside,l,k⟩ := allowed
  have := earlier ok _ inside
  omega

/-- Even a compressed book giving identical comparisons must retain
each point of the exposed integer edge. -/
theorem indispensable {r s : Book} {m : Nat}
    (h : plane r (2*m)) (eq : same r s) (p : Nat) (le : p ≤ m) :
    (p,2*(m-p)) ∈ s := by
  have both := (same_order r s).mp eq
  obtain ⟨e,inside,l,k⟩ := (both p (2*(m-p))).mp ((h _ _).mpr (by omega))
  have bound := (h e.1 e.2).mp ((both _ _).mpr ⟨e,inside,Nat.le_refl _,Nat.le_refl _⟩)
  have point : e = (p,2*(m-p)) :=
    Prod.ext (show e.1 = p by omega) (show e.2 = 2*(m-p) by omega)
  exact point ▸ inside

end UHM.Criterion

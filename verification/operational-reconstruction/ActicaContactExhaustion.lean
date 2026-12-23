import ActicaContactFrontier
set_option autoImplicit false

/-! Saturation is a test on the actual retained paths. No bound on the
orbit size is passed to the test. The bound below is for the proof. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport

variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a : X} {pool : Path X} {n : Nat}

def Accessible (L : X → X → X) (a : X) (pool : Path X) (z : X) :=
  ∃ w, Legal pool w ∧ point L a w = z

def Limit (L : X → X → X) (a : X) (pool : Path X) (m : Nat) :=
  ∀ xs : List X, xs.Nodup → (∀ z ∈ xs, Accessible L a pool z) → xs.length ≤ m

theorem grows (ws : List (Path X)) : ws.Sublist (expand L lamp a pool ws) := by
  have aux (vs base : List (Path X)) : base.Sublist (vs.foldl (insert L lamp a) base) := by
    induction vs generalizing base with
    | nil => exact List.Sublist.refl _
    | cons v vs ih =>
      apply List.Sublist.trans _ (ih (insert L lamp a base v))
      unfold insert
      split
      · exact List.Sublist.refl _
      · exact List.Sublist.cons _ (List.Sublist.refl _)
  exact aux _ _

variable (h : Bench L lamp a)
include h

theorem fixed :
    closed L lamp a pool (layer L lamp a pool n) = true ↔
      ∀ z, Accessible L a pool z → Has L a (layer L lamp a pool n) z := by
  constructor
  · rintro stop _ ⟨w,legal,rfl⟩
    exact final h stop legal
  intro cover
  apply List.all_eq_true.mpr
  intro v mv
  obtain ⟨u,mu,p,mp,rfl⟩ := pushed.mp mv
  apply (recognized h).mpr (cover _ _)
  refine ⟨_,?_,rfl⟩
  intro r m
  rcases List.mem_cons.mp m with rfl|g
  · exact mp
  · exact (actual mu).1 _ g

theorem progress (more : ¬ closed L lamp a pool (layer L lamp a pool n) = true) :
    (layer L lamp a pool n).length < (layer L lamp a pool (n+1)).length := by
  have inc : (layer L lamp a pool n).Sublist (layer L lamp a pool (n+1)) := grows _
  apply Nat.lt_of_le_of_ne inc.length_le
  intro len
  apply more
  apply List.all_eq_true.mpr
  intro v m
  apply (recognized h).mpr
  rw [inc.eq_of_length len]
  exact included h _ m _

theorem lower (more : ¬ closed L lamp a pool (layer L lamp a pool n) = true) :
    n + 2 ≤ (layer L lamp a pool (n+1)).length := by
  have inc := progress h more
  induction n with
  | zero => exact inc
  | succ n ih =>
    have prior : ¬ closed L lamp a pool (layer L lamp a pool n) = true := by
      intro stop
      apply more
      apply (fixed h).mpr
      intro z hit
      obtain ⟨u,m,e⟩ := (fixed h).mp stop z hit
      exact ⟨u,(grows _).subset m,e⟩
    exact Nat.le_trans (Nat.succ_le_succ (ih prior (progress h prior))) inc

theorem terminates (cap : Limit L a pool (n+1)) :
    closed L lamp a pool (layer L lamp a pool n) = true := by
  have upper := cap _ (distinct h pool (n+1)) (by
    intro z m
    obtain ⟨w,m,e⟩ := List.mem_map.mp m
    exact ⟨w,(actual m).1,e⟩)
  rw [List.length_map] at upper
  by_cases hit : closed L lamp a pool (layer L lamp a pool n) = true
  · exact hit
  · exact False.elim (Nat.not_succ_le_self _ (Nat.le_trans (lower h hit) upper))

end UHM.ContactTrace.Panel.Echo

import ActicaAccessLoop
set_option autoImplicit false

/-! A finite stock exists exactly when instantaneous requests are
uniformly bounded and the bounded circuit tests pass. Infinite sets of
actions are allowed. -/
namespace UHM.AccessReserve
open StockScale StockPool StockReturn AccessLoop MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d) (o : X)

def BoundedDraw (b : Q) := ∀ (w : List X) a i,
  Fits (debit P a (run (lab P) w o) i) b

variable (s : Scale Q)
include s

theorem belowSum {Y : Type} (f : Y → Q) (xs : List Y) {y : Y} (m : y ∈ xs) :
    Fits (f y) (xs.map f).sum := by
  induction xs with
  | nil => contradiction
  | cons x xs ih =>
    rw [List.map_cons,List.sum_cons]
    rcases List.mem_cons.mp m with rfl|h
    · exact s.left _ _
    rw [s.comm]
    exact s.trans (ih h) (s.left _ _)

private theorem sumBound (f g : Fin d → Q) (le : ∀ i, Fits (f i) (g i)) :
    Fits (total f) (total g) := by
  unfold total
  induction List.finRange d with
  | nil => exact s.refl _
  | cons i l ih =>
    rw [List.map_cons,List.map_cons,List.sum_cons,List.sum_cons]
    exact s.add (le i) ih

/-- The total initial advance must dominate even the biggest single
request anywhere in the experiment, independently of the history. -/
theorem bound {B : Fin d → Q} (h : Solvent P o B) : BoundedDraw P o (total B) := by
  intro w a i
  have q := sumBound s _ _ (h w a)
  rw [plus s,plus s,s.comm (total B)] at q
  have t := s.trans q (s.add (pooledWord P s w o) (s.refl _))
  exact s.trans (belowSum s (debit P a (run (lab P) w o)) _ (List.mem_finRange i))
    (s.subtract t)

theorem shortBound (b : Q) (h : BoundedDraw P o b) (n : Nat) :
    Short P o n (fun _ => copies b n) := by
  intro w len a i
  have acc (u v : List X) (k : Nat) (le : v.length ≤ k) :
      Fits (spent P v (run (lab P) u o) i) (copies b k) := by
    induction k generalizing u v with
    | zero =>
      rw [List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero le)]
      exact s.refl _
    | succ k ih =>
      rw [copies]
      cases v with
      | nil => exact ⟨_,(s.empty _).symm⟩
      | cons c t =>
        have rest := ih (u++[c]) t (Nat.le_of_succ_le_succ le)
        rw [appendRun] at rest
        exact s.add (h u c i) rest
  cases n with
  | zero => contradiction
  | succ n =>
    apply s.trans _ (s.left _ _)
    rw [copies,s.comm]
    exact s.add (h w a i) (acc [] w n (Nat.le_of_lt_succ len))

theorem iffBounded (slots : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o slots) :
    (∃ B, Solvent P o B) ↔ Circuits P o slots.length ∧ ∃ b, BoundedDraw P o b := by
  constructor
  · rintro ⟨B,h⟩
    exact ⟨((criterion P o s slots cover B).mp h).1,total B,bound P o s h⟩
  rintro ⟨loops,b,h⟩
  exact ⟨_,(criterion P o s slots cover _).mpr ⟨loops,shortBound P o s b h _⟩⟩

/-- A finite list of representative histories and commands produces
a common bound by addition. The list of microstates can be infinite. -/
theorem finiteMenu (paths : List (List X)) (commands : List X)
    (all : AccessProfile.Covers (panel P) o (paths.map (atWord (panel P) o)))
    (menu : ∀ x a, ∃ c ∈ commands, debit P a x = debit P c x) :
    (∃ B, Solvent P o B) ↔ Circuits P o paths.length := by
  have r := iffBounded P o s _ all
  rw [List.length_map] at r
  rw [r]
  refine ⟨And.left,fun h => ⟨h,?_⟩⟩
  let bill := fun (p : List X) (a : X) => debit P a (run (lab P) p o)
  let cost := fun p => (commands.map fun a => total (bill p a)).sum
  refine ⟨(paths.map cost).sum,fun w a i => ?_⟩
  obtain ⟨p,hit,e⟩ := List.mem_map.mp (all w)
  have same := (AccessProfile.same _ _ _ _).mp e
  rw [runPanel,runPanel] at same
  obtain ⟨c,m,eq⟩ := menu (run (lab P) p o) a
  rw [← (reading P same a i).1,eq]
  exact s.trans (belowSum s (bill p c) _ (List.mem_finRange i))
    (s.trans (belowSum s (fun a => total (bill p a)) _ m) (belowSum s cost _ hit))

end UHM.AccessReserve

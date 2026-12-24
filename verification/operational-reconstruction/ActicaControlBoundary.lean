import ActicaShellProgram
set_option autoImplicit false

/-! The same commands that enable an exact code can destroy its
persistence. These are statements about one declared control alphabet
on one sector. No assumption that commands preserve energy is inferred. -/
namespace UHM.ControlBoundary
open MathFoundations.Autogeny.ActionObservation PersistentFrame
variable {X A O : Type} (S : System X A O Bool)

def Safe (x y : X) := ∀ w, ¬ Equivalent S (run S w x) (run S w y)
def Mobile := ∀ x y u v : X, x ≠ y → u ≠ v →
  ∃ p, run S p x = u ∧ run S p y = v
def Readable := ∃ x y, ¬Equivalent S x y
def Faithful := ∀ a, Function.Injective (S.step a)

theorem inheritPair {x y : X} (survives : Safe S x y) (p : List A) :
    Safe S (run S p x) (run S p y) := by
  intro q e
  apply survives (p ++ q)
  rwa [append,append]

theorem spread (mob : Mobile S) (live : ∃ x y, Safe S x y) :
    ∀ u v, u ≠ v → Safe S u v := by
  obtain ⟨x,y,h⟩ := live
  have ne : x ≠ y := by
    rintro rfl
    exact h [] (equivalent_refl _ _)
  intro u v diff
  obtain ⟨p,rfl,rfl⟩ := mob x y u v ne diff
  exact inheritPair S h p

/-- No finiteness requirement. One protected pair forces cancellation
on every distinct pair, including under commands outside the set of
exchanges. Conversely one observable difference suffices if commands
are injective and the entire ordered pair can be routed. -/
theorem classification [DecidableEq X] (mob : Mobile S) :
    (∃ x y, Safe S x y) ↔ Readable S ∧ Faithful S := by
  constructor
  · intro live
    have all := spread S mob live
    obtain ⟨x,y,h⟩ := live
    refine ⟨⟨x,y,h []⟩,?_⟩
    intro a u v e
    by_cases eq : u = v
    · exact eq
    · apply False.elim
      apply all u v eq [a]
      change Equivalent S (S.step a u) (S.step a v)
      rw [e]
      exact equivalent_refl _ _
  · rintro ⟨⟨x,y,readable⟩,faithful⟩
    have ne : x ≠ y := by
      rintro rfl
      exact readable (equivalent_refl _ _)
    have inj (p : List A) : Function.Injective (run S p) := by
      induction p with
      | nil => exact fun _ _ e => e
      | cons a _ ih => exact ih.comp (faithful a)
    refine ⟨x,y,?_⟩
    intro p e
    obtain ⟨q,l,r⟩ := mob _ _ x y (fun eq => ne (inj p eq)) ne
    have seen := carry S q e
    rw [l,r] at seen
    exact readable seen

private theorem coincide (w : List A) (x : X) :
    run S w x = ShellControl.run S.step w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (S.step a x)

theorem accessible [DecidableEq X] (conn : ShellControl.Connected S.step) : Mobile S := by
  let pair := fun a b : X => fun i : Bool => if i then b else a
  have two {a b : X} (ne : a ≠ b) : Function.Injective (pair a b) := by
    intro i j
    cases i <;> cases j
    · exact fun _ => rfl
    · exact fun e => False.elim (ne e)
    · exact fun e => False.elim (ne e.symm)
    · exact fun _ => rfl
  intro x y u v h k
  obtain ⟨p,_,e⟩ := ShellControl.encode conn (pair x y) (pair u v)
    (two h) (two k) (xs := [false,true]) (by decide)
  exact ⟨p,(coincide S p x).trans (e false (by decide)),
    (coincide S p y).trans (e true (by decide))⟩

theorem residual [DecidableEq X] (L : Roster X A O) (conn : ShellControl.Connected S.step) :
    (∃ a b : Frame S (prepare S L), a ≠ b) ↔ Readable S ∧ Faithful S :=
  (nontrivial S (constructed S L)).trans (classification S (accessible S conn))

/-- A single merger in addition to the exchanges gives a common
synchronizing preparation in a finite system. -/
theorem synchronize [DecidableEq X] (L : Roster X A O)
    (mob : Mobile S) {a : A} {x y : X} (ne : x ≠ y) (eq : S.step a x = S.step a y) :
    ∀ u v, Equivalent S (run S (prepare S L) u) (run S (prepare S L) v) := by
  intro u v
  let p := prepare S L
  by_cases diff : run S p u = run S p v
  · rw [show run S (prepare S L) u = run S (prepare S L) v from diff]
    exact equivalent_refl _ _
  · obtain ⟨q,l,r⟩ := mob _ _ x y diff ne
    apply constructed S L u v (q ++ [a])
    change Equivalent S (run S (q ++ [a]) (run S p u)) (run S (q ++ [a]) (run S p v))
    rw [append,append,l,r]
    change Equivalent S (S.step a x) (S.step a y)
    rw [eq]
    exact equivalent_refl _ _

end UHM.ControlBoundary

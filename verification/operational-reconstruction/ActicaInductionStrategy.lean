import ActicaInductionCriterion
set_option autoImplicit false

/-! The answer trace itself can drive the new experiment. Test when
the question trace can then serve as predictor, without retraining. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport
variable {X : Type} {L : X → X → X} {a b : X} {F H : X → X}

/-- One step at any common anchor decides re-use in a changed context,
provided the new context also preserves contacts. -/
theorem rebase (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (u : Preserves L L H) (q : X × X) (x : X) :
    H (effect L (a,b) x) = effect L q (H x) ↔
      ∀ t n, H (run L (a,b) t n) = run L q (H t) n := by
  rw [u.pair a b x,determined e faith span]
  constructor
  · intro eq t n
    have h := u.pair a b
    rw [eq] at h
    exact h.path t n
  intro all
  exact (determined e faith span _ _ (H x)).mp (((u.pair a b) x).symm.trans (all x 1))

/-- Exact criterion for crossing the two traces. Equality at one
second-generation probe is equivalent to unrestricted crossed use. -/
theorem exchange (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (u : Preserves L L F) (x : X) :
    F (effect L (F a,F b) x) = effect L (a,b) (F x) ↔
      Sends F (effect L (F a,F b)) (effect L (a,b)) := by
  refine ⟨fun h t => ?_,fun h => h x⟩
  have v := u.pair (F a) (F b)
  have eq := (determined e faith span _ _ (F x)).mp ((v x).symm.trans h)
  exact (v t).trans (congrFun eq _)

theorem square (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (u : Preserves L L F) :
    Sends F (effect L (F a,F b)) (effect L (a,b)) ↔
      Sends (F ∘ F) (effect L (a,b)) (effect L (a,b)) := by
  constructor
  · intro v t
    exact (congrArg F (u.pair a b t)).trans (v _)
  intro v
  exact (exchange e faith span u (F a)).mp ((congrArg F (u.pair a b a)).symm.trans (v a))

/-- Alternating the inquiry twice returns the original stride. Thus
even without a prior guarantee of surjectivity the new tour is full. -/
theorem crossed [DecidableEq X] (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (u : Preserves L L F)
    (h : Sends F (effect L (F a,F b)) (effect L (a,b))) (x : X) :
    Visits L (F a,F b) (F x) ∧
    ∀ t n, F (run L (F a,F b) t n) = run L (a,b) (F t) n := by
  have v := (square e faith span u).mp h
  have onto := (full (visits e faith span x) v).mp (visits e faith span (F (F x)))
  refine ⟨(full (visits e faith span x) (u.pair a b)).mpr ?_,h.path⟩
  intro y
  obtain ⟨z,hz⟩ := onto y
  exact ⟨F z,hz⟩

/-- All finite words of the source satisfy the square test. This
structural argument does not inspect the hidden word at replay. -/
theorem word (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (w : Word L F) :
    Preserves L L F ∧ Sends F (effect L (F a,F b)) (effect L (a,b)) := by
  have u : Preserves L L F := fun x y => (w.moves e.toLaw x y).symm
  refine ⟨u,(square e faith span u).mpr ?_⟩
  have shape : ∃ i, F = e.frame.shift i ∨ F = e.frame.row i := by
    clear u
    induction w with
    | empty => exact ⟨0,.inl rfl⟩
    | @push s f _ ih =>
      obtain ⟨k,rfl⟩ := covers e (e.honest faith a) span s
      rw [rowPoint e (e.honest faith a) span]
      obtain ⟨i,rfl|rfl⟩ := ih
      · refine ⟨2*k-i,.inr (funext fun t => ?_)⟩
        rw [Function.comp_apply,Mirror.row,e.frame.reflect,← e.frame.add,Int.sub_eq_add_neg]
        rfl
      exact ⟨2*k-i,.inl (funext (e.frame.product _ _))⟩
  obtain ⟨i,rfl|rfl⟩ := shape
  · intro t
    change e.frame.shift i (e.frame.shift i (e.frame.shift 1 t)) =
      e.frame.shift 1 (e.frame.shift i (e.frame.shift i t))
    simp only [← e.frame.add]
    exact congrArg (fun j => e.frame.shift j t) (by omega)
  intro t
  simp only [Function.comp_apply,e.frame.square]

end UHM.ContactLearning

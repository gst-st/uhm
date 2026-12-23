import ActicaInductionStrategy
set_option autoImplicit false

/-! An ambiguity after a single exposure, failure of a frozen drive,
and the exact price of an unrestricted continuation. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport
variable {X : Type} [DecidableEq X] {L : X → X → X} {a b : X}

/-- The first prediction in ordinary order has not been exposed. -/
theorem withheld (g : Chain L a b) :
    effect L (a,b) a ≠ a ∧ effect L (a,b) a ≠ b := by
  change L b (L a a) ≠ a ∧ L b (L a a) ≠ b
  rw [g.center]
  exact ⟨fun h => g.distinct (g.onlyCenter h).symm,
    fun h => g.distinct (g.law.cancel b (h.trans (g.center b).symm))⟩

/-- Any single question admits opposite continuations even among
contact words. Neither the anchor nor the next query is privileged. -/
theorem ambiguous (g : Chain L a b) (x : X) :
    ∃ F H : X → X, Word L F ∧ Word L H ∧ F x = H x ∧
      ∀ y, y ≠ x → F y ≠ H y :=
  ⟨id,L x,.empty,.push x .empty,(g.center x).symm,
    fun _ ne h => ne (g.onlyCenter h.symm).symm⟩

omit [DecidableEq X] in
/-- In the two indistinguishable worlds at a the second answer
changes the actual question, at every anchor. -/
theorem fork (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (ne : a ≠ b) (x : X) :
    effect L (L a a,L a b) x = effect L (b,a) x ∧
    effect L (a,b) x ≠ effect L (b,a) x := by
  have aa : L a a = a := e.honest faith a
  constructor
  · change L (L a b) (L (L a a) x) = L a (L b x)
    rw [aa,e.moves]
  exact fun h => commuteImpossible e faith ne span ((determined e faith span _ _ x).mp h)

omit [DecidableEq X] in
theorem frozen (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (ne : a ≠ b) (x : X) :
    L a (effect L (a,b) x) ≠ effect L (a,b) (L a x) := by
  have bad := fork e faith span ne (L a x)
  have y := (word e faith span (F := L a) (.push a .empty)).1
  rw [y.pair a b x,bad.1]
  exact Ne.symm bad.2

/-- Remove the restriction on the hidden response. Away from ANY
proper exposed set a different continuation remains possible. -/
theorem untested (ne : a ≠ b) (seen : X → Prop) (t : X) (fresh : ¬seen t)
    (F : X → X) : ∃ H : X → X, (∀ x, seen x → H x = F x) ∧ H t ≠ F t := by
  have other : ∃ z, z ≠ F t := by
    by_cases h : a = F t
    · exact ⟨b,fun e => ne (h.trans e.symm)⟩
    exact ⟨a,h⟩
  obtain ⟨z,nz⟩ := other
  refine ⟨fun x => if x = t then z else F x,fun x hx => ?_,?_⟩
  · exact ite_eq_right (show x ≠ t from fun eq => fresh (eq ▸ hx))
  change (if t = t then z else F t) ≠ F t
  rw [ite_eq_left (Eq.refl t)]
  exact nz

/-- Exact predictions can coexist with a stationary question after
the feedback connection. The first return alone cannot certify coverage. -/
theorem constant (g : Chain L a b) (u : X) :
    Preserves L L (fun _ => u) ∧ ¬ Visits L (u,u) u := by
  refine ⟨fun _ _ => (g.center u).symm,fun coversAll => ?_⟩
  have still (n : Nat) : run L (u,u) u n = u := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change L u (L u (run L (u,u) u n)) = u
      rw [g.twice,ih]
  obtain ⟨i,hi⟩ := coversAll a
  obtain ⟨j,hj⟩ := coversAll b
  exact g.distinct (hi.symm.trans ((still i).trans ((still j).symm.trans hj)))

end UHM.ContactLearning

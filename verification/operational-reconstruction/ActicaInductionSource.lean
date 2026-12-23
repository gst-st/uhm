import ActicaInductionMemory
import ActicaInductionLimits
import ActicaExperimentSource
set_option autoImplicit false

/-! The two exposed settings come from the instrument itself. The
operator that turns two readings into a policy does not know the
length, labels, origin or direction of the response orbit. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport SelfExperiment
variable {X : Type} [DecidableEq X] {L : X → X → X} {a b : X}

omit [DecidableEq X] in
private theorem sampling {m : Nat} {c : Int → X} (h : Chart L m c)
    (odd : m % 2 = 1) (all : Function.Surjective c) :
    Visits L (c 0,c (-2)) (c 0) := by
  have walk (n : Nat) : run L (c 0,c (-2)) (c 0) n = c (-4*n) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change L (c (-2)) (L (c 0) (run L _ _ n)) = _
      rw [ih,h.act,h.act]
      exact congrArg c (by omega)
  intro x
  obtain ⟨i,rfl⟩ := all x
  obtain ⟨j,hj⟩ := h.half odd i
  obtain ⟨k,hk⟩ := h.half odd j
  let n := (-k % (m : Int)).toNat
  have pos := h.pos
  have hn : (n : Int) = -k % (m : Int) :=
    Int.toNat_of_nonneg (Int.emod_nonneg _ (show (m : Int) ≠ 0 by omega))
  have eq : c (-2*n) = c j := by
    rw [← hk,show 2*k = -2*(-k) by omega,h.indices odd,h.eq,hn,Int.emod_emod]
  refine ⟨n,?_⟩
  rw [walk,← hj,show -4*(n : Int) = 2*(-2*n) by omega,h.cancelTwo odd]
  exact eq

theorem generated (xs : List X) (full : ∀ t, t ∈ xs) (ne : a ≠ b)
    (obs : ActicaOrbit.Observable L a b) (r : X) :
    let z := setting L (r,a,b) 1
    Chain L a z ∧ Generates L a z := by
  obtain ⟨faith,e,span⟩ := (ActicaOrbit.entrance xs full ne).mp obs
  have g : Chain L a b := ⟨e.toLaw,faith,ne,obs.2.2.2.1,obs.2.2.2.2⟩
  obtain ⟨m,pos,odd,all,per,act,ha,hb⟩ := normal e faith span
  have h : Chart L m (point e) := ⟨pos,per,act⟩
  let z := setting L (r,a,b) 1
  have atOne : z = point e (-2) := by
    obtain ⟨i,rfl⟩ := all r
    have step := h.clock i (↑((m+1)/2)) (by omega) 1
    rw [ha,hb] at step
    change (sample L _ 1).2.1 = _
    rw [step]
    rfl
  have visit : Visits L (a,z) a := by
    rw [atOne]
    exact sampling h odd all
  have fresh : a ≠ z := by
    intro eq
    rw [← eq] at visit
    obtain ⟨n,hit⟩ := visit b
    have home (i : Nat) : run L (a,a) a i = a := by
      induction i with
      | zero => rfl
      | succ i ih => exact (e.twiceA _).trans ih
    exact ne ((home n).symm.trans hit)
  let d : Encounter L a z := ⟨e.toLaw,e.twiceA,g.twice z⟩
  have gen : d.frame.Spans a := by
    intro x
    obtain ⟨n,rfl⟩ := visit x
    induction n with
    | zero => exact .start
    | succ n ih => exact .right (.left ih)
  obtain ⟨conn,thin⟩ := converse d faith gen
  exact ⟨⟨e.toLaw,faith,fresh,conn,thin⟩,d,gen⟩

/-- From the observable source to a two-exposure learner. No
assumption of an environment word is needed for the exact forward
criterion. A fixed contact word suffices for the crossed strategy. -/
theorem learner (xs : List X) (full : ∀ t, t ∈ xs) (ne : a ≠ b)
    (obs : ActicaOrbit.Observable L a b) (r : X) (F : X → X) (p q : X × X) (i j : Nat) :
    let z := setting L (r,a,b) 1
    let d := store L p a z i
    let s := store L q (F a) (F z) j
    (effect L d a ≠ a ∧ effect L d a ≠ z) ∧
    ((∀ n, F (run L d a n) = run L s (F a) n) ↔ Preserves L L F) ∧
    (Word L F → ∀ x,
      let test := trial L d s x (F x)
      (∀ n, F (test n).1 = (test n).2) ∧ ∀ y, ∃ n, (test n).1 = y) := by
  obtain ⟨g,e,span⟩ := generated xs full ne obs r
  let z := setting L (r,a,b) 1
  have out : Encounter L (F a) (F z) := ⟨g.law,g.twice _,g.twice _⟩
  refine ⟨?_,?_,fun w x => feedback e g.faithful span w p q x i j⟩
  · rw [kept g.law]
    exact withheld g
  unfold run
  rw [kept g.law,kept g.law]
  exact criterion e g.faithful span out (g.center _)

end UHM.ContactLearning

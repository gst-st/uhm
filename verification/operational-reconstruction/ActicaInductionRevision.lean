import ActicaInductionCorrection
set_option autoImplicit false

namespace UHM.ContactLearning
open ContactTransport OrbitSupport SelfExperiment
variable {X : Type} [DecidableEq X] {L : X → X → X} {a b : X} {H : X → X}

/-- The new pair is not selected by a search. Every step of the
original policy supplies another generating pair. -/
theorem successor (e : Encounter L a b) (g : Chain L a b)
    (span : e.frame.Spans a) (x : X) :
    Chain L x (effect L (a,b) x) ∧ Generates L x (effect L (a,b) x) := by
  let d := effect L (a,b)
  let p : Encounter L x (d x) := ⟨g.law,g.twice _,g.twice _⟩
  obtain ⟨m,pos,odd,all,per,act,_⟩ := normal e g.faithful span
  have h : Chart L m (point e) := ⟨pos,per,act⟩
  have ne : x ≠ d x := fun eq => g.distinct ((h.one odd all a b x).mp eq.symm).symm
  have gen : p.frame.Spans x := by
    obtain ⟨i,hi⟩ := all x
    have walk (n : Nat) : p.frame.Reaches x (point e (i+2*n)) := by
      induction n with
      | zero =>
        rw [Int.natCast_zero,Int.mul_zero,Int.add_zero,hi]
        exact .start
      | succ n ih =>
        have step : p.frame.Reaches x (effect L (x,d x) (point e (i+2*n))) :=
          .right (.left ih)
        rw [doubling e g.faithful span (a,b)] at step
        rw [show i+2*↑(n+1) = 1+(1+(i+2*n)) by omega]
        unfold point
        rw [e.frame.add,e.frame.add]
        exact step
    intro t
    obtain ⟨j,rfl⟩ := all t
    obtain ⟨k,hk⟩ := h.half odd (j-i)
    let n := (k % (m : Int)).toNat
    have hn : (n : Int) = k % (m : Int) :=
      Int.toNat_of_nonneg (Int.emod_nonneg _ (show (m : Int) ≠ 0 by omega))
    have eq : point e (2*n) = point e (j-i) := by
      rw [← hk,h.cancelTwo odd,h.eq,hn,Int.emod_emod]
    have v := walk n
    unfold point at v eq ⊢
    rw [e.frame.add,eq,← e.frame.add,show i+(j-i)=j by omega] at v
    exact v
  obtain ⟨conn,thin⟩ := converse p g.faithful gen
  exact ⟨⟨g.law,g.faithful,ne,conn,thin⟩,p,gen⟩

/-- Prediction and policy revision after one new transition. The
previous reply at x is the anchor. The first ordinary test is fresh. -/
theorem revision (e : Encounter L a b) (g : Chain L a b)
    (span : e.frame.Spans a) (u : Preserves L L H) (q s : X × X) (x : X) (j : Nat) :
    let z := effect L (a,b) x
    let d := effect L (x,z)
    let r := corrected L q (residual L q s (H x) (H z) j)
    (d x ≠ x ∧ d x ≠ z) ∧
    (∀ t n, H (Nat.repeat d n t) = Nat.repeat r n (H t)) ∧
    (Word L H → (∀ t n, H (Nat.repeat r n t) = Nat.repeat d n (H t)) ∧
      (∀ y, ∃ n, Nat.repeat r n (H x) = y)) := by
  obtain ⟨chain,p,gen⟩ := successor e g span x
  dsimp only
  rw [correction e g span]
  refine ⟨withheld chain,(u.pair x _).path,fun w => ?_⟩
  exact (crossed p g.faithful gen u (word p g.faithful gen w).2 x).symm

end UHM.ContactLearning

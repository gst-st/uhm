import ActicaInductionPath
import OrbitSeparation
set_option autoImplicit false

namespace UHM.ContactLearning
open ContactTransport OrbitSupport
variable {X Y : Type} {L : X → X → X} {M : Y → Y → Y} {a b : X} {F : X → Y}

/-- Once every state can be reached, all pairs act as translations in
the same *derived* coordinate. Agreement on a single probe suffices. -/
theorem determined (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (p q : X × X) (x : X) :
    effect L p x = effect L q x ↔ effect L p = effect L q := by
  have rep (u : X × X) : ∃ i, effect L u = e.frame.shift i := by
    obtain ⟨j,hj⟩ := covers e (e.honest faith a) span u.1
    obtain ⟨k,hk⟩ := covers e (e.honest faith a) span u.2
    refine ⟨2*k-2*j,?_⟩
    unfold effect
    rw [← hj,← hk,rowPoint e (e.honest faith a) span,rowPoint e (e.honest faith a) span]
    exact funext (e.frame.product _ _)
  obtain ⟨i,hi⟩ := rep p
  obtain ⟨j,hj⟩ := rep q
  rw [hi,hj]
  refine ⟨fun eq => ?_,fun eq => congrFun eq x⟩
  obtain ⟨k,rfl⟩ := covers e (e.honest faith a) span x
  unfold point at eq
  rw [← e.frame.add,← e.frame.add] at eq
  have per := (samePoint e span (i+k) (j+k)).mp eq
  rw [show i+k-(j+k)=i-j by omega] at per
  funext t
  have atT := per (e.frame.shift j t)
  rwa [← e.frame.add,Int.sub_add_cancel] at atT

theorem visits [DecidableEq X] (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (x : X) : Visits L (a,b) x := by
  obtain ⟨m,pos,_,all,per,_⟩ := normal e faith span
  obtain ⟨i,rfl⟩ := all x
  intro y
  obtain ⟨j,rfl⟩ := all y
  let n := ((j-i) % (m : Int)).toNat
  have hn : (n : Int) = (j-i) % (m : Int) :=
    Int.toNat_of_nonneg (Int.emod_nonneg _ (show (m : Int) ≠ 0 by omega))
  refine ⟨n,?_⟩
  change e.frame.shift n (e.frame.shift i a) = _
  rw [← e.frame.add]
  apply (per _ _).mpr
  rw [Int.add_emod,hn,Int.emod_emod,← Int.add_emod,Int.sub_add_cancel]

private theorem lift (e : Encounter L a b) (d : Encounter M (F a) (F b))
    (ok : Sends F (effect L (a,b)) (effect M (F a,F b))) (i : Int) :
    F (point e i) = point d i := by
  have plus (x : X) : F (e.frame.step x) = d.frame.step (F x) := ok x
  have minus (x : X) : F (e.frame.back x) = d.frame.back (F x) := by
    have h := congrArg d.frame.back (plus (e.frame.back x))
    rw [e.frame.fwd,d.frame.rev] at h
    exact h.symm
  cases i with
  | ofNat n => exact ok.path a n
  | negSucc n =>
    induction n with
    | zero => exact minus a
    | succ n ih =>
      exact (minus _).trans (congrArg d.frame.back ih)

/-- Only a single generating pair is tested. The output pair may
collapse or have a smaller period. Its orbit need not span Y. -/
theorem criterion [DecidableEq X] (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (d : Encounter M (F a) (F b)) (fixed : M (F a) (F a) = F a) :
    (∀ n, F (run L (a,b) a n) = run M (F a,F b) (F a) n) ↔ Preserves L M F := by
  rw [fromPath (visits e faith span a)]
  refine ⟨fun ok x y => ?_,fun h => h.pair a b⟩
  obtain ⟨i,rfl⟩ := covers e (e.honest faith a) span x
  obtain ⟨j,rfl⟩ := covers e (e.honest faith a) span y
  rw [reflectPoint e (e.honest faith a),lift e d ok,lift e d ok,lift e d ok,
    reflectPoint d fixed]

end UHM.ContactLearning

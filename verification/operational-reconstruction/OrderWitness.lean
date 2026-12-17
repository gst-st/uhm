import LocalChanges
set_option autoImplicit false

/-! Start with two recorded order comparisons. No stops, active labels
or internal commands have to be supplied. The extracted subexperiment
is the least one retaining both tests with their commands. -/
namespace UHM.OrderWitness
open UHM.EndogenousActions UHM.ActionAtoms UHM.ActicaSelection UHM.ContrastSelection
open UHM.DefectSelection UHM.LocalChanges
open OperationalNetwork.Refusal
open MathFoundations.Metatheory.DualActica13

variable {X : Type} [DecidableEq X] {m : X → X → X} {p q x y : X}
    (c : Census X) (d : Direct m) (h : Checks m)

include c d h in
/-- A single order conflict certifies activity of every label.
The witness for any label is one of three directly visited positions. -/
theorem detects (bad : conflict m p q x) (r : X) :
    m r x ≠ x ∨ m r (m p x) ≠ m p x ∨ m r (m q x) ≠ m q x := by
  by_cases a : m r x = x
  · by_cases b : m r (m p x) = m p x
    · by_cases e : m r (m q x) = m q x
      · have px : m p x ≠ x := by
          intro eq
          have pr := onlyIdle c d h eq a
          exact bad (by rw [pr,a,e])
        have qx : m q x ≠ x := by
          intro eq
          have qr := onlyIdle c d h eq a
          exact bad (by rw [qr,a,b])
        have qp : m q (m p x) ≠ m p x := by
          intro eq
          exact qx ((congrArg (fun z => m z x) (onlyIdle c d h eq b)).trans a)
        exact False.elim (bad (square d h (edge px) (edge qp) (edge qx)))
      exact .inr (.inr e)
    exact .inr (.inl b)
  exact .inl a

include c d h in
theorem live (bad : conflict m p q x) : Active m := by
  intro r
  rcases detects c d h bad r with f | f | f
  · exact ⟨_,f⟩
  · exact ⟨_,f⟩
  · exact ⟨_,f⟩

include c d h in
/-- In a nonempty sector, global commutation has a distinct signature:
one permanently idle label, and no fixed point of any other label. -/
theorem noSignal (start : X) :
    (∀ a b z, ¬ conflict m a b z) ↔
      ∃ i, (∀ z, m i z = z) ∧ ∀ j, i ≠ j → ∀ z, m j z ≠ z := by
  constructor
  · intro good
    obtain ⟨i,s⟩ := idleAt c d h start
    have idleAll : ∀ z, m i z = z := by
      intro z
      by_cases same : start = z
      · exact same ▸ s
      obtain ⟨j,step⟩ := d _ _ same
      rw [← step,Decidable.byContradiction (good i j start),s]
    exact ⟨i,idleAll,fun _ ne z f => ne (onlyIdle c d h (idleAll z) f)⟩
  · rintro ⟨i,f,_⟩ a b z bad
    obtain ⟨u,g⟩ := live c d h bad i
    exact g (f u)

def Keeps (m : X → X → X) (p q x y : X) (W : X → Prop) :=
  Closed m W ∧ Internal m W p ∧ Internal m W q ∧ W x ∧ W y

/-- An inclusion-least block, not just a minimizer of cardinality.
The endpoints are judged by the raw two-slot observation relation. -/
theorem least {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X) (sat : SatAll13Act S) (conn : Accessible B)
    (req : Requests B) (sep : Resolves B.op)
    (bad : Disagree B p q x) (ok : ¬ Disagree B p q y) :
    ∃ (W : X → Prop) (kept : Keeps B.op p q x y W),
      (∀ U, Keeps B.op p q x y U → ∀ z, W z → U z) ∧
      Count (Subtype W) 7 ∧
      let sub := restrict c (direct B sat conn req) (checks sep) kept.1
      Atom sub ∧ Eight sub := by
  have dir := direct B sat conn req
  have test := checks sep
  have f := (orderTest B p q x).mp bad
  have ne : p ≠ q := fun eq => f (by rw [eq])
  have a := live c dir test f
  let C := exchange c dir test a
  have ps : ∀ i j, i ≠ j → Pair (C i) (C j) := pairs c dir test a
  have pq := ps p q ne
  have hit := (defect pq x).mp f
  obtain ⟨k,hk⟩ : ∃ k, (C k).stop = y := cover c dir test a y
  have safe : ¬ Risk (C p) (C q) (C k).stop := by
    rw [hk]
    exact fun r => ok ((orderTest B p q y).mpr ((defect pq _).mpr r))
  have t : Triad (C p) (C q) (C k) :=
    ⟨pq,ps _ _ (fun e => safe (by rw [← e]; exact .left)),
      ps _ _ (fun e => safe (by rw [← e]; exact .right)),safe⟩
  let l := block (C p) (C q) (C k).stop
  have cl : Closed B.op (· ∈ l) := internalBlock ps (fun _ => rfl) t
  have start : x ∈ l := List.mem_append_left _ (pq.risk.mp hit)
  have finish : y ∈ l := by rw [← hk]; simp [l,block,squareAt]
  have keep : Keeps B.op p q x y (· ∈ l) :=
    ⟨cl,⟨_,by simp [l,block,broken],(C p).atStop⟩,
      ⟨_,by simp [l,block,broken],(C q).atStop⟩,start,finish⟩
  have bound : ∀ U, Keeps B.op p q x y U → ∀ z ∈ l, U z := by
    rintro U ⟨closed,hp,hq,hx,hy⟩
    exact pq.containsBlock (fun z hz => ⟨closed p hp z hz,closed q hq z hz⟩)
      ⟨x,hx,hit⟩ (hk.symm ▸ hy : U (C k).stop)
  have count : Count {x // x ∈ l} 7 := attachedCount (pq.distinct safe) rfl
  exact ⟨_,keep,bound,count,eight c dir test cl a count⟩

open Lean Elab Command in
run_cmd
  for decl in [``detects, ``live, ``noSignal, ``least] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms least
end UHM.OrderWitness

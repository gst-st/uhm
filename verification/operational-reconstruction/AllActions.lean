import EndogenousActions
set_option autoImplicit false

/-! Prediction for all commands of the source from a triple extracted
by the order test. Verify that the extra commands never merge orbits. -/
namespace UHM.AllActions
open UHM.EndogenousActions
open OperationalNetwork.Refusal

variable {X : Type} {m : X → X → X} {C : X → Exchange X}
    {i j k p x y u v : X}

/-- Carry an actual transition along a legal, simultaneous path.
The transferred transition is successful at every intermediate pair. -/
theorem carry (d : Direct m) (h : Checks m) (acts : ∀ i, (C i).go = m i)
    (path : SameChange (C i) (C j) (C k) x y u v) (e : Edge m p x y) : Edge m p u v := by
  induction path with
  | stay => exact e
  | @step x y u v key hx hy _ ih =>
    have through (a : X) (left : x ≠ (C a).stop) (right : y ≠ (C a).stop) :
        Edge m p ((C a).go x) ((C a).go y) := by
      have atX : Edge m a x ((C a).go x) :=
        ⟨(congrFun (acts a) x).symm,fun eq => left (((C a).fixed _).mp eq.symm)⟩
      have atY : Edge m a y ((C a).go y) :=
        ⟨(congrFun (acts a) y).symm,fun eq => right (((C a).fixed _).mp eq.symm)⟩
      exact ⟨square d h e atY atX,fun eq => e.moves ((C a).inj eq)⟩
    apply ih
    cases key
    · exact through i hx hy
    · exact through j hx hy
    · exact through k hx hy

variable [DecidableEq X]

/-- A command can fail only at its stop. If its displacement were
different from the word of that stop, it would work there too. -/
theorem predict (d : Direct m) (h : Checks m) (acts : ∀ i, (C i).go = m i)
    (t : Triad (C i) (C j) (C k)) (count : Count X 7) (e : Edge m p x y) :
    let r := read (C i) (C j) (C k)
    r x ^^^ r y = r (C p).stop := by
  let r := read (C i) (C j) (C k)
  let s := (C p).stop
  let z := r x ^^^ r y
  change z = r s
  by_cases same : z = r s
  · exact same
  have nz : r s ^^^ z ≠ 0#3 := fun eq =>
    same ((BitVec.xor_right_inj (r s)).mp (eq.trans BitVec.xor_self.symm))
  obtain ⟨a,ha⟩ := (show ∀ b : BitVec 3, b ≠ 0#3 → ∃ a, code a = b by decide) _ nz
  let v := slot (C i) (C j) (C k) a
  have hit : r v = r s ^^^ z := (t.readout a).trans ha
  have path : SameChange (C i) (C j) (C k) x y s v := by
    apply (t.orbits count).mpr
    change z = r s ^^^ r v
    rw [hit,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
  have fail := carry d h acts path e
  have fixed : m p s = s := by rw [← acts];exact (C p).atStop
  exact False.elim (fail.moves (fixed.symm.trans fail.to))

/-- All available commands, not merely the three used for the coordinates. -/
def Together (m : X → X → X) (x y u v : X) :=
  ∃ w, Walk m x w u ∧ Walk m y w v

omit [DecidableEq X] in
theorem expand (acts : ∀ i, (C i).go = m i)
    (path : SameChange (C i) (C j) (C k) x y u v) : Together m x y u v := by
  induction path with
  | stay => exact ⟨[],.done _,.done _⟩
  | @step x y u v key hx hy _ ih =>
    obtain ⟨w,a,b⟩ := ih
    have through (l : X) {z} (ne : z ≠ (C l).stop) : Edge m l z ((C l).go z) :=
      ⟨(congrFun (acts l) z).symm,fun eq => ne (((C l).fixed _).mp eq.symm)⟩
    cases key
    · exact ⟨i::w,.more (through i hx) a,.more (through i hy) b⟩
    · exact ⟨j::w,.more (through j hx) a,.more (through j hy) b⟩
    · exact ⟨k::w,.more (through k hx) a,.more (through k hy) b⟩

theorem allOrbits (d : Direct m) (h : Checks m) (acts : ∀ i, (C i).go = m i)
    (t : Triad (C i) (C j) (C k)) (count : Count X 7) :
    let r := read (C i) (C j) (C k)
    Together m x y u v ↔ r x ^^^ r y = r u ^^^ r v := by
  let r := read (C i) (C j) (C k)
  constructor
  · rintro ⟨w,a,b⟩
    induction a generalizing y v with
    | done => cases b; rfl
    | @more p x z u w left _ ih =>
      cases b with
      | @more _ _ s _ _ right rest =>
        have same : r x ^^^ r z = r y ^^^ r s :=
          (predict d h acts t count left).trans (predict d h acts t count right).symm
        refine Eq.trans ?_ (ih rest)
        change r x ^^^ r y = r z ^^^ r s
        rw [← BitVec.xor_right_inj (r z),← BitVec.xor_assoc (r z) (r z),BitVec.xor_self,
          BitVec.zero_xor,← BitVec.xor_assoc,BitVec.xor_comm (r z),same]
        rw [BitVec.xor_comm (r y),BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]
  · exact fun eq => expand acts ((t.orbits count).mpr eq)

open Lean Elab Command in
run_cmd
  for decl in [``carry, ``predict, ``expand, ``allOrbits] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms allOrbits
end UHM.AllActions

import OrderWitness
set_option autoImplicit false

/-! Minimal observation quotients and inclusion-minimal experiments.
A command can be attempted even at its stop. A successful joint walk
would forbid exactly the step that makes the result below possible. -/

namespace UHM.UniversalProbe
open UHM.EndogenousActions UHM.ActicaSelection UHM.ContrastSelection
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13

variable {X Y : Type} {m : X → X → X} {p x y s z : X}

/-- Observe one arbitrary question under actual total command attempts. -/
def observe (m : X → X → X) (f : X → Y) : System X X Unit Y :=
  ⟨m,fun _ => f⟩

/-- A move p has stop s. A second move fixing the first endpoint
can take the other endpoint to s. -/
theorem turn [DecidableEq X] (d : Direct m) (h : Checks m) (e : Edge m p x y) (atS : m p s = s) :
    ∃ b, m b x = x ∧ m b y = s := by
  have ys : y ≠ s := fun eq => e.moves ((back d h e).to.symm.trans
    (by rw [eq,atS]))
  obtain ⟨b,hit⟩ := d _ _ ys
  exact ⟨b,transport d h (back d h e) ⟨hit,ys⟩ atS,hit⟩

/-- Both endpoints can be shifted together to any other successful
edge of the same label, in at most one successful simultaneous move. -/
theorem slide (d : Direct m) (h : Checks m) (e : Edge m p x y)
    (diff : x ≠ z) (ok : m p z ≠ z) :
    ∃ a, m a x = z ∧ m a y = m p z := by
  obtain ⟨a,hit⟩ := d _ _ diff
  have u : Edge m a x z := ⟨hit,diff⟩
  exact ⟨a,hit,square d h u (edge ok) e⟩

variable [DecidableEq X] (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
  (f : X → Y)

include c d h live in
theorem steer (e : Edge m p x y) (atS : m p s = s) (zs : z ≠ s) :
    ∃ w, w.length ≤ 2 ∧ run (observe m f) w x = z ∧ run (observe m f) w y = s := by
  by_cases eq : x = z
  · obtain ⟨b,l,r⟩ := turn d h e atS
    exact ⟨[b],by simp,l.trans eq,r⟩
  have ok : m p z ≠ z := fun fix => zs (uniqueStop c d h live fix atS)
  obtain ⟨a,l,r⟩ := slide d h e eq ok
  obtain ⟨b,t,u⟩ := turn d h (edge ok) atS
  exact ⟨[a,b],by simp, (congrArg (m b) l).trans t,(congrArg (m b) r).trans u⟩

include c d h live in
/-- The word may depend on the two candidate preparations and the probe.
It never depends on which preparation was actually supplied. -/
theorem two [DecidableEq Y] (varies : ∃ i j, f i ≠ f j) (ne : x ≠ y) :
    ∃ w, w.length ≤ 2 ∧ f (run (observe m f) w x) ≠ f (run (observe m f) w y) := by
  obtain ⟨p,act⟩ := d x y ne
  obtain ⟨s,stop⟩ := stopExists c d h live p
  obtain ⟨i,j,diff⟩ := varies
  have opposite : ∃ z, f z ≠ f s := by
    by_cases same : f i = f s
    · exact ⟨j,fun eq => diff (same.trans eq.symm)⟩
    exact ⟨i,same⟩
  obtain ⟨z,nz⟩ := opposite
  obtain ⟨w,len,l,r⟩ := steer c d h live f (show Edge m p x y from ⟨act,ne⟩)
    stop (fun eq => nz (congrArg f eq))
  exact ⟨w,len,by rw [l,r];exact nz⟩

include c d h live in
theorem quotient [DecidableEq Y] (varies : ∃ i j, f i ≠ f j) :
    Equivalent (observe m f) x y ↔ x = y := by
  refine ⟨fun eq => ?_, fun same => same ▸ equivalent_refl _ _⟩
  by_cases same : x = y
  · exact same
  obtain ⟨w,_,bad⟩ := two c d h live f varies same
  exact False.elim (bad ((equivalent_iff_all_words _ _ _).mp eq () w))

include c d h live in
/-- Every ordered pair of distinct preparations can be sent to every
other such pair in at most three shared attempts. -/
theorem ordered {u v : X} (ne : x ≠ y) (goal : u ≠ v) :
    ∃ w, w.length ≤ 3 ∧ run (observe m f) w x = u ∧ run (observe m f) w y = v := by
  obtain ⟨p,xp⟩ := d x y ne
  obtain ⟨q,uq⟩ := d u v goal
  obtain ⟨s,stop⟩ := stopExists c d h live p
  have pad {a b : X} (e : Edge m q a b)
      (w : List X) (len : w.length ≤ 2)
      (l : run (observe m f) w x = a) (rgt : run (observe m f) w y = b) :
      ∃ w, w.length ≤ 3 ∧ run (observe m f) w x = u ∧ run (observe m f) w y = v := by
    by_cases eq : a = u
    · have bv := e.to.symm.trans ((congrArg (m q) eq).trans uq)
      exact ⟨w,Nat.le.step len,l.trans eq,rgt.trans bv⟩
    have ok : m q u ≠ u := fun stuck => goal (stuck.symm.trans uq)
    obtain ⟨t,atA,atB⟩ := slide d h e eq ok
    have post (w' : List X) (x' : X) :
        run (observe m f) (w' ++ [t]) x' = m t (run (observe m f) w' x') := by
      induction w' generalizing x' with
      | nil => rfl
      | cons _ _ ih => exact ih _
    refine ⟨w ++ [t],by simpa using len,?_,?_⟩
    · rw [post,l,atA]
    · rw [post,rgt,atB,uq]
  by_cases eq : q = p
  · subst q
    exact pad ⟨xp,ne⟩ [] (by simp) rfl rfl
  have move : m q s ≠ s := fun fixed => eq (onlyIdle c d h fixed stop)
  obtain ⟨w,len,l,r⟩ := steer c d h live f (show Edge m p x y from ⟨xp,ne⟩) stop move
  exact pad (back d h (edge move)) w len l r

include c d h live in
/-- Even a single invariant identification between distinct positions
forces every pair to be identified. -/
theorem collapse (R : X → X → Prop) (refl : ∀ u, R u u)
    (keep : ∀ p a b, R a b → R (m p a) (m p b)) (ne : x ≠ y) (hit : R x y) :
    ∀ a b, R a b := by
  intro a b
  by_cases eq : a = b
  · rw [eq];exact refl _
  obtain ⟨w,len,l,r⟩ := ordered c d h live (fun _ => ()) ne eq
  rw [← l,← r]
  clear l r len
  induction w generalizing x y with
  | nil => exact hit
  | cons t _ ih =>
    have neq : m t x ≠ m t y := fun same => ne (by
      have z := congrArg (m t) same
      rwa [undo d h,undo d h] at z)
    exact ih neq (keep _ _ _ hit)

section Bridge
variable {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool} (B : Sector S r X)

omit [DecidableEq X] in
/-- Lift a local command word through representatives. Each evaluation
takes place on the raw source, not on an assumed action table. -/
theorem lift (o : O) (w : List X) (x : X) {a : S.C.Obj}
    (start : Equivalent (contexts S r) a (B.rep x)) :
    r o (run (contexts S r) (w.map (fun k => .inl (B.rep k))) a) =
    r o (B.rep (run (observe B.op (fun u => r o (B.rep u))) w x)) := by
  induction w generalizing x a with
  | nil => exact start _ (.seed o)
  | cons k _ ih =>
    exact ih (B.op k x) (representative B (equivalent_refl _ (B.rep k)) start)

include c in
/-- With an observed order conflict, one nonconstant declared question
and only left commands suffice. Neither a census of size seven nor a
second order observation is needed. -/
theorem source (sat : SatAll13Act S) (conn : Accessible B)
    (req : Requests B) (sep : Resolves B.op) {i j t : X} (bad : Disagree B i j t)
    (o : O) (varies : ∃ u v, r o (B.rep u) ≠ r o (B.rep v)) (ne : x ≠ y) :
    ∃ w : List X, w.length ≤ 2 ∧
      r o (run (contexts S r) (w.map (fun k => .inl (B.rep k))) (B.rep x)) ≠
      r o (run (contexts S r) (w.map (fun k => .inl (B.rep k))) (B.rep y)) := by
  have dir := direct B sat conn req
  have test := checks sep
  have active := OrderWitness.live c dir test ((orderTest B _ _ _).mp bad)
  obtain ⟨w,len,neq⟩ := two c dir test active (fun u => r o (B.rep u)) varies ne
  exact ⟨w,len,by
    rw [lift B o w x (equivalent_refl _ _),lift B o w y (equivalent_refl _ _)]
    exact neq⟩
end Bridge

namespace Sharp
open EndogenousExamples
abbrev P := Point 3

/-- Addresses 4 and 7 yield true (positions are stored zero-based).
The two inputs have addresses 1 and 2. Neither orientation of any
single substitution distinguishes them, yet 5 then 4 does. -/
def lamp (x : P) := decide (x = 3 ∨ x = 6)

theorem needsTwo :
    lamp 0 = lamp 1 ∧
    (∀ p : P, lamp (step p 0) = lamp (step p 1) ∧ lamp (step 0 p) = lamp (step 1 p)) ∧
    lamp (step 3 (step 4 0)) ≠ lamp (step 3 (step 4 1)) := by decide

/-- The pair with addresses (1,2) cannot reach (1,4) in two attempts. -/
theorem needsThree :
    ∀ w, (run (observe (@step 3) lamp) w 0 = 0) →
      (run (observe (@step 3) lamp) w 1 = 3) → 3 ≤ w.length := by
  intro w
  match w with
  | [] => decide
  | [p] =>
    exact (show ∀ i : P, step i 0 = 0 → step i 1 = 3 → 3 ≤ 1 by decide) p
  | [p,q] =>
    exact (show ∀ i j : P, step j (step i 0) = 0 → step j (step i 1) = 3 → 3 ≤ 2 by decide) p q
  | _ :: _ :: _ :: _ => exact fun _ _ => Nat.le_add_left _ _

end Sharp
open Lean Elab Command in
run_cmd
  for decl in [``turn, ``slide, ``steer, ``two, ``quotient, ``ordered, ``collapse, ``lift, ``source,
      ``Sharp.needsTwo, ``Sharp.needsThree] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms source
#print axioms ordered
#print axioms collapse
end UHM.UniversalProbe

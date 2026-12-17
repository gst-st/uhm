import FirstVariation
import UniversalProbe

/-! Characterize the whole class by observable information tests.
No one-step request, named inverse, group, number of cuts, unique
refusal or cardinality target is included in the tests. -/
set_option autoImplicit false
namespace UHM.InformationLaws
open UHM.EndogenousActions UHM.ContrastSelection UHM.ActicaSelection UHM.GeneratedClosure
open OperationalNetwork.Refusal
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation

variable {X : Type} {m : X → X → X}

/-- The output at any fixed preparation identifies the applied object. -/
def Faithful (m : X → X → X) := ∀ p q x, m p x = m q x → p = q

/-- Comparability on genuine successes, excluding the refusal convention. -/
def Joint (m : X → X → X) :=
  ∀ p q, p ≠ q → ∃ x, m p x ≠ x ∧ m q x ≠ x

/-- A partition of the classes is transported on the successful domain
if equality within that partition is preserved and reflected. -/
def Transport (m : X → X → X) (f : X → Bool) :=
  ∀ {p x y u v}, Edge m p x y → Edge m p u v → (f x = f u ↔ f y = f v)

def Sufficient (m : X → X → X) :=
  ∀ x y, x ≠ y → ∃ f : X → Bool, Transport m f ∧ f x ≠ f y

theorem partition {f b} (bit : Contrast m f b) : Transport m f := by
  intro p x y u v a t
  rw [bit a,bit t]
  exact (show ∀ i j k : Bool, i = j ↔ (i ^^ k) = (j ^^ k) by decide) _ _ _

variable [DecidableEq X] (c : Census X)

/-- The mask is computed by testing whether some success changes the
answer. No arbitrary choice of reference edges is required. -/
def mask (c : Census X) (m : X → X → X) (f : X → Bool) (p : X) :=
  c.states.any fun x => f x != f (m p x)

omit [DecidableEq X] in
theorem effect {f} (stable : Transport m f) : Contrast m f (mask c m f) := by
  intro a x y e
  by_cases found : mask c m f a = true
  · obtain ⟨u,_,ne⟩ := List.any_eq_true.mp found
    have diff : f u ≠ f (m a u) := by simpa using ne
    have moves : m a u ≠ u := fun g => diff (congrArg f g.symm)
    have eq := stable e (edge moves)
    rw [found]
    exact (show ∀ i j k l : Bool, (i = k ↔ j = l) → k ≠ l → j = (i ^^ true)
      by decide) _ _ _ _ eq diff
  have fixed : f x = f y := by
    by_cases same : f x = f y
    · exact same
    exact False.elim (found (List.any_eq_true.mpr ⟨x,c.all x,by simp [e.to,same]⟩))
  rw [Bool.eq_false_iff.mpr found,Bool.xor_false,fixed]

include c
omit [DecidableEq X] in
theorem effects (input : Faithful m) (trial : Joint m) (bits : Sufficient m) :
    Resolves m := by
  intro p q ne
  obtain ⟨x,a,b⟩ := trial p q ne
  obtain ⟨f,t,diff⟩ := bits (m p x) (m q x) (fun eq => ne (input p q x eq))
  have law : Contrast m f (mask c m f) := effect c t
  refine ⟨f,mask c m f,law,fun eq => diff ?_⟩
  rw [law (edge a),law (edge b),eq]

theorem recovered (input : Faithful m) (trial : Joint m) (bits : Sufficient m)
    (many : ∃ x y : X, x ≠ y) : Direct m ∧ Checks m ∧ Active m := by
  refine ⟨fun x y _ => onto c (fun i => m i x) (fun i j => input i j x) y,
    checks (effects c input trial bits),?_⟩
  obtain ⟨x,y,diff⟩ := many
  intro p
  have existsOther : ∃ q, p ≠ q := by
    by_cases eq : p = x
    · exact ⟨y,eq.symm ▸ diff⟩
    exact ⟨x,eq⟩
  obtain ⟨q,pq⟩ := existsOther
  obtain ⟨u,a,_⟩ := trial p q pq
  exact ⟨u,a⟩

variable (d : Direct m) (h : Checks m) (a : Active m)
include d h a

theorem observed : Sufficient m := by
  intro x y ne
  obtain ⟨p,e⟩ := d x y ne
  let C := exchange c d h a
  have ps : ∀ i j, i ≠ j → Pair (C i) (C j) := pairs c d h a
  have cov : ∀ z, ∃ i, (C i).stop = z := cover c d h a
  let t := some (C p).stop
  let f := ObservableCuts.cut c C t
  obtain ⟨_,yes,law⟩ := ObservableCuts.character c ps cov (show t ≠ none by simp [t])
  have bit : Contrast m (fun x => f (some x)) (fun i => f (some (C i).stop)) := by
    intro i u v r
    have g := law (g := CompletedCycles.complete (C i)) (CompletedCycles.commute ps i) (some u)
    rw [CompletedCycles.edge (F := C i) r.to r.moves] at g
    exact g
  refine ⟨_,partition bit,?_⟩
  have g : f (some y) = (f (some x) ^^ f t) :=
    bit (show Edge m p x y from ⟨e,ne⟩)
  change f t = true at yes
  change f (some x) ≠ f (some y)
  rw [g,yes]
  exact (show ∀ b : Bool, b ≠ (b ^^ true) by decide) _

theorem joint : Joint m := by
  intro p q ne
  let C := exchange c d h a
  have t : Pair (C p) (C q) := pairs c d h a p q ne
  let z := (C q).go (C p).stop
  have first : z ≠ (C p).stop := fun v => t.different (((C q).fixed _).mp v)
  have second : z ≠ (C q).stop := (C q).avoids t.different
  exact ⟨z,fun e => first (((C p).fixed _).mp e),fun e => second (((C q).fixed _).mp e)⟩

omit d h a in
/-- Exact criterion on any nontrivial finite carrier. -/
theorem characterize (many : ∃ x y : X, x ≠ y) :
    (Faithful m ∧ Joint m ∧ Sufficient m) ↔ (Direct m ∧ Checks m ∧ Active m) := by
  refine ⟨fun t => recovered c t.1 t.2.1 t.2.2 many,?_⟩
  rintro ⟨dir,test,live⟩
  refine ⟨?_,joint c dir test live,observed c dir test live⟩
  intro i j x eq
  by_cases hit : m i x = x
  · exact onlyIdle c dir test hit (eq.symm.trans hit)
  exact single dir test (edge hit) ⟨eq.symm,Ne.symm hit⟩

omit c d h a [DecidableEq X] in
theorem selfSuccess (atInput : Faithful m) (self : ∀ z, m z z = z)
    {p x : X} (diff : p ≠ x) : m p x ≠ x :=
  fun eq => diff (atInput _ _ _ (eq.trans (self x).symm))

omit c d h a [DecidableEq X] in
theorem atSelf (atInput : Faithful m) (self : ∀ z, m z z = z)
    {p q : X} (diff : p ≠ q) : conflict m p q p := by
  unfold conflict
  rw [self p]
  exact selfSuccess atInput self (Ne.symm (selfSuccess atInput self diff.symm))

omit c d h a in
/-- A single equality of the two orders for distinct labels gives
three distinct objects in a self-calibrated faithful sector. -/
theorem jointly (atInput : Faithful m) (self : ∀ z, m z z = z)
    {p q y : X} (diff : p ≠ q) (same : ¬ conflict m p q y) : Joint m := by
  have yp : y ≠ p := fun e => same (e.symm ▸ atSelf atInput self diff)
  have yq : y ≠ q := fun e => same (e.symm ▸ (Ne.symm (atSelf atInput self diff.symm)))
  intro i j ne
  have spare : ∃ z, i ≠ z ∧ j ≠ z := by
    by_cases ip : i = p
    · subst i
      by_cases jq : j = q
      · exact ⟨y,yp.symm,jq.symm ▸ yq.symm⟩
      exact ⟨q,diff,jq⟩
    by_cases jp : j = p
    · subst j
      by_cases iq : i = q
      · exact ⟨y,iq.symm ▸ yq.symm,yp.symm⟩
      exact ⟨q,iq,diff⟩
    exact ⟨p,ip,jp⟩
  obtain ⟨z,iz,jz⟩ := spare
  exact ⟨z,selfSuccess atInput self iz,selfSuccess atInput self jz⟩

end UHM.InformationLaws

namespace UHM.InformationLaws
open UHM.EndogenousActions UHM.ContrastSelection UHM.ActicaSelection UHM.GeneratedClosure
open OperationalNetwork.Refusal
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
variable {S : Actica13Sig} {O X : Type} {r : O → S.C.Obj → Bool} (B : Sector S r X)

/-- The premise concerns the results of the evaluation in Actica
compared by all future substitutions, prior to taking a sector table. -/
def Reflects : Prop :=
  ∀ p q x, Equivalent (contexts S r) ((S.eval (S.ρ (B.rep p))).obj (B.rep x))
    ((S.eval (S.ρ (B.rep q))).obj (B.rep x)) →
    Equivalent (contexts S r) (B.rep p) (B.rep q)

theorem faithfulIff (sat : SatAll13Act S) : Reflects B ↔ Faithful B.op := by
  obtain ⟨_,_,_,_,evalEq,_⟩ := sat
  constructor
  · intro t p q x e
    refine B.distinct _ _ (t p q x ?_)
    rw [← evalEq,← evalEq]
    have traceEq := B.records p x
    rw [e] at traceEq
    exact equivalent_trans _ traceEq (equivalent_symm _ (B.records _ _))
  · intro t p q x e
    rw [← evalEq,← evalEq] at e
    have eq := B.distinct _ _ (equivalent_trans _ (equivalent_symm _ (B.records p x))
      (equivalent_trans _ e (B.records q x)))
    rw [t _ _ _ eq]
    exact equivalent_refl _ _

variable [DecidableEq X]

/-- Use only the original objects and their actual products in both
roles. A refusal-addressed experiment need not have this property. -/
def Terms (p q y z : X) : Prop :=
  ∀ W : X → Prop, W p → W q → W y →
    (∀ u v, W u → W v → W (B.op u v)) → W z

theorem singleComparison (sat : SatAll13Act S) (c : Census X)
    (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) {p q y : X} (diff : p ≠ q) (same : ¬ Disagree B p q y) :
    let l := history c B.op [p,q,y]
    (∀ z, z ∈ l ↔ Terms B p q y z) ∧
    Count {z // z ∈ l} 7 ∧ Disagree B p q p ∧
    ∃ op : {z // z ∈ l} → {z // z ∈ l} → {z // z ∈ l},
      (∀ u v, (op u v).val = B.op u.val v.val) ∧
      ActionAtoms.Atom op ∧ LocalChanges.Eight op := by
  have input := (faithfulIff B sat).mp reflects
  have self (x : X) := (identityTest B x x).mpr (cal x)
  have ok : ¬ conflict B.op p q y := fun f => same ((orderTest B p q y).mpr f)
  have trials := jointly input self diff ok
  obtain ⟨d,h,active⟩ := recovered c input trials enough ⟨_,_,diff⟩
  let l := history c B.op [p,q,y]
  have g := generated c d h active [p,q,y]
  have cl : ActionAtoms.Closed B.op (· ∈ l) := g.1.closed
  have a : p ∈ l := g.2.1 (by simp)
  have b : q ∈ l := g.2.1 (by simp)
  have t : y ∈ l := g.2.1 (by simp)
  have bad := atSelf input self diff
  have terms (z : X) : z ∈ l ↔ Terms B p q y z := by
    constructor
    · intro hit W wp wq wy e
      have closed : ActionAtoms.Closed B.op W := by
        apply (closedIff c d h (V := W)).mpr
        rwa [raw c d h self]
      apply g.2.2 W closed _ z hit
      intro i hi
      simp only [List.mem_cons,List.not_mem_nil,or_false] at hi
      rcases hi with rfl | rfl | rfl
      · exact wp
      · exact wq
      · exact wy
    · intro e
      exact e _ a b t ((FirstVariation.sameNames c d h).mp self _ cl)
  have signal : ActionAtoms.Varies B.op (· ∈ l) :=
    ⟨p,q,diff,⟨p,a,self p⟩,⟨q,b,self q⟩,⟨p,a,bad⟩,⟨y,t,ok⟩⟩
  have upper (w : List X) : (history c B.op w).length + 1 ≤ 2 ^ w.length := by
    induction w using fromEnd with
    | nil => exact Nat.le_refl _
    | append_singleton w x ih =>
      rw [append,GeneratedClosure.length,List.length_append,List.length_singleton,Nat.pow_succ]
      split <;> omega
  have lim : l.length + 1 ≤ 8 := upper [p,q,y]
  obtain ⟨k,nd,len,sub,_⟩ := ActionAtoms.extract c d h cl signal
  have low := OperationalNetwork.ChangeSpectrum.Gap.subsetLength nd
    (show k ⊆ l from fun {_} => sub _)
  have count := LocalChanges.attachedCount g.1.once (show l.length = 7 by omega)
  refine ⟨terms,count,(orderTest B _ _ _).mpr bad,LocalChanges.restrict c d h cl,?_,
    LocalChanges.eight c d h cl active count⟩
  intro u v
  exact congrFun (congrFun (raw c d h self) u.val) v.val

open Lean Elab Command in
run_cmd
  for decl in [``partition, ``effect, ``effects, ``recovered, ``observed, ``joint, ``characterize,
      ``atSelf, ``jointly, ``faithfulIff, ``singleComparison] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms characterize
#print axioms singleComparison
end UHM.InformationLaws

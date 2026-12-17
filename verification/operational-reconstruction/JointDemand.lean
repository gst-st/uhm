import InformationLaws
import Innovation

/-! A joint demand talks only about observable success. A-9 provides
existence for admitted demands. Neither admission nor a choice function
is built into the test. -/
set_option autoImplicit false
namespace UHM.JointDemand
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection UHM.GeneratedClosure UHM.InformationLaws
open UHM.EndogenousActions UHM.SymmetryAction UHM.DualNovelty
open OperationalNetwork.Refusal

variable {S : Actica13Sig} {O X : Type} {r : O → S.C.Obj → Bool} (B : Sector S r X)

def Pass (l : List X) (u : X) :=
  ∀ x ∈ l, ¬ Equivalent (contexts S r) (S.act (B.rep u) (B.rep x)) (B.rep x)

def Answer (q : S.Conf) (u : X) :=
  ∃ a, S.Sat a q ∧ Equivalent (contexts S r) a (B.rep u)

/-- Raw A-9 obligation. Neither an outside index nor an address is requested. -/
def Requires (q : S.Conf) (l : List X) :=
  ∀ a, S.Sat a q → (∃ u, Equivalent (contexts S r) a (B.rep u)) ∧
    ∀ x ∈ l, ¬ Equivalent (contexts S r) ((S.eval (S.ρ a)).obj (B.rep x)) (B.rep x)

theorem passIff (input : Faithful B.op) (self : ∀ x, B.op x x = x)
    (l : List X) (u : X) : Pass B l u ↔ u ∉ l := by
  refine ⟨fun ok hu => ok u hu ((identityTest B u u).mp (self u)),?_⟩
  intro out x hx e
  have eq := input u x x (((identityTest B u x).mpr e).trans (self x).symm)
  exact out (eq.symm ▸ hx)

theorem fragments (input : Faithful B.op) (self : ∀ x, B.op x x = x)
    (l t : List X) (missing : ∃ u ∈ l, u ∉ t) :
    (∃ u ∈ l, Pass B t u) ∧ ¬ ∃ a ∈ l, Pass B l a := by
  obtain ⟨u,old,omitU⟩ := missing
  exact ⟨⟨u,old,(passIff B input self t u).mpr omitU⟩,
    fun ⟨a,ha,ok⟩ => (passIff B input self l a).mp ok ha⟩

/-- Sound requests need only guarantee observable displacements.
A-9 itself is used once, at the declared configuration. -/
theorem issue (sat : SatAll13Act S) {q : S.Conf} {l : List X}
    (adm : S.Adm q) (req : Requires B q l) :
    ∃ u, Answer B q u ∧ Pass B l u := by
  obtain ⟨_,_,_,_,ev,_,_,_,_,rich,_⟩ := sat
  obtain ⟨a,ha⟩ := rich q adm
  obtain ⟨⟨u,rep⟩,shift⟩ := req a ha
  refine ⟨u,⟨a,ha,rep⟩,fun x hx same => shift x hx ?_⟩
  rw [← ev]
  exact equivalent_trans _ (congruent rep (equivalent_refl _ _)) same

variable [DecidableEq X] (c : Census X)

/-- A complete test for stopping, relative to a declared repertoire R.
It handles multivalued and symmetry-breaking primitives as well. The
refusal may depend on the input tuple and on the realized answer. -/
theorem stopping {P : Type} (R : Innovation.Rules P X) (w : List X)
    (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) (trial : Joint B.op) (many : ∃ a b : X, a ≠ b) :
    let l := history c B.op w
    ((∀ u, Innovation.Reach B.op R w u ↔ u ∈ l) ↔
      ∀ p n a u, (∀ i, a i ∈ l) → R p n a u →
        ∃ x ∈ l, Equivalent (contexts S r) (S.act (B.rep u) (B.rep x)) (B.rep x)) ∧
    ((∃ z, Innovation.Reach B.op R w z ∧ z ∉ l) ↔
      ∃ p n a u, (∀ i, a i ∈ l) ∧ R p n a u ∧ Pass B l u) := by
  have input := (faithfulIff B sat).mp reflects
  have self (x : X) := (identityTest B x x).mpr (cal x)
  obtain ⟨d,h,live⟩ := recovered c input trial enough many
  let l := history c B.op w
  have old := Innovation.reachable c d h live R w
  have exits := Innovation.escape c d h live (w := w) (R := R)
  rw [raw c d h self] at old exits
  refine ⟨⟨?_,?_⟩,exits.trans ?_⟩
  · intro exactSet p n a u args call
    have mem := (exactSet u).mp (.call (fun i => old _ (args i)) call)
    exact ⟨u,mem,cal u⟩
  · intro refusals z
    refine ⟨fun hit => Decidable.byContradiction (fun out => ?_),old z⟩
    obtain ⟨p,n,a,u,args,call,new⟩ := exits.mp ⟨z,hit,out⟩
    obtain ⟨x,hx,fixed⟩ := refusals p n a u args call
    exact (passIff B input self l u).mpr new x hx fixed
  unfold Innovation.Boundary
  exact exists_congr fun _ => exists_congr fun _ => exists_congr fun _ =>
    exists_congr fun u => and_congr Iff.rfl (and_congr Iff.rfl (passIff B input self l u).symm)

/-- From one order comparison to an exact test for the next rank.
The symmetry here is of the actual operation on observed classes.
The bit is extra mathematical evidence, not a declared sensor. -/
theorem branch (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) {p q y : X} (diff : p ≠ q) (same : ¬ Disagree B p q y) :
    let w := [p,q,y]
    let l := history c B.op w
    l.length = 7 ∧
    (∀ u, Pass B l u ↔ (history c B.op (w ++ [u])).length = 15) ∧
    (∀ u, Pass B l u ↔ ∃ f, Additive c B.op f ∧ (∀ z ∈ l, f z = false) ∧ f u = true) ∧
    (∀ u, Pass B l u ↔ ∃ g, Renaming B.op g ∧ Fixes w g ∧ g u ≠ u) ∧
    (∀ u v, Pass B l u → Pass B l v → ∃ g, Renaming B.op g ∧ Fixes l g ∧ g u = v) ∧
    (∀ t, S.Adm t → Requires B t l →
      ∃ u, Answer B t u ∧ (history c B.op (w ++ [u])).length = 15) := by
  have input := (faithfulIff B sat).mp reflects
  have self (x : X) := (identityTest B x x).mpr (cal x)
  have agree : ¬ conflict B.op p q y := fun bad => same ((orderTest B p q y).mpr bad)
  obtain ⟨d,h,live⟩ := recovered c input (jointly input self diff agree) enough ⟨p,q,diff⟩
  let w := [p,q,y]
  let l := history c B.op w
  have G := generated c d h live w
  have size : l.length = 7 := by
    have count := (singleComparison B sat c reflects cal enough diff same).2.1
    have k := (exactRank c d h live w).mp count
    rw [← cardinal] at k
    exact Nat.succ.inj k.symm
  have pass := passIff B input self l
  have grow (u : X) : Pass B l u ↔ (history c B.op (w ++ [u])).length = 15 := by
    rw [pass,GeneratedClosure.append,GeneratedClosure.length]
    change u ∉ l ↔ (if u ∈ l then l.length else 2 * l.length + 1) = 15
    by_cases b : u ∈ l <;> simp [b,size]
  refine ⟨size,grow,fun u => (pass u).trans (separation c d h live G.1 u),?_,?_,?_⟩
  · intro u
    rw [pass,← raw c d h self]
    constructor
    · intro out
      have inside := G.2.1 (show p ∈ w by simp [w])
      obtain ⟨g,ren,fix,ne⟩ := displaced c d h live G.1 ⟨p,inside⟩ out
      exact ⟨g,ren,fun _ e => fix _ (G.2.1 e),ne⟩
    rintro ⟨g,ren,fix,move⟩ hu
    exact move (fixGenerated c d h live ren fix u hu)
  · intro u v a b
    obtain ⟨g,ren,fix,send⟩ := transit c d h live G.1 ((pass _).mp a) ((pass _).mp b)
    rw [raw c d h self] at ren
    exact ⟨g,ren,fix,send⟩
  intro t adm req
  obtain ⟨u,ans,ok⟩ := issue B sat adm req
  exact ⟨u,ans,(grow u).mp ok⟩

open Lean Elab Command in
run_cmd
  for decl in [``passIff, ``fragments, ``issue, ``stopping, ``branch] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms passIff
#print axioms fragments
#print axioms issue
#print axioms stopping
#print axioms branch
end UHM.JointDemand

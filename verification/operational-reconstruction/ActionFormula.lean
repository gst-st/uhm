import LayerEmbedding
import DemandModels
set_option autoImplicit false

/-! A uniform admission test. It uses only the old operation, a formula,
and the two census lengths. The interpretation of a request may contain
arbitrarily nested actions, repeated variables, equalities and Boolean
connectives. No search in a proposed extension's action table is needed. -/
namespace UHM.ActionFormula
open UHM.FreeLayer UHM.FreeLayer.Layer UHM.LayerEmbedding UHM.EndogenousActions
open OperationalNetwork.ChangeSpectrum (Gap.subsetLength)
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection
open UHM.DemandModels (enrich enrichPreserves Escapes)

inductive Expr (X V : Type)
  | known (x : X)
  | unknown (v : V)
  | act (p x : Expr X V)

inductive Formula (X V : Type)
  | eq (a b : Expr X V)
  | neg (p : Formula X V)
  | both (p q : Formula X V)

variable {X Y Z V : Type}

def run (m : Y → Y → Y) (e : X → Y) (v : V → Y) : Expr X V → Y
  | .known x => e x
  | .unknown i => v i
  | .act a b => m (run m e v a) (run m e v b)

def check [DecidableEq Y] (m : Y → Y → Y) (e : X → Y) (v : V → Y) :
    Formula X V → Bool
  | .eq a b => decide (run m e v a = run m e v b)
  | .neg p => !(check m e v p)
  | .both p q => check m e v p && check m e v q

theorem transport {a : Y → Y → Y} {b : Z → Z → Z} {j : Y → Z}
    (incl : Embeds a b j) (e : X → Y) (v : V → Y) (t : Expr X V) :
    j (run a e v t) = run b (j ∘ e) (j ∘ v) t := by
  induction t with
  | known | unknown => rfl
  | act p x ih₁ ih₂ => rw [run,run,incl.op,ih₁,ih₂]

theorem preserve [DecidableEq Y] [DecidableEq Z]
    {a : Y → Y → Y} {b : Z → Z → Z} {j : Y → Z}
    (incl : Embeds a b j) (e : X → Y) (v : V → Y) (f : Formula X V) :
    check a e v f = check b (j ∘ e) (j ∘ v) f := by
  induction f with
  | eq p x =>
    apply Bool.eq_iff_iff.mpr
    rw [check,check,decide_eq_true_iff,decide_eq_true_iff,
      ← transport incl,← transport incl]
    exact ⟨congrArg _,incl.inj _ _⟩
  | neg _ ih => rw [check,check,ih]
  | both _ _ i j => rw [check,check,i,j]

abbrev Request (X : Type) := Formula X Unit

def passes [DecidableEq Y] (q : Y → Y → Y) (e : X → Y) (y : Y) :=
  check q e (fun _ : Unit => y)

variable [DecidableEq X] {m : X → X → X} {q : Y → Y → Y} {e : X → Y}

def internal (c : Census X) (m : X → X → X) (f : Request X) :=
  c.states.any fun x => passes m id x f

def generic (m : X → X → X) (f : Request X) :=
  passes (mul m) old tip f

def admit (c : Census X) (m : X → X → X) (size : Nat) (f : Request X) :=
  internal c m f || (decide (c.states.length < size) && generic m f)

theorem same (c : Census X) (f : Request X) :
    internal c m f = true ↔ ∃ x, passes m id x f = true := by
  rw [internal,List.any_eq_true]
  exact ⟨fun ⟨x,_,r⟩ => ⟨x,r⟩,fun ⟨x,r⟩ => ⟨x,c.all x,r⟩⟩

variable [DecidableEq Y] (c : Census X) (d : Census Y) (law : Laws q)
    (inc : Embeds m q e)

include inc in
theorem known (x : X) (f : Request X) :
    passes q e (e x) f = passes m id x f :=
  (preserve inc id (fun _ => x) f).symm

include d law inc in
theorem outside {y : Y} (fresh : Extra e y) (f : Request X) :
    passes q e y f = generic m f :=
  (preserve (universal d law inc fresh) old (fun _ => tip) f).symm

include c d inc in
omit [DecidableEq X] in
theorem room : (∃ y, Extra e y) ↔ c.states.length < d.states.length := by
  have unique : (c.states.map e).Nodup :=
    List.pairwise_map.mpr (c.once.imp fun {a b} diff eq => diff (inc.inj a b eq))
  constructor
  · rintro ⟨y,new⟩
    have nd : (y :: c.states.map e).Nodup := by
      refine List.nodup_cons.mpr ⟨?_,unique⟩
      rintro hit
      obtain ⟨x,_,eq⟩ := List.mem_map.mp hit
      exact new x eq.symm
    have bound := Gap.subsetLength nd (show y :: c.states.map e ⊆ d.states from fun {_} _ => d.all _)
    rwa [List.length_cons,List.length_map] at bound
  intro gt
  obtain ⟨y,no⟩ := DemandModels.outside d (c.states.map e) (by rwa [List.length_map])
  exact ⟨y,fun x eq => no (List.mem_map.mpr ⟨x,c.all x,eq.symm⟩)⟩

include c d law inc in
theorem soundComplete (f : Request X) :
    admit c m d.states.length f = true ↔ ∃ y, passes q e y f = true := by
  rw [admit,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_iff,same,← room c d inc]
  constructor
  · rintro (⟨x,yes⟩|⟨⟨y,extra⟩,yes⟩)
    · exact ⟨_,(known inc x f).trans yes⟩
    exact ⟨_,(outside d law inc extra f).trans yes⟩
  rintro ⟨y,yes⟩
  by_cases hit : y ∈ c.states.map e
  · obtain ⟨x,_,rfl⟩ := List.mem_map.mp hit
    exact .inl ⟨x,(known inc _ f).symm.trans yes⟩
  have fresh : Extra e y := fun x eq => hit (List.mem_map.mpr ⟨x,c.all x,eq.symm⟩)
  exact .inr ⟨⟨_,fresh⟩,(outside d law inc fresh f).symm.trans yes⟩

variable {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}

def answer (B : Sector S r Y) (e : X → Y) (a : S.C.Obj) (f : Request X) :=
  ∃ y, Equivalent (contexts S r) a (B.rep y) ∧ passes B.op e y f = true

include c d in
/-- Characterize every admissibility policy on this request language.
For soundness of a new policy A-8 is transported by the stated co-orbit
witness. Necessity uses A-9 alone on the enlarged signature. -/
theorem policies (B : Sector S r Y) (sat : SatAll13Act S) (free : Escapes S)
    (frame : Laws B.op) (base : Embeds m B.op e) (lic : Request X → Prop) :
    SatAll13Act (enrich S lic (answer B e)) ↔
      ∀ f, lic f → admit c m d.states.length f = true := by
  constructor
  · intro conditions f yes
    obtain ⟨_,_,_,_,_,_,_,_,_,rich,_⟩ := conditions
    obtain ⟨_,y,_,hit⟩ := rich (.inr f) yes
    exact (soundComplete c d frame base f).mpr ⟨y,hit⟩
  intro ok
  apply enrichPreserves _ _ sat free
  intro f yes
  obtain ⟨y,hit⟩ := (soundComplete c d frame base f).mp (ok f yes)
  exact ⟨B.rep y,y,equivalent_refl _ _,hit⟩

include c in
/-- Uniform guarantees over all extensions include the identity case.
The witness in the converse is computed inside the original sector. -/
theorem robust (base : Laws m) (f : Request X) :
    internal c m f = true ↔
    ∀ (Z : Type) [DecidableEq Z] (p : Z → Z → Z) (j : X → Z),
      Census Z → Laws p → Embeds m p j → ∃ z, passes p j z f = true := by
  constructor
  · intro ok Z _ p j _ _ keep
    obtain ⟨x,pass⟩ := (same c f).mp ok
    exact ⟨j x,(known keep x f).trans pass⟩
  intro all
  exact (same c f).mpr (all X m id c base here)

open Lean Elab Command in
run_cmd
  for decl in [``transport, ``preserve, ``same, ``known, ``outside, ``room, ``soundComplete, ``policies, ``robust] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms transport
#print axioms preserve
#print axioms same
#print axioms known
#print axioms outside
#print axioms room
#print axioms soundComplete
#print axioms policies
#print axioms robust
end UHM.ActionFormula

import JointDemand
import VariationLimits

/-! Independence of admission. All original requests are retained.
The extra interface only asks for simultaneous successes. The finite registry
controls a syntactic coverage test, never the correct answers or any
observation. Richness of the extension is proved, not assumed. -/
set_option autoImplicit false
namespace UHM.DemandModels
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection UHM.JointDemand UHM.InformationLaws
open UHM.GeneratedClosure UHM.EndogenousExamples
open OperationalNetwork.Refusal

variable {S : Actica13Sig} {O X Q : Type} {r : O → S.C.Obj → Bool}

/-- Adjoin a request language, retaining every original configuration
with its original admission rule and interpretation. -/
def enrich (S : Actica13Sig) {Q : Type} (lic : Q → Prop) (realize : S.C.Obj → Q → Prop) :
    Actica13Sig :=
  { S with
    Conf := S.Conf ⊕ Q
    Adm := Sum.elim S.Adm lic
    Sat := fun a => Sum.elim (S.Sat a) (realize a) }

section General
variable (B : Sector S r X) (lic : Q → Prop) (realize : S.C.Obj → Q → Prop)

theorem experiments : contexts (enrich S lic realize) r = contexts S r := by
  unfold contexts
  congr 1
  funext x
  cases x <;> rfl

theorem observations (x y : S.C.Obj) :
    Equivalent (contexts (enrich S lic realize) r) x y ↔ Equivalent (contexts S r) x y :=
  Iff.of_eq (congrArg (fun sys => Equivalent sys x y)
    (experiments (S := S) (r := r) lic realize))

def enrichSector : Sector (enrich S lic realize) r X where
  rep := B.rep
  op := B.op
  distinct x y e := B.distinct x y ((observations (S := S) (r := r) lic realize _ _).mp e)
  records p x := (observations (S := S) (r := r) lic realize _ _).mpr (B.records p x)

/-- A sufficient witness of A-8 stable under a change of the request
language. We transport the co-orbit itself, not a postulated size bound. -/
def Escapes (S : Actica13Sig) :=
  ∃ A, S.IsA A ∧ ∃ a, S.IsAnchor a ∧
    Nonempty (S.C.Hom1 ((S.eval A).obj a) a) ∧
    ∀ u, ∃ n, ¬ Nonempty (S.C.Hom1 u (iterA S A n a))

theorem unbounded (free : Escapes S) : SatA8 (enrich S lic realize) := by
  obtain ⟨A,live,a,base,⟨step⟩,away⟩ := free
  refine ⟨A,live,a,base,step,?_⟩
  intro u rep
  obtain ⟨n,miss⟩ := away u
  have same : iterA (enrich S lic realize) A n a = iterA S A n a := by
    clear miss
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg (S.eval A).obj ih
  let z := iterA (enrich S lic realize) A n a
  have p : CoOrbitColimObj (enrich S lic realize) A a z := ⟨n,S.C.id1 z⟩
  apply miss
  rw [← same]
  exact ⟨rep.toRep z p⟩

theorem enrichPreserves (sat : SatAll13Act S) (free : Escapes S)
    (sound : ∀ q, lic q → ∃ a, realize a q) : SatAll13Act (enrich S lic realize) := by
  obtain ⟨a,b,c,d,e,f,g,h,_,j,k,l,m⟩ := sat
  refine ⟨a,b,c,d,e,f,g,h,unbounded lic realize free,?_,k,l,m⟩
  intro q ok
  cases q with
  | inl t => exact j t ok
  | inr t => exact sound t ok
end General

section Coverage
variable [DecidableEq X] (B : Sector S r X) (catalog : List X)

/-- Delete every tested symbol from the registry. No evaluation,
realization or search in the action table occurs in this operation. -/
def untested (catalog t : List X) := catalog.filter (fun u => decide (u ∉ t))

def license (catalog t : List X) := untested catalog t ≠ []

omit [DecidableEq X] in
def joint (a : S.C.Obj) (t : List X) :=
  ∃ u, Equivalent (contexts S r) a (B.rep u) ∧ Pass B t u

def extend : Actica13Sig := enrich S (license catalog) (joint B)

def sector : Sector (extend B catalog) r X := enrichSector B (license catalog) (joint B)

theorem admission (t : List X) :
    (extend B catalog).Adm (.inr t) ↔ ∃ u ∈ catalog, u ∉ t := by
  change untested catalog t ≠ [] ↔ _
  have hit (l : List X) : l ≠ [] ↔ ∃ u, u ∈ l := by
    cases l with
    | nil => simp
    | cons u w => exact ⟨fun _ => ⟨u,List.mem_cons_self⟩,fun _ e => by contradiction⟩
  rw [hit]
  exact exists_congr fun u => (List.mem_filter).trans (and_congr Iff.rfl decide_eq_true_iff)

theorem preserves (sat : SatAll13Act S) (free : Escapes S) (input : Faithful B.op)
    (self : ∀ z, B.op z z = z) : SatAll13Act (extend B catalog) := by
  apply enrichPreserves _ _ sat free
  intro t ok
  obtain ⟨u,_,absent⟩ := (admission B catalog t).mp ok
  exact ⟨B.rep u,u,equivalent_refl _ _,(passIff B input self t u).mpr absent⟩

theorem specification (sat : SatAll13Act S) (t : List X) :
    Requires (sector B catalog) (.inr t) t ∧
    ∀ u, Answer (sector B catalog) (.inr t) u ↔ Pass B t u := by
  obtain ⟨_,_,_,_,ev,_⟩ := sat
  constructor
  · rintro a ⟨u,rep,pass⟩
    refine ⟨⟨u,(observations (S := S) (r := r) (license catalog) (joint B) _ _).mpr rep⟩,fun x hx eq => pass x hx ?_⟩
    have eq := (observations (S := S) (r := r) (license catalog) (joint B) _ _).mp eq
    change Equivalent (contexts S r) ((S.eval (S.ρ a)).obj (B.rep x)) (B.rep x) at eq
    erw [← ev a (B.rep x)] at eq
    exact equivalent_trans _ (equivalent_symm _ (congruent rep (equivalent_refl _ _))) eq
  intro u
  constructor
  · rintro ⟨a,⟨v,rep,pass⟩,e⟩
    have same := B.distinct v u (equivalent_trans _ (equivalent_symm _ rep) ((observations (S := S) (r := r) (license catalog) (joint B) _ _).mp e))
    exact same ▸ pass
  intro ok
  exact ⟨_,⟨u,equivalent_refl _ _,ok⟩,equivalent_refl _ _⟩

open UHM.EndogenousActions (Census)
open OperationalNetwork.ChangeSpectrum (Gap.subsetLength)

/-- Upper bound for a request in *any* original language. Coverage
alone prohibits a positive answer. This direction only needs calibration,
articulation, richness and a faithful statement of the request. -/
theorem necessary (c : Census X) (ev : SatA4 S) (rich : SatA9 S)
    (self : ∀ z, B.op z z = z) {q : S.Conf} {t : List X}
    (ok : S.Adm q) (req : Requires B q t) : (extend B c.states).Adm (.inr t) := by
  obtain ⟨a,ha⟩ := rich q ok
  obtain ⟨⟨u,rep⟩,shift⟩ := req a ha
  refine (admission B c.states t).mpr ⟨u,c.all u,fun hit => shift u hit ?_⟩
  rw [← ev]
  exact equivalent_trans _ (congruent rep (equivalent_refl _ _))
    ((identityTest B u u).mp (self u))

/-- Complete classification for the added language of joint tests.
Every subpolicy of full-catalogue admission works. The converse rules
out every other policy even if it depends on test order or repetitions. -/
theorem greatest (c : Census X) (sat : SatAll13Act S) (free : Escapes S)
    (input : Faithful B.op) (self : ∀ z, B.op z z = z) (policy : List X → Prop) :
    SatAll13Act (enrich S policy (joint B)) ↔
    ∀ t, policy t → (extend B c.states).Adm (.inr t) := by
  constructor
  · rintro ⟨_,_,_,_,_,_,_,_,_,rich,_⟩ t ok
    obtain ⟨a,u,_,pass⟩ := rich (.inr t) ok
    exact (admission B c.states t).mpr ⟨u,c.all u,(passIff B input self t u).mp pass⟩
  intro sub
  apply enrichPreserves _ _ sat free
  obtain ⟨_,_,_,_,_,_,_,_,_,rich,_⟩ := preserves B c.states sat free input self
  exact fun t ok => rich (.inr t) (sub t ok)

/-- The two sources agree even on satisfaction for the full request.
Only the permission to issue it changes. The last clause also covers
any reordered, duplicated or partial set of tests missing an old one. -/
theorem independent (sat : SatAll13Act S) (free : Escapes S) (input : Faithful B.op)
    (self : ∀ z, B.op z z = z) (c : Census X) (l : List X) (out : ∃ z, z ∉ l) :
    let A := extend B l
    let D := extend B c.states
    SatAll13Act A ∧ SatAll13Act D ∧ A.act = D.act ∧ A.Sat = D.Sat ∧
    ¬ A.Adm (.inr l) ∧ D.Adm (.inr l) ∧
    ∀ t, (∃ u ∈ l, u ∉ t) → A.Adm (.inr t) ∧ D.Adm (.inr t) := by
  obtain ⟨z,hz⟩ := out
  refine ⟨preserves B _ sat free input self,preserves B _ sat free input self,rfl,rfl,?_,
    (admission B c.states l).mpr ⟨z,c.all z,hz⟩,?_⟩
  · intro ok
    obtain ⟨u,hu,miss⟩ := (admission B l l).mp ok
    exact miss hu
  intro t miss
  refine ⟨(admission B l t).mpr miss,(admission B c.states t).mpr ?_⟩
  obtain ⟨u,_,hu⟩ := miss
  exact ⟨u,c.all u,hu⟩

/-- The same maximal admission rule at every size. For a complete
experimental domain, rejection is equivalent to exhausting the sector. -/
theorem maximal (c : Census X) (t : List X) :
    ¬ (extend B c.states).Adm (.inr t) ↔ ∀ u, u ∈ t := by
  rw [admission]
  constructor
  · intro no u
    exact Decidable.byContradiction fun out => no ⟨u,c.all u,out⟩
  rintro full ⟨u,_,miss⟩
  exact miss (full u)
end Coverage

section Control
open UHM.ActicaCountermodels (allThirteen)
open UHM.EndogenousActions (Census)
open OperationalNetwork.ChangeSpectrum (Gap.subsetLength)

theorem levels {D : Type} (T : UHM.ActicaCountermodels.Table D) :
    Escapes (UHM.ActicaCountermodels.source T) := by
  let d : Nat × D := (1,T.idle)
  refine ⟨d,fun eq => Nat.one_ne_zero (congrArg Prod.fst eq),(0,T.idle),rfl,
    ⟨⟨.inl (Nat.lt_succ_self 0)⟩⟩,fun u => ⟨u.1+1,?_⟩⟩
  rintro ⟨ar⟩
  have down := ar.down
  unfold d at down
  rw [UHM.ActicaCountermodels.orbit] at down
  rcases down with lt|eq
  · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
  exact (Nat.ne_of_lt (Nat.lt_succ_self u.1)) (congrArg Prod.fst eq)

theorem outside [DecidableEq X] (c : Census X) (l : List X)
    (short : l.length < c.states.length) : ∃ u, u ∉ l := by
  have hit : c.states.any (fun u => decide (u ∉ l)) = true := by
    apply Decidable.byContradiction
    intro no
    have sub : c.states ⊆ l := fun {u} hu => Decidable.byContradiction fun out =>
      no (List.any_eq_true.mpr ⟨u,hu,decide_eq_true out⟩)
    exact Nat.not_le_of_gt short (Gap.subsetLength c.once sub)
  obtain ⟨u,_,ok⟩ := List.any_eq_true.mp hit
  exact ⟨u,of_decide_eq_true ok⟩

theorem sizeTest [DecidableEq X] (B : Sector S r X) (c : Census X)
    {t : List X} (once : t.Nodup) :
    (extend B c.states).Adm (.inr t) ↔ t.length < c.states.length := by
  rw [admission]
  constructor
  · rintro ⟨u,_,hu⟩
    have nd := List.nodup_cons.mpr ⟨hu,once⟩
    exact Gap.subsetLength nd (show u :: t ⊆ c.states from fun {_} _ => c.all _)
  intro lt
  obtain ⟨u,hu⟩ := outside c t lt
  exact ⟨u,c.all u,hu⟩

/-- A concrete control, obtained from the same three preparations.
We count without computing a privileged fourth address. -/
theorem control {k : Nat} (wide : 3 ≤ k) :
    let B := VariationLimits.sector k
    let S := extend B (census k).states
    ∃ w, let l := history (census k) B.op w
         SatAll13Act S ∧ l.length = 7 ∧
         (S.Adm (.inr l) ↔ 3 < k) ∧ Requires (sector B (census k).states) (.inr l) l ∧
         (∀ u, Answer (sector B (census k).states) (.inr l) u ↔
           (history (census k) B.op (w ++ [u])).length = 15) ∧
         (3 < k → SatAll13Act (extend B l) ∧ ¬ (extend B l).Adm (.inr l)) := by
  let B := VariationLimits.sector k
  have sat := allThirteen (UHM.ActicaRealization.table (@step k))
  have free := levels (UHM.ActicaRealization.table (@step k))
  have high : 8 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) wide
  have two : 1 < 2^k-1 := Nat.lt_of_lt_of_le (by decide : 1 < 8-1) (Nat.sub_le_sub_right high 1)
  let p : Point k := ⟨0,Nat.lt_trans Nat.zero_lt_one two⟩
  let q : Point k := ⟨1,two⟩
  have ne : p ≠ q := fun e => Nat.zero_ne_one (congrArg Fin.val e)
  obtain ⟨_,y,agree⟩ := (VariationLimits.both (Nat.le_trans (by decide : 2 ≤ 3) wide) ne).mpr wide
  have live := EndogenousExamples.active (Nat.le_trans (by decide : 2 ≤ 3) wide)
  have law := (characterize (census k) (m := B.op) ⟨p,q,ne⟩).mpr
    ⟨EndogenousExamples.direct k,checks k,live⟩
  have self (z) : B.op z z = z := (refusal _ _).mpr rfl
  obtain ⟨len,grow,_⟩ := branch B (census k) sat ((faithfulIff B sat).mpr law.1)
    (fun z => (identityTest B z z).mp (self z)) law.2.2 ne agree
  let w := [p,q,y]
  let l := history (census k) B.op w
  have G := (generated (census k) (EndogenousExamples.direct k) (checks k) live w).1
  have len7 : l.length = 7 := len
  have length : (census k).states.length = 2^k-1 := List.length_finRange
  have extra (gt : 3 < k) : l.length < (census k).states.length := by
    have lower : 16 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) gt
    rw [length,len7]
    exact Nat.lt_of_lt_of_le (by decide : 7 < 16-1) (Nat.sub_le_sub_right lower 1)
  obtain ⟨req,answers⟩ := specification B (census k).states sat l
  refine ⟨w,preserves B _ sat free law.1 self,len,?_,req,fun u => (answers u).trans (grow u),?_⟩
  · refine (sizeTest B (census k) G.once).trans ⟨?_,extra⟩
    intro bound
    change l.length < (census k).states.length at bound
    rw [len7,length] at bound
    by_cases e : k = 3
    · rw [e] at bound
      exact False.elim ((by decide : ¬ 7 < 2^3-1) bound)
    exact Nat.lt_of_le_of_ne wide (Ne.symm e)
  intro gt
  have pair := independent B sat free law.1 self (census k) l (outside (census k) l (extra gt))
  exact ⟨pair.1,pair.2.2.2.2.1⟩
end Control
open Lean Elab Command in
run_cmd
  for decl in [``experiments, ``observations, ``outside, ``unbounded, ``enrichPreserves, ``admission,
      ``sizeTest, ``levels, ``preserves, ``necessary, ``greatest, ``specification, ``independent, ``maximal, ``control] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms preserves
#print axioms necessary
#print axioms greatest
#print axioms specification
#print axioms independent
#print axioms maximal
#print axioms control
end UHM.DemandModels

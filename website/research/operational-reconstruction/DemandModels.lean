import JointDemand
import VariationLimits

/-! Independence of admission. All original requests are retained.
The extra interface only asks for simultaneous successes. V controls
admission, never the set of correct answers or any observation. -/
set_option autoImplicit false
namespace UHM.DemandModels
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaSelection UHM.JointDemand UHM.InformationLaws
open UHM.GeneratedClosure UHM.EndogenousExamples
open OperationalNetwork.Refusal

variable {S : Actica13Sig} {O X : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X) (V : X → Prop)

def extend : Actica13Sig :=
  { S with
    Conf := S.Conf ⊕ List X
    Adm := Sum.elim S.Adm (fun t => ∃ u, V u ∧ Pass B t u)
    Sat := fun a => Sum.elim (S.Sat a)
      (fun t => ∃ u, Equivalent (contexts S r) a (B.rep u) ∧ Pass B t u) }

theorem experiments : contexts (extend B V) r = contexts S r := by
  unfold contexts
  congr 1
  funext x
  cases x <;> rfl

theorem observations (x y : S.C.Obj) :
    Equivalent (contexts (extend B V) r) x y ↔ Equivalent (contexts S r) x y :=
  Iff.of_eq (congrArg (fun sys => Equivalent sys x y) (experiments B V))

def sector : Sector (extend B V) r X where
  rep := B.rep
  op := B.op
  distinct x y e := B.distinct x y ((observations B V _ _).mp e)
  records p x := (observations B V _ _).mpr (B.records p x)

/-- A sufficient witness of A-8 stable under a change of the request
language. We transport the co-orbit itself, not a postulated size bound. -/
def Escapes (S : Actica13Sig) :=
  ∃ A, S.IsA A ∧ ∃ a, S.IsAnchor a ∧
    Nonempty (S.C.Hom1 ((S.eval A).obj a) a) ∧
    ∀ u, ∃ n, ¬ Nonempty (S.C.Hom1 u (iterA S A n a))

theorem unbounded (free : Escapes S) : SatA8 (extend B V) := by
  obtain ⟨A,live,a,base,⟨step⟩,away⟩ := free
  refine ⟨A,live,a,base,step,?_⟩
  intro u rep
  obtain ⟨n,miss⟩ := away u
  have same : iterA (extend B V) A n a = iterA S A n a := by
    clear miss
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg (S.eval A).obj ih
  let z := iterA (extend B V) A n a
  have p : CoOrbitColimObj (extend B V) A a z := ⟨n,S.C.id1 z⟩
  apply miss
  rw [← same]
  exact ⟨rep.toRep z p⟩

theorem preserves (sat : SatAll13Act S) (free : Escapes S) : SatAll13Act (extend B V) := by
  obtain ⟨a,b,c,d,e,f,g,h,_,j,k,l,m⟩ := sat
  refine ⟨a,b,c,d,e,f,g,h,unbounded B V free,?_,k,l,m⟩
  intro q ok
  cases q with
  | inl t => exact j t ok
  | inr t =>
    obtain ⟨u,_,pass⟩ := ok
    exact ⟨B.rep u,u,equivalent_refl _ _,pass⟩

theorem specification (sat : SatAll13Act S) (t : List X) :
    Requires (sector B V) (.inr t) t ∧
    ∀ u, Answer (sector B V) (.inr t) u ↔ Pass B t u := by
  obtain ⟨_,_,_,_,ev,_⟩ := sat
  constructor
  · rintro a ⟨u,rep,pass⟩
    refine ⟨⟨u,(observations B V _ _).mpr rep⟩,fun x hx eq => pass x hx ?_⟩
    have eq := (observations B V _ _).mp eq
    change Equivalent (contexts S r) ((S.eval (S.ρ a)).obj (B.rep x)) (B.rep x) at eq
    erw [← ev a (B.rep x)] at eq
    exact equivalent_trans _ (equivalent_symm _ (congruent rep (equivalent_refl _ _))) eq
  intro u
  constructor
  · rintro ⟨a,⟨v,rep,pass⟩,e⟩
    have same := B.distinct v u (equivalent_trans _ (equivalent_symm _ rep) ((observations B V _ _).mp e))
    exact same ▸ pass
  intro ok
  exact ⟨_,⟨u,equivalent_refl _ _,ok⟩,equivalent_refl _ _⟩

/-- The two sources agree even on satisfaction for the full request.
Only the permission to issue it changes. The last clause also covers
any reordered, duplicated or partial set of tests missing an old one. -/
theorem independent (sat : SatAll13Act S) (free : Escapes S) (input : Faithful B.op)
    (self : ∀ z, B.op z z = z) (l : List X) (out : ∃ z, z ∉ l) :
    let A := extend B (· ∈ l)
    let D := extend B (fun _ => True)
    SatAll13Act A ∧ SatAll13Act D ∧ A.act = D.act ∧ A.Sat = D.Sat ∧
    ¬ A.Adm (.inr l) ∧ D.Adm (.inr l) ∧
    ∀ t, (∃ u ∈ l, u ∉ t) → A.Adm (.inr t) ∧ D.Adm (.inr t) := by
  obtain ⟨z,hz⟩ := out
  refine ⟨preserves B _ sat free,preserves B _ sat free,rfl,rfl,?_,
    ⟨z,trivial,(passIff B input self l z).mpr hz⟩,?_⟩
  · rintro ⟨u,hu,yes⟩
    exact (passIff B input self l u).mp yes hu
  intro t miss
  obtain ⟨u,hu,ok⟩ := (fragments B input self l t miss).1
  exact ⟨⟨u,hu,ok⟩,⟨u,trivial,ok⟩⟩

/-- The same maximal admission rule at every size. For a complete
experimental domain, rejection is equivalent to exhausting the sector. -/
theorem maximal (input : Faithful B.op) (self : ∀ z, B.op z z = z)
    [DecidableEq X] (t : List X) :
    ¬ (extend B (fun _ => True)).Adm (.inr t) ↔ ∀ u, u ∈ t := by
  constructor
  · intro no u
    exact Decidable.byContradiction fun out => no ⟨u,trivial,(passIff B input self t u).mpr out⟩
  rintro full ⟨u,_,pass⟩
  exact (passIff B input self t u).mp pass (full u)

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

/-- A concrete control, obtained from the same three preparations.
We count without computing a privileged fourth address. -/
theorem control {k : Nat} (wide : 3 ≤ k) :
    let B := VariationLimits.sector k
    let S := extend B (fun _ => True)
    ∃ w, let l := history (census k) B.op w
         SatAll13Act S ∧ l.length = 7 ∧
         (S.Adm (.inr l) ↔ 3 < k) ∧ Requires (sector B (fun _ => True)) (.inr l) l ∧
         (∀ u, Answer (sector B (fun _ => True)) (.inr l) u ↔
           (history (census k) B.op (w ++ [u])).length = 15) ∧
         (3 < k → SatAll13Act (extend B (· ∈ l)) ∧ ¬ (extend B (· ∈ l)).Adm (.inr l)) := by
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
  have all := (census k).all
  have length : (census k).states.length = 2^k-1 := List.length_finRange
  have extra (gt : 3 < k) : ∃ u, u ∉ l := by
    have lower : 16 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) gt
    apply outside (census k)
    rw [length,len7]
    exact Nat.lt_of_lt_of_le (by decide : 7 < 16-1) (Nat.sub_le_sub_right lower 1)
  obtain ⟨req,answers⟩ := specification B (fun _ => True) sat l
  refine ⟨w,preserves B _ sat free,len,⟨?_,?_⟩,req,fun u => (answers u).trans (grow u),?_⟩
  · rintro ⟨u,_,pass⟩
    have nd : (u :: l).Nodup := List.nodup_cons.mpr ⟨(passIff B law.1 self l u).mp pass,G.once⟩
    have bound := Gap.subsetLength nd (show u :: l ⊆ (census k).states from fun {_} _ => all _)
    rw [List.length_cons,len7,length] at bound
    by_cases e : k = 3
    · rw [e] at bound
      exact False.elim ((by decide : ¬ 7+1 ≤ 2^3-1) bound)
    exact Nat.lt_of_le_of_ne wide (Ne.symm e)
  · intro gt
    obtain ⟨z,hz⟩ := extra gt
    exact ⟨z,trivial,(passIff B law.1 self l z).mpr hz⟩
  intro gt
  have pair := independent B sat free law.1 self l (extra gt)
  exact ⟨pair.1,pair.2.2.2.2.1⟩
end Control
open Lean Elab Command in
run_cmd
  for decl in [``experiments, ``observations, ``outside, ``unbounded, ``levels, ``preserves, ``specification, ``independent, ``maximal, ``control] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms preserves
#print axioms specification
#print axioms independent
#print axioms maximal
#print axioms control
end UHM.DemandModels

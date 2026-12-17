import ActicaTraceControls
set_option autoImplicit false

/-! Arbitrary autonomous dynamics at the unique mathematical anchor.
No outside input selects a command. The activation of A-6,A-7,A-8
is the same in all three clauses, even at this preparation. -/
namespace UHM.Rooted
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open UHM.InquirySource UHM.SelfTrace
open UHM.ActicaCountermodels (source desc allThirteen equivalentLevel)

variable {X O : Type} [DecidableEq X] (F : X → X) (s : X)

abbrev base := source (Loom.table (Start.direct F))
abbrev rooted : Actica13Sig :=
  { base F with IsAnchor := fun a => a = Loom.loc s }

abbrev vertical (X : Type) : Nat × Option X := (1,none)
local notation "a" => Loom.loc s
local notation "L" => vertical X

theorem reference (n : Nat) : iterA (rooted F s) L n a = (n,some s) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg ((rooted F s).eval L).obj ih

theorem unbounded (p : (rooted F s).C.Hom1 (((rooted F s).eval L).obj a) a)
    (u : (rooted F s).C.Obj) (rep : CoOrbitRepEquiv (rooted F s) L a p u) : False := by
  let later := iterA (rooted F s) L (u.1+1) a
  have e := rep.toRep later ⟨u.1+1,(rooted F s).C.id1 _⟩
  have q : desc u later := e.down
  dsimp only [later] at q
  rw [reference] at q
  rcases q with lt|eq
  · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
  exact Nat.ne_of_lt (Nat.lt_succ_self u.1) (congrArg Prod.fst eq)

theorem axioms : SatAll13Act (rooted F s) ∧ SatA5_inj (rooted F s) ∧ (∀ x, (rooted F s).IsAnchor x ↔ x = a) := by
  obtain ⟨h0,h1,h2,_,h4,h5,_,_,_,h9,_,hs,ht⟩ := allThirteen (Loom.table (Start.direct F))
  have active : (rooted F s).IsA L := fun eq => Nat.one_ne_zero (congrArg Prod.fst eq)
  refine ⟨⟨h0,h1,h2,⟨a,rfl⟩,h4,h5,⟨L,active,a,?_⟩,
    ⟨idStrict2Functor _,rfl,L,active,fun x => objEquiv_refl _ _⟩,
    ⟨L,active,a,rfl,⟨.inl Nat.zero_lt_one⟩,unbounded F s _⟩,
    h9,⟨a,rfl,L,?_⟩,hs,ht⟩,fun _ _ h => h,fun _ => Iff.rfl⟩
  · intro e
    exact Nat.one_ne_zero (congrArg Prod.fst ((equivalentLevel _ _).mp e))
  · rintro ⟨f⟩
    rcases f.down with lt|eq
    · exact Nat.not_succ_le_zero _ lt
    exact Nat.one_ne_zero (congrArg Prod.fst eq.symm)

theorem closed (x : X) : (rooted F s).act (Loom.loc x) (Loom.loc x) = Loom.loc (F x) :=
  (Start.actual _ _).trans (congrArg Loom.loc (Start.direct_step F _))

omit [DecidableEq X] in
theorem faithful (x y : X) (eq : Loom.loc x = Loom.loc y) : x = y :=
  Option.some.inj (congrArg Prod.snd eq)

theorem iterate (n : Nat) :
    Nat.repeat (fun x => (rooted F s).act x x) n a = Loom.loc (Nat.repeat F n s) := by
  induction n with
  | zero => rfl
  | succ n ih => exact (congrArg (fun x => (rooted F s).act x x) ih).trans (closed F s _)

/- Such a trajectory is simultaneously the certified production law
for any organization invariant under F, including the constant one. -/
variable (label : X → O)
abbrev realization : AutRealObj where
  S := X
  P := X
  R := Nat
  O := O
  ev u x := some (Loom.eval (Start.direct F) u x)
  prod x u r := if r = 0 then none else some (Loom.eval (Start.direct F) u x)
  desc := id
  sem := label
  Valid _ := True
  Goal x := F x = x
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := X
  obs := id
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

variable (inv : ∀ x, label (F x) = label x)
def certificate : SelfReproCert (realization F label) where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next x _ := ⟨F x,congrArg some (Start.direct_step F x),trivial,inv x⟩

theorem same (n : Nat) :
    let x : State (realization F label) := ⟨s,trivial⟩
    let u := Nat.repeat (update (certificate F label inv)) n x
    u.val = Nat.repeat F n s ∧
      Nat.repeat (fun y => (rooted F s).act y y) n a = Loom.loc u.val := by
  intro x u
  have step (v : State (realization F label)) :
      (update (certificate F label inv) v).val = F v.val :=
    (Option.some.inj (executes (certificate F label inv) v).2.1).symm.trans
      (Start.direct_step F _)
  have run (k) : (Nat.repeat (update (certificate F label inv)) k x).val =
      Nat.repeat F k s := by
    induction k with
    | zero => rfl
    | succ k ih => exact (step _).trans (congrArg F ih)
  exact ⟨run n,(iterate F s n).trans (congrArg Loom.loc (run n).symm)⟩
end UHM.Rooted

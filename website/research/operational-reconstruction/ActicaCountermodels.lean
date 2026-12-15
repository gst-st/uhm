import MathFoundations.Metatheory.DualActica13Axioms2Cat
import MathFoundations.Autogeny.ActionObservation
import RefusalDynamics
import Lean

/-!
Joint countermodels for the repaired 13-condition signature. All control
transitions here are actual evaluations of ρ. The local experiment reads
only whether a command changed its input. No state identifier is read.
-/
set_option autoImplicit false
namespace UHM.ActicaCountermodels

open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Refusal

section Layer
variable {D : Type}

/-- The labels are unrelated at a fixed depth. Every greater depth
has arrows to all earlier levels. The whole source is connected. -/
def desc (x y : Nat × D) : Prop := y.1 < x.1 ∨ x = y

private theorem transDesc {x y z : Nat × D} (xy : desc x y) (yz : desc y z) : desc x z := by
  rcases xy with a|rfl
  · rcases yz with b|rfl
    · exact .inl (Nat.lt_trans b a)
    · exact .inl a
  · exact yz

abbrev level (D : Type) : Strict2Cat.{0,0,0} :=
  preorderZ2Cat (Nat × D) desc (fun _ => .inr rfl) transDesc

theorem equivalentLevel (x y : Nat × D) : ObjEquiv (level D) x y ↔ x = y := by
  constructor
  · rintro ⟨f,g,_,_⟩
    rcases f.down with lt|eq
    · rcases g.down with gt|eq
      · exact False.elim (Nat.lt_asymm lt gt)
      · exact eq.symm
    · exact eq
  · rintro rfl
    exact objEquiv_refl _ _

theorem connected (x y : Nat × D) :
    ∃ u, Nonempty ((level D).Hom1 u x) ∧ Nonempty ((level D).Hom1 u y) :=
  ⟨(x.1+y.1+1,x.2),⟨⟨.inl (show x.1 < x.1+y.1+1 by omega)⟩⟩,
    ⟨⟨.inl (show y.1 < x.1+y.1+1 by omega)⟩⟩⟩

private def z2Zero : Fin 2 := ⟨0,Nat.zero_lt_succ 1⟩
private def z2One : Fin 2 := 1
private def z2Add (a b : Fin 2) : Fin 2 := ⟨(a.val + b.val) % 2, Nat.mod_lt _ (Nat.zero_lt_succ 1)⟩

theorem twoCells (x : Nat × D) :
    (z2Zero : (level D).Hom2 ((level D).id1 x) ((level D).id1 x)) ≠ z2One :=
  fun h => Nat.noConfusion (congrArg Fin.val h)

private theorem z2unit : ∀ a : Fin 2, z2Add z2Zero (z2Add a z2Zero) = a := by decide

/-- A strict 2-endofunctor for every transition, with no commutativity
or refusal assumptions. -/
def liftStep (n : Nat) (f : D → D) : Strict2FunctorP (level D) (level D) where
  obj x := (x.1 + n, f x.2)
  map1 {x y} h := ⟨by
    rcases h.down with a|rfl
    · exact .inl (Nat.add_lt_add_right a n)
    · exact .inr rfl⟩
  map2 α := α
  map1_id _ := rfl
  map1_comp _ _ := rfl
  map2_id _ := rfl
  map2_vcomp _ _ := rfl
  map2_hcomp α β := by
    change z2Add z2Zero (z2Add (z2Add α β) z2Zero) = z2Add α β
    exact z2unit _

structure Table (D : Type) where
  idle : D
  apply : D → D → D
  rest : ∀ s, apply idle s = s

variable (T : Table D)

/-- All non-idle addresses are admissible. In particular the designated
vertical activation used in A-8 and all horizontal controls live in the
same EndCat, with the same evaluation, ρ and object embedding. -/
abbrev source : Actica13Sig where
  C := level D
  EndCat := level D
  idEnd := (0,T.idle)
  eval a := liftStep a.1 (T.apply a.2)
  ι_cand := some (idStrict2Functor _)
  IsA a := a ≠ (0,T.idle)
  IsAnchor a := a = (0,T.idle)
  ρ := id
  act a x := (x.1 + a.1,T.apply a.2 x.2)
  Conf := D × Nat × Nat
  Adm c := c.2.1 ≤ c.2.2
  Sat x c := x.2 = c.1 ∧ c.2.1 ≤ x.1 ∧ x.1 ≤ c.2.2
  ActVis x y := Nonempty ((level D).Hom1 x y)
  Pred := Nat × Nat
  predDepth p := p.1
  predModal p := p.2
  objDepth x := x.1
  objModalCap x := x.1
  CompAllowed p x := p.1 < x.1 ∧ p.2 < x.1

theorem articulation (a x : Nat × D) :
    (source T).act a x = ((source T).eval ((source T).ρ a)).obj x := rfl

theorem injective : SatA5_inj (source T) := fun _ _ h => h

private theorem orbit (n : Nat) :
    iterA (source T) (1,T.idle) n (0,T.idle) = (n,T.idle) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change ((iterA (source T) (1,T.idle) n (0,T.idle)).1 + 1,
      T.apply T.idle (iterA (source T) (1,T.idle) n (0,T.idle)).2) = _
    rw [ih,T.rest]

theorem allThirteen : SatAll13Act (source T) := by
  let a : Nat × D := (0,T.idle)
  let d : Nat × D := (1,T.idle)
  have active : (source T).IsA d := fun e => Nat.one_ne_zero (congrArg Prod.fst e)
  have action : (source T).act d a = d := Prod.ext rfl (T.rest _)
  refine ⟨⟨a⟩,⟨idStrict2Functor _,rfl,idStrict2Functor_is2FullyFaithful _⟩,
    ⟨fun x => Prod.ext rfl (T.rest _),d,active⟩,⟨a,rfl⟩,articulation T,
    ⟨d,a,fun h => active ((equivalentLevel d a).mp h)⟩,?_,
    ⟨idStrict2Functor _,rfl,d,active,fun x => objEquiv_refl _ _⟩,
    ?_,?_,?_,fun _ _ h => h.1,fun _ _ h => h⟩
  · exact ⟨d,active,a,fun h => active (action.symm.trans ((equivalentLevel _ _).mp h))⟩
  · refine ⟨d,active,a,rfl,⟨.inl (Nat.lt_succ_self 0)⟩,fun u r => ?_⟩
    let b : Nat × D := (u.1+1,T.idle)
    let p : CoOrbitColimObj (source T) d a b :=
      ⟨u.1+1,⟨.inr (orbit T _)⟩⟩
    have bad : desc u b := (r.toRep b p).down
    rcases bad with lt|eq
    · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
    · exact (Nat.ne_of_lt (Nat.lt_succ_self u.1)) (congrArg Prod.fst eq)
  · exact fun c h => ⟨(c.2.1,c.1),rfl,Nat.le_refl _,h⟩
  · refine ⟨a,rfl,d,?_⟩
    rintro ⟨h⟩
    rcases h.down with lt|eq
    · exact Nat.not_succ_le_zero _ lt
    · exact active eq.symm

private def swap [DecidableEq D] (a b s : D) :=
  if s = a then b else if s = b then a else s

private theorem swapUndo [DecidableEq D] (a b s : D) : swap a b (swap a b s) = s := by
  by_cases eq : a = b
  · subst b
    by_cases h : s = a <;> simp [swap,h]
  by_cases h : s = a
  · simp [swap,h,(Ne.symm eq)]
  by_cases e : s = b
  · simp [swap,e,(Ne.symm eq)]
  simp [swap,h,e]

def reversible (f : D → D) (h : ∀ s, f (f s) = s) : Strict2Aut (level D) where
  toFun := liftStep 0 f
  invFun := liftStep 0 f
  left_inv x := Prod.ext rfl (h x.2)
  right_inv x := Prod.ext rfl (h x.2)

/-- Even the stronger depth-homogeneity condition holds. -/
theorem homogeneous [DecidableEq D] : SatTEpsHom (source T) := by
  refine ⟨(0,T.idle),rfl,?_⟩
  rintro ⟨n,b⟩ h
  exact ⟨reversible (swap T.idle b) (swapUndo _ _), Prod.ext (Eq.symm h)
    (show swap T.idle b T.idle = b by simp [swap])⟩

/-- Refusal in this experiment is a fixed point of the actual evaluation.
No configuration, predicate or auxiliary depth is available to the readout. -/
def experiment [DecidableEq D] : System (Nat × D) D D Bool where
  step a x := (source T).act (0,a) x
  read a x := decide ((source T).act (0,a) x = x)

def machine [DecidableEq D] : System D D D Bool where
  step := T.apply
  read a x := decide (T.apply a x = x)

theorem observedRefusal [DecidableEq D] (a : D) (x : Nat × D) :
    (experiment T).read a x = true ↔ (source T).act (0,a) x = x :=
  decide_eq_true_iff

theorem runEquals [DecidableEq D] (w : List D) (x : Nat × D) :
    run (experiment T) w x = (x.1,run (machine T) w x.2) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih ((source T).act (0,a) x)

theorem compare [DecidableEq D] (a : D) (w : List D) (x : Nat × D) :
    (experiment T).read a (run (experiment T) w x) =
      (machine T).read a (run (machine T) w x.2) := by
  rw [runEquals]
  simp [experiment,source,machine]

/-- Equality in the full horizontal closure, not only on an initial list
of questions, is exactly that of the intended table. -/
theorem closureExact [DecidableEq D] (x y : Nat × D) :
    Equivalent (experiment T) x y ↔ Equivalent (machine T) x.2 y.2 := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [compare]

/-- Also permit the full object alphabet, including arbitrarily deep
activations. The only observable remains actual refusal. -/
def full [DecidableEq D] : System (Nat × D) (Nat × D) (Nat × D) Bool where
  step := (source T).act
  read a x := decide ((source T).act a x = x)

theorem fullPath [DecidableEq D] (w : List (Nat × D)) (x : Nat × D) :
    (run (full T) w x).2 = run (machine T) (w.map Prod.snd) x.2 := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih ((source T).act a x)

theorem fullAnswer [DecidableEq D] (a : Nat × D) (w : List (Nat × D)) (x : Nat × D) :
    (full T).read a (run (full T) w x) =
      (decide (a.1 = 0) && (machine T).read a.2 (run (machine T) (w.map Prod.snd) x.2)) := by
  rw [← fullPath]
  generalize run (full T) w x = s
  obtain ⟨n,d⟩ := s
  apply Bool.eq_iff_iff.mpr
  change decide ((n+a.1,T.apply a.2 d) = (n,d)) = true ↔
    (decide (a.1 = 0) && decide (T.apply a.2 d = d)) = true
  rw [Bool.and_eq_true,decide_eq_true_iff,decide_eq_true_iff,decide_eq_true_iff,Prod.mk.injEq]
  exact and_congr ⟨fun h => Nat.add_left_cancel (h.trans (Nat.add_zero n).symm),
    fun h => by rw [h,Nat.add_zero]⟩ Iff.rfl

/-- The same quotient is recovered using *every* object as a control
and every refusal flag, without a restriction to selected actions. -/
theorem fullClosureExact [DecidableEq D] (x y : Nat × D) :
    Equivalent (full T) x y ↔ Equivalent (machine T) x.2 y.2 := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  constructor
  · intro h a w
    have e := h (0,a) (w.map (fun d => (0,d)))
    rw [fullAnswer,fullAnswer] at e
    simpa [List.map_map,Function.comp_def] using e
  · intro h a w
    rw [fullAnswer,fullAnswer,h]

end Layer

section Five
abbrev Port := Fin 5

/-- Three reflections on five ports, and an exchange of two neighbours.
The fifth label is the identity. -/
def controls : Table Port where
  idle := 0
  apply a x :=
    if a = 0 then x
    else if a = 1 then 0 - x
    else if a = 2 then 2 - x
    else if a = 3 then swap 0 1 x
    else 4 - x
  rest _ := by simp

theorem fiveSource : SatAll13Act (source controls) ∧ SatA5_inj (source controls) ∧
    SatTEpsHom (source controls) :=
  ⟨allThirteen controls,injective controls,homogeneous controls⟩

theorem undo : ∀ a s, controls.apply a (controls.apply a s) = s := by decide

theorem reversibleControls (a : Port) :
    ∃ σ : Strict2Aut (source controls).C,
      σ.toFun = (source controls).eval ((source controls).ρ (0,a)) ∧
      σ.invFun = σ.toFun :=
  ⟨reversible _ (undo a),rfl,rfl⟩

theorem realControl (a : Port) (h : a ≠ 0) :
    (source controls).IsA ((source controls).ρ (0,a)) :=
  fun e => h (congrArg Prod.snd e)

/-- A successful preparation must never use a fixed point as an edge. -/
def legal : List Port → Port → Prop
  | [],_ => True
  | a::w,s => controls.apply a s ≠ s ∧ legal w (controls.apply a s)

private instance legalDec : ∀ w s, Decidable (legal w s)
  | [],_ => isTrue trivial
  | a::w,s => @instDecidableAnd _ _ (inferInstanceAs (Decidable (controls.apply a s ≠ s)))
      (legalDec w (controls.apply a s))

def route (x : Port) : List Port :=
  if x = 0 then [] else if x = 2 then [2] else if x = 3 then [2,1]
  else if x = 4 then [2,1,2] else [2,1,2,1]

theorem reaches : ∀ x : Port,
    legal (route x) 0 ∧ run (machine controls) (route x) 0 = x := by decide

/-- Use only the two path reflections. Even ports with the same current
pair of refusal flags split after one jointly legal preparation. -/
def question (x y : Port) : Port × List Port :=
  if x = 0 ∨ y = 0 then (1,[])
  else if x = 1 ∨ y = 1 then (2,[])
  else if x = 2 ∨ y = 2 then (1,[2])
  else (2,[1])

theorem separates : ∀ x y : Port, x ≠ y →
    legal (question x y).2 x ∧ legal (question x y).2 y ∧
    (machine controls).read (question x y).1 (run (machine controls) (question x y).2 x) ≠
      (machine controls).read (question x y).1 (run (machine controls) (question x y).2 y) :=
  by decide

theorem quotient (x y : Nat × Port) :
    Equivalent (experiment controls) x y ↔ x.2 = y.2 := by
  rw [closureExact]
  constructor
  · intro h
    by_cases e : x.2 = y.2
    · exact e
    · exact False.elim ((separates _ _ e).2.2 (h _ (closure_word _ _ _)))
  · intro e
    rw [e]
    exact equivalent_refl _ _

theorem fullQuotient (x y : Nat × Port) :
    Equivalent (full controls) x y ↔ x.2 = y.2 :=
  (fullClosureExact controls x y).trans
    ((closureExact controls x y).symm.trans (quotient x y))

/-- Refusals belong to three distinct operational classes, while 0 and
1 are genuinely exchanged. Reversibility is therefore insufficient for
a unique refusal even after observational minimization. -/
theorem severalRefusals (n : Nat) :
    (∀ s : Port, (experiment controls).read 3 (n,s) = true ↔ s = 2 ∨ s = 3 ∨ s = 4) ∧
    (source controls).act (0,3) (n,0) = (n,1) ∧
    (source controls).act (0,3) (n,1) = (n,0) ∧
    (∀ s t : Port, s ≠ t → ¬ Equivalent (experiment controls) (n,s) (n,t)) := by
  refine ⟨?_,rfl,rfl,fun s t ne eq => ne ((quotient _ _).mp eq)⟩
  intro s
  rw [observedRefusal]
  have fix : ∀ x, controls.apply 3 x = x ↔ x = 2 ∨ x = 3 ∨ x = 4 := by decide
  exact ⟨fun h => (fix s).mp (congrArg Prod.snd h),fun h => Prod.ext rfl ((fix s).mpr h)⟩

def F : Exchange Port := ⟨0,controls.apply 1,undo 1,by decide⟩
def G : Exchange Port := ⟨1,controls.apply 2,undo 2,by decide⟩

theorem admissiblePair :
    F.stop ≠ G.stop ∧ (∀ s, F.go s ≠ G.go s) ∧
    (∀ s : Nat × Port, (experiment controls).step 1 s = (s.1,F.go s.2) ∧
      (experiment controls).step 2 s = (s.1,G.go s.2)) :=
  ⟨by decide,by decide,fun _ => ⟨rfl,rfl⟩⟩

/-- Both orders execute from port 3. Their final refusal flags differ.
The failure is operational, not an artifact of equality on raw states. -/
theorem squareFails (n : Nat) :
    legal [1,2] 3 ∧ legal [2,1] 3 ∧
    ¬ Equivalent (experiment controls)
      (run (experiment controls) [1,2] (n,3)) (run (experiment controls) [2,1] (n,3)) ∧
    ¬ Pair F G := by
  refine ⟨by decide, by decide, ?_,?_⟩
  · rw [quotient,runEquals,runEquals]
    exact (show run (machine controls) [1,2] 3 ≠ run (machine controls) [2,1] 3 by decide)
  · intro pair
    exact (show F.go (G.go 3) ≠ G.go (F.go 3) by decide)
      (pair.square 3 (by decide) (by decide) (by decide) (by decide))

theorem noSingleStop :
    ¬ ∃ z, ∀ x, (full controls).read (0,3) x = true ↔ Equivalent (full controls) x z := by
  rintro ⟨z,h⟩
  have e : (2 : Port) = (3 : Port) :=
    ((fullQuotient (0,2) z).mp ((h (0,2)).mp rfl)).trans
      ((fullQuotient (0,3) z).mp ((h (0,3)).mp rfl)).symm
  exact (by decide : (2 : Port) ≠ 3) e

theorem fullSquareFails (n : Nat) :
    (full controls).read (0,1) (n,3) = false ∧
    (full controls).read (0,2) (n,3) = false ∧
    (full controls).read (0,2) ((full controls).step (0,1) (n,3)) = false ∧
    (full controls).read (0,1) ((full controls).step (0,2) (n,3)) = false ∧
    ¬ Equivalent (full controls)
      (run (full controls) [(0,1),(0,2)] (n,3)) (run (full controls) [(0,2),(0,1)] (n,3)) := by
  have moves (a x : Port) (h : controls.apply a x ≠ x) :
      (full controls).read (0,a) (n,x) = false := by
    exact decide_eq_false (fun e => h (congrArg Prod.snd e))
  refine ⟨moves 1 3 (by decide),moves 2 3 (by decide),moves 2 2 (by decide),
    moves 1 4 (by decide),?_⟩
  exact fun h => (squareFails n).2.2.1 ((quotient _ _).mpr ((fullQuotient _ _).mp h))

end Five

open Lean Elab Command in
run_cmd
  for decl in [``equivalentLevel, ``connected, ``twoCells, ``articulation, ``injective,
      ``allThirteen, ``homogeneous, ``observedRefusal, ``runEquals, ``compare, ``closureExact,
      ``fullPath, ``fullAnswer, ``fullClosureExact, ``fullQuotient,
      ``fiveSource, ``undo, ``reversibleControls, ``realControl, ``reaches, ``separates,
      ``quotient, ``severalRefusals, ``admissiblePair, ``squareFails,
      ``noSingleStop, ``fullSquareFails] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms allThirteen
#print axioms fiveSource
#print axioms closureExact
#print axioms reversibleControls
#print axioms quotient
#print axioms fullQuotient
#print axioms severalRefusals
#print axioms squareFails
#print axioms noSingleStop
#print axioms fullSquareFails

end UHM.ActicaCountermodels

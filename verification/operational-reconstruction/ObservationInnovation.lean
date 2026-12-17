import UniversalProbe
set_option autoImplicit false

/-! Innovation on a fixed source. An experiment uses old and additional
commands in arbitrary order, followed by one old or additional reading.
The two kinds of readings need not have the same value type. -/
namespace UHM.ObservationInnovation
open MathFoundations.Autogeny.ActionObservation

universe s a o v b p u
variable {X : Type s} {A : Type a} {O : Type o} {V : Type v}
    {B : Type b} {P : Type p} {U : Type u}
    (m : System X A O V) (n : System X B P U) {x y : X}

def join : System X (A ⊕ B) (O ⊕ P) (V ⊕ U) where
  step := Sum.elim m.step n.step
  read := Sum.elim (fun q z => .inl (m.read q z)) (fun q z => .inr (n.read q z))

/-- Positive separation by an actual old, new or mixed experiment. -/
def Apart (x y : X) := ∃ q w, m.read q (run m w x) ≠ m.read q (run m w y)

theorem retains (e : Equivalent (join m n) x y) : Equivalent m x y := by
  intro f hf
  induction hf generalizing x y with
  | seed q =>
    have h := e _ (.seed (.inl q))
    exact Sum.inl.inj h
  | pullback a _ _ ih => exact ih (equivalent_step _ e (.inl a))

/-- No assumption of finiteness, decidability or a complete list of probes. -/
theorem conservative :
    (∀ x y, Equivalent (join m n) x y ↔ Equivalent m x y) ↔
    (∀ x y, Equivalent m x y → ∀ q, n.read q x = n.read q y) ∧
    (∀ x y, Equivalent m x y → ∀ a, Equivalent m (n.step a x) (n.step a y)) := by
  constructor
  · intro h
    exact ⟨fun x y e q => by
        have eq := (h x y).mpr e _ (.seed (.inr q))
        exact Sum.inr.inj eq,
      fun x y e a => retains m n (equivalent_step _ ((h x y).mpr e) (.inr a))⟩
  · rintro ⟨reads,steps⟩ x y
    refine ⟨retains m n, ?_⟩
    intro e f hf
    induction hf generalizing x y with
    | seed q =>
      cases q with
      | inl q => exact congrArg Sum.inl (e _ (.seed q))
      | inr q => exact congrArg Sum.inr (reads x y e q)
    | pullback a _ _ ih =>
      cases a with
      | inl a => exact ih _ _ (equivalent_step _ e a)
      | inr a => exact ih _ _ (steps _ _ e a)

/-- A constructive comparison returns an experiment in the negative case.
This is stronger than decidability of the old equivalence alone. -/
def Resolved := ∀ x y, Equivalent m x y ∨ Apart m x y

theorem panel [DecidableEq V] (tests : List (O × List A))
    (complete : ∀ x y, (∀ t ∈ tests, m.read t.1 (run m t.2 x) =
      m.read t.1 (run m t.2 y)) → Equivalent m x y) : Resolved m := by
  intro x y
  specialize complete x y
  induction tests with
  | nil => exact .inl (complete (by simp))
  | cons t tail ih =>
    by_cases h : m.read t.1 (run m t.2 x) = m.read t.1 (run m t.2 y)
    · have aux : (∀ r ∈ tail, m.read r.1 (run m r.2 x) =
          m.read r.1 (run m r.2 y)) → Equivalent m x y := by
        intro h'
        apply complete
        intro r hr
        rcases List.mem_cons.mp hr with rfl | mem
        · exact h
        exact h' r mem
      exact ih aux
    exact .inr ⟨t.1,t.2,h⟩

/-- A common preparation that stays inside paired old classes at every prefix. -/
inductive Inside : X → X → List (A ⊕ B) → Prop
  | nil {x y : X} : Equivalent m x y → Inside x y []
  | cons {x y : X} {a : A ⊕ B} {w : List (A ⊕ B)} : Equivalent m x y →
      Inside ((join m n).step a x) ((join m n).step a y) w →
      Inside x y (a :: w)

/-- Either the actual final probe splits an old class, or an additional
command first leaves old equivalence. In the latter case its output can
already be distinguished by an entirely old continuation. -/
def Break (q : O ⊕ P) (w : List (A ⊕ B)) (x y : X) :=
  (w = [] ∧ ∃ p, q = .inr p ∧ n.read p x ≠ n.read p y) ∨
  ∃ a tail, w = .inr a :: tail ∧ Apart m (n.step a x) (n.step a y)

theorem first (compare : Resolved m) (e : Equivalent m x y) (q : O ⊕ P)
    (w : List (A ⊕ B))
    (diff : (join m n).read q (run (join m n) w x) ≠
        (join m n).read q (run (join m n) w y)) :
    ∃ pre tail, w = pre ++ tail ∧ Inside m n x y pre ∧
      Break m n q tail (run (join m n) pre x) (run (join m n) pre y) := by
  induction w generalizing x y with
  | nil =>
    cases q with
    | inl o => exact False.elim (diff (congrArg Sum.inl (e _ (.seed o))))
    | inr p =>
      exact ⟨[],[],rfl,.nil e,.inl ⟨rfl,p,rfl,fun h => diff (congrArg Sum.inr h)⟩⟩
  | cons a w ih =>
    have next (h : Equivalent m ((join m n).step a x) ((join m n).step a y)) :
        ∃ pre tail, a :: w = pre ++ tail ∧ Inside m n x y pre ∧
          Break m n q tail (run (join m n) pre x) (run (join m n) pre y) := by
      obtain ⟨pre,tail,eq,inside,bad⟩ := ih h diff
      exact ⟨a :: pre,tail,congrArg (List.cons a) eq,.cons e inside,bad⟩
    cases a with
    | inl a => exact next (equivalent_step m e a)
    | inr a =>
      rcases compare (n.step a x) (n.step a y) with same | apart
      · exact next same
      exact ⟨[],.inr a :: w,rfl,.nil e,.inr ⟨a,w,rfl,apart⟩⟩

theorem Inside.ends {w} (h : Inside m n x y w) :
    Equivalent m (run (join m n) w x) (run (join m n) w y) := by
  induction h with
  | nil eq => exact eq
  | cons _ _ ih => exact ih

theorem carry (diff : Apart m x y) : Apart (join m n) x y := by
  obtain ⟨q,w,neq⟩ := diff
  have lift (z : X) : run (join m n) (w.map Sum.inl) z = run m w z := by
    clear neq
    induction w generalizing z with
    | nil => rfl
    | cons a w ih => exact ih (m.step a z)
  refine ⟨.inl q,w.map Sum.inl,?_⟩
  rw [lift,lift]
  intro eq
  exact neq (Sum.inl.inj eq)

/-- A global change is always witnessed at some old pair by a single
extra primitive. That pair can differ from the original preparations. -/
theorem innovation (compare : Resolved m) :
    (∃ x y, Equivalent m x y ∧ Apart (join m n) x y) ↔
    ∃ x y, Equivalent m x y ∧ ((∃ p, n.read p x ≠ n.read p y) ∨
       ∃ a, Apart m (n.step a x) (n.step a y)) := by
  constructor
  · rintro ⟨x,y,e,q,w,diff⟩
    obtain ⟨_,_,_,inside,bad⟩ := first m n compare e q w diff
    refine ⟨_,_,Inside.ends m n inside,?_⟩
    rcases bad with ⟨_,p,_,ne⟩|⟨a,_,_,apart⟩
    · exact .inl ⟨p,ne⟩
    exact .inr ⟨a,apart⟩
  · rintro ⟨x,y,e,split⟩
    refine ⟨x,y,e,?_⟩
    rcases split with ⟨p,ne⟩|⟨a,apart⟩
    · exact ⟨.inr p,[],fun eq => ne (Sum.inr.inj eq)⟩
    obtain ⟨q,w,diff⟩ := carry m n apart
    exact ⟨q,.inr a :: w,diff⟩

section Factor
open UHM.EndogenousActions
open OperationalNetwork.Refusal OperationalNetwork.ChangeSpectrum
variable {I Y : Type} [DecidableEq I] {op : I → I → I}
    (c : Census I) (d : Direct op) (h : Checks op) (live : Active op)
    (rep : I → X)
    (commands : ∀ p, ∃ a, ∀ i, Equivalent m (m.step a (rep i)) (rep (op p i)))

include c d h live commands in
/-- On the refined sector every attempted command has an old realization,
uniform across inputs but only up to old equivalence. Even one old split
within the sector then forces all its distinct points to be old splits. -/
theorem rigid (contrast : ∃ i j, ¬ Equivalent m (rep i) (rep j)) (i j : I) :
    Equivalent m (rep i) (rep j) ↔ i = j := by
  refine ⟨?_, fun eq => eq ▸ equivalent_refl _ _⟩
  intro hit
  by_cases eq : i = j
  · exact eq
  have keep (p a b : I) (e : Equivalent m (rep a) (rep b)) :
      Equivalent m (rep (op p a)) (rep (op p b)) := by
    obtain ⟨u,ok⟩ := commands p
    exact equivalent_trans m (equivalent_symm m (ok a))
      (equivalent_trans m (equivalent_step m e u) (ok b))
  obtain ⟨k,l,ne⟩ := contrast
  exact False.elim (ne (UniversalProbe.collapse c d h live
    (fun a b => Equivalent m (rep a) (rep b)) (fun _ => equivalent_refl _ _)
    keep eq hit k l))

include c d h live commands in
/-- In particular, seven old labels cannot support fifteen refined
points with the stated dynamics. A constant old factor is excluded. -/
theorem sizeBound (label : I → Y)
    (labels : ∀ i j, label i = label j ↔ Equivalent m (rep i) (rep j))
    (varies : ∃ i j, label i ≠ label j)
    {k l : Nat} (fine : Count I k) (old : Count Y l) : k ≤ l := by
  obtain ⟨i,j,ne⟩ := varies
  have eq := rigid m c d h live rep commands ⟨i,j,fun e => ne ((labels i j).mpr e)⟩
  obtain ⟨s,once,sk,_⟩ := fine
  obtain ⟨t,_,tl,all⟩ := old
  have once' : (s.map label).Nodup := List.pairwise_map.mpr (once.imp (by
    intro a b diff same
    exact diff ((eq a b).mp ((labels a b).mp same))))
  have le := Gap.subsetLength once' (show s.map label ⊆ t from fun {_} _ => all _)
  rwa [List.length_map,sk,tl] at le
end Factor

section Actica
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaSelection UHM.ActicaCountermodels
variable {S : Actica13Sig} {Q : Type} {r : Q → S.C.Obj → Bool}

/-- Arbitrary nesting with constants and repeated uses of the input. -/
inductive Term (S : Actica13Sig) where
  | input
  | fixed (a : S.C.Obj)
  | act (f g : Term S)

def eval : Term S → S.C.Obj → S.C.Obj
  | .input, x => x
  | .fixed a, _ => a
  | .act f g, x => S.act (eval f x) (eval g x)

theorem substitution {i j : S.C.Obj} (e : Equivalent (contexts S r) i j) (t : Term S) :
    Equivalent (contexts S r) (eval t i) (eval t j) := by
  induction t with
  | input => exact e
  | fixed a => exact equivalent_refl _ a
  | act _ _ f g => exact congruent f g

def computed (S : Actica13Sig) (r : Q → S.C.Obj → Bool) :
    System S.C.Obj (Term S) (Q × Term S) Bool :=
  ⟨eval, fun q i => r q.1 (eval q.2 i)⟩

theorem internalTerms (S : Actica13Sig) (r : Q → S.C.Obj → Bool) :
    ∀ i j, Equivalent (join (contexts S r) (computed S r)) i j ↔
      Equivalent (contexts S r) i j := by
  apply (conservative _ _).mpr
  exact ⟨fun _ _ e q => substitution e q.2 _ (.seed q.1),
    fun _ _ e t => substitution e t⟩

/-! One source meeting all thirteen conditions. Acting on the left
changes only the target's visible bit, by the actor's hidden bit. -/
namespace Example
def table : Table (Bool × Bool) where
  idle := (false,false)
  apply a x := (x.1 ^^ a.2,x.2)
  rest x := by simp

abbrev src := source table
abbrev Z := Nat × (Bool × Bool)
def bit (_ : Unit) (x : Z) := x.2.1
def left : System Z Z Unit Bool := ⟨src.act,bit⟩
def right : System Z Z Empty Empty := ⟨fun x a => src.act a x,Empty.elim⟩
def both := contexts src bit
def depth : System Z Empty Unit Nat := ⟨Empty.elim,fun _ => src.objDepth⟩

theorem old (i j : Z) : Equivalent left i j ↔ i.2.1 = j.2.1 := by
  refine ⟨fun e => e _ (.seed ()),?_⟩
  intro same f hf
  induction hf generalizing i j with
  | seed _ => exact same
  | pullback a _ _ ih => exact ih _ _ (congrArg (· ^^ a.2.2) same)

theorem twoSlots (i j : Z) : Equivalent both i j ↔ i.2 = j.2 := by
  constructor
  · intro e
    have fst : i.2.1 = j.2.1 := e _ (.seed ())
    have snd : (false ^^ i.2.2) = (false ^^ j.2.2) :=
      equivalent_step both e (.inr (0,false,false)) _ (.seed ())
    exact Prod.ext fst (by simpa using snd)
  intro same f hf
  induction hf generalizing i j with
  | seed _ => exact congrArg Prod.fst same
  | pullback a _ _ ih =>
    cases a with
    | inl a => exact ih _ _ (congrArg (table.apply a.2) same)
    | inr a => exact ih _ _ (congrArg (fun z => table.apply z a.2) same)

theorem fullDepth (i j : Z) : Equivalent (join both depth) i j ↔ i = j := by
  refine ⟨fun e => ?_,fun eq => eq ▸ equivalent_refl _ _⟩
  have obs := e _ (.seed (.inr ()))
  exact Prod.ext (Sum.inr.inj obs) ((twoSlots i j).mp (retains both depth e))

/-- The additional command is the missing argument slot of actual
evaluation. The additional reader is the source's own object depth.
Neither separation follows from more repetitions of the old tests. -/
theorem witness :
    SatAll13Act src ∧
    (∃ i j, Equivalent left i j ∧ Apart (join left right) i j) ∧
    (∃ i j, Equivalent (join both (computed src bit)) i j ∧ Apart (join both depth) i j) := by
  refine ⟨allThirteen table,?_,?_⟩
  · exact ⟨(0,false,false),(0,false,true),(old _ _).mpr rfl,
      .inl (),[.inr (0,false,false)],by decide⟩
  · exact ⟨(0,false,false),(1,false,false),
      (internalTerms src bit _ _).mpr ((twoSlots _ _).mpr rfl),.inr (),[],by decide⟩
end Example
end Actica

open Lean Elab Command in
run_cmd
  for decl in [``retains, ``conservative, ``panel, ``first, ``Inside.ends, ``carry,
      ``innovation, ``rigid, ``sizeBound, ``substitution, ``internalTerms,
      ``Example.old, ``Example.twoSlots, ``Example.fullDepth, ``Example.witness] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms innovation
#print axioms sizeBound
#print axioms Example.witness
end UHM.ObservationInnovation

import ActicaResetBound
import ActicaOrderTest
set_option autoImplicit false

/-! A local update uses an arbitrary instruction computed from the
unchanged registers. No injectivity, conservation law, choice of inverse
or inequality of metered quantities is assumed for the whole device. -/
namespace UHM.ResetCircuit
open OrderTest ResetBound
variable {X I : Type} [DecidableEq I] (z : X) (D : X → X → X)

structure Gate (X I : Type) where
  target : I
  drive : (I → X) → X

def hide (g : Gate X I) (x : I → X) (i : I) := if i = g.target then z else x i

def step (g : Gate X I) (x : I → X) (i : I) :=
  if i = g.target then D (x i) (g.drive (hide z g x)) else x i

def run (gs : List (Gate X I)) (x : I → X) := gs.foldl (fun a g => step z D g a) x

def Local := ∀ t, Function.Injective (fun x => D x t)

theorem fromDrift (right : ∀ x, D x z = x) (drift : Drift D) : Local D := by
  intro t x y e
  have h := congrArg (fun a => D a (D z t)) e
  simpa only [recover z D right drift] using h

theorem single (loc : Local D) (g : Gate X I) :
    Function.Injective (step z D g) := by
  intro x y e
  have outside (i : I) (h : i ≠ g.target) : x i = y i := by
    simpa only [step,ite_eq_right h] using congrFun e i
  have fixed : hide z g x = hide z g y := by
    funext i
    unfold hide
    split
    · rfl
    · exact outside i ‹_›
  funext i
  by_cases h : i = g.target
  · have a := congrFun e i
    simp only [step,ite_eq_left h,fixed] at a
    exact loc _ a
  · exact outside i h

theorem trace (loc : Local D) (gs : List (Gate X I)) :
    Function.Injective (run z D gs) := by
  induction gs with
  | nil => exact fun _ _ h => h
  | cons g gs ih => exact ih.comp (single z D loc g)

theorem criterion : Local D ↔ ∀ gs : List (Gate X Unit), Function.Injective (run z D gs) := by
  refine ⟨trace z D,fun h t x y e => ?_⟩
  let g : Gate X Unit := ⟨(),fun _ => t⟩
  have a : run z D [g] (fun _ => x) = run z D [g] (fun _ => y) := by
    funext i
    cases i
    exact e
  exact congrFun (h [g] a) ()

/-- Independent preparations of all external test strings and all
initial hidden records. The final list covers every possible full
state for that batch. It may overcount, never omit, residual records.
The two register banks can be encoded in any physically specified way. -/
structure Trial (I : Type) [DecidableEq I] (z : X) (D : X → X → X)
    (b : Nat) (input output : Int) where
  h : Nat
  j : Nat
  k : Nat
  i : Nat
  o : Nat
  charge : input = (i : Int)
  release : output = (o : Int)
  live : 0 < h
  room : j < h*b^k
  gates : List (Gate X I)
  initial : Fin (h*b^(k*o)) → (I → X)
  separate : Function.Injective initial
  final : Fin (j*b^(k*i)) → (I → X)
  index : (I → X) → Fin (j*b^(k*i))
  cover : ∀ a, let y := run z D gates (initial a)
               final (index y) = y

theorem supply {b : Nat} {a c : Int} (loc : Local D)
    (r : Trial I z D b a c) : Supply b a c := by
  refine ⟨r.i,r.o,r.charge,r.release,r.h,r.j,r.k,r.live,r.room,?_,?_⟩
  · exact fun x => r.index (run z D r.gates (r.initial x))
  · intro x y e
    apply r.separate
    apply trace z D loc r.gates
    exact (r.cover x).symm.trans ((congrArg r.final e).trans (r.cover y))

/-- Without hiding the target, destructive self-comparison can
clear a live register with neither an input nor a growing tape. -/
theorem selfErase (dark : ∀ x, D x x = z) (x y : X) (ne : x ≠ y) :
    ¬ Function.Injective (fun t => D t t) :=
  fun inj => ne (inj ((dark x).trans (dark y).symm))

end UHM.ResetCircuit

import ActicaPersistentFrame
import ActicaCellBath
import MathFoundations.Autogeny.ActionTransfer
set_option autoImplicit false

/-! A signed reading is supplied on edges, independently of any
memory test. The transfer potential is inferred from repeated returns.
The exact debit is on every trial, not an ensemble average. -/
namespace UHM.ShellCost
open MathFoundations.Autogeny.ActionTransfer
open CellBath

variable {B C : Type} (R : B → B → Int → Prop) (o : B) (routes : Routes R o)
local notation "E" => reserve R o routes

/-- All remaining output information must be included in the bath
description. Other degrees of freedom can be fixed or recoverable
from it. The input labels can describe any independent preparations. -/
structure Reset (R : B → B → Int → Prop) (V : B → Int)
    (F : C → C) (n : Nat) (e q : Int) where
  before : Fin n → C
  distinct : Function.Injective before
  bath : C → B
  start : ∀ i, V (bath (before i)) = e
  path : ∀ i, Walk R (bath (before i)) (bath (F (before i))) (-q)
  cleared : ∀ i j, bath (F (before i)) = bath (F (before j)) →
    F (before i) = F (before j)

variable {F : C → C} {n : Nat} {e q : Int}

theorem level (cycles : Bounded R o) (t : Reset R E F n e q) (i : Fin n) :
    E (t.bath (F (t.before i))) = e + q := by
  have law := localSufficient R o routes
    (localNecessary R o routes ((repeatCriterion R o).mp cycles))
  have x := accountPath R law (t.path i)
  rw [t.start] at x
  omega

theorem necessary (cycles : Bounded R o) (inj : Function.Injective F)
    (t : Reset R E F n e q) (out : List B)
    (cover : ∀ y, E y = e + q → y ∈ out) : n ≤ out.length := by
  let f := fun i => t.bath (F (t.before i))
  have sep : Function.Injective f :=
    fun i j h => t.distinct (inj (t.cleared i j h))
  have once : ((List.finRange n).map f).Nodup :=
    List.Pairwise.map f (fun _ _ ne h => ne (sep h)) (List.nodup_finRange n)
  have full : (List.finRange n).map f ⊆ out := by
    intro x hx
    obtain ⟨i,_,rfl⟩ := List.mem_map.mp hx
    exact cover _ (level R o routes cycles t i)
  simpa only [List.length_map,List.length_finRange] using FibreCost.fit once full

/-- From raw transitions and observations to the bound. No assumption
of injectivity on the raw system or on the whole circuit. -/
theorem prepared {X A O I : Type} [DecidableEq I]
    (S : MathFoundations.Autogeny.ActionObservation.System X A O Bool)
    (L : PersistentFrame.Roster X A O)
    (z : PersistentFrame.Frame S (PersistentFrame.prepare S L))
    (cmd : PersistentFrame.Frame S (PersistentFrame.prepare S L) → List A)
    (gs : List (ResetCircuit.Gate (PersistentFrame.Frame S (PersistentFrame.prepare S L)) I))
    (cycles : Bounded R o)
    (t : Reset R E (ResetCircuit.run z
      (fun x a => PersistentFrame.localStep S (PersistentFrame.prepare S L) (cmd a) x) gs) n e q)
    (out : List B) (cover : ∀ y, E y = e + q → y ∈ out) :
    n ≤ out.length :=
  necessary R o routes cycles (ResetCircuit.trace z _
    (PersistentFrame.localLaw S (PersistentFrame.constructed S L) cmd) gs) t out cover

/-- Rescale the entire independent meter. Every path is retained
with the scaled reading. In particular the action does not fix a gap. -/
def rescale (k : Int) (x y : B) (t : Int) := ∃ d, R x y d ∧ t = k*d

theorem scaleWalk (k : Int) {x y : B} {d : Int} (w : Walk R x y d) :
    Walk (rescale R k) x y (k*d) := by
  induction w with
  | refl => rw [Int.mul_zero]; exact .refl _
  | cons edge _ ih => rw [Int.mul_add]; exact .cons ⟨_,edge,rfl⟩ ih

theorem scalePotential (k : Int) {V : B → Int} (v : Potential R V) :
    Potential (rescale R k) (fun x => k*V x) := by
  rintro x y _ ⟨d,h,rfl⟩
  rw [← Int.mul_add,v x y d h]

/-- Each sector with the same inaccessible spectator data must
pass its own count. A bit is independent of all initial bath states. -/
def Fits (active frozen r : Nat) : Prop :=
  ∀ s, s ≤ active → s ≤ r → r ≤ s + frozen → 2*g active s ≤ g active (s+1)

theorem threshold {active frozen r : Nat} (hr : r ≤ active + frozen) :
    Fits active frozen r ↔ 3*r + 2 ≤ active := by
  constructor
  · intro f
    by_cases le : r ≤ active
    · exact (oneBit le).mp (f r le (Nat.le_refl _) (Nat.le_add_right _ _))
    · have h := (oneBit (Nat.le_refl active)).mp
        (f active (Nat.le_refl _) (by omega) hr)
      omega
  · intro bound s hs le _
    exact (oneBit hs).mpr (by omega)

/-- A fixed bath at its original level cannot accept even one new
independent bit if all its initial states are used. -/
theorem noRoom {N r : Nat} (hr : r ≤ N) : ¬ 2*g N r ≤ g N r := by
  have := positive hr
  omega

theorem splitExample :
    g 10 2 = 45 ∧ g 10 3 = 120 ∧ g 10 4 = 210 ∧ g 10 5 = 252 ∧
    2*g 10 2 ≤ g 10 3 ∧ ¬ 2*g 10 3 ≤ g 10 4 ∧ 2*g 10 3 ≤ g 10 5 ∧
    2*g 8 2 = g 8 3 ∧ ¬ 2*g 7 2 ≤ g 7 3 := by decide

end UHM.ShellCost

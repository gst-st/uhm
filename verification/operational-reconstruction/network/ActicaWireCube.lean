import ActicaWireScale
import ActicaResolutionCases
set_option autoImplicit false

/-! Three contacts, seven nonempty signatures. Even allowing every
square symmetry as a pulse, no receiver can be isolated.
Removing any one receiver restores every remaining address.
The obstruction applies to words of arbitrary length. -/
namespace OperationalNetwork.Actica.Wire.Cube
open SquareMotion
abbrev V := Fin 7
abbrev C := Fin 3

def incidence (p : C) (i : V) : Bool := (i.val + 1).testBit p.val

theorem clear : Covered incidence ∧ Separated incidence := by
  unfold Covered Separated
  decide

def linear (a b c : Bool) (i : V) :=
  (a && incidence 0 i) ^^ (b && incidence 1 i) ^^ (c && incidence 2 i)

def balanced (d : V → Fin 4) :=
  d 6 + d 0 + d 1 + d 3 = d 2 + d 4 + d 5

def valid (v : V → State) :=
  (∀ i, (v i).1 = linear (v 0).1 (v 1).1 (v 3).1 i) ∧
  balanced (fun i => (v i).2)

local instance : Std.Associative (α := Fin 4) (· + ·) := ⟨by decide⟩
local instance : Std.Commutative (α := Fin 4) (· + ·) := ⟨by decide⟩

private theorem plus {x y : V → Fin 4} (a : balanced x) (b : balanced y) :
    balanced (fun i => x i + y i) := by
  unfold balanced at *
  dsimp only
  calc
    _ = (x 6 + x 0 + x 1 + x 3) + (y 6 + y 0 + y 1 + y 3) := by ac_rfl
    _ = _ := by rw [a,b]; ac_rfl

def delta (a b c : Bool) (p : C) (t : Fin 4) (i : V) :=
  if incidence p i then (if linear a b c i then -t else t) else 0

private theorem signed : ∀ a b c p t, balanced (delta a b c p t) := by
  unfold balanced
  decide

def push (a b c : Bool) (p : C) (k : Bool) (i : V) :=
  linear a b c i ^^ (incidence p i && k)

private theorem carry : ∀ a b c p k i, push a b c p k i =
    linear (push a b c p k 0) (push a b c p k 1) (push a b c p k 3) i := by decide

private theorem extend (v : V → State) (ok : valid v) (p : C) (q : State) :
    valid (send G (wiring G incidence) (p,q) v) := by
  let f := send G (wiring G incidence) (p,q) v
  have flag (i : V) : (f i).1 = push (v 0).1 (v 1).1 (v 3).1 p q.1 i := by
    change ((v i).1 ^^ (if incidence p i then q else G.e).1) = _
    rw [ok.1 i]
    cases h : incidence p i <;> simp [push,h,G]
  have offset (i : V) : (f i).2 = (v i).2 + delta (v 0).1 (v 1).1 (v 3).1 p q.2 i := by
    change (mul (v i) (if incidence p i then q else G.e)).2 = _
    unfold mul delta
    dsimp only
    rw [ok.1 i]
    cases h : incidence p i <;> cases linear (v 0).1 (v 1).1 (v 3).1 i <;>
      simp [G,Fin.sub_eq_add_neg,show -(0 : Fin 4) = 0 from rfl]
  change valid f
  constructor
  · intro i
    rw [flag i,flag 0,flag 1,flag 3]
    exact carry ..
  · simp only [offset]
    exact plus ok.2 (signed ..)

theorem invariant (w : List (C × State)) : valid (pattern G (wiring G incidence) w) := by
  unfold pattern
  refine List.foldlRecOn (motive := valid) w _ ?_ ?_
  · exact ⟨by decide,rfl⟩
  · exact fun v ok p _ => extend v ok p.1 p.2

private def single (i : V) (x : State) (k : V) := if k = i then x else G.e

private theorem singletonLaw : ∀ i x, valid (single i x) → x = G.e := by
  rintro i ⟨b,d⟩
  revert i b d
  unfold valid balanced
  decide

theorem blocked (i : V) (w : List (C × State)) : ¬ Selects G (wiring G incidence) i w := by
  intro hit
  let v := pattern G (wiring G incidence) w
  have eq : v = single i (v i) := by
    funext j
    unfold single
    split
    next same => rw [same]
    next diff => exact Decidable.byContradiction (fun ne => diff ((hit j).mp ne))
  have law : valid v := invariant w
  rw [eq] at law
  exact (hit i).mpr rfl (singletonLaw i (v i) law)

/-- A half-turn on the intersection of two contacts. -/
def cross (p q : C) : List (C × State) :=
  [(p,(true,0)),(q,(true,1)),(p,(true,0)),(q,(true,1))]

/-- Connect a signature to the common intersection by a pair of
half-turns. Singletons require cancelling both incident pairs. -/
def spoke (i : V) : List (C × State) :=
  match i.val with
  | 0 => (0,(false,2)) :: cross 0 1 ++ cross 0 2
  | 1 => (1,(false,2)) :: cross 1 0 ++ cross 1 2
  | 2 => cross 0 1
  | 3 => (2,(false,2)) :: cross 2 0 ++ cross 2 1
  | 4 => cross 0 2
  | 5 => cross 1 2
  | _ => []

def pair (i j k : V) : State :=
  if (k = i ∧ k ≠ j) ∨ (k ≠ i ∧ k = j) then (false,2) else G.e

private theorem spokeEffect : ∀ i k, pattern G (wiring G incidence) (spoke i) k = pair i 6 k := by
  decide

private theorem combine : ∀ i j k, G.mul (pair i 6 k) (pair j 6 k) = pair i j k := by
  decide

theorem pairEffect (i j k : V) :
    pattern G (wiring G incidence) (spoke i ++ spoke j) k = pair i j k := by
  rw [patternAppend,spokeEffect,spokeEffect,combine]

variable {I : Type} (label : I → V)

def restrict (p : C) (i : I) := incidence p (label i)

private theorem restrictEffect (w : List (C × State)) (k : I) :
    pattern G (wiring G (restrict label)) w k = pattern G (wiring G incidence) w (label k) := by
  induction w with
  | nil => rfl
  | cons p w ih => rw [patternCons,patternCons,ih]; rfl

/-- A nonempty restriction can isolate even one receiver only if
some signature is absent. The proof exhibits the missing signature
as another site reached by the very same word. -/
theorem missing (i : I) (w : List (C × State)) (hit : Selects G (wiring G (restrict label)) i w) :
    ∃ t, (∀ j, label j ≠ t) ∧ pattern G (wiring G incidence) w t ≠ G.e := by
  have active (k : I) : pattern G (wiring G incidence) w (label k) ≠ G.e ↔ k = i := by
    rw [← restrictEffect label]; exact hit k
  have extra : ∃ t, t ≠ label i ∧ pattern G (wiring G incidence) w t ≠ G.e := by
    apply Decidable.byContradiction
    intro no
    exact blocked (label i) w (fun k => ⟨fun on => Decidable.byContradiction
      (fun diff => no ⟨k,diff,on⟩),fun eq => eq.symm ▸ (active i).mpr rfl⟩)
  obtain ⟨t,other,on⟩ := extra
  refine ⟨t,fun j equal => other ?_,on⟩
  have same := (active j).mp (by rw [equal]; exact on)
  exact equal.symm.trans (congrArg label same)

/-- An address exists exactly for a unique signature and a missing
partner. Other receivers may have repeated signatures. -/
theorem deletion (i : I) :
    (∃ w, Selects G (wiring G (restrict label)) i w) ↔
      (∀ j, label j = label i → j = i) ∧ ∃ t, ∀ j, label j ≠ t := by
  constructor
  · rintro ⟨w,hit⟩
    obtain ⟨t,miss,_⟩ := missing label i w hit
    refine ⟨fun j eq => (hit j).mp ?_,t,miss⟩
    rw [restrictEffect,eq,← restrictEffect label]
    exact (hit i).mpr rfl
  · rintro ⟨inj,t,absent⟩
    refine ⟨spoke (label i) ++ spoke t,fun j => ?_⟩
    rw [restrictEffect,pairEffect]
    by_cases ne : label j = label i
    · have h := inj j ne
      subst j
      rw [pair,ite_eq_left (Or.inl ⟨rfl,absent i⟩)]
      exact iff_of_true (by decide) rfl
    have h : j ≠ i := fun eq => ne (congrArg label eq)
    have off : ¬ ((label j = label i ∧ label j ≠ t) ∨ (label j ≠ label i ∧ label j = t)) :=
      fun bad => bad.elim (fun m => ne m.1) (fun m => absent j m.2)
    rw [pair,ite_eq_right off]
    exact iff_of_false (fun r => r rfl) h

/-- Same contacts, strictly smaller signal group, all seven addresses. -/
theorem contrast :
    Full Triangle.G (wiring Triangle.G incidence) ∧
    ¬ Full G (wiring G incidence) := by
  refine ⟨(s3ScaleIff incidence (List.finRange 7) List.mem_finRange).mpr clear,?_⟩
  intro yes
  obtain ⟨w,h⟩ := yes 6
  exact blocked 6 w h

theorem notPersistent (live : State → Prop) : ¬ Persistent G live := by
  intro keep
  exact contrast.2 ((scaleIff keep incidence (List.finRange 7) List.mem_finRange).mpr clear)

#print axioms contrast
#print axioms notPersistent
#print axioms invariant
#print axioms blocked
#print axioms pairEffect
#print axioms missing
#print axioms deletion
end OperationalNetwork.Actica.Wire.Cube

import ActicaPredictPlan
import ActicaPredictClosure
import ObservationDepth
set_option autoImplicit false

/-! A finite list covering the two-way scope need not decide membership.
Restriction of path composition to those pivots gives the exact test,
even for an infinite ambient graph. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionReflection
open OperationalNetwork.Inquiry.Waiting (Path)
variable {V : Type} (g : V → V → Bool) (s d : V)

def Bounded := ∃ l : List V, ∀ i, Core g s d i → i ∈ l
def Complete (xs : List V) := Plan g s d xs ∧ ∀ i, Core g s d i → i ∈ xs

variable [DecidableEq V]

def Restores (w : List (Cmd g)) := ∀ p, key g s d (p++w) = key g s d []

def active (l : List V) (i : V) :=
  ArrowCut.closure g l s i && ArrowCut.closure g l i d

theorem activeIff (l : List V) (h : ∀ i, Core g s d i → i ∈ l) (i : V) :
    active g s d l i = true ↔ Core g s d i := by
  have sound (x y : V) : ArrowCut.closure g l x y = true → Path (Edge g) x y :=
    ArrowCut.viaSound l (fun _ _ => by simp only [Bool.or_eq_true,decide_eq_true_eq,Edge]) x y
  have hit {x y : V} (p : Path (Edge g) x y) (a : Path (Edge g) s x)
      (b : Path (Edge g) y d) : ArrowCut.closure g l x y = true := by
    unfold ArrowCut.closure
    induction p with
    | nil => exact ArrowCut.viaInclude l (by simp)
    | @cons u v _ edge tail ih =>
      have r := a.cat (.single edge)
      exact ArrowCut.viaCompose (h v ⟨r,tail.cat b⟩)
        (ArrowCut.viaInclude l (by simp [show g u v = true from edge])) (ih r b)
  rw [active,Bool.and_eq_true]
  exact ⟨fun ⟨a,b⟩ => ⟨sound _ _ a,sound _ _ b⟩,
    fun ⟨p,q⟩ => ⟨hit p .nil q,hit q p .nil⟩⟩

theorem discover (b : Bounded g s d) : ∃ xs, Complete g s d xs := by
  obtain ⟨l,h⟩ := b
  obtain ⟨xs,p,all⟩ := organize (g:=g) (s:=s) (d:=d) (l.filter (active g s d l))
    (fun i m => (activeIff g s d l h i).mp (List.mem_filter.mp m).2)
  exact ⟨xs,p,fun i c => all i (List.mem_filter.mpr ⟨h i c,(activeIff g s d l h i).mpr c⟩)⟩

theorem isolate (i : V) (c : Core g s d i) :
    ∃ p, ∀ j, fire g s d p blank j = decide (j = i) := by
  obtain ⟨xs,plan,all⟩ := organize (g:=g) (s:=s) (d:=d) [i]
    (fun j m => (List.mem_singleton.mp m).symm ▸ c)
  obtain ⟨w,_,hit,rest⟩ := plan.load (fun j => decide (j = i))
  refine ⟨w,fun j => ?_⟩
  by_cases m : j ∈ xs
  · exact hit _ _ m
  have ne : j ≠ i := fun e => m (e ▸ all i (.head _))
  rw [rest _ _ m,decide_eq_false ne]
  rfl

theorem mark (i : V) (c : Core g s d i) : ∃ p, fire g s d p blank i = true := by
  obtain ⟨p,h⟩ := isolate g s d i c
  exact ⟨p,(h i).trans (decide_eq_true rfl)⟩

theorem necessary (f : PredictClosure.Finite (lab g s d) blank) : Bounded g s d := by
  obtain ⟨slots,h⟩ := f
  obtain ⟨ps,rfl⟩ := PredictClosure.representatives _ _ slots
  refine ⟨ps.flatMap (fun p => p.map (target g s)),fun i c => ?_⟩
  obtain ⟨w,on⟩ := mark g s d i c
  obtain ⟨p,m,e⟩ := List.mem_map.mp (h w)
  refine List.mem_flatMap.mpr ⟨p,m,?_⟩
  apply Decidable.byContradiction
  intro off
  have bad := (untouched g s d p blank i off).symm.trans
    (((exactClass g s d p w).mp e i c).trans on)
  contradiction

theorem touches {w} (r : Restores g s d w) (i : V) (c : Core g s d i) :
    i ∈ w.map (target g s) := by
  obtain ⟨p,on⟩ := mark g s d i c
  have off := (exactClass g s d _ _).mp (r p) i c
  unfold fire at off
  rw [append] at off
  apply Decidable.byContradiction
  intro miss
  have bad := off.symm.trans ((untouched g s d w _ i miss).trans on)
  contradiction

variable {g s d} {xs : List V}

theorem shortest (c : Complete g s d xs) :
    (∃ w, Restores g s d w ∧ w.length = xs.length) ∧
    ∀ w, Restores g s d w → xs.length ≤ w.length := by
  obtain ⟨w,n,off⟩ := c.1.clear
  refine ⟨⟨w,fun p => (exactClass _ _ _ _ _).mpr ?_,n⟩,?_⟩
  · intro i h
    unfold fire
    rw [append]
    exact off _ i (c.2 i h)
  intro v r
  have sub : xs ⊆ v.map (target g s) := fun {i} m => touches g s d r i (c.1.inside _ m)
  simpa only [List.length_map] using ObservationDepth.lengthBound c.1.distinct sub

/-- The recipe depends on the destination but is independent of the past. -/
theorem reproduce (c : Complete g s d xs) (q : List (Cmd g)) :
    ∃ w : List (Cmd g), w.length ≤ xs.length * xs.length ∧
      ∀ p, key g s d (p++w) = key g s d q := by
  obtain ⟨w,n,f,_⟩ := c.1.load (fire g s d q blank)
  refine ⟨w,n,fun p => (exactClass _ _ _ _ _).mpr ?_⟩
  intro i h
  unfold fire
  rw [append]
  exact f _ i (c.2 i h)

end UHM.PredictWire

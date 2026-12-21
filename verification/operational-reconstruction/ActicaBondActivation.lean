import ActicaBondTree
import ActicaBondPulse
set_option autoImplicit false

/-! Topological and occupation conditions for compulsory activity,
and the obstruction to extending this conclusion to arbitrary contacts. -/
namespace UHM.BondActivation
open BondTree ReturnTest ReachableMemory

variable {V : Type} [DecidableEq V] (es : List (Edge V)) (x : Field V)

/-- On arbitrary networks the actual sweep, not connectivity of the
contact graph alone, decides. Independently of a supply of blanks. -/
theorem exact_law :
    (∀ n, Growth (plant (sweep es) (sweep es.reverse) x) n) ↔ sweep es x ≠ x :=
  BondPulse.active (reverse_sweep es) (sweep_reverse es) x

theorem forest_law (tree : Acyclic es) :
    (∀ n, Growth (plant (sweep es) (sweep es.reverse) x) n) ↔ ¬ Along es x := by
  rw [exact_law]
  exact not_congr ⟨fixed_along tree,Along.fixed⟩

theorem forced (tree : Acyclic es) (conn : Connected es) :
    (∀ n, Growth (plant (sweep es) (sweep es.reverse) x) n) ↔ ¬ Uniform x := by
  rw [exact_law]
  exact not_congr (fixed_iff tree conn x)

theorem measure (tree : Acyclic es) (conn : Connected es)
    (vs : List V) (load : 0 < mass vs (fun _ => true) x)
    (vacancy : mass vs (fun _ => true) x < vs.length) :
    ∀ n, Growth (plant (sweep es) (sweep es.reverse) x) n := by
  apply (forced es x tree conn).mpr
  intro same
  have bimodal : mass vs (fun _ => true) x = 0 ∨ mass vs (fun _ => true) x = vs.length := by
    cases vs with
    | nil => exact .inl rfl
    | cons a xs =>
      have uniform : x = fun _ => x a := funext fun i => same i a
      rw [uniform]
      cases x a
      · left
        simp [mass,List.map_const',List.sum_replicate_nat]
      right
      simp [mass,List.map_const',List.sum_replicate_nat,Nat.add_comm]
  exact bimodal.elim (Nat.ne_of_gt load) (Nat.ne_of_lt vacancy)

theorem cancelled :
    ¬ (∀ n, Growth (plant (sweep (es ++ es.reverse))
      (sweep (es ++ es.reverse).reverse) x) n) := by
  rw [exact_law,sweep_append,reverse_sweep]
  exact fun h => h rfl

/-- Even using each edge of a connected triangle exactly once
can return a nonuniform pattern unchanged. -/
theorem triangle :
    let w : List (Edge (Option Bool)) :=
      [(none,some false),(some false,some true),(some true,none)]
    let z := fun i : Option Bool => i.isNone
    Connected w ∧ ¬ Uniform z ∧ sweep w z = z := by
  intro w z
  have fan (v : Option Bool) : Path w none v := by
    rcases v with _|(_|_)
    · exact .refl _
    · exact .edge (e:=(none,some false)) (by decide)
    exact .symm (.edge (e:=(some true,none)) (by decide))
  refine ⟨fun a b => .trans (.symm (fan a)) (fan b),fun h => ?_,?_⟩
  · exact (by decide : z none ≠ z (some false)) (h _ _)
  funext i
  rcases i with _|(_|_) <;> rfl

end UHM.BondActivation

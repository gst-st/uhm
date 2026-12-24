import ActicaPredictScope
import ActicaAncestorCount
set_option autoImplicit false

/-! Count realized future response classes. Both the upper and lower
bounds refer to preparations produced through the single writing site. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionReflection AncestorCount
variable {V : Type} {g : V → V → Bool} {s d : V} [DecidableEq V] {xs : List V}

private theorem prepare (p : Plan g s d xs) (fs : List (State V)) (sub : fs ⊆ assignments xs) :
    ∃ ws : List (List (Cmd g)), ws.map (fun w => fire g s d w blank) = fs := by
  induction fs with
  | nil => exact ⟨[],rfl⟩
  | cons f fs ih =>
    obtain ⟨ws,h⟩ := ih (fun {_} m => sub (.tail _ m))
    obtain ⟨u,_,set,keep⟩ := p.load f
    have e : fire g s d u blank = f := by
      funext i
      by_cases m : i ∈ xs
      · exact set _ i m
      exact (keep _ i m).trans ((memAssignments f).mp (sub (.head _)) i m).symm
    exact ⟨u::ws,by rw [List.map_cons,h]; exact congrArg (· :: fs) e⟩

theorem patterns (plan : Plan g s d xs) :
    ∃ ws : List (List (Cmd g)), (ws.map (key g s d)).Nodup ∧ ws.length = 2^xs.length ∧
      ∀ p, ∃ w ∈ ws, ∀ i ∈ xs, fire g s d p blank i = fire g s d w blank i := by
  obtain ⟨ws,e⟩ := prepare plan (assignments xs) (fun {_} m => m)
  have outside (w) (m : w ∈ ws) : ∀ i, i ∉ xs → fire g s d w blank i = false := by
    apply (memAssignments _).mp
    rw [← e]
    exact List.mem_map.mpr ⟨w,m,rfl⟩
  refine ⟨ws,?_,?_,?_⟩
  · have nd := nodup plan.distinct
    rw [← e,List.Nodup,List.pairwise_map] at nd
    rw [List.Nodup,List.pairwise_map]
    apply nd.imp_of_mem
    intro u v mu mv ne eq
    apply ne
    funext i
    by_cases m : i ∈ xs
    · exact (exactClass g s d u v).mp eq i (plan.inside _ m)
    exact (outside u mu i m).trans (outside v mv i m).symm
  · have len := total xs
    rw [← e,List.length_map] at len
    exact len
  intro p
  let f := fun i => if i ∈ xs then fire g s d p blank i else false
  have a : f ∈ assignments xs := (memAssignments f).mpr (fun _ m => ite_eq_right m)
  rw [← e] at a
  obtain ⟨w,m,h⟩ := List.mem_map.mp a
  exact ⟨w,m,fun i r => ((congrFun h i).trans (ite_eq_left r)).symm⟩

theorem census (c : Complete g s d xs) :
    ∃ slots : List (Classes g s d), slots.Nodup ∧ slots.length = 2^xs.length ∧
      AccessProfile.Covers (lab g s d) blank slots := by
  obtain ⟨ws,nd,n,rep⟩ := patterns c.1
  refine ⟨ws.map (key g s d),nd,(List.length_map _).trans n,fun p => ?_⟩
  obtain ⟨w,m,h⟩ := rep p
  exact List.mem_map.mpr ⟨w,m,((exactClass g s d p w).mpr (fun i u => h i (c.2 i u))).symm⟩

theorem minimum (c : Complete g s d xs) (slots : List (Classes g s d))
    (cov : AccessProfile.Covers (lab g s d) blank slots) : 2^xs.length ≤ slots.length := by
  obtain ⟨ys,nd,len,_⟩ := census c
  rw [← len]
  exact ObservationDepth.lengthBound nd (fun {k} _ => Quotient.inductionOn k cov)

variable (g s d)

theorem finiteIff : PredictClosure.Finite (lab g s d) blank ↔ Bounded g s d := by
  refine ⟨necessary g s d,?_⟩
  intro b
  obtain ⟨_,c⟩ := discover g s d b
  obtain ⟨slots,_,_,h⟩ := census c
  exact ⟨slots,h⟩

theorem resetIff : PredictClosure.Finite (lab g s d) blank ↔ ∃ w, Restores g s d w := by
  rw [finiteIff]
  constructor
  · intro b
    obtain ⟨_,c⟩ := discover g s d b
    obtain ⟨w,r,_⟩ := (shortest c).1
    exact ⟨w,r⟩
  rintro ⟨w,r⟩
  exact ⟨_,touches g s d r⟩

end UHM.PredictWire

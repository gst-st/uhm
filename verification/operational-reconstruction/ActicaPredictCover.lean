import ActicaAccessDecision
import ObservationDepth
set_option autoImplicit false

/-! Finite codes can include unused slots. Turn them into a cover by
attained predictive classes without deciding equality on those classes. -/
namespace UHM.PredictCover
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X C I V : Type}

section Bound
variable {K : Type} (S : System X C I V) (s : X) (key : List C → K)
  (same : ∀ p q, key p = key q → atWord S s p = atWord S s q)

private theorem suffix (p q w : List C) (e : atWord S s p = atWord S s q) :
    atWord S s (p ++ w) = atWord S s (q ++ w) := by
  induction w generalizing p q with
  | nil => simpa only [List.append_nil] using e
  | cons c w ih =>
    rw [show p ++ c :: w = (p ++ [c]) ++ w by simp,
      show q ++ c :: w = (q ++ [c]) ++ w by simp]
    exact ih _ _ (congrArg (push S s c) e)

include same in
theorem bound (slots : List K) (all : ∀ p, key p ∈ slots) (w : List C) :
    ∃ v, v.length < slots.length ∧ atWord S s v = atWord S s w := by
  generalize h : w.length = n
  induction n using Nat.strongRecOn generalizing w with
  | ind n ih =>
    rcases Nat.lt_or_ge w.length slots.length with lt|long
    · exact ⟨w,lt,rfl⟩
    obtain ⟨u,v,t,rfl,pos,_,e⟩ := AccessProfile.cut key slots all w long
    have lt : (u ++ t).length < n := by
      simp only [List.length_append] at h ⊢
      omega
    obtain ⟨r,b,a⟩ := ih _ lt _ rfl
    rw [← List.append_assoc]
    exact ⟨r,b,a.trans (suffix S s u (u ++ v) t (same _ _ e))⟩
end Bound

/-- Finite collection in Prop. An unused cell can be padded with the
empty history. This does not assert that all cells occur. -/
private theorem pack {K : Type} (key : List C → K) (cells : List K) (ps : List (List C))
    (all : ∀ p ∈ ps, key p ∈ cells) : ∃ qs : List (List C), qs.length = cells.length ∧
      ∀ p ∈ ps, ∃ q ∈ qs, key q = key p := by
  induction cells generalizing ps with
  | nil => exact ⟨[],rfl,fun p m => False.elim (List.not_mem_nil (all p m))⟩
  | cons k cells ih =>
    have split : ∃ q, ∃ ts : List (List C), (∀ t ∈ ts, key t ∈ cells) ∧
        ∀ p ∈ ps, (key p = k ∧ key q = k) ∨ p ∈ ts := by
      induction ps with
      | nil => exact ⟨[],[],by simp⟩
      | cons p ps step =>
        obtain ⟨q,ts,inside,rest⟩ := step (fun u m => all _ (List.mem_cons_of_mem _ m))
        rcases List.mem_cons.mp (all p List.mem_cons_self) with e|m
        · refine ⟨p,ts,inside,fun u hu => ?_⟩
          rcases List.mem_cons.mp hu with rfl|a
          · exact .inl ⟨e,e⟩
          exact (rest _ a).imp_left fun b => ⟨b.1,e⟩
        refine ⟨q,p::ts,?_,?_⟩
        · intro u hu
          rcases List.mem_cons.mp hu with rfl|a
          · exact m
          exact inside _ a
        intro u hu
        rcases List.mem_cons.mp hu with rfl|a
        · exact .inr List.mem_cons_self
        exact (rest _ a).imp_right (List.mem_cons_of_mem _)
    obtain ⟨q,ts,inside,partition⟩ := split
    obtain ⟨qs,size,rep⟩ := ih ts inside
    refine ⟨q::qs,congrArg Nat.succ size,fun p hp => ?_⟩
    rcases partition p hp with ⟨a,b⟩|m
    · exact ⟨q,List.mem_cons_self,b.trans a.symm⟩
    obtain ⟨t,ht,eq⟩ := rep p m
    exact ⟨t,List.mem_cons_of_mem _ ht,eq⟩

variable {K : Type} (S : System X C I V) (s : X) (key : List C → K)
  (same : ∀ p q, key p = key q → atWord S s p = atWord S s q)
  (cells : List K) (all : ∀ p, key p ∈ cells)
include same all

theorem width (ps : List (List C)) (apart : (ps.map (atWord S s)).Nodup) :
    ps.length ≤ cells.length := by
  have unique : (ps.map key).Nodup := by
    simp only [List.Nodup,List.pairwise_map] at apart ⊢
    exact apart.imp fun n e => n (same _ _ e)
  have sub : ps.map key ⊆ cells := by
    intro y m
    obtain ⟨p,_,rfl⟩ := List.mem_map.mp m
    exact all p
  simpa only [List.length_map] using ObservationDepth.lengthBound unique sub

theorem list (cs : List C) (menu : ∀ c, c ∈ cs) :
    ∃ slots : List (Reach S s), slots.length = cells.length ∧ AccessProfile.Covers S s slots := by
  obtain ⟨qs,size,rep⟩ := pack key cells (AccessDecision.words cs cells.length) (fun p _ => all p)
  refine ⟨qs.map (atWord S s),by rw [List.length_map,size],fun w => ?_⟩
  obtain ⟨v,lt,e⟩ := bound S s key same cells all w
  obtain ⟨q,m,eq⟩ := rep v ((AccessDecision.listed cs menu _ v).mpr lt)
  exact List.mem_map.mpr ⟨q,m,(same q v eq).trans e⟩

end UHM.PredictCover

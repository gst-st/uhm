import SparseComparison
set_option autoImplicit false

/-! Exact query cost for one order reading. The source is fixed. The
decoder may pick any comparison and any Boolean postprocessing using
the command and its own current bit. No history or other measurements. -/
namespace UHM.ComparisonCost
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer
open UHM.OrderOrganization UHM.SparseComparison UHM.SuccessfulMemory
open OperationalNetwork.ChangeSpectrum OperationalNetwork.Refusal

variable {X : Type} [DecidableEq X] {m : X → X → X} {p q u : X}
    (c : Census X) (law : Laws m) (diff : p ≠ q) (out : agree m p q u = true)
include c law diff out

theorem gap (wide : ¬ Count X 7) : 10 < c.states.length := by
  obtain ⟨d,h,live⟩ := derive c law
  have st := (generated c d h live [p,q]).1
  have four := List.nodup_cons.mpr ⟨(outsideIff c law diff u).mp out,st.once⟩
  have lb := Gap.subsetLength four (show _ ⊆ c.states from fun {_} _ => c.all _)
  rw [line c law diff] at lb
  change 4 ≤ c.states.length at lb
  obtain ⟨w,nd,len,full⟩ := GeneratedClosure.all c d h live
  have left := Gap.subsetLength nd (show w ⊆ c.states from fun {_} _ => c.all _)
  have right := Gap.subsetLength c.once (show c.states ⊆ w from fun {_} _ => full _)
  by_cases small : rank c m c.states ≤ 3
  · have ub := Nat.pow_le_pow_right (by decide : 0 < 2) small
    have lo : 3 ≤ rank c m c.states := by
      apply Decidable.byContradiction
      intro no
      have := Nat.pow_le_pow_right (by decide : 0 < 2)
        (show rank c m c.states ≤ 2 by omega)
      omega
    have := Nat.pow_le_pow_right (by decide : 0 < 2) lo
    exact False.elim (wide ⟨w,nd,by omega,full⟩)
  have := Nat.pow_le_pow_right (by decide : 0 < 2)
    (show 4 ≤ rank c m c.states by omega)
  omega

/-- Even restricted to the branch where the local answer is true,
one additional comparison cannot implement the requested output. -/
theorem oneHelper (wide : ¬ Count X 7) (a b : X) (g : Bool → Bool) :
    ¬ ∀ x, u ≠ x → agree m p q x = true → g (agree m a b x) = agree m p q (m u x) := by
  intro works
  obtain ⟨d,h,live⟩ := derive c law
  let L := history c m [p,q]
  let T := L.map (m u)
  let H := history c m [a,b]
  have st : Stage m L := (generated c d h live [p,q]).1
  have len : L.length = 3 := by rw [show L = _ from line c law diff]; rfl
  have fresh : u ∉ L := (outsideIff c law diff u).mp out
  have shift (x : X) (hx : x ∈ L) := outsideProduct c law st fresh hx
  have large := gap c law diff out wide
  have hl : H.length ≤ 3 := by
    by_cases ne : a = b
    · subst b
      simp [H,history,advance]
    rw [show H = _ from line c law ne]
    exact Nat.le_refl _
  let bad := u :: (L ++ T ++ H)
  have hit : c.states.any (fun x => decide (x ∉ bad)) = true := by
    apply Decidable.byContradiction
    intro no
    have sub : c.states ⊆ bad := by
      intro x hx
      by_cases e : x ∈ bad
      · exact e
      exact False.elim (no (List.any_eq_true.mpr ⟨x,hx,decide_eq_true e⟩))
    have small := Gap.subsetLength c.once sub
    simp only [bad,List.length_cons,List.length_append,T,List.length_map,len] at small
    omega
  obtain ⟨z,_,outsideAll⟩ := List.any_eq_true.mp hit
  have miss : z ∉ bad := of_decide_eq_true outsideAll
  simp only [bad,List.mem_cons,List.mem_append,not_or] at miss
  have helper (x : X) (no : x ∉ H) : agree m a b x = true := by
    by_cases eq : a = b
    · simp [agree,eq]
    exact (outsideIff c law eq x).mpr no
  have good : g true = true := by
    have far : m u z ∉ L := by
      intro hz
      exact miss.2.1.2 (List.mem_map.mpr ⟨_,hz,reflect c law _ _⟩)
    have ok := works z (Ne.symm miss.1) ((outsideIff c law diff z).mpr miss.2.1.1)
    rw [helper z miss.2.2,(outsideIff c law diff _).mpr far] at ok
    exact ok
  have sub : T ⊆ H := by
    intro y hy
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hy
    have moved := shift x hx
    apply Decidable.byContradiction
    intro no
    have eq := works _ (Ne.symm moved.2) ((outsideIff c law diff _).mpr moved.1)
    rw [helper _ no,good,reflect c law] at eq
    exact ((outsideIff c law diff _).mp eq.symm) hx
  have hp : p ∈ L := (generated c d h live [p,q]).2.1 (by simp)
  have hq : q ∈ L := (generated c d h live [p,q]).2.1 (by simp)
  have cl := (closedIff c d h).mp (generated c d h live [a,b]).1.closed
  have par := parallel c d h live (show u ≠ p from fun e => fresh (e ▸ hp))
    (show u ≠ q from fun e => fresh (e ▸ hq)) diff
  rw [raw c d h law.self] at cl par
  have extra : m p q ∈ H := par ▸
    cl _ _ (sub (List.mem_map.mpr ⟨p,hp,rfl⟩)) (sub (List.mem_map.mpr ⟨q,hq,rfl⟩))
  have apart : m p q ∉ T := by
    intro e
    obtain ⟨x,hx,eq⟩ := List.mem_map.mp e
    exact (shift x hx).1 (by rw [eq,show L = _ from line c law diff]; simp)
  have once : T.Nodup := List.pairwise_map.mpr (st.once.imp (by
    intro x y ne eq
    have same := congrArg (m u) (show m u x = m u y from eq)
    rw [reflect c law,reflect c law] at same
    exact ne same))
  have impossible := Gap.subsetLength (List.nodup_cons.mpr ⟨apart,once⟩)
    (show m p q :: T ⊆ H from List.cons_subset.mpr ⟨extra,sub⟩)
  rw [List.length_cons,show T = L.map (m u) from rfl,List.length_map,len] at impossible
  omega

open Lean Elab Command in
run_cmd
  for decl in [``gap, ``oneHelper] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms gap
#print axioms oneHelper
end UHM.ComparisonCost

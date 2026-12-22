import OrbitImage
set_option autoImplicit false

/-! A single-step symmetry and the obstruction from commuting rows.
For an active source the only false positives commute everywhere. -/
namespace UHM.OrbitImage
open ContactTransport OpenContact EncounterRecurrence

variable {X : Type} [DecidableEq X] {L : X → X → X}
variable (xs : List X) (full : ∀ x, x ∈ xs)

theorem marker {z s : X} (onto : Function.Surjective (joint L z s)) :
    Function.Surjective (L s) := by
  intro x
  obtain ⟨w,e⟩ := onto (x,x)
  exact ⟨w.1,congrArg Prod.fst e⟩

/- This direction needs neither a spanning action nor a clock. -/
include xs full in
theorem lawOfReturn (ret : Repeats L) : Law L := by
  have rev : Rows L := fun s => invertible (cyclicOfOnto xs full
    (marker (invertible (ret s s)).2))
  refine ⟨fun s => (rev s).2,fun s => (rev s).1,(overlap L).mpr ?_⟩
  intro s z d
  exact (missing rev _ _ _).mp ((invertible (ret z s)).2 _)

theorem commonStep (law : Law L) (z s d x : X) :
    joint L z s (d,x) = (L s d,L s (L z x)) :=
  EncounterScan.free (S := L s) (site := id) (d := d)
    (G := effect L (z,s)) (H := effect L (renew L (z,s))) (law.moves s z d) x

def pairs (xs : List X) := xs.flatMap fun d => xs.map (Prod.mk d)
omit [DecidableEq X] in
include full in
theorem pairsFull (w : X × X) : w ∈ pairs xs := by
  obtain ⟨d,x⟩ := w
  exact List.mem_flatMap.mpr ⟨d,full d,List.mem_map.mpr ⟨x,full x,rfl⟩⟩

include xs full in
theorem returns (law : Law L) : Repeats L := by
  intro z s
  apply periodic (pairs xs) (pairsFull xs full)
  rintro ⟨d,x⟩ ⟨e,y⟩ h
  rw [commonStep law,commonStep law] at h
  exact Prod.ext (law.cancel s (congrArg Prod.fst h))
    (law.cancel z (law.cancel s (congrArg Prod.snd h)))

theorem output (ret : Repeats L) : Closed L := by
  intro z s d x _ t
  exact (invertible (ret z s)).2 _

theorem quietClosed (rev : Rows L) (quiet : Quiet L) : Closed L := by
  intro z s d x h t
  obtain ⟨⟨w,u⟩,e⟩ := h
  refine ⟨(L t w,L t u),?_⟩
  have eq (r v : X) : L r (L t v) = L t (L r v) := congrFun (quiet r t).symm v
  have swap : joint L z s (L t w,L t u) =
      Prod.map (L t) (L t) (joint L z s (w,u)) := by
    by_cases same : u = w
    · subst u
      simp only [joint,EncounterScan.step,effect,renew,id_eq,Function.comp_apply,ite_true,
        Prod.map,eq s w,eq (L s z) (L s w)]
    · have ne : L t u ≠ L t w := fun a => same ((rev t).1 a)
      simp only [joint,EncounterScan.step,effect,renew,id_eq,Function.comp_apply,ite_eq_right ne,
        ite_eq_right same,Prod.map,eq s w,eq z u,eq s (L z u)]
  rw [swap,e]
  rfl

omit [DecidableEq X] in
private theorem casesAll (xs : List X) (P : X → Prop) [DecidablePred P] :
    (∀ x ∈ xs, P x) ∨ ∃ x ∈ xs, ¬ P x := by
  induction xs with
  | nil => exact .inl (by simp)
  | cons x xs ih =>
    by_cases e : P x
    · rcases ih with h|⟨y,u,v⟩
      · exact .inl (fun y m => (List.mem_cons.mp m).elim (fun a => a.symm ▸ e) (h y))
      · exact .inr ⟨y,.tail _ u,v⟩
    · exact .inr ⟨x,.head _,e⟩

include xs full in
theorem alternatives : Quiet L ∨ OrderEffect L := by
  let agrees (a b : X) := xs.all (fun x => L a (L b x) == L b (L a x))
  have iffEq (a b : X) : agrees a b = true ↔ L a ∘ L b = L b ∘ L a := by
    simp only [agrees,List.all_eq_true,beq_iff_eq]
    exact ⟨fun h => funext (fun x => h x (full x)),fun e x _ => congrFun e x⟩
  rcases casesAll (pairs xs) (fun w => agrees w.1 w.2 = true) with h|⟨⟨t,z⟩,_,e⟩
  · exact .inl (fun z t => (iffEq t z).mp (h (t,z) (pairsFull xs full _)))
  · exact .inr ⟨z,t,fun q => e ((iffEq t z).mpr q)⟩

include xs full in
theorem classification (mov : Active L) :
    Closed L ↔ Repeats L ∨ (Rows L ∧ Quiet L) := by
  constructor
  · intro ok
    have rev := rows ok xs full mov
    rcases alternatives (L := L) xs full with q|clash
    · exact .inr ⟨rev,q⟩
    · exact .inl (returns xs full (transport ok rev mov clash))
  · exact fun q => q.elim output (fun h => quietClosed h.1 h.2)

include xs full in
theorem sourceTest (mov : Active L) (effect : OrderEffect L) :
    Closed L ↔ Repeats L :=
  ⟨fun ok => returns xs full (transport ok (rows ok xs full mov) mov effect),output⟩

/- In the commuting branch every row image is already closed under
every actor. A law of transport can then only have one response. -/
omit [DecidableEq X] in
include xs full in
theorem quietRows (mov : Active L) (q : Quiet L) : Rows L := by
  intro s
  apply invertible
  apply cyclicOfOnto xs full
  intro d
  induction mov (L s s) d with
  | start => exact ⟨s,rfl⟩
  | @act t y _ ih =>
    obtain ⟨x,rfl⟩ := ih
    exact ⟨L t x,(congrFun (q s t) x).symm⟩

omit [DecidableEq X] in
theorem uniform (mov : Active L) (law : Law L) (q : Quiet L) (x y : X) : L x = L y := by
  induction mov x y with
  | start => rfl
  | @act t v _ ih => exact ih.trans ((law.same t v).mpr (q v t)).symm

include xs full in
theorem sharp (mov : Active L) :
    Closed L ↔ Repeats L ∨ Quiet L := by
  rw [classification xs full mov]
  exact or_congr Iff.rfl ⟨And.right,fun q => ⟨quietRows xs full mov q,q⟩⟩

include xs full in
theorem necessity (mov : Active L) (h : Closed L) :
    Repeats L ↔ OrderEffect L ∨ ∀ x y, L x = L y := by
  constructor
  · intro ok
    exact (alternatives (L := L) xs full).symm.imp_right (uniform mov (lawOfReturn xs full ok))
  · rintro (clash|same)
    · exact (sourceTest xs full mov clash).mp h
    have rev := rows h xs full mov
    apply returns xs full
    refine ⟨fun s => (rev s).2,fun s => (rev s).1,(overlap L).mpr ?_⟩
    intro s z x
    rw [same (L s z) s,same z s]

end UHM.OrbitImage

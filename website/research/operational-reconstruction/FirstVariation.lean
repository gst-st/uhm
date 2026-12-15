import GeneratedClosure

/-! The first appearance theorem has no minimality, dimension,
independence, or stopping-time assumption. A history may repeat a
class or supply a class already inferred from earlier observations. -/
set_option autoImplicit false
namespace UHM.FirstVariation
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure
open UHM.DefectSelection UHM.ActicaSelection UHM.ContrastSelection
open OperationalNetwork.Refusal
open OperationalNetwork.ChangeSpectrum
open MathFoundations.Metatheory.DualActica13

variable {X : Type} [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {l : List X}

include c d h live
theorem varied (stage : Stage m l) :
    Varies m (· ∈ l) ↔ 3 < l.length := by
  constructor
  · intro signal
    obtain ⟨t,nd,len,sub,_⟩ := extract c d h stage.closed signal
    have large := Gap.subsetLength nd (show t ⊆ l from fun {_} => sub _)
    omega
  intro more
  have two : ∃ x y, x ∈ l ∧ y ∈ l ∧ x ≠ y := by
    have nd := stage.once
    cases l with
    | nil => simp at more
    | cons x xs =>
      cases xs with
      | nil => simp at more
      | cons y ys =>
        exact ⟨x,y,by simp,by simp,fun eq => (List.nodup_cons.mp nd).1 (by simp [eq])⟩
  obtain ⟨x,y,hx,hy,ne⟩ := two
  let p := idle c m x
  let q := idle c m y
  let C := exchange c d h live
  have px : m p x = x := rests c d h x
  have qy : m q y = y := rests c d h y
  have diff : p ≠ q := fun e => ne (uniqueStop c d h live (e ▸ px : m q x = x) qy)
  have pair : Pair (C p) (C q) := pairs c d h live p q diff
  have bad := (defect pair _).mpr Risk.left
  rw [← ((C p).fixed x).mp px] at bad
  refine ⟨p,q,diff,⟨x,hx,px⟩,⟨y,hy,qy⟩,⟨x,hx,bad⟩,?_⟩
  let D := broken (C p) (C q)
  have existsGood : l.any (fun z => !D.contains z) = true := by
    apply Decidable.byContradiction
    intro no
    have sub : l ⊆ D := by
      intro z hz
      by_cases e : z ∈ D
      · exact e
      exact False.elim (no (List.any_eq_true.mpr ⟨z,hz,by simp [e]⟩))
    have low := Gap.subsetLength stage.once sub
    exact Nat.not_le_of_gt more low
  obtain ⟨z,hz,ok⟩ := List.any_eq_true.mp existsGood
  refine ⟨z,hz,fun disagree => ?_⟩
  have inside : z ∈ D := pair.risk.mp ((defect pair z).mp disagree)
  simp [inside] at ok

/-- A stage can acquire sensitivity to order without any test
of the cardinality or any search for a minimal subsystem. -/
theorem onset (stage : Stage m l) (u : X)
    (before : ¬ Varies m (· ∈ l)) (after : Varies m (· ∈ advance c m l u)) :
    u ∉ l ∧ l.length = 3 ∧ (advance c m l u).length = 7 := by
  have small := mt (varied c d h live stage).mpr before
  have ext := next c d h live stage u
  obtain ⟨t,nd,len,sub,_⟩ := extract c d h ext.closed after
  have large := Gap.subsetLength nd (show t ⊆ advance c m l u from fun {_} => sub _)
  have fresh : u ∉ l := fun old => before (by simpa [advance,old] using after)
  have size := GeneratedClosure.length c (m := m) l u
  rw [ite_eq_right fresh] at size
  exact ⟨fresh,by omega,by omega⟩

theorem find {w : List X} (finish : Varies m (· ∈ history c m w)) :
    ∃ (w₀ : List X) (u : X) (rest : List X), w = w₀ ++ u :: rest ∧
      ¬ Varies m (· ∈ history c m w₀) ∧ Varies m (· ∈ history c m (w₀ ++ [u])) := by
  induction w using fromEnd with
  | nil => exact False.elim (Nat.not_lt_zero _ ((varied c d h live (generated c d h live []).1).mp finish))
  | append_singleton w x ih =>
    have g := (generated c d h live w).1
    by_cases more : 3 < (history c m w).length
    · obtain ⟨b,u,r,e,no,yes⟩ := ih ((varied c d h live g).mpr more)
      exact ⟨b,u,r ++ [x],by rw [e,List.append_assoc]; rfl,no,yes⟩
    exact ⟨w,x,[],rfl,mt (varied c d h live g).mp more,finish⟩

/-- For a history that exhausts a varying sector the threshold must be
crossed. The observed change in behaviour determines the local repertoire. -/
theorem first {w : List X} (finish : Varies m (· ∈ history c m w)) :
    ∃ (w₀ : List X) (u : X) (rest : List X), w = w₀ ++ u :: rest ∧
      ¬ Varies m (· ∈ history c m w₀) ∧ Varies m (· ∈ history c m (w₀ ++ [u])) ∧
      (history c m w₀).length = 3 ∧
      let W := history c m (w₀ ++ [u])
      ∃ cl : Closed m (· ∈ W), Count {x // x ∈ W} 7 ∧
        let sub := LocalChanges.restrict c d h cl
        Atom sub ∧ LocalChanges.Eight sub := by
  obtain ⟨b,u,r,e,no,yes⟩ := find c d h live finish
  have g := (generated c d h live b).1
  have t := (generated c d h live (b ++ [u])).1
  have size := onset c d h live g u no (by rwa [← append])
  have count := LocalChanges.attachedCount t.once (show (history c m (b ++ [u])).length = 7 by
    rw [append]; exact size.2.2)
  exact ⟨b,u,r,e,no,yes,size.2.1,t.closed,count,LocalChanges.eight c d h t.closed live count⟩

/-- Having exhausted the sector, the observation of variation
forces some onset along *any* order of presentation, with repeats. -/
theorem censusCrossing {w : List X} (full : ∀ x, x ∈ history c m w)
    (signal : Varies m (fun _ => True)) :
    ∃ b u r, w = b ++ u :: r ∧ (history c m b).length = 3 ∧
      (history c m (b ++ [u])).length = 7 ∧
      (Atom m ↔ ∀ z ∈ r, z ∈ history c m (b ++ [u])) := by
  have whole : (· ∈ history c m w) = (fun _ => True) := by
    funext x
    exact propext ⟨fun _ => trivial,fun _ => full x⟩
  obtain ⟨b,u,r,eq,no,yes,before,cl,count,_⟩ := first c d h live (w := w) (by rwa [whole])
  have g := generated c d h live (b ++ [u])
  have len : (history c m (b ++ [u])).length = 7 := by
    rw [append]
    exact (onset c d h live (generated c d h live b).1 u no (by rwa [← append])).2.2
  refine ⟨b,u,r,eq,before,len,?_,?_⟩
  · exact fun atom z _ => atom.2 _ cl yes z
  intro contained
  have kept : ∀ x ∈ w, x ∈ history c m (b ++ [u]) := by
    rw [eq,← List.singleton_append,← List.append_assoc]
    intro x hx
    exact (List.mem_append.mp hx).elim (fun e => g.2.1 e) (contained x)
  exact (minimal c d h).mpr ⟨_,g.1.once,len,
    fun x => (generated c d h live w).2.2 _ cl kept x (full x)⟩

omit live in
/-- No externally supplied new input is needed to keep the block
closed. Conversely the original names must be calibrated if raw
self-application is to be an internal operation. -/
theorem stable (cl : Closed m (· ∈ l)) (x y : X) (hx : x ∈ l) (hy : y ∈ l) :
    advance c m l (act c m x y) = l := by
  rw [advance,ite_eq_left ((closedIff c d h).mp cl _ _ hx hy)]

omit live in
theorem sameNames :
    (∀ p, m p p = p) ↔ ∀ W : X → Prop, Closed m W →
      ∀ x y, W x → W y → W (m x y) := by
  constructor
  · intro self W cl
    have close := (closedIff c d h).mp cl
    rwa [raw c d h self] at close
  intro every p
  have cl : Closed m (· = p) := by
    rintro q ⟨x,rfl,eq⟩ y rfl
    exact eq
  exact every _ cl p p rfl rfl

open Lean Elab Command in
run_cmd
  for decl in [``varied, ``onset, ``find, ``first, ``censusCrossing, ``stable, ``sameNames] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms first
#print axioms censusCrossing
end UHM.FirstVariation

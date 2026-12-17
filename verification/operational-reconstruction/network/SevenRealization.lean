import SevenAtlas

/-!
Realize an admissible list of relations by a genuine binary linear map.
Eliminate the *residual* of each generator, preserving all previous zeros.
No table of attainable kernels and no choice of coset representatives is input.
-/
set_option autoImplicit false
namespace OperationalNetwork.ChangeSpectrum.Seven

private def pivot {n : Nat} (v : BitVec n) : Nat :=
  ((List.range n).find? v.getLsbD).getD 0

private def eliminate {n : Nat} (v x : BitVec n) :=
  if x.getLsbD (pivot v) then x ^^^ v else x

private theorem eliminateSelf {n : Nat} (v : BitVec n) : eliminate v v = 0 := by
  unfold eliminate pivot
  cases h : (List.range n).find? v.getLsbD with
  | some i =>
    have hi : v.getLsbD i = true := List.find?_some h
    simp [hi]
  | none =>
    have zero : v = 0#n := by
      apply BitVec.eq_of_getLsbD_eq
      intro i hi
      rw [BitVec.getLsbD_zero]
      exact Bool.eq_false_iff.mpr (List.find?_eq_none.mp h i (List.mem_range.mpr hi))
    simp [zero]

private theorem eliminateAdd {n : Nat} (v x y : BitVec n) :
    eliminate v (x ^^^ y) = eliminate v x ^^^ eliminate v y := by
  simp only [eliminate, BitVec.getLsbD_xor]
  cases x.getLsbD (pivot v) <;> cases y.getLsbD (pivot v) <;> simp only [Bool.false_eq_true,
    ite_false, ite_true, Bool.false_xor, Bool.true_xor, Bool.not_false, Bool.not_true]
  · rw [BitVec.xor_assoc]
  · rw [BitVec.xor_assoc,BitVec.xor_comm y,← BitVec.xor_assoc]
  · rw [← BitVec.xor_assoc,BitVec.xor_assoc x v y,BitVec.xor_comm v y,
      ← BitVec.xor_assoc,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]

/-- A constructive binary quotient. Redundant and repeated generators
are harmless because elimination of zero is the identity. -/
def project : List Tag → Linear 6
  | [] => ⟨id,fun _ _ => rfl⟩
  | g :: rows =>
    let L := project rows
    ⟨fun x => eliminate (L.f g) (L.f x), fun x y => by rw [L.add,eliminateAdd]⟩

theorem killsGenerator (rows : List Tag) (x : Tag) (hx : x ∈ rows) :
    (project rows).f x = 0 := by
  induction rows with
  | nil => contradiction
  | cons a t ih =>
    change eliminate ((project t).f a) ((project t).f x) = 0
    rcases List.mem_cons.mp hx with rfl|h
    · exact eliminateSelf _
    · rw [ih h]
      simp [eliminate]

variable {k : List Tag}

/-- Every displacement lies in every additive subgroup containing the
generators. Thus no extra relation is introduced, even with dependent rows. -/
theorem displacement (z : (0 : Tag) ∈ k)
    (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k)
    (rows : List Tag) (sub : rows ⊆ k) (x : Tag) :
    x ^^^ (project rows).f x ∈ k := by
  induction rows generalizing x with
  | nil =>
    change x ^^^ x ∈ k
    rw [BitVec.xor_self]
    exact z
  | cons a t ih =>
    have old : t ⊆ k := fun _ h => sub (List.mem_cons_of_mem _ h)
    have ha := sum a (sub List.mem_cons_self) _ (ih old a)
    rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor] at ha
    change x ^^^ eliminate ((project t).f a) ((project t).f x) ∈ k
    unfold eliminate
    split
    · rw [← BitVec.xor_assoc]
      exact sum _ (ih old x) _ ha
    · exact ih old x

theorem projectExact (z : (0 : Tag) ∈ k) (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k) :
    (project k).Represents k := by
  intro x
  refine ⟨killsGenerator k x, ?_⟩
  intro h
  have e := displacement z sum k (fun _ hx => hx) x
  rw [h] at e
  simpa using e

theorem projectTwice (z : (0 : Tag) ∈ k) (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k)
    (x : Tag) : (project k).f ((project k).f x) = (project k).f x := by
  symm
  exact ((project k).same_iff _ _).mpr ((projectExact z sum _).mp
    (displacement z sum k (fun _ hx => hx) x))

private theorem edgeOfLt {a b : Tag} (ha : a ∈ sites) (hb : b ∈ sites)
    (lt : a.toNat < b.toNat) : a ^^^ b ∈ edges := by
  apply List.mem_flatMap.mpr
  exact ⟨a,ha,List.mem_map.mpr ⟨b,List.mem_filter.mpr ⟨hb,decide_eq_true
    (show a < b from lt)⟩,rfl⟩⟩

theorem projectSeparates (z : (0 : Tag) ∈ k) (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k)
    (safe : ∀ x ∈ k, x ∉ edges) : (project k).Separates := by
  intro x hx y hy eq
  have no := safe _ ((projectExact z sum _).mpr (((project k).same_iff _ _).mp eq))
  apply BitVec.toNat_inj.mp
  rcases Nat.lt_trichotomy x.toNat y.toNat with lt|same|gt
  · exact False.elim (no (edgeOfLt hx hy lt))
  · exact same
  · rw [BitVec.xor_comm] at no
    exact False.elim (no (edgeOfLt hy hx gt))

/-- Coordinates of the actual seven reports. -/
def realized (k : List Tag) : Support 6 :=
  fun x => sites.any (fun a => x.toNat == ((project k).f a).toNat)

def realizedPanel (z : (0 : Tag) ∈ k) (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k)
    (safe : ∀ x ∈ k, x ∉ edges) : Panel (realized k) where
  origin := 0
  L := project k
  sep := projectSeparates z sum safe
  image x := by
    simp [realized, List.any_eq_true, BitVec.toNat_inj]

/-- Constructively remove the same element from both duplicate-free
lists. Their common length does not depend on an ambient choice principle. -/
private theorem equalLength {α : Type} {l r : List α} (hl : l.Nodup) (hr : r.Nodup)
    (eq : ∀ x, x ∈ l ↔ x ∈ r) : l.length = r.length := by
  induction l generalizing r with
  | nil =>
    cases r with
    | nil => rfl
    | cons a t => exact False.elim (List.not_mem_nil ((eq a).mpr List.mem_cons_self))
  | cons a l ih =>
    obtain ⟨p,q,rfl⟩ := List.mem_iff_append.mp ((eq a).mp List.mem_cons_self)
    have perm : (p ++ a :: q).Perm (a :: (p ++ q)) := List.perm_middle
    obtain ⟨ha,nd⟩ := List.nodup_cons.mp hl
    obtain ⟨hb,nr⟩ := List.nodup_cons.mp (perm.nodup_iff.mp hr)
    have rest := ih nd nr (by
      intro x
      have h := (eq x).trans perm.mem_iff
      constructor
      · intro hx
        exact (List.mem_cons.mp (h.mp (List.mem_cons_of_mem _ hx))).resolve_left
          (fun e => ha (e ▸ hx))
      · intro hx
        exact (List.mem_cons.mp (h.mpr (List.mem_cons_of_mem _ hx))).resolve_left
          (fun e => hb (e ▸ hx)))
    rw [perm.length_eq, List.length_cons,List.length_cons,rest]

/-- Separation and exact support suffice to certify the census for any
realization, independently of its width or origin. -/
theorem panelSize {n : Nat} {A : Support n} (P : Panel A) : size A = 7 := by
  let f := fun a => P.origin ^^^ P.L.f a
  have nd : (sites.map f).Nodup := by
    have clean : sites.Nodup := by decide
    apply List.pairwise_map.mpr
    apply clean.imp_of_mem
    intro a b ha hb ne eq
    have e : P.L.f a = P.L.f b := (BitVec.xor_right_inj _).mp eq
    exact ne (P.sep a ha b hb e)
  have eq (x : BitVec n) : x ∈ roster A ↔ x ∈ sites.map f := by
    rw [listed_iff,P.image,List.mem_map]
    exact ⟨fun ⟨a,ha,e⟩ => ⟨a,ha,e.symm⟩,fun ⟨a,ha,e⟩ => ⟨a,ha,e.symm⟩⟩
  rw [← census,equalLength (listedOnce A) nd eq,List.length_map]
  rfl

theorem realize (z : (0 : Tag) ∈ k) (sum : ∀ x ∈ k, ∀ y ∈ k, x ^^^ y ∈ k)
    (safe : ∀ x ∈ k, x ∉ edges) :
    ∃ A : Support 6, size A = 7 ∧ ∃ P : Panel A, P.L.Represents k :=
  ⟨realized k, panelSize (realizedPanel z sum safe),realizedPanel z sum safe,projectExact z sum⟩

#print axioms projectTwice
#print axioms panelSize
#print axioms realize

end OperationalNetwork.ChangeSpectrum.Seven

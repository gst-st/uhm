import SevenClassification
set_option autoImplicit false

/-! Which comparisons must survive a change of coordinates for it to
descend to the entire generated space of differences? -/
namespace OperationalNetwork.ChangeSpectrum.Seven

variable {n w : Nat} {L : Linear n} {M : Linear w}
variable {A : Support n} {B : Support w}

/-- Add all records except one. A zero is a coincidence of the sums
of two disjoint triples, independent of their grouping and of origin. -/
def six (a : Tag) := (lane a).foldl (· ^^^ ·) 0

def equalTriples (P : Panel A) (a : Tag) :=
  match lane a with
  | [i,j,k,r,s,t] =>
    P.record i ^^^ P.record j ^^^ P.record k = P.record r ^^^ P.record s ^^^ P.record t
  | _ => False

private theorem shift (x y z : BitVec n) : x ^^^ (y ^^^ z) = y ^^^ (x ^^^ z) := by ac_rfl
private theorem cancel (x y : BitVec n) : x ^^^ (x ^^^ y) = y := by
  rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]

theorem triples_iff (P : Panel A) {a : Tag} (ha : a ∈ sites) :
    equalTriples P a ↔ P.L.f (six a) = 0 := by
  have len : ∀ x ∈ sites, (lane x).length = 6 := by decide
  have shape (l : List Tag) (hl : l.length = 6) :
      ∃ i j k r s t, l = [i,j,k,r,s,t] := by
    match l with
    | [i,j,k,r,s,t] => exact ⟨_,_,_,_,_,_,rfl⟩
    | [] | [_] | [_,_] | [_,_,_] | [_,_,_,_] | [_,_,_,_,_] | _::_::_::_::_::_::_::_ =>
      simp only [List.length_cons,List.length_nil] at hl; exfalso; omega
  obtain ⟨i,j,k,r,s,t,h⟩ := shape _ (len _ ha)
  have iff (x y : BitVec n) : x = y ↔ x ^^^ y = 0 := by
    exact ⟨fun e => by rw [e,BitVec.xor_self]; rfl,
      fun e => (BitVec.xor_left_inj y).mp (e.trans BitVec.xor_self.symm)⟩
  simp only [equalTriples,six,h,List.foldl_cons,List.foldl_nil,Panel.record,P.L.add,P.L.zero]
  rw [iff]
  simp only [BitVec.xor_assoc, shift, cancel]
  rw [show (0 : BitVec n) = 0#n from rfl,BitVec.zero_xor]

theorem remaining : hidden = (sites.map six).reverse := by
  rw [shape.2.2.2.2.2.1]
  decide

/-- A map on the span of changes. No claim is made off that span. -/
def Descends (L : Linear n) (M : Linear w) :=
  ∃ F : BitVec n → BitVec w, (∀ t, F (L.f t) = M.f t) ∧
    ∀ s t, F (L.f s ^^^ L.f t) = F (L.f s) ^^^ F (L.f t)

theorem descent : Descends L M ↔ ∀ t, L.f t = 0 → M.f t = 0 := by
  constructor
  · rintro ⟨F,h,_⟩ t eq
    rw [← h,eq,← L.zero,h,M.zero]
  · intro h
    let rep (z) := (allTags.find? (fun t => L.f t == z)).getD 0
    have eq (x) : M.f (rep (L.f x)) = M.f x := by
      apply (M.same_iff _ _).mpr
      apply h
      apply (L.same_iff _ _).mp
      unfold rep
      cases e : allTags.find? (fun t => L.f t == L.f x) with
      | none =>
        exact False.elim ((List.find?_eq_none.mp e) x
          (List.mem_map.mpr ⟨x.toFin,List.mem_finRange _,rfl⟩) (beq_iff_eq.mpr rfl))
      | some t => have h := List.find?_some e; exact eq_of_beq (show (L.f t == L.f x) = true from h)
    refine ⟨fun x => M.f (rep x),eq,fun s t => ?_⟩
    dsimp only; rw [← L.add,eq,eq,eq,M.add]

/-- A reference-free experimental test on the seven matched labels. -/
theorem exactTransfer (P : Panel A) (Q : Panel B) :
    Descends P.L Q.L ↔ Preserved P.L Q.L ∧
      ∀ a ∈ sites, equalTriples P a → equalTriples Q a := by
  rw [descent]
  constructor
  · intro h
    refine ⟨fun x _ y _ e => (Q.L.same_iff _ _).mpr (h _ ((P.L.same_iff _ _).mp e)),?_⟩
    intro a ha e
    exact (triples_iff Q ha).mpr (h _ ((triples_iff P ha).mp e))
  · rintro ⟨pairs,triples⟩ z hz
    by_cases test : z ∈ pairTests
    · have f := (preserved_iff.mp pairs) (List.mem_filter.mpr
        ⟨test, beq_iff_eq.mpr hz⟩ : z ∈ signature P.L)
      exact eq_of_beq (List.mem_filter.mp f).2
    have h : z ∈ hidden := List.mem_filter.mpr
      ⟨List.mem_map.mpr ⟨z.toFin,List.mem_finRange _,rfl⟩,by simp [test]⟩
    rw [remaining,List.mem_reverse] at h
    obtain ⟨a,ha,rfl⟩ := List.mem_map.mp h
    exact (triples_iff Q ha).mp (triples a ha ((triples_iff P ha).mpr hz))

/-- A repeated nonzero change between different pairs gives a four-
site relation. Adding it reduces every six-site test to a pair test. -/
theorem collisionSuffices (sep : L.Separates) (p : Preserved L M) {r : Tag} (hr : r ∈ signature L)
    (nr : r ≠ 0) : Descends L M := by
  have visible {z} (hz : z ∈ signature L) : M.f z = 0 :=
    eq_of_beq (List.mem_filter.mp (preserved_iff.mp p hz)).2
  have reduce : ∀ t ∈ ([31,47,55,59,61,62,63] : List Tag), ∀ s ∈ pairTests,
      s ≠ 0 → s ∉ edges → t ^^^ s ∈ pairTests := by decide +kernel
  have safe : r ∉ edges := by
    obtain ⟨k,hk,reprK⟩ := L.enumerate sep
    have h := accepted hk
    simp only [admissible,Bool.and_eq_true,List.all_eq_true,Bool.not_eq_true',
      Bool.eq_false_iff,ne_eq,List.contains_iff_mem] at h
    exact (h.2 r ((reprK _).mpr (eq_of_beq (List.mem_filter.mp hr).2))).1
  rw [descent]
  intro t ht
  by_cases test : t ∈ pairTests
  · exact visible (List.mem_filter.mpr ⟨test,beq_iff_eq.mpr ht⟩)
  have h : t ∈ hidden := List.mem_filter.mpr
    ⟨List.mem_map.mpr ⟨t.toFin,List.mem_finRange _,rfl⟩,by simp [test]⟩
  rw [shape.2.2.2.2.2.1] at h
  have hit := reduce t h r (List.mem_filter.mp hr).1 nr safe
  have zero : L.f r = 0 := eq_of_beq (List.mem_filter.mp hr).2
  have he := (M.same_iff t r).mpr (visible (List.mem_filter.mpr
    ⟨hit,beq_iff_eq.mpr ((L.same_iff _ _).mp (ht.trans zero.symm))⟩))
  exact he.trans (visible hr)

/-- Identical pair tests can conceal different answers on two triples.
These are genuine realizations on seven distinct profiles. -/
theorem blind :
    ∃ U V : Support 6, ∃ P : Panel U, ∃ Q : Panel V,
      signature P.L = signature Q.L ∧ equalTriples P 0 ∧ ¬ equalTriples Q 0 ∧
      ¬ Descends P.L Q.L := by
  have build (k : List Tag) (ok : admissible k = true) :
      ∃ U : Support 6, size U = 7 ∧ ∃ P : Panel U, P.L.Represents k := by
    simp only [admissible,Bool.and_eq_true,List.contains_iff_mem,
      List.all_eq_true,Bool.not_eq_true', Bool.eq_false_iff,ne_eq] at ok
    exact realize ok.1 (fun x hx => (ok.2 x hx).2) (fun x hx => (ok.2 x hx).1)
  obtain ⟨U,_,P,h⟩ := build [0,63] (by decide)
  obtain ⟨V,_,Q,k⟩ := build [0] (by decide)
  have z : (0 : Tag) ∈ sites := by decide
  have yes := (triples_iff P z).mpr ((h _).mp (by decide))
  have no : ¬ equalTriples Q 0 :=
    fun e => absurd ((k _).mpr ((triples_iff Q z).mp e)) (by decide)
  refine ⟨U,V,P,Q,?_,yes,no,fun d => no (((exactTransfer P Q).mp d).2 _ z yes)⟩
  rw [signature_eq h,signature_eq k]
  decide +kernel

#print axioms blind
#print axioms exactTransfer
#print axioms collisionSuffices
end OperationalNetwork.ChangeSpectrum.Seven

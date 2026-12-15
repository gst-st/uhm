import SevenAtlas
set_option autoImplicit false

/-!
Meaning of a finite atlas entry in arbitrary observation width. Counting
representatives counts measured changes; a successful lane is exactly a
possible row with that excluded profile. No physical deployment is inferred.
-/
namespace OperationalNetwork.ChangeSpectrum.Seven

variable {n : Nat} {A D : Support n} {k : List Tag} {a x y : Tag}

theorem changes_iff (t : Tag) :
    t ∈ changes ↔ ∃ r ∈ sites, ∃ s ∈ sites, t = r ^^^ s := by
  constructor
  · intro h
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨0,by decide,0,by decide,rfl⟩
    obtain ⟨r,hr,h⟩ := List.mem_flatMap.mp h
    obtain ⟨s,hs,rfl⟩ := List.mem_map.mp h
    exact ⟨r,hr,s,(List.mem_filter.mp hs).1,rfl⟩
  · rintro ⟨r,hr,s,hs,rfl⟩
    exact (show ∀ i ∈ sites, ∀ j ∈ sites, i ^^^ j ∈ changes by decide) r hr s hs

namespace Linear

variable {L : Linear n}

/-- A representative is the least observed formal tag for its actual change. -/
theorem representative (reprK : L.Represents k) :
    x ∈ reps k ↔ x ∈ changes ∧
    ∀ y ∈ changes, L.f x = L.f y → x.toNat ≤ y.toNat := by
  simp only [reps,List.mem_filter,Bool.not_eq_true',Bool.eq_false_iff,ne_eq,
    List.any_eq_true,Bool.and_eq_true,decide_eq_true_eq,List.contains_iff_mem,BitVec.lt_def]
  constructor
  · rintro ⟨hx,ok⟩
    refine ⟨hx,fun y hy eq => Nat.le_of_not_gt (fun lt => ok ?_)⟩
    exact ⟨x ^^^ y,(reprK _).mpr ((L.same_iff _ _).mp eq),
      by rwa [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor],
      by rwa [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]⟩
  · rintro ⟨hx,lo⟩
    refine ⟨hx,?_⟩
    rintro ⟨t,ht,lt,hy⟩
    exact Nat.not_lt.mpr (lo _ hy (by rw [L.add,(reprK t).mp ht]; exact BitVec.xor_zero.symm)) lt

private theorem chooseLeast (reprK : L.Represents k) (hx : x ∈ changes) :
    ∃ y ∈ reps k, L.f y = L.f x := by
  generalize e : x.toNat = i
  induction i using Nat.strongRecOn generalizing x with
  | ind i ih =>
    by_cases hit : x ∈ reps k
    · exact ⟨_,hit,rfl⟩
    have smaller : ∃ y ∈ changes, L.f x = L.f y ∧ y.toNat < x.toNat := by
      by_cases pick : (changes.any fun y => decide (L.f x = L.f y ∧ y.toNat < x.toNat)) = true
      · simpa only [List.any_eq_true,decide_eq_true_eq] using pick
      exact False.elim (hit ((representative reprK).mpr ⟨hx,
        fun y hy eq => Nat.le_of_not_gt (fun lt =>
          pick (List.any_eq_true.mpr ⟨_,hy,decide_eq_true ⟨eq,lt⟩⟩))⟩))
    obtain ⟨y,hy,eq,lt⟩ := smaller
    obtain ⟨z,hz,h⟩ := ih _ (e ▸ lt) hy rfl
    exact ⟨_,hz,h.trans eq.symm⟩

theorem distinct (reprK : L.Represents k) : ((reps k).map L.f).Nodup := by
  have nd : (reps k).Nodup := (show changes.Nodup by decide).filter _
  apply List.pairwise_map.mpr
  refine List.Pairwise.imp_of_mem ?_ nd
  intro x y hx hy ne eq
  exact ne (BitVec.eq_of_toNat_eq (Nat.le_antisymm
    (((representative reprK).mp hx).2 _ ((representative reprK).mp hy).1 eq)
    (((representative reprK).mp hy).2 _ ((representative reprK).mp hx).1 eq.symm)))

end Linear

namespace Panel
variable (P : Panel A)

def record (a : Tag) := P.origin ^^^ P.L.f a

theorem pair (r s : Tag) : P.record r ^^^ P.record s = P.L.f (r ^^^ s) := by
  unfold record
  rw [P.L.add,BitVec.xor_assoc,BitVec.xor_comm (P.L.f r),← BitVec.xor_assoc,
    ← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor,BitVec.xor_comm]

theorem measuredChanges (law : Complete A D) (reprK : P.L.Represents k) (z : BitVec n) :
    z ∈ (reps k).map P.L.f ↔ z ∈ roster D := by
  rw [listed_iff,law]
  constructor
  · intro hz
    obtain ⟨t,ht,rfl⟩ := List.mem_map.mp hz
    obtain ⟨r,hr,s,hs,rfl⟩ := (changes_iff _).mp ((Linear.representative reprK).mp ht).1
    exact ⟨_,_,(P.image _).mpr ⟨_,hr,rfl⟩,(P.image _).mpr ⟨_,hs,rfl⟩,(P.pair r s).symm⟩
  · rintro ⟨x,y,hx,hy,rfl⟩
    obtain ⟨r,hr,rfl⟩ := (P.image _).mp hx
    obtain ⟨s,hs,rfl⟩ := (P.image _).mp hy
    obtain ⟨z,hz,eq⟩ := Linear.chooseLeast reprK ((changes_iff _).mpr ⟨_,hr,_,hs,rfl⟩)
    exact List.mem_map.mpr ⟨_,hz,eq.trans (P.pair r s).symm⟩

theorem sizeReps (law : Complete A D) (reprK : P.L.Represents k) : size D = (reps k).length := by
  have eq := P.measuredChanges law reprK
  rw [← census,← List.length_map (f := P.L.f)]
  exact Nat.le_antisymm (Gap.subsetLength (listedOnce D) (fun _ h => (eq _).mpr h))
    (Gap.subsetLength (Linear.distinct reprK) (fun _ h => (eq _).mp h))

private theorem separate (hx : x ∈ sites) (hy : y ∈ sites)
    (e : P.record x = P.record y) : x = y :=
  P.sep x hx y hy ((BitVec.xor_right_inj P.origin).mp e)

private theorem inLane : x ∈ lane a ↔ x ∈ sites ∧ x ≠ a := by
  simp only [lane,List.mem_filter,bne_iff_ne]

private theorem first (ha : a ∈ sites) : (lane a).headD 0 ∈ lane a :=
  (show ∀ i ∈ sites, (lane i).headD 0 ∈ lane i by decide) _ ha

private theorem endpoints (ha : a ∈ sites) (hx : x ∈ lane a) :
    A (P.record x) = true ∧ P.record x ≠ P.record a := by
  have t := inLane.mp hx
  exact ⟨(P.image _).mpr ⟨_,t.1,rfl⟩,fun e => t.2 (P.separate t.1 ha e)⟩

private theorem locate {u : BitVec n} (hu : A u) (ne : u ≠ P.record a) :
    ∃ x ∈ lane a, P.record x = u := by
  obtain ⟨x,hx,h⟩ := (P.image _).mp hu
  exact ⟨x,inLane.mpr ⟨hx,fun e => ne (h.trans (congrArg P.record e))⟩,h.symm⟩

private theorem enabled_iff (reprK : P.L.Represents k) :
    enabled k a = true ↔
      ∃ y ∈ lane a, y ≠ (lane a).headD 0 ∧ ∀ u ∈ lane a, ∃ v ∈ lane a,
        P.record ((lane a).headD 0) ^^^ P.record y = P.record u ^^^ P.record v := by
  have eq (r s t w) : same k (r ^^^ s) (t ^^^ w) = true ↔
      P.record r ^^^ P.record s = P.record t ^^^ P.record w := by
    rw [same,List.contains_iff_mem,reprK,← P.L.same_iff,P.pair,P.pair]
  simp only [enabled,List.any_eq_true,Bool.and_eq_true,bne_iff_ne,List.all_eq_true,eq]

private theorem toRow (ha : a ∈ sites) (reprK : P.L.Represents k)
    (h : enabled k a = true) : ∃ R, Row A (P.record a) R := by
  let x := (lane a).headD 0
  have hx : x ∈ lane a := first ha
  obtain ⟨y,hy,ne,all⟩ := (P.enabled_iff reprK).mp h
  let d := P.record x ^^^ P.record y
  let R : Experiment n := fun u v => A u = true ∧ u ≠ P.record a ∧ v = u ^^^ d
  have px := P.endpoints ha hx
  have unequal : P.record x ≠ P.record y :=
    fun e => ne (P.separate (inLane.mp hy).1 (inLane.mp hx).1 e.symm)
  have hit : R (P.record x) (P.record y) :=
    ⟨px.1,px.2,by rw [show d = P.record x ^^^ P.record y from rfl,
      ← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]⟩
  refine ⟨R,?_,fun u hu e => ⟨_,hu,e,rfl⟩,⟨_,_,hit,unequal⟩,?_⟩
  · rintro u _ ⟨hu,nu,rfl⟩
    refine ⟨hu,nu,?_⟩
    obtain ⟨i,hi,rfl⟩ := P.locate hu nu
    obtain ⟨j,hj,eq⟩ := all _ hi
    change d = _ at eq
    rw [eq,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
    exact P.endpoints ha hj
  · rintro u _ w _ ⟨_,_,rfl⟩ ⟨_,_,rfl⟩ i
    simp only [BitVec.getLsbD_xor]
    exact (show ∀ r s t : Bool, (r = s ↔ (r ^^ t) = (s ^^ t)) by decide) _ _ _

private theorem fromRow (ha : a ∈ sites) (reprK : P.L.Represents k)
    {R : Experiment n} (p : Row A (P.record a) R) : enabled k a = true := by
  obtain ⟨d,nd,predict⟩ := translation p
  have hit (i) (hi : i ∈ lane a) :
      ∃ j ∈ lane a, P.record i ^^^ P.record j = d := by
    have ends := P.endpoints ha hi
    obtain ⟨v,hv⟩ := p.total _ ends.1 ends.2
    obtain ⟨j,hj,e⟩ := P.locate (p.ends hv).2.2.1 (p.ends hv).2.2.2
    exact ⟨j,hj,by rw [e,predict hv,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]⟩
  obtain ⟨y,hy,eq⟩ := hit _ (first ha)
  apply (P.enabled_iff reprK).mpr
  refine ⟨y,hy,fun e => nd ?_,fun i hi => ?_⟩
  · rw [← eq,e,BitVec.xor_self]
  · obtain ⟨j,hj,s⟩ := hit i hi
    exact ⟨j,hj,eq.trans s.symm⟩

theorem setting_iff (reprK : P.L.Represents k) (ha : a ∈ sites) :
    a ∈ settings k ↔ ∃ R, Row A (P.origin ^^^ P.L.f a) R := by
  rw [settings,List.mem_filter]
  exact ⟨fun h => P.toRow ha reprK h.2,fun ⟨_,p⟩ => ⟨ha,P.fromRow ha reprK p⟩⟩

/-- Count distinct exclusions, not arbitrary choices of presentations for a relation. -/
theorem exclusions (reprK : P.L.Represents k) :
    ((settings k).map P.record).Nodup ∧
      ∀ z, z ∈ (settings k).map P.record ↔ A z = true ∧ ∃ R, Row A z R := by
  have sub : settings k ⊆ sites := fun _ h => (List.mem_filter.mp h).1
  constructor
  · have nd : (settings k).Nodup := (show sites.Nodup by decide).filter _
    apply List.pairwise_map.mpr
    exact nd.imp_of_mem (fun hx hy ne eq => ne (P.separate (sub hx) (sub hy) eq))
  · intro z
    constructor
    · intro hz
      obtain ⟨i,hi,rfl⟩ := List.mem_map.mp hz
      exact ⟨(P.image _).mpr ⟨_,sub hi,rfl⟩,(P.setting_iff reprK (sub hi)).mp hi⟩
    · rintro ⟨hz,h⟩
      obtain ⟨i,hi,rfl⟩ := (P.image _).mp hz
      exact List.mem_map.mpr ⟨_,(P.setting_iff reprK hi).mpr h,rfl⟩

end Panel
end OperationalNetwork.ChangeSpectrum.Seven

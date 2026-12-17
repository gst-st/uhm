import SevenCensus
import SevenReadings
import SevenRealization
set_option autoImplicit false

/-! Classification of actual records, in both directions. Distinct
settings are counted by their excluded input. In particular exclusions
cannot be supplied as independent labels detached from the transitions. -/
namespace OperationalNetwork.ChangeSpectrum.Seven

variable {n w : Nat} {A D : Support n} {B : Support w}
variable {k : List Tag} {L : Linear n} {M : Linear w}

/-- Equality classes of changes, encoded by exactly the zero sums tested
by comparisons between two differences. -/
def signature (L : Linear n) := pairTests.filter (fun x => L.f x == 0)

theorem signature_eq (e : L.Represents k) : signature L = pattern k := by
  apply List.filter_congr
  intro t _
  exact Bool.eq_iff_iff.mpr (by simp only [beq_iff_eq,List.contains_iff_mem,e t])

def Preserved (L : Linear n) (M : Linear w) :=
  ∀ x ∈ changes, ∀ y ∈ changes, L.f x = L.f y → M.f x = M.f y

theorem tests_iff (z : Tag) :
    z ∈ pairTests ↔ ∃ x ∈ changes, ∃ y ∈ changes, z = x ^^^ y := by
  have all : z ∈ allTags := List.mem_map.mpr ⟨z.toFin, List.mem_finRange _,rfl⟩
  simp only [pairTests,List.mem_filter,all,true_and,List.any_eq_true,List.contains_iff_mem]
  constructor
  · rintro ⟨x,hx,h⟩
    exact ⟨x,hx,_,h,by rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]⟩
  · rintro ⟨x,hx,y,hy,rfl⟩
    exact ⟨x,hx,by rwa [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]⟩

theorem preserved_iff : Preserved L M ↔ signature L ⊆ signature M := by
  simp only [signature,List.subset_def,List.mem_filter,beq_iff_eq]
  constructor
  · rintro p z ⟨hz,h⟩
    refine ⟨hz,?_⟩
    obtain ⟨x,hx,y,hy,rfl⟩ := (tests_iff z).mp hz
    exact (M.same_iff _ _).mp (p x hx y hy ((L.same_iff _ _).mpr h))
  · intro sub x hx y hy eq
    exact (M.same_iff _ _).mpr (sub ⟨(tests_iff _).mpr
      ⟨x,hx,y,hy,rfl⟩,(L.same_iff _ _).mp eq⟩).2

theorem fingerprint : signature L = signature M ↔ Preserved L M ∧ Preserved M L := by
  rw [preserved_iff,preserved_iff]
  refine ⟨fun h => ⟨h ▸ List.Subset.refl _,h ▸ List.Subset.refl _⟩,?_⟩
  rintro ⟨f,g⟩
  apply List.filter_congr
  intro z hz
  exact Bool.eq_iff_iff.mpr ⟨fun e => (List.mem_filter.mp (f (List.mem_filter.mpr ⟨hz,e⟩))).2,
    fun e => (List.mem_filter.mp (g (List.mem_filter.mpr ⟨hz,e⟩))).2⟩

def Exclusions (A : Support n) (xs : List (BitVec n)) :=
  xs.Nodup ∧ ∀ x, x ∈ xs ↔ A x = true ∧ ∃ R, Row A x R

theorem classify (P : Panel A) (law : Complete A D) {xs : List (BitVec n)}
    (ex : Exclusions A xs) : (signature P.L, size D, xs.length) ∈ atlas := by
  obtain ⟨h, mem, rep⟩ := P.L.enumerate P.sep
  have e := P.exclusions rep
  have eq (z) := (ex.2 z).trans (e.2 z).symm
  have len := Nat.le_antisymm (Gap.subsetLength ex.1 (fun {_} hz => (eq _).mp hz))
    (Gap.subsetLength e.1 (fun {_} hz => (eq _).mpr hz))
  rw [signature_eq rep, P.sizeReps law rep, len, List.length_map]
  exact List.mem_eraseDups.mpr (List.mem_map.mpr ⟨h,mem,rfl⟩)

/-- A real change census can be computed at any width. -/
def reports (A : Support n) : Support n :=
  fun z => (roster A).any fun x => A (z ^^^ x)

theorem complete (A : Support n) : Complete A (reports A) := by
  intro z
  simp only [reports,List.any_eq_true,listed_iff]
  exact ⟨fun ⟨x,hx,h⟩ => ⟨_,_,h,hx, by rw [BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]⟩,
    fun ⟨x,y,hx,hy,e⟩ => ⟨y,hy,by rw [e,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]; exact hx⟩⟩

theorem realizedKernel (e : k ∈ kernels) :
    ∃ U : Support 6, size U = 7 ∧ ∃ P : Panel U, P.L.Represents k := by
  have ok := accepted e
  simp only [admissible,Bool.and_eq_true,List.contains_iff_mem,
    List.all_eq_true,Bool.not_eq_true', Bool.eq_false_iff,ne_eq] at ok
  exact realize ok.1 (fun x hx => (ok.2 x hx).2) (fun x hx => (ok.2 x hx).1)

/-- Every row of the table is attained, with exactly its labelled pattern. -/
theorem attainable {s : List Tag} {d t : Nat} (e : (s,d,t) ∈ atlas) :
    ∃ U : Support 6, size U = 7 ∧ ∃ P : Panel U, signature P.L = s ∧
      size (reports U) = d ∧ ∃ xs, Exclusions U xs ∧ xs.length = t := by
  obtain ⟨h,mem,eq⟩ := List.mem_map.mp (List.mem_eraseDups.mp e)
  change (pattern h, (reps h).length, (settings h).length) = (s,d,t) at eq
  simp only [Prod.mk.injEq] at eq
  obtain ⟨U,sz,P,rep⟩ := realizedKernel mem
  exact ⟨U,sz,P,(signature_eq rep).trans eq.1,(P.sizeReps (complete _) rep).trans eq.2.1,
    _,P.exclusions rep, (List.length_map _).trans eq.2.2⟩

theorem classification {d t : Nat} :
    (d,t) ∈ spectrum ↔ ∃ n, ∃ A D : Support n, size A = 7 ∧ Complete A D ∧
      size D = d ∧ ∃ xs, Exclusions A xs ∧ xs.length = t := by
  constructor
  · intro e
    obtain ⟨⟨s,r⟩,mem,hit⟩ := List.any_eq_true.mp (List.all_eq_true.mp counts.2.2.2.2 _ e)
    have eq : r = (d,t) := eq_of_beq hit
    subst r
    rw [← tabulated] at mem
    obtain ⟨U,sz,_,_,card,rest⟩ := attainable mem
    exact ⟨_,U,_,sz,complete _,card,rest⟩
  · rintro ⟨m,U,V,sz,law,rfl,xs,ex,rfl⟩
    obtain ⟨P⟩ := panelExists sz
    have mem := classify P law ex
    rw [tabulated] at mem
    exact List.contains_iff_mem.mp (List.all_eq_true.mp counts.2.2.2.1 _ mem)

#print axioms classification
#print axioms attainable
#print axioms fingerprint

end OperationalNetwork.ChangeSpectrum.Seven

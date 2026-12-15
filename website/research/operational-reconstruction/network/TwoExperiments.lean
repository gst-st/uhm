import DynamicSpectrum
import SevenGap
set_option autoImplicit false

/-! Identification from two independent exclusions. All arguments concern
the recorded profiles. Missing hardware cannot be inferred from them. -/
namespace OperationalNetwork.ChangeSpectrum

variable {n : Nat} {A D : Support n} {a b m d e : BitVec n}

private def member (A : Support n) (m x : BitVec n) : Prop :=
  x = 0#n ∨ A (x ^^^ m) = true

private def Period (A : Support n) (m d : BitVec n) : Prop :=
  ∀ x, member A m x → member A m (x ^^^ d)

private theorem twice (x y : BitVec n) : x ^^^ y ^^^ y = x := by
  rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

private theorem periodOf {R : Experiment n} (ha : A a) (p : Row A a R)
    (h : Predicts R d) (eq : m = a ^^^ d) : Period A m d := by
  rintro x (rfl | hx)
  · right; rw [BitVec.zero_xor, eq, BitVec.xor_comm a, ← BitVec.xor_assoc,
      BitVec.xor_self, BitVec.zero_xor]; exact ha
  by_cases hit : x ^^^ m = a
  · left
    rw [show d = a ^^^ m by rw [eq, ← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor],
      ← hit, twice x m, BitVec.xor_self]
  obtain ⟨y, hy⟩ := p.total _ hx hit
  right
  rw [BitVec.xor_assoc, BitVec.xor_comm d, ← BitVec.xor_assoc, ← h hy]
  exact (p.ends hy).2.2.1

/-- Periods account for at least half the chart. If x+y is absent, the
orbit of x is disjoint from the periods and y is outside both lists. -/
private theorem enough {H : List (BitVec n)} (many : size A < 2 * H.length)
    (nd : H.Nodup) (per : ∀ h ∈ H, Period A m h)
    {x : BitVec n} (hx : member A m x) : Period A m x := by
  intro y hy
  have split : member A m (y ^^^ x) ∨ ¬ member A m (y ^^^ x) := by
    unfold member; exact Decidable.em _
  rcases split with ok | bad
  · exact ok
  exfalso
  have yn : y ∉ H := fun h => bad (by rw [BitVec.xor_comm]; exact per y h x hx)
  let K := H.map (fun h => x ^^^ h)
  have sep : ∀ u ∈ H, ∀ v ∈ K, u ≠ v := by
    intro u hu v hv eq
    obtain ⟨t, ht, vt⟩ := List.mem_map.mp hv
    have w := per t ht _ (per u hu y hy)
    rw [eq, ← vt, BitVec.xor_assoc, twice] at w
    exact bad w
  have ny : y ∉ K := by
    intro h
    obtain ⟨t, ht, eq⟩ := List.mem_map.mp h
    apply bad
    rw [BitVec.xor_comm, ← eq, ← BitVec.xor_assoc, BitVec.xor_self]
    exact per t ht _ (.inl rfl)
  have distinct : (y :: (H ++ K)).Nodup := by
    have k : K.Nodup := nd.map _ (fun _ _ ne eq => ne ((BitVec.xor_right_inj x).mp eq))
    exact List.nodup_cons.mpr ⟨by simp [yn,ny], List.nodup_append.mpr ⟨nd, k, sep⟩⟩
  have seen (u : BitVec n) (hu : member A m u) :
      u ∈ 0#n :: (roster A).map (· ^^^ m) := by
    rcases hu with z | hu
    · exact List.mem_cons.mpr (.inl z)
    exact List.mem_cons.mpr (.inr (List.mem_map.mpr
      ⟨_,(listed_iff _ _).mpr hu, twice u m⟩))
  have sub : y :: (H ++ K) ⊆ 0#n :: (roster A).map (· ^^^ m) := by
    intro u hu
    apply seen
    rcases List.mem_cons.mp hu with eq | e
    · exact eq.symm ▸ hy
    rcases List.mem_append.mp e with h | h
    · have hh := per _ h _ (.inl rfl)
      rwa [BitVec.zero_xor] at hh
    obtain ⟨t, ht, rfl⟩ := List.mem_map.mp h
    exact per t ht x hx
  have count := Gap.subsetLength distinct sub
  simp only [List.length_cons, List.length_append, K, List.length_map, census] at count
  omega

/-- With enough translations and one actual edge, the computed profile
chart gives exactly the measured spectrum of pairwise changes. -/
private theorem exactChart (law : Complete A D) (hole : A m ≠ true)
    (all : ∀ x, member A m x → Period A m x) {x y : BitVec n}
    (hx : A x) (hy : A y) (ne : x ≠ y) : Chart A D m := by
  have inside {t} (h : A t) : member A m (t ^^^ m) :=
    .inr (by rwa [twice])
  have step (z) (h : member A m z) {t} (ht : A t) (nt : z ≠ t ^^^ m) : D z := by
    have e := all z h _ (inside ht)
    have ht' := e.resolve_left (fun eq => nt ((BitVec.xor_right_inj (t ^^^ m)).mp
      (eq.trans BitVec.xor_self.symm)))
    rw [BitVec.xor_assoc, BitVec.xor_comm z m, ← BitVec.xor_assoc, twice] at ht'
    exact (law _).mpr ⟨_,_,ht,ht', by rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]⟩
  refine ⟨hole, fun z => ⟨fun h => ?_, fun h => ?_⟩⟩
  · obtain ⟨r,s,hr,hs,rfl⟩ := (law z).mp h
    have he := all _ (inside hs) _ (inside hr)
    rwa [BitVec.xor_assoc, BitVec.xor_comm s m, ← BitVec.xor_assoc, ← BitVec.xor_assoc, twice] at he
  · by_cases eq : z = x ^^^ m
    · exact step _ h hy (fun e => ne ((BitVec.xor_left_inj m).mp (eq.symm.trans e)))
    exact step _ h hx eq

/-- Two different excluded profiles suffice at seven. Neither reversal
nor the existence of the other five operations is a premise. -/
theorem twoExperiments (law : Complete A D) (seven : size A = 7)
    {R S : Experiment n} (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) :
    ∃ u, Chart A D u ∧ Predicts R (a ^^^ u) ∧ Predicts S (b ^^^ u) := by
  obtain ⟨r,nr,pr⟩ := translation p
  obtain ⟨s,ns,ps⟩ := translation q
  have eq := common ha ab p pr nr q ps ns
  have ne : r ≠ s := fun e => ab ((BitVec.xor_left_inj s).mp ((congrArg (a ^^^ ·) e.symm).trans eq))
  let H := [0#n,r,s,r ^^^ s]
  have nz : 0#n ≠ r ^^^ s := fun e => ne ((BitVec.xor_left_inj s).mp (e.symm.trans BitVec.xor_self.symm))
  have er : r ≠ r ^^^ s := fun e => ns ((BitVec.xor_right_inj r).mp (e.symm.trans BitVec.xor_zero.symm))
  have es : s ≠ r ^^^ s := fun e => nr ((BitVec.xor_left_inj s).mp (e.symm.trans BitVec.zero_xor.symm))
  have nd : H.Nodup := by
    simp only [H, List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false, not_or]
    exact ⟨⟨nr.symm,ns.symm,nz⟩,⟨ne,er⟩,es,id,List.nodup_nil⟩
  have u := periodOf ha p pr rfl
  have v := periodOf hb q ps eq
  have per : ∀ t ∈ H, Period A (a ^^^ r) t := by
    intro t ht
    simp only [H, List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl | rfl | rfl
    · intro x hx; rwa [BitVec.xor_zero]
    · exact u
    · exact v
    · intro x hx; rw [← BitVec.xor_assoc]; exact v _ (u x hx)
  have all (x) (hx : member A (a ^^^ r) x) := enough (H:=H) (by rw [seven]; exact Nat.lt_succ_self 7) nd per hx
  refine ⟨_, exactChart law (absent p pr nr) all ha hb ab, ?_, ?_⟩
  · rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]; exact pr
  · rw [eq, ← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]; exact ps


/-- One row at seven does not suffice. The visible profiles are
1, 2, 3, 4, 5, 8, 9. Flipping the low bit exchanges all but 1. -/
def thin : Support 4 := fun x => [1,2,3,4,5,8,9].contains x
def wide : Support 4 := fun x => x.toNat < 14

theorem oneInsufficient : Complete thin wide ∧ size thin = 7 ∧ size wide = 14 ∧
    thin 1 = true ∧ Row thin 1 (graph thin 1 0) ∧ ¬ ∃ m, Chart thin wide m := by
  have s : size thin = 7 := by decide
  have t : size wide = 14 := by decide
  refine ⟨(check_iff _ _).mp (by decide), s, t, rfl, ?_, ?_⟩
  · refine ⟨?_, fun _ h ne => ⟨_,h,ne,rfl⟩, ⟨2,3,⟨rfl,by decide,rfl⟩,by decide⟩, ?_⟩
    · rintro x _ ⟨hx,ne,rfl⟩
      have pairs : ∀ j : Fin 16, thin (@BitVec.ofFin 4 j) = true → @BitVec.ofFin 4 j ≠ 1 →
          thin (@BitVec.ofFin 4 j ^^^ 1) = true ∧ @BitVec.ofFin 4 j ^^^ 1 ≠ 1 := by decide
      exact ⟨hx, ne, pairs x.toFin hx ne⟩
    · rintro u _ v _ ⟨_, _, rfl⟩ ⟨_, _, rfl⟩ i
      simp only [BitVec.getLsbD_xor]
      exact (show ∀ r s t : Bool, (r = s ↔ (r ^^ t) = (s ^^ t)) by decide) _ _ _
  · rintro ⟨_, h⟩
    have := chartSize h
    omega

end OperationalNetwork.ChangeSpectrum

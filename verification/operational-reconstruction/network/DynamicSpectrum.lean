import ChangeSpectrum
set_option autoImplicit false

/-!
Reconstruct an exchange table from relations on actual records. Each
experiment has one specified exclusion at both ends. We do not assume
functions, reversal, the same shift on all edges or a rule for composition.
-/
namespace OperationalNetwork.ChangeSpectrum

variable {n : Nat} {A D : Support n} {a b m : BitVec n}
abbrev Experiment (n : Nat) := BitVec n → BitVec n → Prop

structure Row (A : Support n) (a : BitVec n) (R : Experiment n) : Prop where
  ends : ∀ {x y}, R x y → A x = true ∧ x ≠ a ∧ A y = true ∧ y ≠ a
  total : ∀ x, A x = true → x ≠ a → ∃ y, R x y
  active : ∃ x y, R x y ∧ x ≠ y
  localTest : ∀ {x y z w}, R x y → R z w → ∀ i : Fin n,
    (x.getLsbD i = z.getLsbD i ↔ y.getLsbD i = w.getLsbD i)

def Predicts (R : Experiment n) (d : BitVec n) : Prop := ∀ {x y}, R x y → y = x ^^^ d

private theorem exchange' (x y z : BitVec n) : x ^^^ (y ^^^ z) = y ^^^ (x ^^^ z) := by ac_rfl
private theorem cancel' (x y : BitVec n) : x ^^^ (x ^^^ y) = y := by
  rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]

variable {R : Experiment n}

theorem translation (p : Row A a R) : ∃ d, d ≠ 0#n ∧ Predicts R d := by
  obtain ⟨x, y, edge, ne⟩ := p.active
  refine ⟨x ^^^ y, fun h => ne ((BitVec.xor_left_inj y).mp
    (h.trans BitVec.xor_self.symm)), ?_⟩
  intro z w h
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  simp only [BitVec.getLsbD_xor]
  exact (show ∀ r s t u : Bool, (r = t ↔ s = u) → u = (t ^^ (r ^^ s)) by decide)
    _ _ _ _ (p.localTest edge h ⟨i,hi⟩)

theorem returns (p : Row A a R) {x y} (h : R x y) :
    R y x ∧ ∀ z, R y z → z = x := by
  obtain ⟨d, _, hd⟩ := translation p
  have ep := p.ends h
  have unique (z) (k : R y z) : z = x := by
    rw [hd k, hd h, BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]
  obtain ⟨z, k⟩ := p.total y ep.2.2.1 ep.2.2.2
  exact ⟨unique z k ▸ k, unique⟩

private theorem maps {d : BitVec n} (p : Row A a R) (h : Predicts R d)
    {x} (hx : A x) (ne : x ≠ a) : A (x ^^^ d) := by
  obtain ⟨y, e⟩ := p.total x hx ne
  rw [← h e]
  exact (p.ends e).2.2.1

theorem absent {d : BitVec n} (p : Row A a R) (h : Predicts R d) (ne : d ≠ 0#n) :
    A (a ^^^ d) ≠ true := by
  intro ha
  have diff : a ^^^ d ≠ a := fun e => ne ((BitVec.xor_right_inj a).mp
    (e.trans BitVec.xor_zero.symm))
  obtain ⟨y, e⟩ := p.total _ ha diff
  exact (p.ends e).2.2.2 (by rw [h e, BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero])

/-- Two experiments with distinct exclusions already agree on the
unobserved record. Otherwise the physical path b,a,b from a reaches it. -/
theorem common {d e : BitVec n} {S : Experiment n}
    (ha : A a) (ne : a ≠ b)
    (p : Row A a R) (hd : Predicts R d) (nd : d ≠ 0#n)
    (q : Row A b S) (he : Predicts S e) (ne' : e ≠ 0#n) :
    a ^^^ d = b ^^^ e := by
  have x := maps q he ha ne
  have y := maps p hd x (fun h => ne' ((BitVec.xor_right_inj a).mp
    (h.trans BitVec.xor_zero.symm)))
  have back : a ^^^ e ^^^ d ^^^ e = a ^^^ d := by
    rw [BitVec.xor_assoc, BitVec.xor_assoc, exchange' e d e, BitVec.xor_self, BitVec.xor_zero]
  by_cases hit : a ^^^ e ^^^ d = b
  · rw [← hit, back]
  · have last := maps q he y hit
    exact False.elim (absent p hd nd (back ▸ last))

/-- Every measured endpoint is forced by one absent word. -/
theorem endpoints (u : BitVec n) (hu : A u)
    (rows : ∀ a, A a = true → ∃ R, Row A a R) :
    ∃ m, A m ≠ true ∧ ∀ a, A a = true → ∀ R, Row A a R → Predicts R (a ^^^ m) := by
  obtain ⟨S,q⟩ := rows u hu
  obtain ⟨e, ne, he⟩ := translation q
  refine ⟨u ^^^ e, absent q he ne, fun a ha R p => ?_⟩
  obtain ⟨d, nd, hd⟩ := translation p
  by_cases h : a = u
  · subst a
    obtain ⟨x, _, edge, _⟩ := p.active
    have eq : u ^^^ d = u ^^^ e := by
      have nx := (p.ends edge).2.1.symm
      obtain ⟨T,t⟩ := rows x (p.ends edge).1
      obtain ⟨f, nf, hf⟩ := translation t
      exact (common hu nx p hd nd t hf nf).trans (common hu nx q he ne t hf nf).symm
    rw [← eq, cancel']
    exact hd
  · rw [← common ha h p hd nd q he ne, cancel']
    exact hd

/-- Exact census on the domain of the measurements, including the zero
change. Every nonzero change occurs as one of the experimental rows. -/
theorem recover (law : Complete A D) {u : BitVec n} (hu : A u)
    (rows : ∀ a, A a = true → ∃ R, Row A a R) :
    ∃ m, Chart A D m ∧ ∀ a, A a = true → ∀ R, Row A a R → Predicts R (a ^^^ m) := by
  obtain ⟨v, absentV, predict⟩ := endpoints u hu rows
  refine ⟨v, ⟨absentV, fun z => ⟨fun hz => ?_, ?_⟩⟩, predict⟩
  · obtain ⟨a,x,ha,hx,rfl⟩ := (law z).mp hz
    by_cases eq : x = a
    · exact .inl (by rw [eq, BitVec.xor_self])
    obtain ⟨S,h⟩ := rows a ha
    have hv := maps h (predict a ha _ h) hx eq
    rw [exchange' x, ← BitVec.xor_assoc] at hv
    exact .inr hv
  · rintro (rfl | ha)
    · exact (law _).mpr ⟨_, _, hu, hu, BitVec.xor_self.symm⟩
    obtain ⟨S,h⟩ := rows _ ha
    obtain ⟨x,y,e,_⟩ := h.active
    refine (law _).mpr ⟨_, _, (h.ends e).1, (h.ends e).2.2.1, ?_⟩
    rw [predict _ ha S h e, cancel', BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

def graph (A : Support n) (a m : BitVec n) : Experiment n :=
  fun x y => A x = true ∧ x ≠ a ∧ y = x ^^^ (a ^^^ m)

/-- The inverse construction supplies an abstract table of target
records, with no claim of experimental reachability. -/
theorem generate (law : Complete A D) (h : Chart A D m) (ha : A a)
    {x : BitVec n} (hx : A x) (nx : x ≠ a) : Row A a (graph A a m) := by
  have noM {z} (hz : A z) : z ≠ m := fun e => h.1 (e ▸ hz)
  refine ⟨?_, fun _ ht ne => ⟨_,ht,ne,rfl⟩,
    ⟨x, _, ⟨hx,nx,rfl⟩, ?_⟩, ?_⟩
  · rintro z _ ⟨hz, nz, rfl⟩
    have seen := (h.2 _).mp ((law _).mpr ⟨_, _, hz, ha, rfl⟩)
    have yes := seen.resolve_left (fun e => nz ((BitVec.xor_left_inj a).mp
      (e.trans BitVec.xor_self.symm)))
    refine ⟨hz,nz,by rwa [← BitVec.xor_assoc],fun e => noM hz ?_⟩
    rw [exchange' z] at e
    exact (BitVec.xor_left_inj m).mp (((BitVec.xor_right_inj a).mp (e.trans BitVec.xor_zero.symm)).trans
      BitVec.xor_self.symm)
  · intro e
    have eq : a ^^^ m = 0#n := (BitVec.xor_right_inj x).mp (e.symm.trans BitVec.xor_zero.symm)
    exact noM ha ((BitVec.xor_left_inj m).mp (eq.trans BitVec.xor_self.symm))
  · rintro u _ v _ ⟨_, _, rfl⟩ ⟨_, _, rfl⟩ i
    simp only [BitVec.getLsbD_xor]
    exact (show ∀ r s t : Bool, (r = s ↔ (r ^^ t) = (s ^^ t)) by decide) _ _ _

/-- A check on the set of answers alone determines whether the entire
family can exist. No enumeration of transition tables is needed. -/
theorem existence (law : Complete A D) {u v : BitVec n} (hu : A u) (hv : A v)
    (ne : u ≠ v) : (∀ a, A a = true → ∃ R, Row A a R) ↔ Closed D ∧ size D = size A + 1 := by
  constructor
  · intro rows
    obtain ⟨_,h,_⟩ := recover law hu rows
    exact ⟨chartClosed law h, chartSize h⟩
  · rintro ⟨stable, gap⟩ a ha
    obtain ⟨r, h⟩ := reconstruct law stable gap
    refine ⟨graph A a r, ?_⟩
    by_cases e : u = a
    · exact generate law h ha hv (fun eq => ne (e.trans eq.symm))
    · exact generate law h ha hu e

def table (D : Support n) (idle : D 0#n) (h : Closed D) :
    Pairing {x : BitVec n // D x = true} where
  hole := ⟨0#n,idle⟩
  move a x := ⟨a.val ^^^ x.val, h _ _ a.property x.property⟩
  idle _ := Subtype.ext BitVec.zero_xor
  start _ := Subtype.ext BitVec.xor_zero
  undo _ _ := Subtype.ext (cancel' _ _)
  unique := fun {_ _ x} eq => Subtype.ext
    ((BitVec.xor_left_inj x.val).mp (congrArg Subtype.val eq))

theorem tableLaw (idle : D 0#n) (h : Closed D) : (table D idle h).VisibleLaw :=
  (table D idle h).law_iff.mpr fun _ _ _ => Subtype.ext (by exact (BitVec.xor_assoc ..).symm)

end OperationalNetwork.ChangeSpectrum

import DistinctionDynamics
set_option autoImplicit false

/-! Counting the different reports of change between all realized Boolean
answer profiles. Only the answers have binary coordinates. No operation
on preparations, choices of origin, or group of physical actions is given. -/
namespace OperationalNetwork.ChangeSpectrum

variable {n : Nat}
abbrev Support (n : Nat) := BitVec n → Bool

/-- The record of change includes the report of no change. -/
def Complete (A D : Support n) : Prop :=
  ∀ z, D z = true ↔ ∃ a b, A a = true ∧ A b = true ∧ z = a ^^^ b

def Closed (D : Support n) : Prop :=
  ∀ a b, D a = true → D b = true → D (a ^^^ b) = true

private def words (n : Nat) := (List.finRange (2^n)).map (@BitVec.ofFin n)
private def mass (f : BitVec n → Nat) := ((words n).map f).sum
def size (A : Support n) := mass (fun x => (A x).toNat)

private theorem listed (x : BitVec n) : x ∈ words n :=
  List.mem_map.mpr ⟨x.toFin, List.mem_finRange _, rfl⟩

private theorem nodup (n : Nat) : (words n).Nodup :=
  (List.nodup_finRange _).map _ (fun _ _ h e => h (congrArg BitVec.toFin e))

private theorem extract {x : BitVec n} {l : List (BitVec n)} (h : x ∈ l) :
    ∃ tail, l.Perm (x :: tail) := by
  induction l with
  | nil => simp at h
  | cons y t ih =>
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨_, List.Perm.refl _⟩
    obtain ⟨s, p⟩ := ih h
    exact ⟨_, (p.cons y).trans (List.Perm.swap _ _ _)⟩

private theorem reorder {s t : List (BitVec n)} (hs : s.Nodup) (ht : t.Nodup)
    (eq : ∀ x, x ∈ s ↔ x ∈ t) : s.Perm t := by
  induction s generalizing t with
  | nil =>
    cases t with
    | nil => exact List.Perm.nil
    | cons x _ => exact False.elim (by simpa using (eq x).mpr List.mem_cons_self)
  | cons a l ih =>
    obtain ⟨r, p⟩ := extract ((eq a).mp List.mem_cons_self)
    obtain ⟨hl, nl⟩ := List.nodup_cons.mp hs
    obtain ⟨hr, nr⟩ := List.nodup_cons.mp (p.nodup_iff.mp ht)
    refine (List.Perm.cons a (ih nl nr ?_)).trans p.symm
    intro x
    have e := (eq x).trans p.mem_iff
    by_cases h : x = a
    · subst x; simp [hl, hr]
    · simpa only [List.mem_cons, h, false_or] using e

private theorem transport (A : Support n) (u : BitVec n) :
    mass (fun x => (A (x ^^^ u)).toNat) = size A := by
  have perm : ((words n).map (· ^^^ u)).Perm (words n) := by
    apply reorder
      ((nodup n).map _ (fun _ _ h e => h ((BitVec.xor_left_inj u).mp e))) (nodup n)
    intro x
    exact ⟨fun _ => listed _, fun _ => List.mem_map.mpr ⟨x ^^^ u, listed _,
      by simp [BitVec.xor_assoc]⟩⟩
  simpa only [mass, size, List.map_map, Function.comp_def] using
    (perm.map (fun x => (A x).toNat)).sum_nat

private theorem massAdd (f g : BitVec n → Nat) :
    mass (fun x => f x + g x) = mass f + mass g := by
  unfold mass
  induction words n with
  | nil => rfl
  | cons h l ih => simp only [List.map_cons, List.sum_cons, ih]; omega

private theorem massLe (f g : BitVec n → Nat) (a b : Nat)
    (h : ∀ x, a * f x ≤ b * g x) : a * mass f ≤ b * mass g := by
  unfold mass
  induction words n with
  | nil => simp
  | cons x l ih =>
    simp only [List.map_cons, List.sum_cons, Nat.mul_add]
    exact Nat.add_le_add (h x) ih

private theorem exchange (a b c : BitVec n) : a ^^^ (b ^^^ c) = b ^^^ (a ^^^ c) := by ac_rfl
private theorem cancel (a b : BitVec n) : a ^^^ (a ^^^ b) = b := by
  rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]

private def cover (a b c d : Bool) : Nat := (a || b || c || d).toNat

/-- Complementary positions cannot both be occupied. The eight translates
of a tetrahedron cover at least seven quarters of the occupied count.
Coordinates in each row are ordered by the generator used for the step. -/
private theorem localBound : ∀ a b c d p q r s : Bool,
    (a && p) = false → (b && q) = false → (c && r) = false → (d && s) = false →
    7 * (a.toNat + b.toNat + c.toNat + d.toNat +
      p.toNat + q.toNat + r.toNat + s.toNat) ≤
    4 * (cover a b c d + cover b a s r + cover c s a q + cover d r q a +
      cover s c b p + cover r d p b + cover q p d c + cover p q r s) := by decide

private theorem coverAt {A D : Support n} (law : Complete A D)
    {a b c d : BitVec n} (ha : A a) (hb : A b) (hc : A c) (hd : A d) (x : BitVec n) :
    cover (A (x ^^^ a)) (A (x ^^^ b)) (A (x ^^^ c)) (A (x ^^^ d)) ≤ (D x).toNat := by
  have step {u : BitVec n} (hu : A u) (h : A (x ^^^ u)) : D x :=
    (law x).mpr ⟨_, _, h, hu, by simp [BitVec.xor_assoc]⟩
  unfold cover
  cases h : (A (x ^^^ a) || A (x ^^^ b) || A (x ^^^ c) || A (x ^^^ d)) with
  | false => exact Nat.zero_le _
  | true =>
    simp only [Bool.or_eq_true] at h
    have e : D x := h.elim (fun t => t.elim
      (fun u => u.elim (step ha) (step hb)) (step hc)) (step hd)
    exact Nat.le_of_eq (congrArg Bool.toNat e.symm)

private theorem opposite {A D : Support n} (law : Complete A D)
    {z : BitVec n} (hz : D z ≠ true) (i j : BitVec n) (eq : z = i ^^^ j) :
    (A i && A j) = false := by
  cases hi : A i <;> cases hj : A j <;> first | rfl | exact False.elim (hz
    ((law z).mpr ⟨i, j, hi, hj, eq⟩))

/-- A missing composition is a four-preparation obstruction. Sum the
pointwise bound over all translations. This counts with multiplicity, so
there is no choice of coset representatives or independence assumption. -/
theorem missing {A D : Support n} (law : Complete A D)
    {a b c d : BitVec n} (ha : A a) (hb : A b) (hc : A c) (hd : A d)
    (hz : D ((a ^^^ b) ^^^ (c ^^^ d)) ≠ true) : 7 * size A ≤ 4 * size D := by
  let input := fun x =>
    (A (x ^^^ a)).toNat + (A (x ^^^ b)).toNat + (A (x ^^^ c)).toNat + (A (x ^^^ d)).toNat +
    (A (x ^^^ (b ^^^ c ^^^ d))).toNat + (A (x ^^^ (a ^^^ c ^^^ d))).toNat +
    (A (x ^^^ (a ^^^ b ^^^ d))).toNat + (A (x ^^^ (a ^^^ b ^^^ c))).toNat
  let output := fun x =>
    (D x).toNat + (D (x ^^^ (a ^^^ b))).toNat + (D (x ^^^ (a ^^^ c))).toNat +
    (D (x ^^^ (a ^^^ d))).toNat + (D (x ^^^ (b ^^^ c))).toNat +
    (D (x ^^^ (b ^^^ d))).toNat + (D (x ^^^ (c ^^^ d))).toNat +
    (D (x ^^^ (a ^^^ b ^^^ c ^^^ d))).toNat
  have bound (x : BitVec n) : 7 * input x ≤ 4 * output x := by
    have op := opposite law hz
    have cells := localBound (A (x ^^^ a)) (A (x ^^^ b)) (A (x ^^^ c)) (A (x ^^^ d))
      (A (x ^^^ (b ^^^ c ^^^ d))) (A (x ^^^ (a ^^^ c ^^^ d)))
      (A (x ^^^ (a ^^^ b ^^^ d))) (A (x ^^^ (a ^^^ b ^^^ c)))
      (op _ _ (by simp only [BitVec.xor_comm, exchange, BitVec.xor_self, BitVec.xor_zero]))
      (op _ _ (by simp only [BitVec.xor_comm, exchange, BitVec.xor_self, BitVec.xor_zero]))
      (op _ _ (by simp only [BitVec.xor_comm, exchange, BitVec.xor_self, BitVec.xor_zero]))
      (op _ _ (by simp only [BitVec.xor_comm, exchange, BitVec.xor_self, BitVec.xor_zero]))
    apply Nat.le_trans cells
    apply Nat.mul_le_mul_left
    unfold output
    repeat' apply Nat.add_le_add
    all_goals
      refine Nat.le_trans (Nat.le_of_eq ?_) (coverAt law ha hb hc hd _)
      simp only [BitVec.xor_comm, exchange, cancel]
  have avg := massLe input output 7 4 bound
  dsimp only [input, output] at avg
  simp only [massAdd, transport] at avg
  change _ ≤ 4 * (size D + _ + _ + _ + _ + _ + _ + _) at avg
  omega

theorem smallChange {A D : Support n} (law : Complete A D)
    (budget : 4 * size D < 7 * size A) : Closed D := by
  intro x y hx hy
  obtain ⟨a,b,ha,hb,rfl⟩ := (law _).mp hx
  obtain ⟨c,d,hc,hd,rfl⟩ := (law _).mp hy
  by_cases e : D ((a ^^^ b) ^^^ (c ^^^ d)) = true
  · exact e
  · exact False.elim (Nat.not_le.mpr budget (missing law ha hb hc hd e))


/-- No multiplicities of the physical preparations enter the census. -/
def roster (A : Support n) := (words n).filter A

theorem listed_iff (A : Support n) (x : BitVec n) : x ∈ roster A ↔ A x = true := by
  simp only [roster, List.mem_filter, listed, true_and]

theorem listedOnce (A : Support n) : (roster A).Nodup := (nodup n).filter _

theorem census (A : Support n) : (roster A).length = size A := by
  unfold roster size mass
  rw [← List.countP_eq_length_filter]
  induction words n with
  | nil => rfl
  | cons x xs ih =>
    rw [List.countP_cons, List.map_cons, List.sum_cons, ih, Nat.add_comm]
    cases A x <;> rfl

private theorem singleton (A : Support n) :
    size A = 1 ↔ ∃ u, ∀ x, A x = true ↔ x = u := by
  rw [← census]
  constructor
  · intro h
    obtain ⟨u, eq⟩ := List.length_eq_one_iff.mp h
    exact ⟨u, fun x => by rw [← listed_iff, eq, List.mem_singleton]⟩
  · rintro ⟨u, h⟩
    have perm : (roster A).Perm [u] := by
      apply reorder (listedOnce A) (by simp)
      intro x; rw [listed_iff, h, List.mem_singleton]
    exact perm.length_eq

private theorem occupied {A : Support n} (h : 0 < size A) : ∃ u, A u = true := by
  rw [← census] at h
  cases e : roster A with
  | nil => simp [e] at h
  | cons x xs => exact ⟨x, (listed_iff A x).mp (by simp [e])⟩

private theorem halves {D : Support n} (law : Closed D)
    {u : BitVec n} (hu : D u) {i : Nat} (hi : u.getLsbD i) :
    ∃ E : Support n, Closed E ∧ size D = 2 * size E := by
  let E := fun x => D x && !(x.getLsbD i)
  refine ⟨E, ?_, ?_⟩
  · intro x y hx hy
    simp only [E, Bool.and_eq_true, Bool.not_eq_true', BitVec.getLsbD_xor] at *
    exact ⟨law _ _ hx.1 hy.1, by rw [hx.2, hy.2]; rfl⟩
  · have eq : (fun x => (D x).toNat) =
        (fun x => (E x).toNat + (E (x ^^^ u)).toNat) := by
      funext x
      have h : D (x ^^^ u) = D x := by
        apply Bool.eq_iff_iff.mpr
        exact ⟨fun e => by simpa [BitVec.xor_assoc] using law _ _ e hu,
          fun e => law _ _ e hu⟩
      simp only [E, h, BitVec.getLsbD_xor, hi]
      cases x.getLsbD i <;> cases D x <;> rfl
    change mass (fun x => (D x).toNat) = _
    rw [eq, massAdd, transport, Nat.two_mul]
    rfl

/-- Repeatedly bisect on an actually changing answer. No dimension is assumed. -/
theorem power {D : Support n} (law : Closed D) (pos : 0 < size D) :
    ∃ k : Nat, size D = 2^k := by
  generalize eq : size D = m at *
  induction m using Nat.strongRecOn generalizing D with
  | ind m ih =>
    by_cases bit : (roster D).any (fun u => (List.finRange n).any (fun j => u.getLsbD j.val)) = true
    · obtain ⟨u, mem, hu'⟩ := List.any_eq_true.mp bit
      obtain ⟨j, _, hj⟩ := List.any_eq_true.mp hu'
      have hu := (listed_iff D u).mp mem
      obtain ⟨E, hE, h⟩ := halves law hu hj
      obtain ⟨k, hk⟩ := ih (size E) (by omega) hE rfl (by omega)
      exact ⟨k+1, by rw [← eq, h, hk, Nat.pow_succ, Nat.mul_comm]⟩
    · have zero (x : BitVec n) (hx : D x) : x = 0#n := by
        apply BitVec.eq_of_getLsbD_eq
        intro i hi
        rw [BitVec.getLsbD_zero]
        exact Bool.eq_false_iff.mpr (fun b =>
          bit (List.any_eq_true.mpr ⟨x, (listed_iff D x).mpr hx,
            List.any_eq_true.mpr ⟨⟨i, hi⟩, List.mem_finRange _, b⟩⟩))
      obtain ⟨u, hu⟩ := occupied (A := D) (by omega)
      exact ⟨0, eq.symm.trans ((singleton D).mpr ⟨u, fun x =>
        ⟨fun hx => (zero x hx).trans (zero u hu).symm, fun e => e.symm ▸ hu⟩⟩)⟩

theorem covers {A D : Support n} (law : Complete A D)
    {u : BitVec n} (hu : A u) : size A ≤ size D := by
  have e := massLe (fun x => (A (x ^^^ u)).toNat) (fun x => (D x).toNat) 1 1 (by
    intro x
    cases h : A (x ^^^ u) with
    | false => simp
    | true =>
      have hd := (law x).mpr ⟨_, _, h, hu, by simp [BitVec.xor_assoc]⟩
      simp [hd])
  rw [transport, Nat.one_mul, Nat.one_mul] at e
  exact e

theorem seven {A D : Support n} (law : Complete A D)
    (ha : size A = 7) (hd : size D ≤ 12) : Closed D ∧ size D = 8 := by
  obtain ⟨a, p⟩ := occupied (A := A) (by omega)
  have lo := covers law p
  have stable := smallChange law (by omega)
  obtain ⟨k, e⟩ := power stable (by omega)
  refine ⟨stable, ?_⟩
  match k with
  | 0 | 1 | 2 | 3 => simp_all <;> omega
  | k+4 =>
    have := Nat.pow_le_pow_right (n := 2) (by decide) (show 4 ≤ k+4 by omega)
    omega

/-- A constructive decision procedure for a complete finite census. -/
def check (A D : Support n) : Bool :=
  (words n).all fun z => D z ==
    (roster A).any (fun x => (roster A).any (fun y => z == x ^^^ y))

theorem check_iff (A D : Support n) : check A D = true ↔ Complete A D := by
  simp only [check, List.all_eq_true, listed, forall_const, beq_iff_eq]
  have e (z : BitVec n) :
      ((roster A).any fun x => (roster A).any (fun y => z == x ^^^ y)) = true ↔
        ∃ x y, A x = true ∧ A y = true ∧ z = x ^^^ y := by
    simp only [List.any_eq_true, listed_iff, beq_iff_eq]
    exact ⟨fun ⟨x,hx,y,hy,eq⟩ => ⟨x,y,hx,hy,eq⟩,
      fun ⟨x,y,hx,hy,eq⟩ => ⟨x,hx,y,hy,eq⟩⟩
  exact ⟨fun h z => (Bool.eq_iff_iff.mp (h z)).trans (e z),
    fun h z => Bool.eq_iff_iff.mpr ((h z).trans (e z).symm)⟩

/-- The threshold cannot be made weak, even for three questions. -/
def corners : Support 3 := fun x => x == 0 || x == 1 || x == 2 || x == 4
def faces : Support 3 := fun x => x != 7

theorem sharp : Complete corners faces ∧ size corners = 4 ∧ size faces = 7 ∧ ¬ Closed faces := by
  refine ⟨?_, by decide, by decide, fun h => absurd (h 3 4 rfl rfl) (by decide)⟩
  exact (check_iff _ _).mp (by decide)

/-- The unique unoccupied profile of a completed chart, in the original
question coordinates. The zero report is not a missing observation. -/
def Chart (A D : Support n) (m : BitVec n) : Prop :=
  A m ≠ true ∧ ∀ z, D z = true ↔ z = 0#n ∨ A (z ^^^ m) = true

theorem chartSize {A D : Support n} {m : BitVec n} (h : Chart A D m) :
    size D = size A + 1 := by
  let E := fun z => z == 0#n
  have one : size E = 1 := (singleton _).mpr ⟨0#n, by simp [E]⟩
  have eq : (fun x => (D x).toNat) =
      (fun x => (A (x ^^^ m)).toNat + (E x).toNat) := by
    funext x
    by_cases hx : x = 0#n
    · subst x; rw [(h.2 _).mpr (.inl rfl), BitVec.zero_xor, Bool.eq_false_iff.mpr h.1]; rfl
    · have d : D x = A (x ^^^ m) := Bool.eq_iff_iff.mpr (by simp [h.2, hx])
      have he : E x = false := Bool.eq_false_iff.mpr (fun e => hx (eq_of_beq e))
      rw [d, he]; rfl
  change mass (fun x => (D x).toNat) = _
  rw [eq, massAdd, transport, ← one]
  rfl

theorem chartClosed {A D : Support n} {m : BitVec n} (law : Complete A D)
    (h : Chart A D m) : Closed D := by
  intro x y hx hy
  rcases (h.2 x).mp hx with rfl | a
  · rwa [BitVec.zero_xor]
  rcases (h.2 y).mp hy with rfl | b
  · rwa [BitVec.xor_zero]
  exact (law _).mpr ⟨_, _, a, b, by simp only [BitVec.xor_comm, exchange, cancel]⟩

theorem chartUnique {A D : Support n} {m r : BitVec n} (law : Complete A D)
    {u : BitVec n} (hu : A u) (h : Chart A D m) (k : Chart A D r) : m = r := by
  have e {v} (p : Chart A D v) : D (u ^^^ v) :=
    (p.2 _).mpr (.inr (by simpa [BitVec.xor_assoc]))
  have hd := chartClosed law h _ _ (e h) (e k)
  rw [BitVec.xor_assoc, exchange m, cancel] at hd
  rcases (k.2 _).mp hd with eq | f
  · exact (BitVec.xor_left_inj r).mp (eq.trans BitVec.xor_self.symm)
  · exact False.elim (h.1 (by simpa [BitVec.xor_assoc] using f))

/-- Count missing points after translation by any observed profile. -/
theorem reconstruct {A D : Support n} (law : Complete A D)
    (stable : Closed D) (gap : size D = size A + 1) :
    ∃ m, Chart A D m := by
  obtain ⟨z, hz⟩ := occupied (A := D) (by omega)
  obtain ⟨u, _, hu, _⟩ := (law _).mp hz
  let E := fun x => D x && !(A (x ^^^ u))
  have eq : (fun x => (D x).toNat) =
      (fun x => (A (x ^^^ u)).toNat + (E x).toNat) := by
    funext x
    unfold E
    cases ha : A (x ^^^ u) with
    | true =>
      rw [(law x).mpr ⟨_, _, ha, hu, by simp [BitVec.xor_assoc]⟩]
      rfl
    | false => cases D x <;> rfl
  change mass (fun x => (D x).toNat) = _ at gap
  rw [eq, massAdd, transport] at gap
  obtain ⟨r, hr⟩ := (singleton E).mp (Nat.add_left_cancel gap)
  have ed := Bool.and_eq_true _ _ |>.mp ((hr r).mpr rfl)
  refine ⟨r ^^^ u, by simpa using ed.2, fun x => ⟨fun hx => ?_, ?_⟩⟩
  · rw [← BitVec.xor_assoc]
    by_cases ha : A (x ^^^ r ^^^ u) = true
    · exact .inr ha
    have er := (hr _).mp (Bool.and_eq_true _ _ |>.mpr
      ⟨stable _ _ hx ed.1, by simpa using ha⟩)
    exact .inl ((BitVec.xor_left_inj r).mp (er.trans BitVec.zero_xor.symm))
  · rintro (rfl | ha)
    · exact (law _).mpr ⟨_, _, hu, hu, BitVec.xor_self.symm⟩
    have hd := (law _).mpr ⟨_, _, ha, hu, rfl⟩
    simpa only [BitVec.xor_comm, exchange, cancel]
      using stable _ _ hd ed.1

end OperationalNetwork.ChangeSpectrum

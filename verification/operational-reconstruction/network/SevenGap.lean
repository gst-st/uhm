import ChangeSpectrum
set_option autoImplicit false

/-! A sharp gap for seven preparations. A missing composition supplies
four vertices of a binary cube. Its opposite diagonal cannot be observed,
so translating these vertices by three further preparations forces at
least seven more distinct reports outside the original cube. -/
namespace OperationalNetwork.ChangeSpectrum
namespace Gap

variable {n : Nat}

/- Count directly by removal and decide existence through finite indices,
keeping both constructions independent of choice. -/
local instance (priority := high) bitExists (p : BitVec n → Prop) [DecidablePred p] :
    Decidable (∃ i, p i) :=
  if h : ∃ i : Fin (2^n), p (BitVec.ofFin i) then
    isTrue (let ⟨_,hi⟩ := h; ⟨_,hi⟩)
  else isFalse (fun ⟨i,hi⟩ => h ⟨i.toFin,hi⟩)

theorem subsetLength {α : Type} {s t : List α} (nd : s.Nodup) (sub : s ⊆ t) :
    s.length ≤ t.length := by
  induction s generalizing t with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    obtain ⟨hx,ns⟩ := List.nodup_cons.mp nd
    have rem : xs ⊆ l ++ r := by
      intro y hy
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons.mpr (.inr hy))) with h | h
      · exact .inl h
      · rcases List.mem_cons.mp h with rfl | h
        · exact False.elim (hx hy)
        exact .inr h
    have h := ih ns rem
    simp only [List.length_append, List.length_cons] at *
    omega

private abbrev Tag := BitVec 3
private def corner : List Tag := [0,1,2,4]
private def base : List Tag := [0,1,2,3,4,5,6]

private theorem split : ∀ i : Tag, i ∈ corner ∨ i ^^^ 7 ∈ corner := by decide
private theorem represent : ∀ i : Tag, i ≠ 7 → ∃ j ∈ corner, ∃ k ∈ corner, i = j ^^^ k :=
  by decide
private theorem twoFree : ∀ r : Tag, r ≠ 0 →
    ∃ i ∈ corner, ∃ j ∈ corner, i ≠ j ∧ i ^^^ r ∉ corner ∧ j ^^^ r ∉ corner :=
  by decide
private theorem oneFree : ∀ r s : Tag, r ≠ 0 → s ≠ 0 → r ^^^ s ≠ 7 →
    ∃ i ∈ corner, i ^^^ r ∉ corner ∧ i ^^^ s ∉ corner := by decide

private def pick (b : Bool) (v : BitVec n) : BitVec n := if b then v else 0
private theorem pickXor (b c : Bool) (v : BitVec n) :
    pick (b ^^ c) v = pick b v ^^^ pick c v := by
  cases b <;> cases c <;> simp [pick]

private def cube (a b c d : BitVec n) (i : Tag) : BitVec n :=
  pick (i.getLsbD 0) (a ^^^ b) ^^^ pick (i.getLsbD 1) (a ^^^ c) ^^^
  pick (i.getLsbD 2) (a ^^^ d)

private theorem linear (a b c d : BitVec n) (i j : Tag) :
    cube a b c d (i ^^^ j) = cube a b c d i ^^^ cube a b c d j := by
  simp only [cube, BitVec.getLsbD_xor, pickXor]
  ac_rfl

private theorem swapXor (x y z : BitVec n) : x ^^^ (y ^^^ z) = y ^^^ (x ^^^ z) := by ac_rfl
private theorem kill (x y : BitVec n) : x ^^^ (x ^^^ y) = y := by
  rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]

private theorem diagonal (a b c d : BitVec n) :
    cube a b c d 7 = (a ^^^ b) ^^^ (c ^^^ d) := by
  change a ^^^ b ^^^ (a ^^^ c) ^^^ (a ^^^ d) = _
  simp only [swapXor, BitVec.xor_comm, kill]

private theorem corners (a b c d : BitVec n) {i : Tag} (hi : i ∈ corner) :
    a ^^^ cube a b c d i ∈ [a,b,c,d] := by
  simp only [corner, List.mem_cons, List.not_mem_nil, or_false] at hi
  rcases hi with rfl | rfl | rfl | rfl
  · change a ^^^ (0 ^^^ 0 ^^^ 0) ∈ _
    simp
  · change a ^^^ (a ^^^ b ^^^ 0 ^^^ 0) ∈ _
    simp [kill]
  · change a ^^^ (0 ^^^ (a ^^^ c) ^^^ 0) ∈ _
    simp [kill]
  · change a ^^^ (0 ^^^ 0 ^^^ (a ^^^ d)) ∈ _
    simp [kill]

private theorem fresh {A : Support n} (ha : size A = 7) (xs : List (BitVec n))
    (h : xs.length < 7) : ∃ x, A x = true ∧ x ∉ xs := by
  by_cases hit : ∃ x ∈ roster A, x ∉ xs
  · obtain ⟨x,hx,hne⟩ := hit
    exact ⟨x, (listed_iff A _).mp hx, hne⟩
  · have sub : roster A ⊆ xs := by
      intro x hx
      by_cases e : x ∈ xs
      · exact e
      · exact False.elim (hit ⟨x,hx,e⟩)
    have count := subsetLength (listedOnce A) sub
    rw [census, ha] at count
    exact False.elim (Nat.not_le.mpr h count)

/-- Coordinates forced by a missing composition, restricted to the seven
observed diagonal reports and the one missing opposite. -/
private structure Frame (A D : Support n) where
  f : Tag → BitVec n
  a : BitVec n
  add : ∀ i j, f (i ^^^ j) = f i ^^^ f j
  observed : ∀ i ∈ corner, A (a ^^^ f i) = true
  missing : D (f 7) ≠ true
  complete : Complete A D

namespace Frame
variable {A D : Support n} (t : Frame A D)

include t in
private theorem pair (x y : BitVec n) (hx : A x) (hy : A y) : D (x ^^^ y) :=
  (t.complete _).mpr ⟨_, _, hx, hy, rfl⟩

private theorem both (x y z : BitVec n) :
    x ^^^ y ^^^ (x ^^^ z) = y ^^^ z := by rw [BitVec.xor_assoc, swapXor y, kill]

private theorem inside (i : Tag) (h : i ≠ 7) : D (t.f i) := by
  obtain ⟨j,hj,k,hk,rfl⟩ := represent i h
  rw [t.add]
  simpa only [both] using
    t.pair _ _ (t.observed j hj) (t.observed k hk)

private theorem injective {i j : Tag} (e : t.f i = t.f j) : i = j := by
  by_cases h : i ^^^ j ^^^ 7 = 7
  · apply BitVec.xor_eq_zero_iff.mp
    apply (BitVec.xor_left_inj (7 : Tag)).mp
    rw [h, BitVec.zero_xor]
  · have d := t.inside _ h
    rw [t.add, t.add, e, BitVec.xor_self, BitVec.zero_xor] at d
    exact False.elim (t.missing d)

private def point (x : BitVec n) (i : Tag) := x ^^^ (t.a ^^^ t.f i)
private def row (x : BitVec n) := corner.map (t.point x)
private def out (x : BitVec n) : Prop := ∀ i ∈ corner, x ≠ t.a ^^^ t.f i

private theorem pointIn {x : BitVec n} (hx : A x) {i : Tag} (hi : i ∈ corner) :
    t.point x i ∈ roster D :=
  (listed_iff _ _).mpr (t.pair _ _ hx (t.observed _ hi))

private theorem oneToOne (x : BitVec n) {i j : Tag} (h : t.point x i = t.point x j) :
    i = j :=
  t.injective ((BitVec.xor_right_inj _).mp ((BitVec.xor_right_inj _).mp h))

private theorem disjoint {x : BitVec n} (hx : A x) (hout : t.out x)
    (i j : Tag) : t.point x i ≠ t.f j := by
  intro e
  have eq : x = t.a ^^^ t.f (i ^^^ j) := by
    rw [t.add, ← e, point]
    simp only [swapXor, BitVec.xor_self, BitVec.xor_zero]
  rcases split (i ^^^ j) with h | h
  · exact hout _ h eq
  · have d := t.pair _ _ hx (t.observed _ h)
    rw [eq, t.add (i ^^^ j) 7] at d
    apply t.missing
    rwa [both, kill] at d

private theorem collide {x y : BitVec n} {i j : Tag}
    (e : t.point x i = t.point y j) : t.f (i ^^^ j) = x ^^^ y := by
  have eq : x ^^^ t.point x i = x ^^^ t.point y j := congrArg (x ^^^ ·) e
  rw [point, point, kill] at eq
  rw [t.add, ← both t.a, eq, ← BitVec.xor_assoc x, BitVec.xor_assoc,
      BitVec.xor_self, BitVec.xor_zero]

private theorem free {x y : BitVec n} {r i : Tag}
    (h : t.f r = x ^^^ y) (hi : i ^^^ r ∉ corner) : t.point x i ∉ t.row y := by
  intro e
  obtain ⟨j,hj,he⟩ := List.mem_map.mp e
  apply hi
  rw [t.injective (h.trans (t.collide he.symm).symm), kill]
  exact hj

private theorem nonzero {u z : BitVec n} {k : Tag} (h : z ≠ u) (eq : t.f k = z ^^^ u) : k ≠ 0 := by
  intro e
  apply h
  apply BitVec.xor_eq_zero_iff.mp
  have zero : (0 : Tag) ^^^ 0 = 0 := by decide
  rw [← eq, e, ← zero, t.add, BitVec.xor_self]

private theorem two {x y : BitVec n} (hne : y ≠ x) :
    ∃ i ∈ corner, ∃ j ∈ corner, i ≠ j ∧ t.point y i ∉ t.row x ∧ t.point y j ∉ t.row x := by
  by_cases shift : ∃ r : Tag, t.f r = y ^^^ x
  · obtain ⟨r,hr⟩ := shift
    obtain ⟨i,hi,j,hj,hn,pi,pj⟩ := twoFree r (t.nonzero hne hr)
    exact ⟨i,hi,j,hj,hn,t.free hr pi,t.free hr pj⟩
  · have allFree (i : Tag) : t.point y i ∉ t.row x := by
      intro e
      obtain ⟨j,_,he⟩ := List.mem_map.mp e
      exact shift ⟨_,t.collide he.symm⟩
    exact ⟨0,by decide,1,by decide,by decide,allFree _,allFree _⟩

private theorem one {x y z : BitVec n} (hx : A x) (hy : A y) (hzx : z ≠ x) (hzy : z ≠ y) :
    ∃ i ∈ corner, t.point z i ∉ t.row x ∧ t.point z i ∉ t.row y := by
  by_cases sx : ∃ r : Tag, t.f r = z ^^^ x
  · by_cases sy : ∃ s : Tag, t.f s = z ^^^ y
    · obtain ⟨r,hr⟩ := sx
      obtain ⟨s,hs⟩ := sy
      have avoid : r ^^^ s ≠ 7 := by
        intro eq
        apply t.missing
        rw [← eq, t.add, hr, hs, both]
        exact t.pair _ _ hx hy
      obtain ⟨i,hi,px,py⟩ := oneFree r s (t.nonzero hzx hr) (t.nonzero hzy hs) avoid
      exact ⟨i,hi,t.free hr px,t.free hs py⟩
    · obtain ⟨i,hi,_,_,_,pi,_⟩ := t.two hzx
      refine ⟨i,hi,pi,?_⟩
      intro e
      obtain ⟨j,_,he⟩ := List.mem_map.mp e
      exact sy ⟨_,t.collide he.symm⟩
  · obtain ⟨i,hi,_,_,_,pi,_⟩ := t.two hzy
    refine ⟨i,hi,?_,pi⟩
    intro e
    obtain ⟨j,_,he⟩ := List.mem_map.mp e
    exact sx ⟨_,t.collide he.symm⟩

/-- Count the seven old reports, all four in the next translate, two
fresh ones in the second, and one more in the third. -/
private theorem fourteen {x y z : BitVec n}
    (hx : A x) (hy : A y) (hz : A z)
    (ox : t.out x) (oy : t.out y) (oz : t.out z)
    (hyx : y ≠ x) (hzx : z ≠ x) (hzy : z ≠ y) : 14 ≤ size D := by
  obtain ⟨i,hi,j,hj,hn,pi,pj⟩ := t.two hyx
  obtain ⟨k,hk,qx,qy⟩ := t.one hx hy hzx hzy
  let extra := t.point z k :: t.point y i :: t.point y j :: t.row x
  let reports := extra ++ base.map t.f
  have zy {v : Tag} (hv : v ∈ corner) : t.point z k ≠ t.point y v :=
    fun e => qy (List.mem_map.mpr ⟨v,hv,e.symm⟩)
  have nd : reports.Nodup := by
    apply List.nodup_append.mpr
    refine ⟨?_,?_,?_⟩
    · simp only [extra, List.nodup_cons, List.mem_cons, not_or]
      refine ⟨⟨zy hi,zy hj,qx⟩,⟨fun e => hn (t.oneToOne _ e),pi⟩,pj,?_⟩
      exact (show corner.Nodup by decide).map _ (fun _ _ h e => h (t.oneToOne _ e))
    · exact (show base.Nodup by decide).map _ (fun _ _ h e => h (t.injective e))
    · intro u hu v hv
      obtain ⟨l,_,rfl⟩ := List.mem_map.mp hv
      simp only [extra, List.mem_cons] at hu
      rcases hu with rfl | rfl | rfl | hu
      · exact t.disjoint hz oz _ _
      · exact t.disjoint hy oy _ _
      · exact t.disjoint hy oy _ _
      · obtain ⟨m,_,rfl⟩ := List.mem_map.mp hu
        exact t.disjoint hx ox _ _
  have sub : reports ⊆ roster D := by
    intro u hu
    simp only [reports, List.mem_append, extra, List.mem_cons] at hu
    rcases hu with (rfl | rfl | rfl | hu) | hu
    · exact t.pointIn hz hk
    · exact t.pointIn hy hi
    · exact t.pointIn hy hj
    · obtain ⟨l,hl,rfl⟩ := List.mem_map.mp hu
      exact t.pointIn hx hl
    · obtain ⟨l,hl,rfl⟩ := List.mem_map.mp hu
      exact (listed_iff _ _).mpr (t.inside _ (fun e => (show (7 : Tag) ∉ base by decide) (e ▸ hl)))
  rw [← census]
  exact subsetLength nd sub
end Frame

theorem missingFourteen {A D : Support n} (law : Complete A D)
    (ha : size A = 7) {a b c d : BitVec n} (pa : A a) (pb : A b) (pc : A c) (pd : A d)
    (h : D ((a ^^^ b) ^^^ (c ^^^ d)) ≠ true) : 14 ≤ size D := by
  let t : Frame A D := {
    f := cube a b c d
    a := a
    add := linear a b c d
    observed := by
      intro i hi
      have p := corners a b c d hi
      simp only [List.mem_cons, List.not_mem_nil, or_false] at p
      rcases p with p | p | p | p <;> rw [p] <;> assumption
    missing := by rwa [diagonal]
    complete := law }
  have outside {u : BitVec n} (hu : u ∉ [a,b,c,d]) : t.out u := by
    intro i hi e
    apply hu
    rw [e]
    exact corners a b c d hi
  obtain ⟨x,hx,ox⟩ := fresh ha [a,b,c,d] (by simp)
  obtain ⟨y,hy,oy⟩ := fresh ha [x,a,b,c,d] (by simp)
  obtain ⟨z,hz,oz⟩ := fresh ha [y,x,a,b,c,d] (by simp)
  obtain ⟨hyx,oy⟩ := not_or.mp (fun p => oy (List.mem_cons.mpr p))
  obtain ⟨hzy,oz⟩ := not_or.mp (fun p => oz (List.mem_cons.mpr p))
  obtain ⟨hzx,oz⟩ := not_or.mp (fun p => oz (List.mem_cons.mpr p))
  exact t.fourteen hx hy hz (outside ox) (outside oy) (outside oz) hyx hzx hzy

end Gap

/-- Seven distinct preparations generate either exactly eight reports,
closed under composition, or at least fourteen reports. -/
theorem sevenGap {n : Nat} {A D : Support n} (law : Complete A D)
    (ha : size A = 7) (hd : size D < 14) : Closed D ∧ size D = 8 := by
  by_cases small : size D ≤ 12
  · exact seven law ha small
  have closed : Closed D := by
    intro x y hx hy
    obtain ⟨a,b,pa,pb,rfl⟩ := (law _).mp hx
    obtain ⟨c,d,pc,pd,rfl⟩ := (law _).mp hy
    by_cases e : D ((a ^^^ b) ^^^ (c ^^^ d)) = true
    · exact e
    exact False.elim (Nat.not_le.mpr hd (Gap.missingFourteen law ha pa pb pc pd e))
  obtain ⟨k,hk⟩ := power closed (by omega)
  exfalso
  match k with
  | 0 | 1 | 2 | 3 => simp at hk; omega
  | k+4 =>
    have := Nat.pow_le_pow_right (n := 2) (by decide) (show 4 ≤ k+4 by omega)
    omega

end OperationalNetwork.ChangeSpectrum

import TwoRowPhase

set_option autoImplicit false

/-! Two measurements of the same system. The action-only lower test
asks for perpetual admissibility in a nonempty region. No input sign at
zero, completed colour table, dimension or error code occurs in it. -/
namespace OperationalNetwork.ChangeSpectrum
variable {n : Nat} {A D : Support n} {a b : BitVec n} {R S : Experiment n}
  {f : Phase.Signs n}

/-- Every choice remains possible for arbitrarily long continuations.
Rows are functional on profiles as a consequence of the per-bit test. -/
def Persistent (R S : Experiment n) :=
  ∃ K : BitVec n → Prop, (∃ x, K x) ∧ ∀ x, K x →
    (∃ y, R x y ∧ K y) ∧ (∃ y, S x y ∧ K y)

private theorem third (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) :
    ∃ c, R b c ∧ S a c ∧ c ≠ a ∧ c ≠ b := by
  obtain ⟨c,r⟩ := p.total b hb ab.symm
  obtain ⟨v,s⟩ := q.total a ha ab
  obtain ⟨d,nd,hd⟩ := translation p
  obtain ⟨e,ne,he⟩ := translation q
  have same := common ha ab p hd nd q he ne
  have mid : c = v := by
    rw [hd r,he s]
    have z := congrArg (fun t => a ^^^ t ^^^ b) same
    change a ^^^ (a ^^^ d) ^^^ b = a ^^^ (b ^^^ e) ^^^ b at z
    rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor,BitVec.xor_assoc a,
        BitVec.xor_comm b e,BitVec.xor_assoc e,BitVec.xor_self,BitVec.xor_zero] at z
    exact (BitVec.xor_comm _ _).trans z
  subst v
  exact ⟨c,r,s,(p.ends r).2.2.2,(q.ends s).2.2.2⟩

/-- No infinite search is required. A protected region exists iff some
input can start either move and neither leads directly to the opposite
refusal. -/
def ClearStart (R S : Experiment n) (a b : BitVec n) :=
  ∃ x y z, R x y ∧ S x z ∧ y ≠ b ∧ z ≠ a

private theorem region (p : Row A a R) (q : Row A b S) {c : BitVec n}
    (r : R b c) (s : S a c) (x) (hx : A x) (xa : x ≠ a) (xb : x ≠ b) (xc : x ≠ c) :
    Persistent R S := by
  let K := fun t => A t = true ∧ t ≠ a ∧ t ≠ b ∧ t ≠ c
  refine ⟨K,⟨x,hx,xa,xb,xc⟩,?_⟩
  rintro t ⟨ht,ta,tb,tc⟩
  obtain ⟨y,ty⟩ := p.total _ ht ta
  obtain ⟨z,tz⟩ := q.total _ ht tb
  obtain ⟨_,_,hy,ya⟩ := p.ends ty
  obtain ⟨_,_,hz,zb⟩ := q.ends tz
  have revR := (returns p ty).1
  have revS := (returns q tz).1
  refine ⟨⟨y,ty,hy,ya,?_,?_⟩,⟨z,tz,hz,?_,zb,?_⟩⟩
  · intro e; subst y; exact tc ((returns p (returns p r).1).2 _ revR)
  · intro e; subst y; exact tb ((returns p r).2 _ revR)
  · intro e; subst z; exact tc ((returns q (returns q s).1).2 _ revS)
  · intro e; subst z; exact ta ((returns q s).2 _ revS)

theorem persistentTest (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) :
    (Persistent R S ↔ ClearStart R S a b) ∧ (Persistent R S ↔ 3 < size A) ∧ 3 ≤ size A := by
  obtain ⟨c,r,s,ca,cb⟩ := third ha hb ab p q
  have hc := (p.ends r).2.2.1
  have nd : [a,b,c].Nodup := by simp [ab,ca.symm,cb.symm]
  have sub : [a,b,c] ⊆ roster A := by
    intro z hz
    rw [listed_iff]
    simp at hz
    rcases hz with rfl | rfl | rfl <;> assumption
  have one : Persistent R S → ClearStart R S a b := by
    rintro ⟨K,⟨x,hx⟩,ok⟩
    obtain ⟨⟨y,xy,hy⟩,⟨z,xz,hz⟩⟩ := ok _ hx
    obtain ⟨_,ey,_⟩ := (ok _ hy).2
    obtain ⟨_,ez,_⟩ := (ok _ hz).1
    exact ⟨x,y,z,xy,xz,(q.ends ey).2.1,(p.ends ez).2.1⟩
  have two : ClearStart R S a b → 3 < size A := by
    rintro ⟨x,y,z,xy,xz,yb,_⟩
    have ax := p.ends xy
    have xc : x ≠ c := by
      intro e; subst x; exact yb ((returns p r).2 _ xy)
    have outside : x ∉ [a,b,c] := by simp [ax.2.1,(q.ends xz).2.1,xc]
    rw [← census]
    exact Gap.subsetLength (List.nodup_cons.mpr ⟨outside,nd⟩)
      (List.cons_subset.mpr ⟨(listed_iff _ _).mpr ax.1,sub⟩)
  have three : 3 < size A → Persistent R S := by
    intro hi
    have existsOut : (roster A).any (fun x => ![a,b,c].contains x) = true := by
      apply Decidable.byContradiction
      intro no
      have inc : roster A ⊆ [a,b,c] := by
        intro x hx
        by_cases e : x ∈ [a,b,c]
        · exact e
        exact False.elim (no (List.any_eq_true.mpr ⟨x,hx,by simp [e]⟩))
      rw [← census] at hi
      exact Nat.not_le.mpr hi (Gap.subsetLength (listedOnce A) inc)
    obtain ⟨x,hx,out⟩ := List.any_eq_true.mp existsOut
    simp at out
    exact region p q r s x ((listed_iff _ _).mp hx) out.1 out.2.1 out.2.2
  have low := Gap.subsetLength nd sub
  rw [census] at low
  exact ⟨⟨one,three ∘ two⟩,⟨two ∘ one,three⟩,low⟩

/-- Selection without accessing even one phase at the origin. -/
theorem dynamicSelection (law : Complete A D) (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) (test : Phase.InteriorTest D f) :
    (Persistent R S ↔ size A = 7 ∧ size D = 8) ∧
    (¬ Persistent R S ↔ size A = 3 ∧ size D = 4) := by
  obtain ⟨m,chart,_,_,high⟩ := Phase.twoRowChart law ha hb ab p q test
  obtain ⟨_,live,low⟩ := persistentTest ha hb ab p q
  have link := chartSize chart
  have either : size D = 4 ∨ size D = 8 := by
    obtain ⟨k,eq⟩ := power (chartClosed law chart) (by omega)
    match k with
    | 0 | 1 | 2 => simp at eq; omega
    | k+3 =>
      have large : 2^3 ≤ 2^(k+3) := Nat.pow_le_pow_right (by decide) (by omega)
      omega
  rw [live]
  rcases either with small | big
  · have three : size A = 3 := by omega
    rw [three,small]
    decide
  · have seven : size A = 7 := by omega
    rw [seven,big]
    decide

/-- With the zero controls also checked, the two experiments predict
each other. The first statement has no sign parameter. -/
theorem crossPrediction (law : Complete A D) (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) (test : Phase.AvailableTest D f) :
    ClearStart R S a b ↔ Phase.MeasuredSignal D f := by
  have interior : Phase.InteriorTest D f := fun i j k ok nz => test i j k ok nz.2.2.1
  exact (persistentTest ha hb ab p q).1.symm.trans
    ((dynamicSelection law ha hb ab p q interior).1.trans
      (Phase.twoRowSelection law ha hb ab p q test).1.symm)

#print axioms dynamicSelection
#print axioms crossPrediction
end OperationalNetwork.ChangeSpectrum

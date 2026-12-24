import ActicaStockScale
set_option autoImplicit false

/-! Nonnegative rational stocks, identified by cross multiplication.
All operations and proofs descend from natural numbers. -/
namespace UHM.StockScale

private structure Part where
  n : Nat
  d : Nat
  pos : 0 < d

private def same : Setoid Part where
  r x y := x.n * y.d = y.n * x.d
  iseqv := by
    refine ⟨fun _ => rfl,fun e => e.symm,?_⟩
    intro x y z h k
    apply Nat.eq_of_mul_eq_mul_right y.pos
    calc
      _ = (x.n * y.d) * z.d := by ac_rfl
      _ = (y.n * x.d) * z.d := congrArg (· * z.d) h
      _ = (y.n * z.d) * x.d := by ac_rfl
      _ = (z.n * y.d) * x.d := congrArg (· * x.d) k
      _ = _ := by ac_rfl

def Fraction := Quotient same

private def part (n d : Nat) (h : 0 < d) : Fraction := Quotient.mk same ⟨n,d,h⟩

instance fractionZero : Zero Fraction := ⟨part 0 1 Nat.zero_lt_one⟩
instance fractionOne : One Fraction := ⟨part 1 1 Nat.zero_lt_one⟩

private def plus (a b : Part) : Fraction :=
  part (a.n*b.d + b.n*a.d) (a.d*b.d) (Nat.mul_pos a.pos b.pos)

instance fractionAdd : Add Fraction where
  add x y := Quotient.liftOn₂ (s₁ := same) (s₂ := same) x y plus (by
    intro a b c d h k
    apply Quotient.sound
    change (a.n*b.d + b.n*a.d) * (c.d*d.d) = (c.n*d.d + d.n*c.d) * (a.d*b.d)
    rw [Nat.add_mul,Nat.add_mul]
    congr 1
    · calc
        _ = (a.n*c.d) * (b.d*d.d) := by ac_rfl
        _ = (c.n*a.d) * (b.d*d.d) := congrArg (· * (b.d*d.d)) h
        _ = _ := by ac_rfl
    calc
      _ = (b.n*d.d) * (a.d*c.d) := by ac_rfl
      _ = (d.n*b.d) * (a.d*c.d) := congrArg (· * (a.d*c.d)) k
      _ = _ := by ac_rfl)

private theorem represent (x : Fraction) : ∃ n d h, x = part n d h := by
  refine Quotient.inductionOn (s := same) x ?_
  intro a
  exact ⟨a.n,a.d,a.pos,rfl⟩

private theorem expand (n d e : Nat) (p : 0 < d) (q : 0 < e) :
    part n d p = part (n*e) (d*e) (Nat.mul_pos p q) := by
  apply Quotient.sound
  change n * (d*e) = n*e*d
  ac_rfl

private theorem expandLeft (n d e : Nat) (p : 0 < d) (q : 0 < e) :
    part n d p = part (n*e) (e*d) (Nat.mul_pos q p) := by
  apply Quotient.sound
  exact (Nat.mul_assoc n e d).symm

private theorem common (x y : Fraction) :
    ∃ d h n m, x = part n d h ∧ y = part m d h := by
  obtain ⟨a,d,p,rfl⟩ := represent x
  obtain ⟨b,e,q,rfl⟩ := represent y
  exact ⟨_,_,_,_,expand a d e p q,expandLeft b e d q p⟩

private theorem commonThree (x y z : Fraction) :
    ∃ d h n m k, x = part n d h ∧ y = part m d h ∧ z = part k d h := by
  obtain ⟨d,p,a,b,rfl,rfl⟩ := common x y
  obtain ⟨c,e,q,rfl⟩ := represent z
  exact ⟨_,_,_,_,_,expand a d e p q,expand b d e p q,expandLeft c e d q p⟩

private theorem equalParts {a b d : Nat} {p : 0 < d}
    (e : part a d p = part b d p) : a = b :=
  Nat.eq_of_mul_eq_mul_right p (Quotient.exact e)

private theorem zeroPart (d : Nat) (p : 0 < d) : part 0 d p = 0 := by
  apply Quotient.sound
  exact (Nat.zero_mul 1).trans (Nat.zero_mul d).symm

private theorem nonzeroPart {a d : Nat} {p : 0 < d} :
    part a d p ≠ 0 ↔ 0 < a := by
  constructor
  · intro h
    exact Nat.pos_of_ne_zero (fun e => h (e.symm ▸ zeroPart d p))
  intro pos e
  exact Nat.ne_of_gt pos (equalParts (e.trans (zeroPart d p).symm))

theorem fractionOne_ne_zero : (1 : Fraction) ≠ 0 :=
  (nonzeroPart (p := Nat.zero_lt_one)).mpr Nat.zero_lt_one

private theorem addParts (a b d : Nat) (p : 0 < d) :
    part a d p + part b d p = part (a+b) d p := by
  change part (a*d+b*d) (d*d) _ = _
  rw [← Nat.add_mul]
  exact (expand (a+b) d d p p).symm

private theorem fitsParts {a b d : Nat} {p : 0 < d} :
    Fits (part a d p) (part b d p) ↔ a ≤ b := by
  constructor
  · rintro ⟨r,h⟩
    obtain ⟨c,e,q,rfl⟩ := represent r
    rw [expand a d e p q,expand b d e p q,expandLeft c e d q p,addParts] at h
    apply Nat.le_of_mul_le_mul_right _ q
    rw [equalParts h]
    exact Nat.le_add_right _ _
  intro h
  obtain ⟨c,rfl⟩ := Nat.exists_eq_add_of_le h
  exact ⟨part c d p,(addParts _ _ _ _).symm⟩

private theorem copyParts (a d : Nat) (p : 0 < d) (n : Nat) :
    copies (part a d p) n = part (a*n) d p := by
  induction n with
  | zero => rw [copies,Nat.mul_zero,zeroPart]
  | succ n ih => rw [copies,ih,addParts,Nat.mul_succ,Nat.add_comm a]

theorem fractionScale : Scale Fraction where
  live := ⟨1,fractionOne_ne_zero⟩
  empty x := by
    obtain ⟨a,d,p,rfl⟩ := represent x
    rw [← zeroPart d p,addParts,Nat.zero_add]
  comm x y := by
    obtain ⟨d,p,a,b,rfl,rfl⟩ := common x y
    rw [addParts,addParts,Nat.add_comm]
  assoc x y z := by
    obtain ⟨d,p,a,b,c,rfl,rfl,rfl⟩ := commonThree x y z
    rw [addParts,addParts,addParts,addParts,Nat.add_assoc]
  cancel x y z := by
    obtain ⟨d,p,a,b,c,rfl,rfl,rfl⟩ := commonThree x y z
    intro e
    rw [addParts,addParts] at e
    rw [Nat.add_left_cancel (equalParts e)]
  zeroTest x := by
    obtain ⟨a,d,p,rfl⟩ := represent x
    rcases Nat.eq_zero_or_pos a with rfl|h
    · exact .inl (zeroPart _ _)
    exact .inr (nonzeroPart.mpr h)
  compare x y := by
    obtain ⟨d,p,a,b,rfl,rfl⟩ := common x y
    exact (Nat.le_total a b).imp fitsParts.mpr fitsParts.mpr
  arch u h x := by
    obtain ⟨d,p,a,b,rfl,rfl⟩ := common u x
    refine ⟨b+1,?_⟩
    rw [copyParts,fitsParts]
    exact fun fit => Nat.not_succ_le_self b
      (Nat.le_trans (Nat.le_mul_of_pos_left _ (nonzeroPart.mp h)) fit)

/-- Every positive rational stock splits into halves. -/
theorem fractionFine : ArbitrarilyFine Fraction := by
  apply fractionScale.fine_iff_splits.mpr
  intro x h
  obtain ⟨a,d,p,rfl⟩ := represent x
  have q : 0 < 2 := Nat.succ_pos _
  have pos : part a (d*2) (Nat.mul_pos p q) ≠ 0 := nonzeroPart.mpr (nonzeroPart.mp h)
  refine ⟨_,_,pos,pos,?_⟩
  rw [addParts,← Nat.mul_two]
  exact expand a d 2 p q

/-- A bounded stock still has infinitely many distinguishable exact amounts. -/
theorem boundedFamily : ∃ c : Nat → Fraction, Function.Injective c ∧ ∀ n, Fits (c n) 1 := by
  refine ⟨fun n => part 1 (n+1) (Nat.succ_pos _),?_,?_⟩
  · intro m n e
    have h : 1*(n+1) = 1*(m+1) := Quotient.exact e
    simpa only [Nat.one_mul,Nat.succ.injEq] using h.symm
  · intro n
    refine ⟨part n (n+1) (Nat.succ_pos _),?_⟩
    rw [addParts]
    apply Quotient.sound
    change 1 * (n+1) = (1+n)*1
    rw [Nat.one_mul,Nat.mul_one,Nat.add_comm 1]

/-- A single coherent sequence of halvings, constructed without
selecting one split independently for each positive amount. -/
theorem descendingFamily : ∃ f : Nat → Fraction, (∀ n, f n ≠ 0) ∧
    f 0 + f 0 = 1 ∧ ∀ n, f (n+1) + f (n+1) = f n := by
  have pos : 0 < 2 := Nat.succ_pos _
  let unit (n : Nat) := part 1 (2^n) (Nat.pow_pos pos)
  have twice (n : Nat) : unit (n+1) + unit (n+1) = unit n := by
    unfold unit
    rw [addParts]
    exact (expand 1 (2^n) 2 (Nat.pow_pos pos) pos).symm
  exact ⟨fun n => unit (n+1),fun _ => nonzeroPart.mpr Nat.zero_lt_one,
    twice 0,fun n => twice (n+1)⟩

end UHM.StockScale

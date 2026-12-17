import ActicaCover
set_option autoImplicit false

/-! Order lost under every incomplete future-stable observation.
A central packing gives two different directions with the same n-th
power. Their quotient forces an involution. Its square root cannot
lie in the centre, excluding every longer cycle. -/
namespace OperationalNetwork.Actica.Cycles
variable {A : Type} [DecidableEq A] {G : Arena A} {a b x y : A} {n : Nat}
local infixl:70 " ◇ " => G.mul

private def pairs : Nat → Nat
  | 0 => 0
  | i+1 => pairs i + i

private theorem twicePairs (i : Nat) : pairs i + pairs i + i = i*i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [pairs,Nat.mul_succ,Nat.succ_mul]
    omega

variable (h : Fragile G)
include h

private theorem collect (x y : A) (i : Nat) :
    rep G (x ◇ y) i = (rep G x i ◇ rep G y i) ◇ rep G (delta G y x) (pairs i) := by
  induction i with
  | zero => simp only [rep,pairs,G.left]
  | succ i ih =>
    rw [rep,ih,G.assoc,quiet (central h y x) _ (x ◇ y),← G.assoc,G.assoc _ (rep G y i),
        ← G.assoc (rep G y i),move h y x i,G.assoc (x ◇ rep G y i),quiet (central h y x) i y,
        pairs,Nat.add_comm (pairs i) i,add (delta G y x),rep,rep]
    simp only [G.assoc]

/-- The error in collecting a product over one complete period is
its own inverse. No parity or exponent is built into the cycle. -/
theorem residue (ne : a ◇ b ≠ b ◇ a) (p : Period G (delta G a b) n)
    (same : rep G x n = rep G y n) :
    let t := rep G (G.rev x ◇ y) n
    t ◇ t = G.e := by
  dsimp only
  rw [collect h,reverse,same,G.undo,G.left,← add]
  have eq := allPowers h ne p.endAt y (G.rev x)
  apply G.sameRight (a := rep G (delta G y (G.rev x)) n)
  rw [← add,twicePairs,times,eq,idle,G.left]

private theorem rootOfOrder (ne : a ◇ b ≠ b ◇ a) (p : Period G (delta G a b) n) :
    ∃ t, t ◇ a ≠ a ◇ t ∧ rep G t n = delta G a b ∧ delta G a b ◇ delta G a b = G.e := by
  obtain ⟨i,w,qw,same⟩ := cover h ne p _ (high h ne p b)
  let x := rep G a i ◇ w
  have comm : x ◇ a = a ◇ x := by
    unfold x
    rw [G.assoc,qw a,← G.assoc,powers (x := a) rfl i,G.assoc]
  have active : G.rev x ◇ b ◇ a ≠ a ◇ (G.rev x ◇ b) := by
    intro eq
    apply ne
    apply G.sameLeft (a := G.rev x)
    have pass : G.rev x ◇ a = a ◇ G.rev x := by
      apply G.sameLeft (a := x)
      rw [G.restore,← G.assoc,comm,G.assoc,G.redo,G.right]
    rw [← G.assoc,pass,G.assoc,← eq,G.assoc]
  have nonzero : rep G (G.rev x ◇ b) n ≠ G.e :=
    fun e => active (kernelQuiet h p e a)
  have hit := residue h ne p same
  have e := oneInvolution h ne hit nonzero
  exact ⟨_,active,e.symm,by rw [e]; exact hit⟩

/-- The cycle length of the swap defect is forced to be two. -/
theorem periodTwo (ne : a ◇ b ≠ b ◇ a) (p : Period G (delta G a b) n) : n = 2 := by
  obtain ⟨_,_,_,sq⟩ := rootOfOrder h ne p
  have long : 1 < n := by
    have pos := p.pos
    by_cases e : n = 1
    · have endAt := p.endAt
      rw [e,one] at endAt
      exact False.elim (live ne endAt)
    omega
  by_cases short : 2 < n
  · have impossible := p.unique 2 0 short p.pos ((two _).trans sq)
    omega
  omega

theorem onlyCentre (ne : a ◇ b ≠ b ◇ a) (q : Quiet G x) :
    x = G.e ∨ x = delta G a b := by
  obtain ⟨m,p⟩ := period G (delta G a b)
  have size := periodTwo h ne p
  subst m
  obtain ⟨t,active,w,_⟩ := rootOfOrder h ne p
  by_cases zero : x = G.e
  · exact .inl zero
  right
  by_cases sq : x ◇ x = G.e
  · exact (oneInvolution h ne sq zero).symm
  obtain ⟨i,hi⟩ := contained h a b sq
  have qt := quiet q i
  have same : rep G (rep G x i) 2 = rep G t 2 := by
    rw [w,← hi,← two x,← times,← times,Nat.mul_comm]
  obtain ⟨k,_,eq⟩ := kernel h p (x := G.rev (rep G x i) ◇ t)
    (by rw [joint (back qt t),reverse,same,G.undo])
  have stop : Quiet G t := by
    have u := qt.product (quiet (central h a b) k)
    rwa [eq,G.restore] at u
  exact False.elim (active (stop a))

theorem moving (ne : a ◇ b ≠ b ◇ a) (d : x ◇ y ≠ y ◇ x) :
    x ◇ x = delta G a b := by
  obtain ⟨m,p⟩ := period G (delta G a b)
  have size := periodTwo h ne p
  subst m
  have q := high h ne p x
  rw [two] at q
  have sq : x ◇ x ≠ G.e := fun e =>
    d (kernelQuiet h p ((two x).trans e) y)
  exact (onlyCentre h ne q).resolve_left sq

theorem carries : Transport G := by
  apply trackIff.mpr
  intro x y
  by_cases comm : x ◇ y = y ◇ x
  · exact .inl comm
  exact .inr (returnFromMoving comm fun _ _ => moving h comm)

theorem complete (ne : a ◇ b ≠ b ◇ a) : OnlySquare G a := by
  intro t sq
  rw [moving h ne ne]
  by_cases trivial : t = G.e
  · exact .inl trivial
  exact .inr (oneInvolution h ne sq trivial).symm

#print axioms periodTwo
#print axioms onlyCentre
#print axioms carries
#print axioms complete
#print axioms residue
end OperationalNetwork.Actica.Cycles

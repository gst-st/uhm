import ActicaArena
set_option autoImplicit false

/-! Separate two commands in a finite commuting family of involutions.
The construction grows the kernel of a binary character along the
arena's own list of commands. -/
namespace OperationalNetwork.Actica
variable {A : Type} {G : Arena A} {S : A → Prop}
local infixl:70 " ◇ " => G.mul

private theorem cancelPair {a x : A} (y : A) (swap : x ◇ a = a ◇ x) (sq : a ◇ a = G.e) :
    (a ◇ x) ◇ (a ◇ y) = x ◇ y := by
  rw [G.assoc,← G.assoc x,swap,G.assoc a x,← G.assoc,sq,G.left]

variable [DecidableEq A] [DecidablePred S]
  (unit : S G.e)
  (closed : ∀ x y, S x → S y → S (G.mul x y))
  (comm : ∀ x y, S x → S y → G.mul x y = G.mul y x)
  (sq : ∀ x, S x → G.mul x x = G.e)
include unit closed comm sq

/-- Every processed command in S is either in the kernel or in its
translate by z. Adding a generator a is safe precisely when az is
outside the old kernel. -/
private theorem cover (z j : A) (hz : S z) (hj : S j) (ne : z ≠ G.e) (diff : z ≠ j)
    (l : List A) :
    ∃ (K : A → Prop) (_ : DecidablePred K),
      K G.e ∧ K j ∧ ¬ K z ∧ (∀ x, K x → S x) ∧
      (∀ x y, K x → K y → K (x ◇ y)) ∧
      ∀ x ∈ l, S x → K x ∨ K (z ◇ x) := by
  induction l with
  | nil =>
    refine ⟨fun x => x = G.e ∨ x = j,fun _ => inferInstance,.inl rfl,.inr rfl,
      fun h => h.elim ne diff,?_,?_,by simp⟩
    · rintro x (rfl | rfl)
      · exact unit
      exact hj
    rintro x y (rfl | rfl) (rfl | rfl)
    · exact .inl (G.left _)
    · exact .inr (G.left _)
    · exact .inr (G.right _)
    exact .inl (sq _ hj)
  | cons a l ih =>
    obtain ⟨K,d,one,keep,miss,sub,mul,all⟩ := ih
    by_cases add : S a ∧ ¬ K (a ◇ z)
    · obtain ⟨ha,safe⟩ := add
      let U := fun x => K x ∨ K (a ◇ x)
      refine ⟨U,fun x => inferInstanceAs (Decidable (K x ∨ K (a ◇ x))),
        .inl one,.inl keep,fun h => h.elim miss safe,?_,?_,?_⟩
      · rintro x (h | h)
        · exact sub x h
        have t := closed a _ ha (sub _ h)
        rwa [← G.assoc,sq a ha,G.left] at t
      · rintro x y (hx | hx) (hy | hy)
        · exact .inl (mul x y hx hy)
        · right
          rw [← G.assoc,comm a x ha (sub x hx),G.assoc]
          exact mul _ _ hx hy
        · right
          rw [← G.assoc]
          exact mul _ _ hx hy
        have t := mul _ _ hx hy
        have sx := closed a _ ha (sub _ hx)
        rw [← G.assoc,sq a ha,G.left] at sx
        rw [cancelPair y (comm x a sx ha) (sq a ha)] at t
        exact .inl t
      intro x mem sx
      rcases List.mem_cons.mp mem with rfl | later
      · exact .inl (.inr (by rw [sq _ ha]; exact one))
      exact (all x later sx).imp Or.inl Or.inl
    refine ⟨K,d,one,keep,miss,sub,mul,?_⟩
    intro x mem sx
    rcases List.mem_cons.mp mem with rfl | later
    · right
      rw [comm z _ hz sx]
      exact Decidable.byContradiction fun h => add ⟨sx,h⟩
    exact all x later sx

/-- A prescribed positive answer at z and negative answer at j.
The value outside S is unconstrained. -/
theorem characterPair (z j : A) (hz : S z) (hj : S j) (ne : z ≠ G.e) (diff : z ≠ j) :
    ∃ f : A → Bool, f G.e = false ∧ f z = true ∧ f j = false ∧
      ∀ x y, S x → S y → f (x ◇ y) = (f x ^^ f y) := by
  obtain ⟨K,d,one,keep,miss,sub,mul,all⟩ :=
    cover unit closed comm sq z j hz hj ne diff G.names
  have outside (x : A) (h : K (z ◇ x)) : ¬ K x := by
    intro k
    have t := mul _ _ h k
    rw [G.assoc,sq x (sub x k),G.right] at t
    exact miss t
  refine ⟨fun x => decide (¬ K x),by simp [one],by simp [miss],by simp [keep],?_⟩
  intro x y sx sy
  rcases all x (G.full x) sx with hx | hx <;> rcases all y (G.full y) sy with hy | hy
  · simp [hx,hy,mul x y hx hy]
  · have t := mul _ _ hx hy
    rw [← G.assoc,comm x z sx hz,G.assoc] at t
    simp [hx,outside y hy,outside _ t]
  · have t := mul _ _ hx hy
    rw [G.assoc] at t
    simp [outside x hx,hy,outside _ t]
  have t := mul _ _ hx hy
  rw [cancelPair y (comm x z sx hz) (sq z hz)] at t
  simp [outside x hx,outside y hy,t]

theorem character (z : A) (hz : S z) (ne : z ≠ G.e) :
    ∃ f : A → Bool, f G.e = false ∧ f z = true ∧
      ∀ x y, S x → S y → f (x ◇ y) = (f x ^^ f y) := by
  obtain ⟨f,zero,pos,_,law⟩ := characterPair unit closed comm sq z G.e hz unit ne ne
  exact ⟨f,zero,pos,law⟩

#print axioms characterPair
#print axioms character
end OperationalNetwork.Actica

import ActicaDiagonal
set_option autoImplicit false

/-! For two commands whose order matters, count misses of a common double for
each of x, ax, bx, abx. These four trials have a common lower bound,
independent of the preparation x used to form the commands. -/
namespace OperationalNetwork.Actica
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

def Flat (G : Arena A) (f : A → Bool) := ∀ x y, f x = true → f y = true → G.mul x x = G.mul y y

def miss (f : A → Bool) (x : A) : Nat := if f x then 0 else 1

def changed (G : Arena A) (x : A) := decide (G.mul x x ≠ G.e)

def quartet (G : Arena A) (f : A → Bool) (a b x : A) : Nat :=
  miss f x + miss f (G.mul a x) +
    miss f (G.mul b x) + miss f (G.mul (G.mul a b) x)

/-- Four equal squares would give two ways to close the same program,
with the last two factors interchanged. -/
theorem quartetBound (ne : a ◇ b ≠ b ◇ a) {f : A → Bool} (d : Flat G f) (x : A) :
    1 ≤ quartet G f a b x := by
  unfold quartet miss
  by_cases start : f x = true
  case neg => rw [ite_eq_right start]; omega
  by_cases first : f (a ◇ x) = true
  case neg => rw [ite_eq_right first]; omega
  by_cases second : f (b ◇ x) = true
  case neg => rw [ite_eq_right second]; omega
  by_cases both : f (a ◇ b ◇ x) = true
  case neg => rw [ite_eq_right both]; omega
  have u := equalDouble (d _ _ first start)
  have v := equalDouble (d _ _ second start)
  have w := equalDouble (d _ _ both start)
  apply False.elim ∘ ne
  apply G.sameLeft (a := a ◇ b ◇ x)
  rw [w,← G.assoc (a ◇ b ◇ x),G.assoc a b x,G.assoc a (b ◇ x),v,u]

/-- Under transport the two order comparisons identify the returning
commands. Left multiplication by a and b flips complementary answers. -/
theorem quartetExact (ne : a ◇ b ≠ b ◇ a) (t : Transport G) (x : A) :
    quartet G (changed G) a b x = 1 := by
  have h := trackIff.mp t
  have weight (u : A) : miss (changed G) u =
      if agrees G a u && agrees G b u then 1 else 0 := by
    simp only [miss,changed,decide_eq_true_iff,ite_not]
    simp only [← h.quietIff ne,h.twoTests ne,agrees,Bool.and_eq_true,decide_eq_true_iff]
    simp only [eq_comm]
  have self (y : A) : agrees G y y = true := by simp [agrees]
  have idle (y : A) : agrees G y G.e = true := by simp [agrees,G.left,G.right]
  have ab : agrees G a b = false := decide_eq_false ne
  have ba : agrees G b a = false := decide_eq_false (Ne.symm ne)
  simp only [quartet,G.assoc a b x,weight,(h.question a).law,(h.question b).law,
    self,idle,ab,ba]
  cases agrees G a x <;> cases agrees G b x <;> rfl

#print axioms quartetBound
#print axioms quartetExact
end OperationalNetwork.Actica

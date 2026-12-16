import ActicaDiagonal
import ActicaSearch
set_option autoImplicit false

/-! Selection from repetitions alone. The list can repeat names. Two
different names outside e, a, a² guarantee that at least one also lies
outside e, a, a², a³. The test does not need to evaluate a³. -/
namespace OperationalNetwork.Actica
section
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

private def twoMore (names : List A) (e a j : A) :=
  match names.find? (fun b => decide (b ≠ e ∧ b ≠ a ∧ b ≠ j)) with
  | none => false
  | some b => names.any fun c => decide (c ≠ e ∧ c ≠ a ∧ c ≠ j ∧ c ≠ b)

private theorem twoMoreIff (G : Arena A) (a j : A) :
    twoMore G.names G.e a j = true ↔
      ∃ b c, (b ≠ G.e ∧ b ≠ a ∧ b ≠ j) ∧ (c ≠ G.e ∧ c ≠ a ∧ c ≠ j) ∧ c ≠ b := by
  unfold twoMore
  split
  next no =>
    simp only [List.find?_eq_none,decide_eq_true_iff] at no
    constructor
    · intro h; contradiction
    rintro ⟨b,_,p,_⟩
    exact False.elim (no b (G.full _) p)
  next x hit =>
    have test := List.find?_some hit
    have p := of_decide_eq_true test
    simp only [List.any_eq_true,decide_eq_true_iff]
    constructor
    · rintro ⟨y,_,h,k,l,d⟩
      exact ⟨x,y,p,⟨h,k,l⟩,d⟩
    rintro ⟨b,c,u,v,d⟩
    by_cases eq : b = x
    · subst b
      exact ⟨c,G.full _,v.1,v.2.1,v.2.2,d⟩
    exact ⟨b,G.full _,u.1,u.2.1,u.2.2,eq⟩

private theorem twoMoreOfOrder (ne : a ◇ b ≠ b ◇ a) :
    twoMore G.names G.e a (a ◇ a) = true := by
  have outside (x : A) (d : a ◇ x ≠ x ◇ a) : x ≠ G.e ∧ x ≠ a ∧ x ≠ a ◇ a :=
    ⟨fun h => d (by rw [h,G.right,G.left]), fun h => d (by rw [h]),
      fun h => d (by rw [h,G.assoc])⟩
  have prod : a ◇ (a ◇ b) ≠ (a ◇ b) ◇ a := by
    rw [G.assoc a b a]
    exact fun h => ne (G.sameLeft h)
  refine (twoMoreIff _ _ _).mpr ⟨b,a ◇ b,outside b ne,outside _ prod,?_⟩
  intro h
  have eq := G.sameRight (h.trans (G.left b).symm)
  rw [eq,G.left,G.right] at ne
  exact ne rfl

/-- With a common nontrivial double and a unique nontrivial returner,
every command commuting with a lies among its first four powers. -/
private theorem orderOfTwoMore (live : a ◇ a ≠ G.e) (d : CommonDouble G)
    (only : OnlySquare G a) (many : twoMore G.names G.e a (a ◇ a) = true) :
    ∃ b, a ◇ b ≠ b ◇ a := by
  have fourth : (a ◇ a) ◇ (a ◇ a) = G.e := by
    apply Decidable.byContradiction
    intro h
    exact live (G.sameRight ((d _ _ h live).trans (G.left _).symm))
  have cube (x : A) (p : x ≠ G.e ∧ x ≠ a ∧ x ≠ a ◇ a) (comm : a ◇ x = x ◇ a) :
      x = a ◇ (a ◇ a) := by
    have long : x ◇ x ≠ G.e := fun h => p.2.2 ((only x h).resolve_left p.1)
    have sq : (a ◇ x) ◇ (a ◇ x) = G.e := by
      rw [G.assoc,← G.assoc x,← comm,G.assoc a x x,← G.assoc a a,d _ _ long live,fourth]
    have short := (only _ sq).resolve_right (fun h => p.2.1 (G.sameLeft h))
    apply G.sameLeft (a := a)
    rw [short,← G.assoc,fourth]
  obtain ⟨b,c,u,v,ne⟩ := (twoMoreIff _ _ _).mp many
  by_cases eq : a ◇ b = b ◇ a
  · exact ⟨c,fun h => ne ((cube c v h).trans (cube b u eq).symm)⟩
  exact ⟨b,eq⟩

/-- One pass through the doubles with the proposed reference, then
at most two scans using only equality of names. -/
private def scanAt (names : List A) (e : A) (square : A → A) (a : A) :=
  let j := square a
  (names.all fun t =>
    let u := square t
    if u = e then decide (t = e ∨ t = j) else decide (u = j)) &&
  twoMore names e a j

def inventoryAt (G : Arena A) (a : A) :=
  scanAt G.names G.e (fun t => G.mul t t) a

private theorem inventoryConditions (live : a ◇ a ≠ G.e) :
    inventoryAt G a = true ↔
      CommonDouble G ∧ OnlySquare G a ∧ twoMore G.names G.e a (a ◇ a) = true := by
  simp only [inventoryAt,scanAt,Bool.and_eq_true,List.all_eq_true]
  constructor
  · rintro ⟨pass,many⟩
    have same (x : A) (no : x ◇ x ≠ G.e) : x ◇ x = a ◇ a := by
      simpa only [ite_eq_right no,decide_eq_true_iff] using pass x (G.full x)
    refine ⟨fun x y h k => (same x h).trans (same y k).symm,?_,many⟩
    intro x h
    simpa only [ite_eq_left h,decide_eq_true_iff] using pass x (G.full x)
  rintro ⟨d,only,many⟩
  refine ⟨fun x _ => ?_,many⟩
  split
  next h => exact decide_eq_true (only x h)
  next h => exact decide_eq_true (d _ _ h live)

theorem inventoryAtIff (live : a ◇ a ≠ G.e) :
    inventoryAt G a = true ↔ selected G = true := by
  rw [inventoryConditions live,selectedIff]
  constructor
  · rintro ⟨d,only,many⟩
    obtain ⟨b,ne⟩ := orderOfTwoMore live d only many
    have t : Transport G := by
      apply (diagonalIff ne).mpr
      refine ⟨d,fun x y hx hy => ?_⟩
      rcases only x hx with rfl|rfl <;> rcases only y hy with rfl|rfl <;>
        simp only [G.left,G.right]
    have law := trackIff.mp t
    exact ⟨⟨a,b,ne⟩,law.signal ne,law.fine ne _ only⟩
  rintro ⟨⟨x,y,ne⟩,_,fine⟩
  have law := trackIff.mp fine.transport
  have d := ((diagonalIff ne).mp fine.transport).1
  refine ⟨d,?_,?_⟩
  · intro t sq
    exact (fine.uniqueReturn ne t sq).imp_right fun h => h.trans (d _ _ (law.active ne) live)
  apply Decidable.byContradiction
  intro no
  apply live
  apply (law.quietIff ne a).mp
  intro b
  exact Decidable.byContradiction fun h => no (twoMoreOfOrder h)

/-- On a supplied complete list of length n, at most 2n + 1 diagonal
products, O(n) equality checks and no mixed products. These costs exclude
obtaining the list, testing the Arena laws and implementing equality. -/
def inventoryFrom (names : List A) (e : A) (square : A → A) :=
  match names.find? (fun a => decide (square a ≠ e)) with
  | none => false
  | some a => scanAt names e square a

def inventory (G : Arena A) := inventoryFrom G.names G.e (fun t => G.mul t t)

theorem inventoryIff (G : Arena A) : inventory G = true ↔ selected G = true := by
  unfold inventory inventoryFrom
  split
  next no =>
    simp only [List.find?_eq_none,decide_eq_true_iff] at no
    constructor
    · intro h; contradiction
    intro h
    obtain ⟨⟨a,b,d⟩,_,fine⟩ := selectedIff.mp h
    exact False.elim (no a (G.full _) ((trackIff.mp fine.transport).active d))
  next a hit =>
    have test := List.find?_some hit
    exact inventoryAtIff (G := G) (a := a) (of_decide_eq_true test)

theorem inventoryFromIff (G : Arena A) :
    inventoryFrom G.names G.e (fun t => G.mul t t) = true ↔ selected G = true :=
  inventoryIff G

end

namespace FourCycle

/-- The four-cycle passes both double tests. A repeated name also
checks that counting list entries would give a false positive. -/
def G : Arena (Fin 4) where
  names := List.finRange 4 ++ [3]
  full x := List.mem_append_left _ (List.mem_finRange x)
  e := 0
  mul := (· + ·)
  left := by decide
  right := by decide
  assoc := by decide
  access := by
    intro i
    refine ⟨0 - i,?_⟩
    revert i
    decide

theorem control : CommonDouble G ∧ OnlySquare G 1 ∧ G.names.length = 5 ∧
    inventory G = false ∧ selected G = false := by
  unfold CommonDouble OnlySquare
  decide

end FourCycle

#print axioms inventoryAtIff
#print axioms inventoryIff
#print axioms inventoryFromIff
#print axioms FourCycle.G
#print axioms FourCycle.control
end OperationalNetwork.Actica

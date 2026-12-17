import ActicaOrder
set_option autoImplicit false

/-! A pair of noncommuting commands that reverse one another by
conjugation generates a copy of the eight-command witness. -/
namespace OperationalNetwork.Actica
open EchoGroup (ix iy)
variable {A : Type} {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul
local infixl:70 " ⋆ " => Witness.G.mul

structure Chart (G : Arena A) (a b : A) where
  map : EchoGroup.A → A
  one : map Witness.G.e = G.e
  first : map ix = a
  second : map iy = b
  link : ∀ x y, map (x ⋆ y) = G.mul (map x) (map y)
  injective : Function.Injective map

namespace Chart

variable (G a b) in
private def word : EchoGroup.A → A
  | (false,0) => G.e
  | (false,1) => a
  | (false,2) => b
  | (false,_) => a ◇ b
  | (true,0) => a ◇ a
  | (true,1) => a ◇ (a ◇ a)
  | (true,2) => a ◇ (a ◇ b)
  | (true,_) => b ◇ a

private theorem labels (x : EchoGroup.A) :
    x = EchoGroup.one ∨ x = EchoGroup.minus ∨ x = ix ∨ x = iy ∨
    x = EchoGroup.iz ∨ x = EchoGroup.nx ∨ x = EchoGroup.ny ∨ x = EchoGroup.nz := by
  simpa only [EchoGroup.labels,List.mem_cons,List.not_mem_nil,or_false] using EchoGroup.full x

/-- Left multiplication is preserved on a product if it is preserved
on both factors. Thus two generator equations suffice. -/
private theorem extend {f : EchoGroup.A → A} (unit : f Witness.G.e = G.e)
    (left : ∀ z, f (ix ⋆ z) = f ix ◇ f z)
    (right : ∀ z, f (iy ⋆ z) = f iy ◇ f z) :
    ∀ x y, f (x ⋆ y) = f x ◇ f y := by
  let P := fun x => ∀ y, f (x ⋆ y) = f x ◇ f y
  have mul {x y} (hx : P x) (hy : P y) : P (x ⋆ y) := by
    intro z
    unfold P at hx hy
    rw [Witness.G.assoc,hx,hy,hx,G.assoc]
  have sign := mul left left
  intro x
  rcases labels x with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · intro y
    change f (Witness.G.e ⋆ y) = f Witness.G.e ◇ f y
    rw [Witness.G.left,unit,G.left]
  · exact sign
  · exact left
  · exact right
  · exact mul left right
  · exact mul sign left
  · exact mul sign right
  · exact mul right left

private theorem product [DecidableEq A] (aba : a ◇ b ◇ a = b) (bab : b ◇ a ◇ b = a) :
    ∀ x y, word G a b (x ⋆ y) = word G a b x ◇ word G a b y := by
  have square : a ◇ a = b ◇ b := by
    calc
      a ◇ a = a ◇ (b ◇ a ◇ b) := congrArg (G.mul a) bab.symm
      _ = b ◇ b := by rw [← G.assoc,← G.assoc,aba]
  have twice (z : A) : a ◇ (a ◇ z) = b ◇ (b ◇ z) := by
    rw [← G.assoc,square,G.assoc]
  rw [G.assoc] at aba bab
  have swap : a ◇ (a ◇ (a ◇ b)) = b ◇ a := by rw [twice,bab]
  have fourth : a ◇ (a ◇ (a ◇ a)) = G.e := by
    apply G.sameRight (a := b)
    simp only [G.assoc,G.left]
    rw [swap,aba]
  have pass (z : A) : b ◇ (a ◇ (a ◇ z)) = a ◇ (a ◇ (b ◇ z)) := by
    rw [twice z,twice]
  apply extend rfl
  · intro z
    rcases labels z with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
    · exact (G.right a).symm
    · rfl
    · rfl
    · rfl
    · rfl
    · exact fourth.symm
    · exact swap.symm
    · exact aba.symm
  intro z
  rcases labels z with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact (G.right b).symm
  · exact (twice b).trans (congrArg (G.mul b) square.symm)
  · rfl
  · exact square
  · exact bab.symm
  · exact ((pass a).trans (congrArg (G.mul a) aba)).symm
  · change G.e = b ◇ (a ◇ (a ◇ b))
    rw [pass,← square,fourth]
  · exact twice a

/-- Any collision would be a stable loss. The finest such loss
identifies the two orders of the generators. -/
private theorem faithful {f : EchoGroup.A → A}
    (link : ∀ x y, f (x ⋆ y) = f x ◇ f y)
    (ne : f (ix ⋆ iy) ≠ f (iy ⋆ ix)) : Function.Injective f := by
  intro x y h
  by_cases eq : x = y
  · exact eq
  have loss : Loss Witness.G (fun u v => f u = f v) := {
    refl _ := rfl
    symm e := e.symm
    trans e d := e.trans d
    step t u v e := by rw [link,link,e]
    merges := ⟨x,y,eq,h⟩
  }
  exact False.elim (ne (Witness.finest _ loss _ _ rfl))

end Chart

def chart [DecidableEq A] (ne : a ◇ b ≠ b ◇ a)
    (aba : a ◇ b ◇ a = b) (bab : b ◇ a ◇ b = a) : Chart G a b where
  map := Chart.word G a b
  one := rfl
  first := rfl
  second := rfl
  link := Chart.product aba bab
  injective := Chart.faithful (Chart.product aba bab) ne

#print axioms chart
end OperationalNetwork.Actica

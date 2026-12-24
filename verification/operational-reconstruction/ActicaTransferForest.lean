import ActicaStockCircuit
set_option autoImplicit false

/-! The invisible channels form a directed multigraph after forgetting
orientation. In particular opposite channels are separate edges.
Flow differences are represented by two ordinary nonnegative flows. -/
namespace UHM.TransferForest
open StockCircuit
open OperationalNetwork.Inquiry.Waiting (Path)

abbrev Flow (d : Nat) := Fin d → Fin d → Nat
abbrev Mask (d : Nat) := Fin d → Fin d → Bool
variable {d : Nat} (H : Mask d)

def out (F : Flow d) (i : Fin d) := sum (F i)
def into (F : Flow d) (i : Fin d) := sum (fun j => F j i)

def Net (F G : Flow d) := ∀ i, out F i + into G i = out G i + into F i
def Seen (F G : Flow d) := ∀ i j, H i j = false → F i j = G i j

def other (i j x y : Fin d) := H x y && decide ((x,y) ≠ (i,j))
def link (i j x y : Fin d) := other H i j x y || other H i j y x

def bypass (i j : Fin d) :=
  ArrowCut.closure (link H i j) (List.finRange d) j i

def forest := decide (∀ i j, H i j = true → bypass H i j = false)

theorem path (i j : Fin d) :
    bypass H i j = true ↔ Path (fun x y => link H i j x y = true) j i :=
  ArrowCut.closureExact List.mem_finRange (fun _ _ => Iff.rfl) j i

def diff (F G : Flow d) : Flow d := fun i j => F i j - G i j

def oriented (F G : Flow d) : Flow d := fun i j => diff F G i j + diff G F j i

theorem circulation {F G : Flow d} (h : Net F G) :
    Balance (oriented F G) (fun _ => 0) := by
  have eq (i j : Fin d) : diff F G i j + G i j = diff G F i j + F i j := by
    unfold diff
    omega
  intro i
  have row := congrArg sum (funext (eq i))
  have col := congrArg sum (funext fun j => eq j i)
  rw [sumAdd,sumAdd] at row col
  have k := h i
  unfold out into at k
  unfold oriented
  rw [sumAdd,sumAdd,Nat.add_zero]
  omega

/-- Trim the path at the first visit to the destination. A return
cannot need the forward edge that is still being tested. -/
theorem detect {F G : Flow d} (h : Net F G) (e : Seen H F G)
    {i j : Fin d} (p : G i j < F i j) : bypass H i j = true := by
  have edge : 0 < oriented F G i j := by unfold oriented diff; omega
  have hidden (x y : Fin d) (ne : F x y ≠ G x y) : H x y = true := by
    cases b : H x y with
    | false => exact False.elim (ne (e x y b))
    | true => rfl
  have trim {x y : Fin d} (r : Path (fun a b => 0 < oriented F G a b) x y) :
      y = i → Path (fun a b => link H i j a b = true) x i := by
    induction r with
    | nil => rintro rfl; exact .nil
    | @cons a b c r _ ih =>
      intro last
      by_cases stop : a = i
      · rw [stop]; exact .nil
      apply Path.cons _ (ih last)
      clear ih last
      unfold oriented diff at r
      simp only [link,other,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq]
      by_cases pos : G a b < F a b
      · exact .inl ⟨hidden _ _ (Nat.ne_of_gt pos),fun h => stop (congrArg Prod.fst h)⟩
      right
      have rev : F b a < G b a := by
        rw [Nat.sub_eq_zero_of_le (Nat.le_of_not_gt pos),Nat.zero_add] at r
        exact Nat.lt_of_sub_pos r
      refine ⟨hidden _ _ (Nat.ne_of_lt rev),?_⟩
      intro k
      have bi := congrArg Prod.fst k
      have aj := congrArg Prod.snd k
      change b = i at bi
      change a = j at aj
      rw [bi,aj] at rev
      exact Nat.lt_asymm rev p
  exact (path H i j).mpr (trim (back (circulation h) edge) rfl)

theorem determines (ok : forest H = true) {F G : Flow d} (h : Net F G)
    (e : Seen H F G) : F = G := by
  have bound {U V : Flow d} (n : Net U V) (r : Seen H U V) (i j : Fin d) :
      U i j ≤ V i j := by
    apply Nat.le_of_not_gt
    intro p
    cases b : H i j with
    | false => exact (Nat.ne_of_gt p) (r i j b)
    | true =>
      have t := (of_decide_eq_true ok) i j b
      exact Bool.false_ne_true (t.symm.trans (detect H n r p))
  exact funext fun i => funext fun j => Nat.le_antisymm (bound h e i j)
    (bound (U := G) (V := F) (fun k => (h k).symm) (fun a b v => (e a b v).symm) i j)

end UHM.TransferForest

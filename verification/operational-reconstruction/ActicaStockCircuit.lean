import ActicaArrowCut
set_option autoImplicit false

/-! Flow measured over a period on a finite network. Nonnegative
losses are the only sinks. Every edge carrying positive flow must
belong to a circuit of edges carrying positive flow. -/
namespace UHM.StockCircuit
open OperationalNetwork.Inquiry.Waiting (Path)

variable {d : Nat}

def sum (f : Fin d → Nat) := ((List.finRange d).map f).sum

theorem sumZero (d : Nat) : sum (fun _ : Fin d => 0) = 0 := by
  unfold sum
  induction List.finRange d with
  | nil => rfl
  | cons _ _ ih => rw [List.map_cons,List.sum_cons,ih]

theorem sumAdd (f g : Fin d → Nat) :
    sum (fun i => f i + g i) = sum f + sum g := by
  unfold sum
  induction List.finRange d with
  | nil => rfl
  | cons _ _ ih =>
    simp only [List.map_cons,List.sum_cons,ih]
    omega

variable {x y : Fin d → Nat}

private theorem compareSums (le : ∀ i, x i ≤ y i) (l : List (Fin d)) :
    (l.map x).sum ≤ (l.map y).sum ∧
    ((l.map y).sum ≤ (l.map x).sum → ∀ i ∈ l, x i = y i) := by
  induction l with
  | nil => exact ⟨Nat.le_refl _,fun _ _ m => by contradiction⟩
  | cons a l ih =>
    simp only [List.map_cons,List.sum_cons]
    refine ⟨Nat.add_le_add (le a) ih.1,?_⟩
    intro h i m
    have := le a
    rcases List.mem_cons.mp m with rfl|mem
    · omega
    exact ih.2 (by omega) i mem

theorem sumMono (le : ∀ i, x i ≤ y i) : sum x ≤ sum y :=
  (compareSums le _).1

theorem totalExact (le : ∀ i, x i ≤ y i) (bound : sum y ≤ sum x) : x = y :=
  funext fun i => (compareSums le (List.finRange d)).2 bound i (List.mem_finRange i)

theorem transpose (F : Fin d → Fin d → Nat) :
    sum (fun i => sum (fun j => F j i)) = sum (fun i => sum (F i)) := by
  have swap (l : List (Fin d)) :
      sum (fun i => (l.map (fun j => F j i)).sum) = (l.map (fun i => sum (F i))).sum := by
    induction l with
    | nil => exact sumZero d
    | cons _ _ ih => simp only [List.map_cons,List.sum_cons,sumAdd,ih]
  exact swap (List.finRange d)

def Balance (F : Fin d → Fin d → Nat) (loss : Fin d → Nat) : Prop :=
  ∀ i, sum (fun j => F j i) = sum (F i) + loss i

variable {F : Fin d → Fin d → Nat} {loss : Fin d → Nat} {i j : Fin d}

theorem noLoss (h : Balance F loss) (i : Fin d) : loss i = 0 := by
  have le (k : Fin d) : sum (F k) ≤ sum (fun l => F l k) := by
    rw [h k]
    exact Nat.le_add_right _ _
  have eq := congrFun (totalExact le (Nat.le_of_eq (transpose F))) i
  rw [h i] at eq
  omega

/-- A forward closed set has no positive edge entering from outside.
Count each edge at its source and then at its destination. -/
theorem closedCut (h : Balance F loss) (mark : Fin d → Bool)
    (closed : ∀ a b, 0 < F a b → mark a = true → mark b = true)
    (e : 0 < F i j) (inside : mark j = true) : mark i = true := by
  let src := fun a b => if mark a then F a b else 0
  let dst := fun a b => if mark b then F a b else 0
  have le (a b : Fin d) : src a b ≤ dst a b := by
    by_cases positive : 0 < F a b
    · cases ha : mark a with
      | false => simp [src,ha]
      | true => simp [src,dst,ha,closed a b positive ha]
    have empty : F a b = 0 := by omega
    simp [src,dst,empty]
  have localSum (a : Fin d) : sum (fun b => dst b a) = sum (src a) := by
    cases ha : mark a with
    | false => simp only [dst,src,ha,Bool.false_eq_true,ite_false]
    | true => simp only [dst,src,ha,ite_true,h a,noLoss h a,Nat.add_zero]
  have total : sum (fun a => sum (dst a)) = sum (fun a => sum (src a)) := by
    rw [← transpose dst]
    exact congrArg sum (funext localSum)
  have rows := totalExact (fun a => sumMono (le a)) (Nat.le_of_eq total)
  have eq := congrFun (totalExact (le i) (Nat.le_of_eq (congrFun rows i).symm)) j
  cases hi : mark i with
  | true => rfl
  | false =>
    simp only [src,dst,hi,Bool.false_eq_true,ite_false,inside,ite_true] at eq
    omega

theorem back (h : Balance F loss) (e : 0 < F i j) :
    Path (fun a b => 0 < F a b) j i := by
  let adj := fun a b => decide (0 < F a b)
  let reach := ArrowCut.closure adj (List.finRange d)
  have spec : ArrowCut.Exact (fun a b => 0 < F a b) reach :=
    ArrowCut.closureExact List.mem_finRange (fun _ _ => ⟨of_decide_eq_true,decide_eq_true⟩)
  apply (spec j i).mp
  apply closedCut h (reach j) _ e ((spec j j).mpr .nil)
  intro a b edge mem
  exact (spec j b).mpr (((spec j a).mp mem).cat (.single edge))

/-- A return with at least one positive edge, including a self-loop. -/
theorem positiveBack (h : Balance F loss) (e : 0 < F i j) :
    ∃ k, 0 < F j k ∧ Path (fun a b => 0 < F a b) k i := by
  cases back h e with
  | nil => exact ⟨_,e,.nil⟩
  | cons first rest => exact ⟨_,first,rest⟩

end UHM.StockCircuit

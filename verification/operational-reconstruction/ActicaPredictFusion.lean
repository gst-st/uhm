import ActicaPredictPair
set_option autoImplicit false

/-! Finite prediction emerges along self-application at a reflecting
boundary. The two command senders and the detector stay fixed. -/
namespace UHM.PredictPair
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open ExistenceLaw (state tick)
variable {x : Nat × Nat}

theorem phase (x : Nat × Nat) (n : Nat) : Aligned (state source x n) ↔ Aligned x := by
  induction n with
  | zero => exact Iff.rfl
  | succ n ih => exact (aligned _ (state source x n)).trans ih

private theorem drop (m n i : Nat) (h : i ≤ m-n ∨ i ≤ 1) :
    reflect i ≤ m-(n+1) ∨ reflect i ≤ 1 := by
  cases i with
  | zero => exact .inr (Nat.le_refl _)
  | succ i =>
    change i ≤ m-(n+1) ∨ i ≤ 1
    omega

theorem approach (x : Nat × Nat) (n : Nat) :
    let z := state source x n
    z.1 ≠ z.2 → (z.1 ≤ x.1-n ∨ z.1 ≤ 1) ∧ (z.2 ≤ x.2-n ∨ z.2 ≤ 1) := by
  induction n with
  | zero => exact fun _ => ⟨.inl (Nat.le_refl _),.inl (Nat.le_refl _)⟩
  | succ n ih =>
    let y := state source x n
    change (act y y).1 ≠ (act y y).2 → _
    intro ne
    have before : y.1 ≠ y.2 := fun e => ne (congrArg (localStep (!together y)) e)
    obtain ⟨a,b⟩ := ih before
    have cmd : (!together y) = true := by simp only [together,decide_eq_false before,Bool.not_false]
    change ((act y y).1 ≤ _ ∨ (act y y).1 ≤ 1) ∧ ((act y y).2 ≤ _ ∨ (act y y).2 ≤ 1)
    rw [act,cmd]
    exact ⟨drop _ _ y.1 a,drop _ _ y.2 b⟩

theorem contact (x : Nat × Nat) (n : Nat) (h : max x.1 x.2 ≤ n) :
    (state source x n).1 = (state source x n).2 ↔ Aligned x := by
  rw [← phase x n]
  refine ⟨fun e => congrArg (· % 2) e,?_⟩
  intro eq
  apply Decidable.byContradiction
  intro ne
  obtain ⟨a,b⟩ := approach x n ne
  unfold Aligned at eq
  omega

theorem autonomous (x : Nat × Nat) (n : Nat) (h : max x.1 x.2 ≤ n) :
    let z := state source x n
    atWord lab z [] ≠ atWord lab z [true] ∧
    AccessProfile.Covers lab z [atWord lab z [],atWord lab z [true]] := by
  apply two
  by_cases e : x.1 % 2 = x.2 % 2
  · exact .inl ((contact x n h).mpr e)
  exact .inr (fun u => e ((phase x n).mp u))

theorem executed (x : Nat × Nat) (n : Nat) :
    ∃ p : List Bool, p.length = n ∧ run lab p x = state source x n := by
  induction n with
  | zero => exact ⟨[],rfl,rfl⟩
  | succ n ih =>
    obtain ⟨w,b,e⟩ := ih
    exact ⟨w ++ [!together (state source x n)],by rw [List.length_append,b]; rfl,
      by rw [append,e]; rfl⟩

def shift (x : Nat × Nat) (k : Nat) := (x.1+k,x.2+k)

theorem away (x : Nat × Nat) (n : Nat) : ∃ p, run lab p x = shift x n := by
  induction n with
  | zero => exact ⟨[],rfl⟩
  | succ n ih =>
    obtain ⟨p,e⟩ := ih
    exact ⟨p++[false],by rw [append,e]; rfl⟩

theorem protectedGap (gap : x.1 ≠ x.2) (w : List Bool) (n : Nat) (h : w.length ≤ n) :
    (run lab w (shift x n)).1 ≠ (run lab w (shift x n)).2 := by
  induction w generalizing n with
  | nil => exact fun e => gap (Nat.add_right_cancel (show x.1+n = x.2+n from e))
  | cons a w ih =>
    cases n with
    | zero => exact False.elim (Nat.not_succ_le_zero _ h)
    | succ n =>
      have b := Nat.le_of_succ_le_succ h
      cases a with
      | true => exact ih n b
      | false => exact ih (n+2) (Nat.le_trans b (Nat.le_add_right _ _))

/-- On a finite quotient a reachable coincidence would be reachable
by a short word. Translating both sites far enough makes this impossible. -/
theorem delayed (gap : x.1 ≠ x.2) (same : Aligned x) : ¬ PredictClosure.Finite lab x := by
  rintro ⟨xs,c⟩
  let y := shift x xs.length
  have eq : Aligned y := by
    simp only [Aligned,y,shift] at same ⊢
    omega
  obtain ⟨p,ep⟩ := away x xs.length
  let n := max y.1 y.2
  obtain ⟨q,_,hit⟩ := executed y n
  let T := ReachReturn.classes lab x
  have start : ReachReturn.Reach T (atWord lab x []) (atWord lab x p) :=
    ⟨p,ReachReturn.classRun _ _ [] p⟩
  have path : ReachReturn.Reach T (atWord lab x p) (atWord lab x (p++q)) :=
    ⟨q,ReachReturn.classRun _ _ p q⟩
  obtain ⟨v,b,e⟩ := ReachReturn.shortPath xs (fun z _ => Quotient.inductionOn z c) start path
  have tied := (AccessProfile.same lab x (p++v) (p++q)).mp
    ((ReachReturn.classRun _ _ p v).symm.trans e)
  rw [append,append,ep] at tied
  have visible : together (run lab v y) = together (run lab q y) :=
    congrArg Prod.snd (tied _ (.seed ()))
  rw [hit,together,together,decide_eq_true ((contact y n (Nat.le_refl _)).mpr eq)] at visible
  exact protectedGap gap v _ (Nat.le_of_lt b) (of_decide_eq_true visible)

theorem classification (x : Nat × Nat) : PredictClosure.Finite lab x ↔ Simple x := by
  refine ⟨?_,fun h => ⟨_,(two h).2⟩⟩
  intro fin
  by_cases eq : x.1 = x.2
  · exact .inl eq
  exact .inr (fun same => delayed eq same fin)

theorem irreversible (gap : x.1 ≠ x.2) (same : Aligned x) (n : Nat) (h : max x.1 x.2 ≤ n) :
    ¬ ∃ r, Equivalent lab (run lab r (state source x n)) x := by
  rintro ⟨r,e⟩
  obtain ⟨p,_,hit⟩ := executed x n
  have f : PredictClosure.Finite lab (run lab p x) := hit.symm ▸
    (show PredictClosure.Finite lab (state source x n) from ⟨_,(autonomous x n h).2⟩)
  apply PredictEntry.cost lab x p (delayed gap same) f
  refine ⟨r,(AccessProfile.same _ _ _ _).mpr ?_⟩
  rw [append,hit]
  exact e

end UHM.PredictPair

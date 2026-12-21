import ActicaCarrierNeed
set_option autoImplicit false

/-! A rank derived from the change in the two participating sites.
No conservation law, utility or ordering of edges is required. -/
namespace UHM.CarrierNeed

def scale (i : Nat) := 2^(i+1)-1
def weight : Slot → Nat
  | none => 0
  | some i => scale i

theorem positive (i : Nat) : 0 < scale i := by
  have h : 0 < 2^i := Nat.pow_pos (by decide)
  unfold scale
  rw [Nat.pow_succ]
  omega

theorem successor (i : Nat) : scale (i+1) = scale i + scale i + 1 := by
  have h : 0 < 2^(i+1) := Nat.pow_pos (by decide)
  unfold scale
  rw [Nat.pow_succ 2 (i+1)]
  omega

theorem least (w : Slot → Nat) (zero : w none = 0)
    (increases : ∀ a b c d, Contact (fun i j => j ≤ i) Eq a b c d →
      w a + w b < w c + w d) (x : Slot) : weight x ≤ w x := by
  cases x with
  | none => exact Nat.zero_le _
  | some i =>
    have := minimal_weight w zero (fun j => increases _ _ _ _ (.write (x := j) rfl))
      (fun j => increases _ _ _ _ (.join (Nat.le_refl j) (Nat.le_refl j))) i
    change 2^(i+1)-1 ≤ _
    omega

variable {F W : Table} {V : Type} {E : V → V → Prop}
  {p q : V → Slot} {n : Nat}

theorem gain (law : UnitLaw F) {a b c d}
    (e : Contact F W a b c d) : weight a + weight b < weight c + weight d := by
  cases e with
  | @write x y _ =>
    exact Nat.add_lt_add_left (positive y) _
  | @join x y f g =>
    obtain rfl := Nat.le_antisymm ((law _ _).mp f) ((law _ _).mp g)
    simp only [weight,successor,Nat.add_zero]
    exact Nat.lt_succ_self _

def sum (xs : List V) (f : V → Nat) := (xs.map f).sum

private theorem perm {xs ys : List V} (p : xs.Perm ys) (f : V → Nat) :
    sum xs f = sum ys f := by
  induction p with
  | nil => rfl
  | cons _ _ ih =>
    simp only [sum,List.map_cons,List.sum_cons] at ih ⊢
    rw [ih]
  | swap =>
    simp only [sum,List.map_cons,List.sum_cons]
    omega
  | trans _ _ ih ik => exact ih.trans ik

private theorem expose {i : V} {xs : List V} (mem : i ∈ xs) :
    ∃ ys, xs.Perm (i :: ys) := by
  induction xs with
  | nil => contradiction
  | cons a xs ih =>
    rcases List.mem_cons.mp mem with rfl|inside
    · exact ⟨_,List.Perm.refl _⟩
    obtain ⟨ys,v⟩ := ih inside
    exact ⟨a::ys,(List.Perm.cons _ v).trans (List.Perm.swap _ _ _)⟩

variable (xs : List V) (nd : xs.Nodup) (full : ∀ i, i ∈ xs)
include nd full

theorem lift {i j : V} (ne : i ≠ j) (f g : V → Nat)
    (same : ∀ k, k ≠ i → k ≠ j → g k = f k)
    (pair : f i + f j < g i + g j) : sum xs f < sum xs g := by
  obtain ⟨ys,p⟩ := expose (full i)
  have hj : j ∈ ys := (List.mem_cons.mp (p.mem_iff.mp (full j))).resolve_left (Ne.symm ne)
  obtain ⟨zs,v⟩ := expose hj
  have view := p.trans (List.Perm.cons i v)
  have uniq := List.nodup_cons.mp (view.nodup_iff.mp nd)
  have rest : zs.map g = zs.map f := by
    apply List.map_congr_left
    intro k hk
    apply same
    · intro eq
      subst k
      exact uniq.1 (List.mem_cons_of_mem _ hk)
    intro eq
    subst k
    exact (List.nodup_cons.mp uniq.2).1 hk
  rw [perm view,perm view g]
  simp only [sum,List.map_cons,List.sum_cons,rest]
  omega

theorem forced (law : UnitLaw F) (path : Walk E F W p n q) :
    sum xs (fun k => weight (p k)) + n ≤ sum xs (fun k => weight (q k)) := by
  induction path with
  | nil => exact Nat.le_refl _
  | @next n q r _ e ih =>
    obtain ⟨i,j,ne,_,h,fixed⟩ := e
    have growth := lift xs nd full ne (fun k => weight (q k)) (fun k => weight (r k))
      (fun k ki kj => congrArg weight (fixed k ki kj)) (gain law h)
    exact Nat.succ_le_of_lt (Nat.lt_of_le_of_lt ih growth)

omit nd full in
theorem limit (f : V → Nat) (k : Nat) (h : ∀ i, f i ≤ k) :
    sum xs f ≤ xs.length * k := by
  induction xs with
  | nil => exact Nat.zero_le _
  | cons a xs ih =>
    simp only [sum,List.map_cons,List.sum_cons,List.length_cons,Nat.succ_mul] at ih ⊢
    have := h a
    omega

theorem capacity (law : UnitLaw F) (path : Walk E F W p n q) (B : Nat)
    (bound : ∀ v i, q v = some i → i ≤ B) :
    sum xs (fun k => weight (p k)) + n ≤ xs.length * scale B := by
  apply Nat.le_trans (forced xs nd full law path)
  apply limit
  intro v
  cases h : q v with
  | none => exact Nat.zero_le _
  | some i =>
    exact Nat.sub_le_sub_right
      (Nat.pow_le_pow_right (by decide : 0 < 2) (Nat.succ_le_succ (bound v i h))) 1

/-- Actual disablement of all further writes, regardless of the firing law. -/
theorem dries (path : Walk E F (fun _ _ => False) p n q) :
    n ≤ xs.length := by
  let vacant (u : Slot) := u.isNone.toNat
  have delta {a b c d : Slot} (h : Contact F (fun _ _ => False) a b c d) :
      vacant a + vacant b < vacant c + vacant d := by
    cases h with
    | write e => exact False.elim e
    | join _ _ => exact Nat.zero_lt_one
  have h : n ≤ sum xs (fun v => vacant (q v)) := by
    induction path with
    | nil => exact Nat.zero_le _
    | @next n q r _ e ih =>
      obtain ⟨i,j,ne,_,h,fixed⟩ := e
      apply Nat.lt_of_le_of_lt ih
      apply lift xs nd full ne _ _ (fun k ki kj => congrArg vacant (fixed k ki kj))
      exact delta h
  have l := limit xs (fun v => vacant (q v)) 1 (fun v => by
    cases q v <;> exact of_decide_eq_true rfl)
  rw [Nat.mul_one] at l
  exact Nat.le_trans h l

end UHM.CarrierNeed

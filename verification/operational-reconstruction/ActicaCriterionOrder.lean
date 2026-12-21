import ActicaCriterionGate
set_option autoImplicit false

namespace UHM.Criterion

def favors (r : Book) := ∀ p q, can r (p+1) q → can r p (q+1)

def mirror (r : Book) := r.map Prod.swap

theorem swap (r : Book) (x y : Nat) : can (mirror r) x y ↔ can r y x := by
  constructor
  · rintro ⟨e,mem,a,b⟩
    obtain ⟨f,inside,rfl⟩ := List.mem_map.mp mem
    exact ⟨f,inside,b,a⟩
  rintro ⟨f,inside,a,b⟩
  exact ⟨f.swap,List.mem_map.mpr ⟨_,inside,rfl⟩,b,a⟩

theorem twice (r : Book) : mirror (mirror r) = r := by
  induction r with
  | nil => rfl
  | cons p t ih =>
    change p :: mirror (mirror t) = p :: t
    rw [ih]

theorem unit (r : Book) : favors r ↔ atLeast r (0,1) (1,0) := by
  unfold favors atLeast
  simp only [Nat.zero_add,Nat.one_add]

theorem shift (r : Book) :
    favors r ↔ ∀ e ∈ r, 0 < e.1 → can r (e.1-1) (e.2+1) := by
  constructor
  · intro h e mem pos
    exact h _ _ ⟨e,mem,by omega,Nat.le_refl _⟩
  rintro test p q ⟨e,mem,a,b⟩
  exact mono (test e mem (by omega)) (by omega) (by omega)

/-- Check every required replacement against a single actual record. -/
def leans (r : Book) : Bool :=
  r.all fun e => e.1 == 0 ||
    r.any fun f => decide (e.1-1 ≤ f.1) && decide (e.2+1 ≤ f.2)

theorem executable (r : Book) : leans r = true ↔ favors r := by
  rw [leans,List.all_eq_true,shift]
  simp only [Bool.or_eq_true,beq_iff_eq,List.any_eq_true,Bool.and_eq_true,
    decide_eq_true_eq]
  constructor
  · intro test e mem pos
    rcases test _ mem with z|h
    · exact False.elim (Nat.ne_of_gt pos z)
    exact h
  intro check e mem
  rcases Nat.eq_zero_or_pos e.1 with z|pos
  · exact .inl z
  exact .inr (check e mem pos)

/-- Transfer also holds for requirements never used to set the criterion. -/
theorem transfer {r : Book} (h : favors r) (k p q : Nat) :
    can r (p+k) q → can r p (q+k) := by
  induction k generalizing q with
  | zero => exact fun e => e
  | succ k ih =>
    intro e
    rw [show q+(k+1) = (q+1)+k by omega]
    exact ih (q+1) (h _ _ e)

def valid : Book → Prop
  | [] => True
  | e :: r => e.1 + e.2 = r.length ∧ valid r

theorem mirrored {r : Book} (ok : valid r) : valid (mirror r) := by
  induction r with
  | nil => trivial
  | cons e t ih =>
    rw [valid] at ok
    change valid (e.swap :: mirror t)
    rw [valid]
    exact ⟨(Nat.add_comm _ _).trans (ok.1.trans (by rw [mirror,List.length_map])),ih ok.2⟩

theorem earlier {r : Book} (ok : valid r) (e : Nat × Nat) (mem : e ∈ r) :
    e.1 + e.2 < r.length := by
  induction r with
  | nil => exact False.elim (List.not_mem_nil mem)
  | cons a t ih =>
    rw [valid] at ok
    rw [List.length_cons]
    rcases List.mem_cons.mp mem with rfl|m
    · exact Nat.lt_succ_of_le (Nat.le_of_eq ok.1)
    exact Nat.lt_succ_of_lt (ih ok.2 m)

theorem suffix (extra : Book) {r : Book} (h : valid (extra ++ r)) : valid r := by
  induction extra with
  | nil => exact h
  | cons a t ih =>
    rw [List.cons_append,valid] at h
    exact ih h.2

end UHM.Criterion

import ActicaCriterionOrder
set_option autoImplicit false

namespace UHM.Criterion

private theorem ceiling (r : Book) : ∃ n, ¬ can r n 0 := by
  induction r with
  | nil => exact ⟨0,fun ⟨_,mem,_⟩ => List.not_mem_nil mem⟩
  | cons e t ih =>
    obtain ⟨n,no⟩ := ih
    refine ⟨max n (e.1+1),?_⟩
    rintro ⟨f,mem,hi,lo⟩
    rcases List.mem_cons.mp mem with rfl|inside
    · omega
    exact no ⟨f,inside,by omega,lo⟩

/-- An available requirement cannot be replaced by its own successor
in every context. Iteration would exceed the finite book. This also
detects the empty book, in which every replacement is vacuous. -/
theorem recover_can (r : Book) (p q : Nat) :
    can r p q ↔ ¬ atLeast r (p+1,q) (p,q) := by
  constructor
  · intro yes higher
    have climb (k : Nat) : can r (p+k) q := by
      induction k with
      | zero => exact yes
      | succ k ih =>
        rw [show p+(k+1) = p+1+k by omega]
        exact higher k 0 ih
    obtain ⟨n,no⟩ := ceiling r
    exact no (mono (climb n) (by omega) (Nat.zero_le _))
  intro notHigher
  letI : Decidable (can r p q) := by unfold can; infer_instance
  by_cases yes : can r p q
  · exact yes
  exact False.elim (notHigher fun i j h =>
    False.elim (yes (mono h (Nat.le_add_right p i) (Nat.le_add_right q j))))

theorem same_order (r s : Book) :
    (∀ u v, atLeast r u v ↔ atLeast s u v) ↔ (∀ p q, can r p q ↔ can s p q) := by
  constructor
  · intro agree p q
    rw [recover_can,recover_can,agree]
  intro agree u v
  exact ⟨fun h p q a => (agree _ _).mp (h p q ((agree _ _).mpr a)),
    fun h p q a => (agree _ _).mpr (h p q ((agree _ _).mp a))⟩

/-- Each row of r must fit a single row of s, including both coordinates. -/
def covers (s r : Book) := ∀ e ∈ r, can s e.1 e.2

theorem covers_iff (s r : Book) :
    covers s r ↔ ∀ p q, can r p q → can s p q := by
  constructor
  · rintro h p q ⟨e,mem,a,b⟩
    exact mono (h e mem) a b
  exact fun h e mem => h _ _ ⟨e,mem,Nat.le_refl _,Nat.le_refl _⟩

theorem compression (r s : Book) :
    (∀ p q, can r p q ↔ can s p q) ↔ covers s r ∧ covers r s := by
  rw [covers_iff,covers_iff]
  exact ⟨fun h => ⟨fun p q => (h p q).mp,fun p q => (h p q).mpr⟩,
    fun h p q => ⟨h.1 p q,h.2 p q⟩⟩

theorem order_compression (r s : Book) :
    (∀ u v, atLeast r u v ↔ atLeast s u v) ↔ covers s r ∧ covers r s :=
  (same_order r s).trans (compression r s)

/-- A pair of upper bounds can replace the book exactly when it was
itself observed in one episode. -/
theorem joint_max {r : Book} {x y : Nat} (cap : ∀ e ∈ r, e.1 ≤ x ∧ e.2 ≤ y) :
    (∀ p q, can r p q ↔ can [(x,y)] p q) ↔ (x,y) ∈ r := by
  rw [compression]
  constructor
  · intro h
    obtain ⟨e,mem,a,b⟩ := h.2 (x,y) List.mem_cons_self
    have eq := Prod.ext (Nat.le_antisymm (cap e mem).1 a)
      (Nat.le_antisymm (cap e mem).2 b)
    exact eq ▸ mem
  intro inside
  refine ⟨fun e mem => ⟨_,List.mem_cons_self,cap e mem⟩,?_⟩
  intro e mem
  obtain rfl := List.mem_singleton.mp mem
  exact ⟨_,inside,Nat.le_refl _,Nat.le_refl _⟩

/-- Even both full marginal multisets and the latest row agree.
The second history admits (2,1) but fails its exchange for (1,2). -/
theorem marginal_counterexample :
    let r : Book := [(0,4),(1,2),(2,0),(0,1),(0,0)]
    let s : Book := [(0,4),(2,1),(0,2),(1,0),(0,0)]
    valid r ∧ valid s ∧ r.head? = s.head? ∧
      (r.map Prod.fst).Perm (s.map Prod.fst) ∧
      (r.map Prod.snd).Perm (s.map Prod.snd) ∧
      can r 1 2 ∧ can s 2 1 ∧ ¬ can s 1 2 ∧ favors r ∧ ¬ favors s := by
  intro r s
  refine ⟨?_,?_,rfl,?_,?_,?_,?_,?_,(executable r).mp rfl,fun h => ?_⟩
  · simp [r,valid]
  · simp [s,valid]
  · exact .cons 0 (.trans (.swap 2 1 [0,0]) (.cons 2 (.swap 0 1 [0])))
  · exact .cons 4 (.trans (.cons 2 (.swap 1 0 [0])) (.swap 1 2 [0,0]))
  · exact ⟨(1,2),by simp [r],Nat.le_refl _,Nat.le_refl _⟩
  · exact ⟨(2,1),by simp [s],Nat.le_refl _,Nat.le_refl _⟩
  · simp [s,can]
  exact Bool.false_ne_true ((executable s).mpr h)

end UHM.Criterion

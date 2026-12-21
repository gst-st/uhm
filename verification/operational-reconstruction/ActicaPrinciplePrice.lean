import ActicaPrincipleLaw
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- For a triangular region of capacities every exact test book must
realize each price, but the particular way of paying it is immaterial. -/
theorem price_spectrum {r w : Book} {m : Nat} (shape : plane r m) :
    ExactOn w r ↔ ∀ k ≤ m, ∃ z ∈ w, 2*z.1+z.2 = k := by
  constructor
  · intro exactOn k le
    by_cases h : ∃ z ∈ w, 2*z.1+z.2 = k
    · exact h
    have rel : law w r (0,m-k+1) (0,m-k) := by
      intro z mem yes
      have neq : 2*z.1+z.2 ≠ k := fun eq => h ⟨z,mem,eq⟩
      have bound := (shape _ _).mp yes
      apply (shape _ _).mpr
      dsimp only at bound ⊢
      omega
    have impossible := (slope shape _ _).mp ((exactOn _ _).mp rel)
    dsimp only at impossible
    omega
  intro tests u v
  refine ⟨fun rel => (slope shape u v).mpr ?_,restrict⟩
  rcases Nat.lt_or_ge m (2*v.1+v.2) with high|low
  · exact .inl high
  obtain ⟨z,mem,cost⟩ := tests (m-(2*v.1+v.2)) (Nat.sub_le _ _)
  have := (shape _ _).mp (rel z mem ((shape _ _).mpr (by omega)))
  exact .inr (by omega)

private def passed (w r : Book) (p q : Nat) : Book :=
  w.filter (fun z => by
    letI : Decidable (can r (p+z.1) (q+z.2)) := by unfold can; infer_instance
    exact decide (can r (p+z.1) (q+z.2)))

private theorem passed_iff {w r : Book} {p q : Nat} {z : Nat × Nat} :
    z ∈ passed w r p q ↔ z ∈ w ∧ can r (p+z.1) (q+z.2) := by
  simp only [passed,List.mem_filter,decide_eq_true_eq]

private theorem drop {w r : Book} {x y p q : Nat} (h : ExactOn w r)
    (left : p ≤ x) (right : q ≤ y) (diff : ¬ atLeast r (x,y) (p,q)) :
    (passed w r x y).length < (passed w r p q).length := by
  have sub : (passed w r x y).Sublist (passed w r p q) := by
    have eq : passed (passed w r p q) r x y = passed w r x y := by
      unfold passed
      rw [List.filter_filter]
      apply List.filter_congr
      intro z _
      letI : Decidable (can r (x+z.1) (y+z.2)) := by unfold can; infer_instance
      by_cases ok : can r (x+z.1) (y+z.2)
      · have yes : can r (p+z.1) (q+z.2) := mono ok (by omega) (by omega)
        simp [ok,yes]
      simp [ok]
    rw [← eq]
    exact List.filter_sublist
  apply Nat.lt_of_not_ge
  intro ge
  apply diff
  apply (h _ _).mp
  intro z mem yes
  have hit : z ∈ passed w r p q := passed_iff.mpr ⟨mem,yes⟩
  rw [← sub.eq_of_length_le ge] at hit
  exact (passed_iff.mp hit).2

/-- Along a path of unit increments, every step from an available
requirement loses a test. Include the final step out of the endpoint. -/
theorem chain_bound {w r : Book} {x y : Nat} (h : ExactOn w r) (yes : can r x y) :
    x+y+1 ≤ w.length := by
  have left (p : Nat) (le : p ≤ x) :
      p+(passed w r p 0).length ≤ w.length := by
    induction p with
    | zero => rw [Nat.zero_add]; exact List.length_filter_le _ _
    | succ p ih =>
      have a := Nat.le_of_succ_le le
      have b := drop (x:=p+1) h (Nat.le_succ p) (Nat.le_refl 0)
        ((recover_can r p 0).mp (mono yes a (Nat.zero_le _)))
      have := ih a
      omega
  have right (q : Nat) (le : q ≤ y) :
      x+q+(passed w r x q).length ≤ w.length := by
    induction q with
    | zero => exact left x (Nat.le_refl _)
    | succ q ih =>
      have a := Nat.le_of_succ_le le
      have diff : ¬ atLeast r (x,q+1) (x,q) := by
        intro rel
        apply (recover_can (mirror r) q x).mp
          ((swap r q x).mpr (mono yes (Nat.le_refl _) a))
        exact fun i j ok => (swap _ _ _).mpr (rel j i ((swap _ _ _).mp ok))
      have b := drop (y:=q+1) h (Nat.le_refl x) (Nat.le_succ q) diff
      have := ih a
      omega
  have strict := drop h (Nat.le_succ x) (Nat.le_refl y) ((recover_can r x y).mp yes)
  have := right y (Nat.le_refl _)
  omega

theorem history_bound {r w : Book} (ok : valid r) (h : ExactOn w r) :
    r.length ≤ w.length := by
  cases r with
  | nil => exact Nat.zero_le _
  | cons e t =>
    have enough : can (e::t) e.1 e.2 :=
      ⟨e,List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩
    have sum : e.1+e.2 = t.length := ok.1
    rw [List.length_cons,← sum]
    exact chain_bound h enough

/-- No bounded number of explicit tests remains exact on this orbit. -/
theorem orbit_bound (w : Book) (n : Nat) (small : w.length < n) :
    ¬ ExactOn w (orbit n) := by
  intro h
  have bound := history_bound (alive n).1 h
  rw [(alive n).2] at bound
  exact Nat.not_le_of_gt small bound

theorem price_minimum {r : Book} {m : Nat} (shape : plane r m) :
    (∀ w, ExactOn w r → m+1 ≤ w.length) ∧
    ∃ w, ExactOn w r ∧ w.length = m+1 := by
  constructor
  · intro w exactOn
    simpa only [Nat.zero_add] using chain_bound exactOn ((shape 0 m).mpr (by omega))
  refine ⟨(List.range (m+1)).map (fun k => (0,k)),(price_spectrum shape).mpr ?_,by simp⟩
  intro k le
  exact ⟨(0,k),List.mem_map.mpr ⟨k,List.mem_range.mpr (Nat.lt_succ_of_le le),rfl⟩,
    Nat.zero_add k⟩

private theorem distinct_bound {a b : Book}
    (nd : a.Nodup) (sub : a ⊆ b) : a.length ≤ b.length := by
  induction a generalizing b with
  | nil => exact Nat.zero_le _
  | cons x t ih =>
    have inside : x ∈ b := sub List.mem_cons_self
    obtain ⟨l,r,eq⟩ := List.mem_iff_append.mp inside
    subst b
    have tail := List.nodup_cons.mp nd
    have rest : t ⊆ l ++ r := by
      intro y hy
      have mem := sub (List.mem_cons_of_mem _ hy)
      rw [List.mem_append,List.mem_cons] at mem
      exact List.mem_append.mpr (mem.imp_right (fun h =>
        h.resolve_left (fun eq => tail.1 (eq ▸ hy))))
    have count := ih tail.2 rest
    simp only [List.length_append,List.length_cons] at count ⊢
    omega

private theorem mandatory {w r : Book} (h : ExactOn w r)
    (u v z : Nat × Nat) (single : ∀ i j,
      (can r (v.1+i) (v.2+j) ∧ ¬ can r (u.1+i) (u.2+j)) ↔ i=z.1 ∧ j=z.2) :
    z ∈ w := by
  by_cases yes : z ∈ w
  · exact yes
  have rel : law w r u v := by
    intro e mem ok
    letI : Decidable (can r (u.1+e.1) (u.2+e.2)) := by unfold can; infer_instance
    by_cases good : can r (u.1+e.1) (u.2+e.2)
    · exact good
    have same := (single _ _).mp ⟨ok,good⟩
    have eq : e = z := Prod.ext same.1 same.2
    exact False.elim (yes (eq ▸ mem))
  have both := (single z.1 z.2).mpr ⟨rfl,rfl⟩
  exact False.elim (both.2 ((h _ _).mp rel _ _ both.1))

/-- The lower bound is not generally attained. The unique minimal
support in this example has five contexts for four records. -/
theorem strict_example :
    let r : Book := [(1,2),(2,0),(0,1),(0,0)]
    let s : Book := [(0,0),(0,1),(0,2),(1,0),(1,1)]
    valid r ∧ ExactOn s r ∧ ∀ w, ExactOn w r → s ⊆ w ∧ r.length < w.length := by
  intro r s
  have shape (i j : Nat) : can r i j ↔ (i ≤ 1 ∧ j ≤ 2) ∨ (i ≤ 2 ∧ j = 0) := by
    simp [r,can]
    constructor
    · rintro (a|b|c|d)
      · exact .inl a
      · exact .inr b
      · exact .inl ⟨by omega,by omega⟩
      exact .inl ⟨by omega,by omega⟩
    exact fun h => h.imp_right Or.inl
  refine ⟨by simp [r,valid],?_,?_⟩
  · intro u v
    refine ⟨?_,restrict⟩
    intro rel i j ok
    have first (jlt : j ≤ 2) : (0,j) ∈ s := by
      rcases (show j = 0 ∨ j = 1 ∨ j = 2 by omega) with rfl|rfl|rfl <;> simp [s]
    have second (jlt : j ≤ 1) : (1,j) ∈ s := by
      rcases (show j = 0 ∨ j = 1 by omega) with rfl|rfl <;> simp [s]
    by_cases mem : (i,j) ∈ s
    · exact rel (i,j) mem ok
    have zero : v.1 = 0 ∧ v.2 = 0 := by
      have yes := (shape _ _).mp ok
      have nz : i ≠ 0 := fun eq => mem (eq.symm ▸ first (by omega))
      have one (eq : i = 1) : 1 < j :=
        Nat.lt_of_not_ge (fun le => mem (eq.symm ▸ second le))
      rcases Nat.eq_or_lt_of_le (Nat.one_le_iff_ne_zero.mpr nz) with eq|gt
      · have := one eq.symm
        clear one
        exact ⟨by omega,by omega⟩
      clear one
      exact ⟨by omega,by omega⟩
    have top := (shape _ _).mp
      (rel (0,2) (by simp [s]) ((shape _ _).mpr (.inl ⟨by dsimp only; omega,by dsimp only; omega⟩)))
    have side := (shape _ _).mp
      (rel (1,1) (by simp [s]) ((shape _ _).mpr (.inl ⟨by dsimp only; omega,by dsimp only; omega⟩)))
    dsimp only at top side
    have eq : u = v := Prod.ext (by omega) (by omega)
    exact eq.symm ▸ ok
  intro w h
  have outside (x y : Nat) (n : ¬ ((x ≤ 1 ∧ y ≤ 2) ∨ (x ≤ 2 ∧ y = 0))) :
      (1 < x ∨ 2 < y) ∧ (2 < x ∨ 0 < y) := by
    constructor
    · rcases Nat.lt_or_ge 1 x with lt|le
      · exact .inl lt
      exact .inr (Nat.lt_of_not_ge (fun small => n (.inl ⟨le,small⟩)))
    rcases Nat.lt_or_ge 2 x with lt|le
    · exact .inl lt
    exact .inr (Nat.pos_of_ne_zero (fun eq => n (.inr ⟨le,eq⟩)))
  have sub : s ⊆ w := by
    intro z mem
    simp [s] at mem
    rcases mem with rfl|rfl|rfl|rfl|rfl
    case' inl => apply mandatory h (3,0) (1,2)
    case' inr.inl => apply mandatory h (0,2) (1,1)
    case' inr.inr.inl => apply mandatory h (0,1) (1,0)
    case' inr.inr.inr.inl => apply mandatory h (1,2) (0,2)
    case' inr.inr.inr.inr => apply mandatory h (1,0) (0,1)
    all_goals
      intro i j
      simp only [shape]
      constructor
      · rintro ⟨yes,no⟩
        have := outside _ _ no
        clear no
        constructor <;> omega
      · rintro ⟨rfl,rfl⟩
        decide
  have nd : s.Nodup := by simp [s]
  exact ⟨sub,Nat.lt_of_lt_of_le (show r.length < s.length by simp [r,s])
    (distinct_bound nd sub)⟩

end UHM.Principle

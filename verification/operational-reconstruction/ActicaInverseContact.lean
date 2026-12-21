import ActicaProductMixer
import ActicaParityCycle
set_option autoImplicit false

/-! Inverse question for a specified joint table on a fixed cut.
A positive two-level weight has an independent origin precisely when
the interaction pulls its level sets back to unions of parallel lines.
No sorting of populations or additional hidden reservoir. -/
namespace UHM.ContactOrigin
open ProductMixer FibreCost EntropyLedger

variable {X Y : Type} {xs : List X} {ys : List Y}

def pulled (D : Shuffle (X × Y)) (w : X → Y → Nat) (x : X) (y : Y) :=
  w (D.run (x,y)).1 (D.run (x,y)).2

theorem inverse (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys)
    (D : Shuffle (X × Y)) (w : X → Y → Nat) :
    (∃ u, Independent xs ys u ∧ advance D u = w) ↔ RankAtMostOne (pulled D w) := by
  constructor
  · rintro ⟨u,h,rfl⟩
    have eq : pulled D (advance D u) = u := funext fun x => funext fun y => carried D u x y
    rw [eq]
    exact (rank_iff fullX fullY).mp h
  intro h
  refine ⟨_,h.independent,?_⟩
  funext x y
  unfold advance pulled
  change w (D.run (D.undo (x,y))).1 (D.run (D.undo (x,y))).2 = _
  rw [D.right]

def Parallel (u : X → Y → Nat) :=
  (∀ x y z, u x y = u x z) ∨ (∀ x i y, u x y = u i y)

private theorem ratio {a b c d : Nat} (pa : 0 < a) (pb : 0 < b) (diff : a ≠ b)
    (c' : c = a ∨ c = b) (d' : d = a ∨ d = b) (eq : a*d = b*c) : a = c := by
  rcases c' with rfl|rfl
  · rfl
  rcases d' with rfl|rfl
  · rcases Nat.lt_or_gt_of_ne diff with h|h
    · exact False.elim (Nat.ne_of_lt (Nat.mul_self_lt_mul_self h) eq)
    exact False.elim (Nat.ne_of_lt (Nat.mul_self_lt_mul_self h) eq.symm)
  exact Nat.mul_right_cancel pb eq

theorem twoLevels {u : X → Y → Nat} {a b : Nat} (pa : 0 < a) (pb : 0 < b)
    (two : ∀ x y, u x y = a ∨ u x y = b) (x : X) (y : Y) (fullY : ∀ z, z ∈ ys) :
    RankAtMostOne u ↔ Parallel u := by
  have positive (i j) : 0 < u i j := (two i j).elim (fun e => e.symm ▸ pa) (fun e => e.symm ▸ pb)
  constructor
  · intro rank
    cases found : ys.find? (fun z => decide (u x y ≠ u x z)) with
    | none =>
      left
      have fixed (z) : u x z = u x y := by
        have h := List.find?_eq_none.mp found z (fullY z)
        apply Eq.symm
        exact Decidable.byContradiction fun ne => h (decide_eq_true ne)
      intro i j k
      apply Nat.mul_left_cancel (positive x y)
      have h := rank x i k j
      rw [fixed k,fixed j] at h
      exact h
    | some z =>
      right
      have hit := List.find?_some found
      have ne : u x y ≠ u x z := of_decide_eq_true hit
      have levels (i j) : u i j = u x y ∨ u i j = u x z := by
        rcases two x y with h|h <;> rcases two x z with k|k <;>
          rw [h,k] at ne ⊢
        · exact False.elim (ne rfl)
        · exact two i j
        · exact (two i j).symm
        exact False.elim (ne rfl)
      have same (i) : u x y = u i y :=
        ratio (positive x y) (positive x z) ne (levels i y) (levels i z) (rank x i y z)
      have row (i j) : u i j = u x j := by
        apply Nat.mul_left_cancel (positive x y)
        have h := rank x i y j
        rw [← same i,Nat.mul_comm (u x j)] at h
        exact h
      exact fun i k j => (row i j).trans (row k j).symm
  rintro (r|c) i j k l
  · rw [r i k l,r j k l]
  rw [c i j k,c i j l,Nat.mul_comm]

theorem test (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys)
    (D : Shuffle (X × Y)) (w : X → Y → Nat) (x : X) (y : Y)
    {a b : Nat} (pa : 0 < a) (pb : 0 < b) (two : ∀ i j, w i j = a ∨ w i j = b) :
    (∃ u, Independent xs ys u ∧ advance D u = w) ↔ Parallel (pulled D w) :=
  (inverse fullX fullY D w).trans (twoLevels pa pb (fun _ _ => two _ _) x y fullY)

/-- A single exceptional cell among positive equal counts excludes
every reversible explanation on this same closed product. -/
theorem isolated [DecidableEq X] [DecidableEq Y] (fullX : ∀ x, x ∈ xs) (fullY : ∀ y, y ∈ ys)
    (nx : ∀ i : X, ∃ j, i ≠ j) (ny : ∀ i : Y, ∃ j, i ≠ j)
    (w : X → Y → Nat) (z : X × Y) {a : Nat} (pa : 0 < a)
    (pz : 0 < w z.1 z.2) (ne : w z.1 z.2 ≠ a)
    (rest : ∀ t : X × Y, t ≠ z → w t.1 t.2 = a) (D : Shuffle (X × Y)) :
    ¬ ∃ u, Independent xs ys u ∧ advance D u = w := by
  intro origin
  obtain ⟨⟨i,j⟩,atZ⟩ : ∃ t, D.run t = z := ⟨D.undo z,D.right z⟩
  have two (x y) : w x y = a ∨ w x y = w z.1 z.2 := by
    by_cases h : (x,y) = z
    · right; rw [← h]
    exact .inl (rest (x,y) h)
  have unique (t : X × Y) (same : pulled D w i j = pulled D w t.1 t.2) : ¬ (i,j) ≠ t := by
    intro diff
    unfold pulled at same
    rw [atZ] at same
    exact ne (same.trans (rest (D.run t) (fun eq => diff (D.injective (atZ.trans eq.symm)))))
  rcases (test fullX fullY D w i j pa pz two).mp origin with row|col
  · obtain ⟨k,diff⟩ := ny j
    exact unique (i,k) (row i j k) (fun eq => diff (congrArg Prod.snd eq))
  obtain ⟨k,diff⟩ := nx i
  exact unique (k,j) (col i k j) (fun eq => diff (congrArg Prod.fst eq))

/-- The entire pairwise-flat family has an independent origin, with
the same gate for all parameters. The original side weights are unique. -/
theorem flat {w : ParityCycle.Table} {s : Nat} :
    ParityCycle.Flat w s ↔
    ∃ a b, s = a+b ∧ w = ParityCycle.advance (ParityCycle.ready a b) ∧
      ∀ c d, w = ParityCycle.advance (ParityCycle.ready c d) → a = c ∧ b = d := by
  constructor
  · intro h
    obtain ⟨a,b,same,eq⟩ := ParityCycle.classification h
    refine ⟨a,b,same,eq.trans (ParityCycle.transport a b).2.2.symm,?_⟩
    intro c d h'
    have e := eq.symm.trans (h'.trans (ParityCycle.transport c d).2.2)
    exact ⟨congrFun e (false,false,false),congrFun e (false,false,true)⟩
  rintro ⟨a,b,rfl,rfl,_⟩
  rw [(ParityCycle.transport a b).2.2]
  exact ParityCycle.proper _ _

end UHM.ContactOrigin

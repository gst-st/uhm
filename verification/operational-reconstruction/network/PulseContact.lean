import Std
set_option autoImplicit false

/-! A pulse on a binary chart. Fixing the exterior restricts where it
can write. The exterior bits it reads are recovered from its action. -/
namespace UHM.PulseContact
variable {I : Type}

structure Laws (F : (I → Bool) → (I → Bool)) (i j : I) : Prop where
  distinct : i ≠ j
  fixed : ∀ x k, k ≠ i → k ≠ j → F x k = x k
  stock : ∀ x, (F x i).toNat + (F x j).toNat = (x i).toNat + (x j).toNat
  inj : Function.Injective F

def Background (i j : I) (x y : I → Bool) : Prop :=
  ∀ k, k ≠ i → k ≠ j → x k = y k

variable [DecidableEq I]

def swap (i j : I) (x : I → Bool) (k : I) :=
  if k = i then x j else if k = j then x i else x k

def probe (i j : I) (x : I → Bool) (k : I) :=
  if k = i then true else if k = j then false else x k

/-- Read the second site after presenting 10 on the same background. -/
def selector (F : (I → Bool) → (I → Bool)) (i j : I) (x : I → Bool) :=
  F (probe i j x) j

variable {F : (I → Bool) → (I → Bool)} {i j k : I} {x y : I → Bool}

private theorem pair_eq (bg : Background i j x y) :
    x = y ↔ x i = y i ∧ x j = y j := by
  constructor
  · rintro rfl
    exact ⟨rfl,rfl⟩
  · rintro ⟨a,b⟩
    funext k
    by_cases ki : k = i
    · exact ki.symm ▸ a
    by_cases kj : k = j
    · exact kj.symm ▸ b
    exact bg k ki kj

theorem selector_background (bg : Background i j x y) :
    selector F i j x = selector F i j y := by
  have e : probe i j x = probe i j y := by
    funext k
    unfold probe
    split
    · rfl
    split
    · rfl
    exact bg k ‹k ≠ i› ‹k ≠ j›
  unfold selector
  rw [e]

/-- Compare an arbitrary pair ab ↦ uv to
the probe 10 ↦ pq. Their outputs coincide exactly when their inputs do. -/
private theorem pair_table : ∀ a b u v p q : Bool,
    u.toNat + v.toNat = a.toNat + b.toNat → p.toNat + q.toNat = 1 →
    ((u = p ∧ v = q) ↔ (a = true ∧ b = false)) →
    if q then u = b ∧ v = a else u = a ∧ v = b := by decide

theorem normalForm (h : Laws F i j) (x : I → Bool) :
    F x = if selector F i j x then swap i j x else x := by
  have input : Background i j x (probe i j x) := by
    intro k a b
    simp [probe,a,b]
  have output : Background i j (F x) (F (probe i j x)) := by
    intro k a b
    rw [h.fixed _ _ a b,h.fixed _ _ a b,input k a b]
  have one : (F (probe i j x) i).toNat + (F (probe i j x) j).toNat = 1 := by
    rw [h.stock]
    simp [probe,h.distinct.symm]
  have rule := pair_table _ _ _ _ _ _ (h.stock x) one (by
    rw [← pair_eq output,h.inj.eq_iff,pair_eq input]
    simp [probe,h.distinct.symm])
  unfold selector
  split
  · rename_i active
    rw [ite_eq_left active] at rule
    apply (pair_eq (i := i) (j := j) ?_).mpr
    · simpa [swap,h.distinct.symm] using rule
    · intro k a b
      rw [h.fixed _ _ a b]
      simp [swap,a,b]
  · rename_i idle
    rw [ite_eq_right idle] at rule
    exact (pair_eq (h.fixed x)).mpr rule

/-- An enabled exchange changes the state precisely on a mixed pair. -/
theorem active_iff (h : Laws F i j) (x : I → Bool) :
    F x ≠ x ↔ x i ≠ x j ∧ selector F i j x = true := by
  have bg : Background i j (swap i j x) x := by
    intro p a b
    simp [swap,a,b]
  rw [normalForm h]
  split
  · rename_i yes
    rw [ne_eq,pair_eq bg]
    simp [swap,h.distinct.symm,yes,eq_comm]
  · rename_i no
    simp [no]

/-- Uniqueness requires background dependence. The action alone cannot
distinguish the selector values on equal inputs 00 and 11. -/
theorem selector_unique (ij : i ≠ j) {s : (I → Bool) → Bool}
    (outside : ∀ x y, Background i j x y → s x = s y)
    (action : ∀ x, F x = if s x then swap i j x else x) :
    s = selector F i j := by
  funext x
  unfold selector
  rw [action,outside (probe i j x) x (by intro k a b; simp [probe,a,b])]
  cases s x <;> simp [swap,probe,ij.symm]

theorem constant_iff (h : Laws F i j) :
    (∃ b, ∀ x, selector F i j x = b) ↔ F = id ∨ F = swap i j := by
  constructor
  · rintro ⟨(_|_),e⟩
    · left
      funext x
      rw [normalForm h,e]
      rfl
    · right
      funext x
      rw [normalForm h,e]
      rfl
  · rintro (rfl|rfl)
    · exact ⟨false,by intro x; simp [selector,probe,h.distinct.symm]⟩
    · exact ⟨true,by intro x; simp [selector,swap,probe,h.distinct.symm]⟩

def flip (k : I) (x : I → Bool) (p : I) :=
  if p = k then !(x p) else x p

/-- A remote flip can reveal dependence even when the two data bits
coincide in the original state. The probe makes the change observable. -/
theorem noncommutes_iff (h : Laws F i j) (ki : k ≠ i) (kj : k ≠ j) :
    (∃ x, F (flip k x) ≠ flip k (F x)) ↔
    ∃ x, selector F i j x ≠ selector F i j (flip k x) := by
  constructor
  · rintro ⟨x,bad⟩
    refine ⟨x,fun same => bad ?_⟩
    rw [normalForm h (flip k x),normalForm h x,same]
    split
    · funext p
      by_cases e : p = k
      · subst p
        simp [flip,swap,ki,kj]
      · simp [flip,swap,e,ki.symm,kj.symm]
    · rfl
  · rintro ⟨x,diff⟩
    refine ⟨probe i j x,fun same => diff ?_⟩
    have commute : probe i j (flip k x) = flip k (probe i j x) := by
      funext p
      by_cases e : p = k
      · subst p
        simp [probe,flip,ki,kj]
      · simp [probe,flip,e]
    unfold selector
    rw [commute,same]
    simp [flip,kj.symm]

/-- All eight assignments on i,j,k, with the remaining sites frozen at x.
The bit on specifies which polarity enables transport. -/
def Controlled (F : (I → Bool) → (I → Bool)) (i j k : I) (x : I → Bool)
    (on : Bool) : Prop :=
  ∀ y, (∀ p, p ≠ i → p ≠ j → p ≠ k → y p = x p) →
    F y = if y k = on then swap i j y else y

theorem toggle_iff (h : Laws F i j) (ki : k ≠ i) (kj : k ≠ j) (x : I → Bool) :
    selector F i j x ≠ selector F i j (flip k x) ↔
    ∃ on, Controlled F i j k x on := by
  constructor
  · intro diff
    refine ⟨if selector F i j x then x k else !(x k),?_⟩
    intro y bg
    rw [normalForm h y]
    by_cases e : y k = x k
    · have same : Background i j y x := by
        intro p a b
        by_cases c : p = k
        · exact c.symm ▸ e
        · exact bg p a b c
      rw [selector_background same,e]
      cases selector F i j x <;> simp
    · have same : Background i j y (flip k x) := by
        intro p a b
        by_cases c : p = k
        · subst p
          simp [flip,Bool.eq_not_of_ne e]
        · simp [flip,c,bg p a b c]
      rw [selector_background same,Bool.eq_not_of_ne diff.symm,Bool.eq_not_of_ne e]
      cases selector F i j x <;> simp
  · rintro ⟨on,gate⟩
    have readout (y : I → Bool) (bg : ∀ p, p ≠ i → p ≠ j → p ≠ k → y p = x p) :
        selector F i j y = decide (y k = on) := by
      unfold selector
      rw [gate (probe i j y) (by intro p a b c; simp [probe,a,b,bg p a b c])]
      split
      · rename_i e
        simp [probe,ki,kj] at e
        simp [swap,probe,h.distinct.symm,e]
      · rename_i e
        simp [probe,ki,kj] at e
        simp [probe,h.distinct.symm,e]
    rw [readout x (by intro _ _ _ _; rfl),
        readout (flip k x) (by intro p _ _ c; simp [flip,c])]
    simp [flip]
    cases x k <;> cases on <;> decide

theorem control_iff_noncommutes (h : Laws F i j) (ki : k ≠ i) (kj : k ≠ j) :
    (∃ x on, Controlled F i j k x on) ↔
    ∃ x, F (flip k x) ≠ flip k (F x) := by
  rw [noncommutes_iff h ki kj]
  exact exists_congr fun x => (toggle_iff h ki kj x).symm

/-- Search the two faces at each listed site. Either the reading is
constant on the whole subcube, or a single flip changes it. -/
private theorem faces (s : (I → Bool) → Bool) (sites : List I) (x : I → Bool) :
    (∀ y, (∀ p, p ∉ sites → y p = x p) → s y = s x) ∨
    ∃ k y, s y ≠ s (flip k y) := by
  induction sites generalizing x with
  | nil =>
    left
    intro y bg
    exact congrArg s (funext fun p => bg p (by simp))
  | cons k rest ih =>
    by_cases e : s x = s (flip k x)
    case neg => exact .inr ⟨k,x,e⟩
    rcases ih x with first|w
    case inr => exact .inr w
    rcases ih (flip k x) with second|w
    case inr => exact .inr w
    left
    intro y bg
    by_cases same : y k = x k
    · apply first
      intro p off
      by_cases pk : p = k
      · exact pk.symm ▸ same
      · exact bg p (by simp [pk,off])
    · apply Eq.trans _ e.symm
      apply second
      intro p off
      by_cases pk : p = k
      · subst p
        simp [flip,Bool.eq_not_of_ne same]
      · simpa [flip,pk] using bg p (by simp [pk,off])

/-- No assumed control site or polarity. A covering list is enough,
and its elements need not be distinct. -/
theorem classify (h : Laws F i j) (sites : List I) (cover : ∀ k, k ∈ sites) :
    (F = id ∨ F = swap i j) ∨
    ∃ k, k ≠ i ∧ k ≠ j ∧ ∃ x on, Controlled F i j k x on := by
  rcases faces (selector F i j) sites (fun _ => false) with same|⟨k,x,diff⟩
  · left
    exact (constant_iff h).mp ⟨_,fun y => same y (fun p off => False.elim (off (cover p)))⟩
  · have ki : k ≠ i := by
      rintro rfl
      exact diff (selector_background (by intro p a _; simp [flip,a]))
    have kj : k ≠ j := by
      rintro rfl
      exact diff (selector_background (by intro p _ b; simp [flip,b]))
    exact .inr ⟨k,ki,kj,x,(toggle_iff h ki kj x).mp diff⟩

theorem switch (h : Laws F i j) (sites : List I) (cover : ∀ k, k ∈ sites)
    (varies : ∃ x y, selector F i j x ≠ selector F i j y) :
    ∃ k, k ≠ i ∧ k ≠ j ∧ ∃ x on, Controlled F i j k x on := by
  apply (classify h sites cover).resolve_left
  intro simple
  obtain ⟨_,same⟩ := (constant_iff h).mpr simple
  obtain ⟨x,y,diff⟩ := varies
  exact diff ((same x).trans (same y).symm)

end UHM.PulseContact

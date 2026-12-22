import ContactScale
set_option autoImplicit false

/-! Measuring order sensitivity at arbitrary temporal resolutions.
No transport or two-generator hypothesis enters the divisibility law. -/
namespace UHM.ContactScale
open OrbitImage ContactTransport

variable {X : Type} {L : X → X → X} {f g : X → X} {m n : Nat}

/-- The actual map of a history of exactly n applications. -/
inductive Block (L : X → X → X) : Nat → (X → X) → Prop
  | start : Block L 0 id
  | push {n : Nat} {f : X → X} (s : X) : Block L n f → Block L (n+1) (L s ∘ f)

def Comm (f g : X → X) := ∀ x, f (g x) = g (f x)

def Free (L : X → X → X) (n : Nat) :=
  ∀ ⦃f g⦄, Block L n f → Block L n g → Comm f g

theorem freeZero : Free L 0 := by
  intro f g p q
  cases p
  cases q
  exact fun _ => rfl

theorem freeOne : Free L 1 ↔ Quiet L := by
  constructor
  · exact fun h s t => funext (h (.push t .start) (.push s .start))
  · intro q f g p r
    cases p with
    | push s u =>
      cases r with
      | push t v =>
        cases u
        cases v
        exact fun x => congrFun (q t s) x

theorem pairBlock (p : X × X) : Block L 2 (effect L p) :=
  .push p.2 (.push p.1 .start)

theorem contact {u : X → X} (w : Block L 2 u) : ∃ p, u = effect L p := by
  cases w with
  | push s v =>
    cases v with
    | push t q =>
      cases q
      exact ⟨(t,s),rfl⟩

theorem freeTwo : Free L 2 ↔ Erasable L := by
  refine ⟨fun h p q => h (pairBlock p) (pairBlock q),?_⟩
  intro h f g p q
  obtain ⟨u,rfl⟩ := contact p
  obtain ⟨v,rfl⟩ := contact q
  exact h u v

theorem Block.join (p : Block L m f) (q : Block L n g) : Block L (n+m) (f ∘ g) := by
  induction p with
  | start => exact q
  | push s _ ih => exact .push s ih

theorem Block.cut (w : Block L (n+m) f) : ∃ u v, Block L n u ∧ Block L m v ∧ f = v ∘ u := by
  induction m generalizing f with
  | zero => exact ⟨_,_,w,.start,rfl⟩
  | succ k ih =>
    cases w with
    | push s p =>
      obtain ⟨u,v,a,b,rfl⟩ := ih p
      exact ⟨_,_,a,.push s b,rfl⟩

private theorem pieces (n k : Nat) (w : Block L (n*(k+1)) f) :
    ∃ u v, Block L (n*k) u ∧ Block L n v ∧ f = v ∘ u :=
  Block.cut (by rw [Nat.mul_succ] at w; exact w)

theorem multiples (h : Free L n) (k : Nat) : Free L (n*k) := by
  have each {u v} (a : Block L n u) (i : Nat) (b : Block L (n*i) v) : Comm u v := by
    induction i generalizing v with
    | zero => rw [Nat.mul_zero] at b; cases b; exact fun _ => rfl
    | succ i ih =>
      obtain ⟨p,q,r,t,rfl⟩ := pieces _ i b
      intro x
      simp only [Function.comp_apply,h a t _,ih r _]
  intro f g p q
  induction k generalizing f g with
  | zero => rw [Nat.mul_zero] at p q; exact freeZero p q
  | succ k ih =>
    obtain ⟨u,v,a,b,rfl⟩ := pieces _ k p
    obtain ⟨s,t,c,d,rfl⟩ := pieces _ k q
    intro x
    simp only [Function.comp_apply]
    rw [← each d k a,h b d,ih a c,each b k c]

private theorem pad (L : X → X → X) (a : X) :
    ∀ n, ∃ f, Block L n f ∧ Comm f (L a) := by
  intro k
  induction k with
  | zero => exact ⟨_,.start,fun _ => rfl⟩
  | succ k ih =>
    obtain ⟨g,p,e⟩ := ih
    exact ⟨_,.push a p,fun x => congrArg (L a) (e x)⟩

theorem Block.perm (rev : Rows L) (w : Block L n f) : OpenContact.Permutes f := by
  induction w with
  | start => exact ⟨fun _ _ e => e,fun x => ⟨x,rfl⟩⟩
  | push s _ ih => exact ⟨(rev s).1.comp ih.1,(rev s).2.comp ih.2⟩

/-- A repeated reference action through a whole erasable block
commutes even with one stimulus. Compare it to a block differing
only at the last port, then cancel their common beginning. -/
theorem reference (rev : Rows L) (h : Free L n) (a : X) :
    ∃ r, Block L n r ∧ ∀ s, Comm r (L s) := by
  cases n with
  | zero => exact ⟨_,.start,fun _ _ => rfl⟩
  | succ k =>
    obtain ⟨u,w,c⟩ := pad L a k
    refine ⟨_,.push a w,fun s x => ?_⟩
    obtain ⟨y,rfl⟩ := (w.perm rev).2 x
    have e := h (.push a w) (.push s w) y
    simp only [Function.comp_apply] at e ⊢
    rwa [c] at e

theorem difference (rev : Rows L) (h : Free L n) (both : Free L (m+n)) :
    Free L m := by
  intro f g p q x
  obtain ⟨r,w,comm⟩ := reference rev h x
  have slide {v} (s : Block L m v) : Comm r v := by
    suffices ∀ {k z}, Block L k z → Comm r z from this s
    intro k z u
    induction u with
    | start => exact fun _ => rfl
    | push t _ ih => exact fun y => (comm t _).trans (congrArg (L t) (ih y))
  have e := both (w.join p) (w.join q) x
  simp only [Function.comp_apply] at e
  rw [← slide p,← slide q] at e
  exact (w.perm rev).1 ((w.perm rev).1 e)

theorem spectrum (rev : Rows L) (pos : 0 < n) (h : Free L n)
    (least : ∀ k, 0 < k → k < n → ¬ Free L k) (m : Nat) :
    Free L m ↔ n ∣ m := by
  constructor
  · intro ok
    have tail : Free L (m % n) := by
      have full : Free L (m % n + n * (m / n)) := by rw [Nat.mod_add_div]; exact ok
      exact difference rev (multiples h _) full
    exact Nat.dvd_of_mod_eq_zero (Nat.eq_zero_of_not_pos
      (fun p => least _ p (Nat.mod_lt m pos) tail))
  · rintro ⟨k,rfl⟩
    exact multiples h k

theorem parity (rev : Rows L) (clash : OrderEffect L) (free : Erasable L) (n : Nat) :
    Free L n ↔ 2 ∣ n := by
  obtain ⟨s,t,e⟩ := clash
  apply spectrum rev (by decide) (freeTwo.mpr free) _ n
  intro k pos lt q
  have eq : k = 1 := by omega
  subst k
  exact e (freeOne.mp q s t)

end UHM.ContactScale

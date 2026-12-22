import OrderFeedback
set_option autoImplicit false

/-! Existence of a stationary feedback rule without a prescribed target
representative. The same command must work at every depth and on the
entire observation fibre. The layer number is not a controller input. -/
namespace UHM.OrderFeedback
open OperationalNetwork.Bell
variable {X Y O : Type} {q : X → Y} {act : Bool → X → X} {T : Y → Y} {n : Nat}

def Thin (q : X → Y) (inside : X → Bool) :=
  ∀ x y, inside x = true → inside y = true → q x = q y → x = y

structure Bands (q : X → Y) (n : Nat) where
  has : Nat → X → Bool
  full : ∀ x, has n x = true
  thin : Thin q (has 0)
  nested : ∀ i x, has i x = true → has (i+1) x = true

namespace Bands
variable (L : Bands q n) (act : Bool → X → X) (read : X → O)

def Good (b : Bool) (x : X) :=
  ∀ i ∈ List.range (n+1), L.has i x = true → L.has (i-1) (act b x) = true

def Fits (o : O) (b : Bool) := ∀ x, read x = o → L.Good act b x
def Feasible := ∀ o, ∃ b, L.Fits act read o b

theorem descend (choose : O → Bool) (h : ∀ x, L.Good act (choose (read x)) x)
    {i : Nat} (le : i ≤ n) (x : X) (inside : L.has i x = true) :
    L.has 0 (orbit (loop act read choose) i x) = true := by
  induction i generalizing x with
  | zero => exact inside
  | succ i ih =>
    rw [← shift]
    exact ih (Nat.le_of_succ_le le) _ (h x (i+1)
      (List.mem_range.mpr (Nat.lt_succ_of_le le)) inside)

variable [DecidableEq O] (xs : List X)

def check (o : O) (b : Bool) : Bool :=
  xs.all fun x => decide (read x = o) == false ||
    (List.range (n+1)).all fun i => !(L.has i x) || L.has (i-1) (act b x)

def select (o : O) : Bool := !(L.check act read xs o false)

variable (cover : ∀ x, x ∈ xs)
include cover

theorem check_iff (o : O) (b : Bool) :
    L.check act read xs o b = true ↔ L.Fits act read o b := by
  simp only [check,List.all_eq_true,Bool.or_eq_true,beq_iff_eq,decide_eq_false_iff_not,
    Bool.not_eq_true']
  constructor
  · intro h x eq i mem on
    have t := (h x (cover x)).resolve_left (fun ne => ne eq) i mem
    exact t.resolve_left (fun e => Bool.false_ne_true (e.symm.trans on))
  · intro h x _
    by_cases eq : read x = o
    · right
      intro i mem
      cases bval : L.has i x with
      | false => exact Or.inl rfl
      | true => exact Or.inr (h x eq i mem bval)
    · exact Or.inl eq

theorem works (h : L.Feasible act read) (x : X) :
    L.Good act (L.select act read xs (read x)) x := by
  unfold select
  cases flag : L.check act read xs (read x) false with
  | true => exact (L.check_iff act read xs cover _ _).mp flag x rfl
  | false =>
    obtain ⟨b,ok⟩ := h (read x)
    cases b with
    | true => exact ok x rfl
    | false =>
      have bad := (L.check_iff act read xs cover _ _).mpr ok
      rw [flag] at bad
      contradiction

theorem reaches (P : Projects act q T) (h : L.Feasible act read) :
    Exact (loop act read (L.select act read xs)) q n := by
  have on := fun x => L.descend act read _ (L.works act read xs cover h) (Nat.le_refl n) x (L.full x)
  intro x y
  constructor
  · exact fun e => (P.sameClass _ _ _ x y).mp (congrArg q e)
  · exact fun e => L.thin _ _ (on x) (on y) ((P.sameClass _ _ _ x y).mpr e)

end Bands

section Necessary
variable [DecidableEq X] (xs : List X) (F : X → X) (n : Nat)

def imageAt (i : Nat) (x : X) := xs.any fun z => decide (orbit F (n-i) z = x)

variable (cover : ∀ x, x ∈ xs)
include cover

theorem image_iff (i : Nat) (x : X) : imageAt xs F n i x = true ↔
    ∃ z, orbit F (n-i) z = x := by
  simp only [imageAt,List.any_eq_true,decide_eq_true_eq]
  exact ⟨fun ⟨z,_,e⟩ => ⟨z,e⟩,fun ⟨z,e⟩ => ⟨z,cover z,e⟩⟩

theorem nested (i : Nat) (x : X) (h : imageAt xs F n i x = true) :
    imageAt xs F n (i+1) x = true := by
  obtain ⟨z,rfl⟩ := (image_iff xs F n cover _ _).mp h
  apply (image_iff xs F n cover _ _).mpr
  rcases Nat.lt_or_ge i n with lt|ge
  · exact ⟨F z,by rw [shift,show n-(i+1)+1 = n-i by omega]⟩
  · exact ⟨z,by rw [Nat.sub_eq_zero_of_le ge,Nat.sub_eq_zero_of_le (by omega : n ≤ i+1)]⟩

theorem forward (i : Nat) (le : i ≤ n) (x : X) (h : imageAt xs F n i x = true) :
    imageAt xs F n (i-1) (F x) = true := by
  obtain ⟨z,rfl⟩ := (image_iff xs F n cover _ _).mp h
  apply (image_iff xs F n cover _ _).mpr
  cases i with
  | zero => exact ⟨F z,shift F n z⟩
  | succ i => exact ⟨z,by rw [show n-(i+1-1) = n-(i+1)+1 by omega]; rfl⟩

end Necessary

theorem synthesis [DecidableEq X] [DecidableEq O] (xs : List X) (cover : ∀ x, x ∈ xs)
    (P : Projects act q T) (read : X → O) (n : Nat) :
    (∃ choose, Exact (loop act read choose) q n) ↔
      ∃ L : Bands q n, L.Feasible act read := by
  constructor
  · rintro ⟨choose,e⟩
    let F := loop act read choose
    have thin : Thin q (imageAt xs F n 0) := by
      intro x y hx hy same
      obtain ⟨u,rfl⟩ := (image_iff xs F n cover _ _).mp hx
      obtain ⟨v,rfl⟩ := (image_iff xs F n cover _ _).mp hy
      exact (e u v).mpr ((P.sameClass read choose n u v).mp same)
    have all (x : X) := (image_iff xs F n cover n x).mpr ⟨x,by rw [Nat.sub_self]; rfl⟩
    refine ⟨⟨imageAt xs F n,all,thin,nested xs F n cover⟩,fun o => ⟨choose o,?_⟩⟩
    intro x h i mem on
    subst o
    exact forward xs F n cover i (Nat.le_of_lt_succ (List.mem_range.mp mem)) x on
  · rintro ⟨L,h⟩
    exact ⟨_,L.reaches act read xs cover P h⟩

end UHM.OrderFeedback

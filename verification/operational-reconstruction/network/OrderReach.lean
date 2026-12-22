import OrderBands
set_option autoImplicit false

/-! Full sensing. Independent paths into a viable transversal can be
compiled to ONE time-independent state rule, without storing the path. -/
namespace UHM.OrderFeedback
open OperationalNetwork.Bell
variable {X Y O : Type} {q : X → Y} {act : Bool → X → X} {T : Y → Y}

def Viable (act : Bool → X → X) (R : X → Bool) :=
  ∀ x, R x = true → ∃ b, R (act b x) = true

def basin (act : Bool → X → X) (R : X → Bool) : Nat → X → Bool
  | 0, x => R x
  | i+1, x => basin act R i (act false x) || basin act R i (act true x)

variable {R : X → Bool}
theorem path (i : Nat) (x : X) : basin act R (i+1) x = true ↔
    ∃ b, basin act R i (act b x) = true := by
  rw [basin,Bool.or_eq_true]
  constructor
  · rintro (h|h)
    · exact ⟨false,h⟩
    · exact ⟨true,h⟩
  · rintro ⟨(_|_),h⟩
    · exact .inl h
    · exact .inr h

theorem advance (v : Viable act R) (i : Nat) (x : X)
    (on : basin act R i x = true) : basin act R (i+1) x = true := by
  induction i generalizing x with
  | zero => exact (path 0 x).mpr (v x on)
  | succ i ih =>
    obtain ⟨b,h⟩ := (path i x).mp on
    exact (path _ x).mpr ⟨b,ih _ h⟩

theorem extendPath (v : Viable act R) {i j : Nat} (le : i ≤ j) (x : X)
    (on : basin act R i x = true) : basin act R j x = true := by
  induction le with
  | refl => exact on
  | step _ ih => exact advance v _ x ih

theorem schedule (v : Viable act R) (x : X) (n : Nat) :
    ∃ b, ∀ i ≤ n, basin act R i x = true → basin act R (i-1) (act b x) = true := by
  induction n with
  | zero =>
    cases e : R x with
    | false =>
      refine ⟨false,fun i le h => ?_⟩
      rw [Nat.eq_zero_of_le_zero le,basin,e] at h
      contradiction
    | true =>
      obtain ⟨b,h⟩ := v x e
      exact ⟨b,fun i le _ => by rw [Nat.eq_zero_of_le_zero le]; exact h⟩
  | succ n ih =>
    by_cases earlier : basin act R n x = true
    · obtain ⟨b,h⟩ := ih
      refine ⟨b,fun i le on => ?_⟩
      rcases Nat.eq_or_lt_of_le le with rfl|lt
      · exact extendPath v (Nat.sub_le n 1) _ (h n (Nat.le_refl _) earlier)
      · exact h _ (Nat.le_of_lt_succ lt) on
    · have one : ∃ b, basin act R (n+1) x = true → basin act R n (act b x) = true := by
        by_cases hit : basin act R (n+1) x = true
        · obtain ⟨b,h⟩ := (path n x).mp hit
          exact ⟨b,fun _ => h⟩
        · exact ⟨false,fun h => False.elim (hit h)⟩
      obtain ⟨b,h⟩ := one
      refine ⟨b,fun i le on => ?_⟩
      rcases Nat.eq_or_lt_of_le le with rfl|lt
      · exact h on
      · exact False.elim (earlier (extendPath v (Nat.le_of_lt_succ lt) x on))

theorem fullRead [DecidableEq X] (xs : List X) (cover : ∀ x, x ∈ xs)
    (P : Projects act q T) (n : Nat) :
    (∃ choose, Exact (loop act id choose) q n) ↔
    ∃ R, Thin q R ∧ Viable act R ∧ ∀ x, basin act R n x = true := by
  rw [synthesis xs cover P]
  constructor
  · rintro ⟨L,h⟩
    have good (x : X) : ∃ b, L.Good act b x := by
      obtain ⟨b,g⟩ := h x
      exact ⟨b,g x rfl⟩
    have reach (i : Nat) (le : i ≤ n) (x : X) (on : L.has i x = true) :
        basin act (L.has 0) i x = true := by
      induction i generalizing x with
      | zero => exact on
      | succ i ih =>
        obtain ⟨b,g⟩ := good x
        exact (path _ x).mpr ⟨b,ih (Nat.le_of_succ_le le) _
          (g _ (List.mem_range.mpr (Nat.lt_succ_of_le le)) on)⟩
    refine ⟨L.has 0,L.thin,?_,fun x => reach n (Nat.le_refl _) x (L.full x)⟩
    intro x on
    obtain ⟨b,g⟩ := good x
    exact ⟨b,g 0 (List.mem_range.mpr (Nat.zero_lt_succ _)) on⟩
  · rintro ⟨R,thin,v,h⟩
    refine ⟨⟨basin act R,h,thin,advance v⟩,?_⟩
    intro o
    obtain ⟨b,g⟩ := schedule v o n
    refine ⟨b,fun x eq i mem on => ?_⟩
    change x = o at eq
    subst o
    exact g i (Nat.le_of_lt_succ (List.mem_range.mp mem)) on

theorem single (F : X → X) (n : Nat) (x y : X) :
    ScaleTail.By (fun (_ : Unit) => F) n x y ↔ orbit F n x = orbit F n y := by
  induction n generalizing x y with
  | zero => exact ScaleTail.zero
  | succ n ih =>
    rw [ScaleTail.succ,← shift,← shift F n y]
    exact ⟨fun h => (ih _ _).mp (h ()),fun h _ => (ih _ _).mpr h⟩

theorem horizon [DecidableEq X] (xs : List X) (cover : ∀ x, x ∈ xs)
    (P : Projects act q T) (read : X → O) (choose : O → Bool) :
    (∃ n, Exact (loop act read choose) q n) ↔ Exact (loop act read choose) q (xs.length-1) := by
  refine ⟨?_,fun e => ⟨_,e⟩⟩
  rintro ⟨n,h⟩ x y
  let F := loop act read choose
  let M : ScaleTail.Menu Unit := ⟨[()],fun _ => .head _⟩
  have stop := M.depth (fun _ => F) xs cover
  exact ⟨fun e => (P.sameClass read choose _ _ _).mp (congrArg q e),
    fun e => (single F _ x y).mp (stop.bound ⟨n,(single F n x y).mpr ((h x y).mpr e)⟩)⟩

end UHM.OrderFeedback

import ActicaCovariance
set_option autoImplicit false

/-! Symmetries of the binary action alone. We impose no preservation
of the order, the anchor, the endpoints or the naming map. -/
namespace UHM.ShiftGroup
open OperationalNetwork.Inquiry
open Threshold Point FirstSource Covariance

theorem respects (k d : Int) : Respects (model k).act (shift d) := by
  intro x y
  change shift d (law k x y) = law k (shift d x) (shift d y)
  cases x with
  | low => rfl
  | high => cases y <;> simp [law,applyAt,shift] <;> omega
  | cell i =>
    cases y with
    | low | high => rfl
    | cell j =>
      simp only [law,applyAt,shift]
      split <;> split <;> simp_all <;> omega

theorem compose (d e : Int) : shift d ∘ shift e = shift (d + e) := by
  funext x
  cases x <;> simp [shift] <;> omega

theorem unique : Function.Injective shift := by
  intro d e h
  simpa [shift] using congrFun h (cell 0)

private theorem stay_or_step (k : Int) (x y : Point) :
    (model k).act x y = y ∨ (model k).act x y = shift 1 y := by
  change law k x y = y ∨ law k x y = shift 1 y
  cases x with
  | low => exact .inl rfl
  | high => exact .inr rfl
  | cell i =>
    cases y with
    | low | high => exact .inl rfl
    | cell j => simp only [law,shift,applyAt]; split <;> simp

variable {k : Int} {F : Point → Point}

/-- Injectivity keeps each successive pair distinct. Surjectivity
gives a preimage of the address that advances every cell. -/
private theorem cell_step (h : Respects (model k).act F)
    (size : Function.Injective F ∨ Function.Surjective F) :
    (∀ i, F (cell (i+1)) = shift 1 (F (cell i))) ∧
    ∃ i j, F (cell i) = cell j := by
  have two (i : Int) : F (cell (i+1)) = F (cell i) ∨
      F (cell (i+1)) = shift 1 (F (cell i)) := by
    change F ((model k).act high (cell i)) = _ ∨ F ((model k).act high (cell i)) = _
    rw [h]
    exact stay_or_step k _ _
  rcases size with inj|onto
  · have moves (i : Int) : F (cell (i+1)) ≠ F (cell i) := by
      intro eq
      have := Point.cell.inj (inj eq)
      omega
    have step (i) := (two i).resolve_left (moves i)
    refine ⟨step,?_⟩
    have neq : shift 1 (F (cell 0)) ≠ F (cell 0) := (step 0) ▸ moves 0
    cases he : F (cell 0) with
    | cell j => exact ⟨0,j,he⟩
    | low | high => rw [he] at neq; exact (neq rfl).elim
  obtain ⟨x,hx⟩ := onto high
  have advance (y) : F ((model k).act x y) = shift 1 (F y) := by rw [h,hx]; rfl
  constructor
  · intro i
    have e := advance (cell i)
    rcases stay_or_step k x (cell i) with stay|step
    · rw [stay] at e
      exact (two i).elim (fun eq => eq.trans e) id
    rw [step] at e
    exact e
  obtain ⟨y,hy⟩ := onto (cell 0)
  have moves : (model k).act x y ≠ y := by
    intro eq
    have e := advance y
    rw [eq,hy] at e
    exact (by decide : cell 0 ≠ shift 1 (cell 0)) e
  cases y with
  | cell i => exact ⟨i,0,hy⟩
  | low | high => exact (moves (by cases x <;> rfl)).elim

private theorem translate (step : ∀ i, F (cell (i+1)) = shift 1 (F (cell i)))
    (i d : Int) : F (cell (i+d)) = shift d (F (cell i)) := by
  have forward (j : Int) (n : Nat) : F (cell (j+n)) = shift n (F (cell j)) := by
    induction n with
    | zero => simp [shift_zero]
    | succ n ih =>
      rw [Int.natCast_succ,← Int.add_assoc,step,ih]
      exact (congrFun (compose 1 n) _).trans (by rw [Int.add_comm 1])
  cases d with
  | ofNat n => exact forward i n
  | negSucc n =>
    have e := forward (i + Int.negSucc n) (n+1)
    rw [show i + Int.negSucc n + ↑(n+1 : Nat) = i by omega] at e
    rw [e,show Int.negSucc n = -↑(n+1 : Nat) by omega,unshift]

/-- Once the images of cells are known, the action on them determines
every address, including both endpoints. -/
private theorem extend_cells (h : Respects (model k).act F) (d : Int)
    (onCells : ∀ i, F (cell i) = shift d (cell i)) : F = shift d := by
  funext x
  apply different_programs k
  funext y
  change law k (F x) y = law k (shift d x) y
  cases y with
  | low | high => cases F x <;> cases shift d x <;> rfl
  | cell j =>
    have e := h x (cell (j-d))
    have same : F ((model k).act x (cell (j-d))) = shift d ((model k).act x (cell (j-d))) := by
      rcases stay_or_step k x (cell (j-d)) with eq|eq <;> rw [eq] <;> exact onCells _
    rw [same,respects k d,onCells] at e
    rw [show shift d (cell (j-d)) = cell j by simp [shift]] at e
    exact e.symm

theorem classify (h : Respects (model k).act F)
    (size : Function.Injective F ∨ Function.Surjective F) : ∃ d : Int, F = shift d := by
  obtain ⟨step,i,j,e⟩ := cell_step h size
  refine ⟨j-i,extend_cells h (j-i) ?_⟩
  intro l
  have t := translate step i (l-i)
  rw [show i+(l-i) = l by omega,e] at t
  exact t.trans (congrArg cell (show j+(l-i) = l+(j-i) by omega))

theorem automorphism_iff (k : Int) (F : Point → Point) :
    (Function.Injective F ∧ Function.Surjective F ∧ Respects (model k).act F) ↔
    ∃ d : Int, F = shift d := by
  constructor
  · rintro ⟨inj,_,h⟩
    exact classify h (.inl inj)
  rintro ⟨d,rfl⟩
  exact ⟨fun {x y} eq => (unshift d x).symm.trans
    ((congrArg (shift (-d)) eq).trans (unshift d y)),
    fun x => ⟨shift (-d) x,restore d x⟩,respects k d⟩

theorem surjective_iff (k : Int) (F : Point → Point) :
    (Function.Surjective F ∧ Respects (model k).act F) ↔ ∃ d : Int, F = shift d :=
  ⟨fun h => classify h.2 (.inr h.1),fun h => ((automorphism_iff k F).mpr h).2⟩

theorem anchored (h : Respects (model k).act F)
    (size : Function.Injective F ∨ Function.Surjective F) (fix : F anchor = anchor) :
    F = id := by
  obtain ⟨d,rfl⟩ := classify h size
  have zero : d = 0 := by simpa [anchor,shift] using fix
  rw [zero]
  exact funext shift_zero

/-- Each finite threshold fails even the homomorphism equation at high
and the cell just below the threshold. This applies also when k ≤ 0. -/
theorem command_iff (k : Int) (x : Point) :
    Respects (model k).act ((model k).act x) ↔ x = low ∨ x = high := by
  constructor
  · intro h
    cases x with
    | low => exact .inl rfl
    | high => exact .inr rfl
    | cell i =>
      let y := cell (i+k-1)
      have bad : law k (cell i) (shift 1 y) = shift 1 (law k (cell i) y) := h high y
      simp [y,law,applyAt,shift] at bad
      omega
  rintro (rfl|rfl)
  · exact fun _ _ => rfl
  exact shift_respects k

def endpoint (b : Bool) := if b then high else low

/-- Three independent choices for low, the entire integer chain and high. -/
def collapse (b : Bool × Bool × Bool) : Point → Point
  | low => endpoint b.1
  | cell _ => endpoint b.2.1
  | high => endpoint b.2.2

theorem collapse_unique : Function.Injective collapse := by
  have sep : Function.Injective endpoint := by
    intro a b
    cases a <;> cases b <;> simp [endpoint]
  intro a b eq
  exact Prod.ext (sep (congrFun eq low))
    (Prod.ext (sep (congrFun eq (cell 0))) (sep (congrFun eq high)))

theorem collapse_irreversible (b : Bool × Bool × Bool) :
    ¬ Function.Injective (collapse b) ∧ ¬ Function.Surjective (collapse b) := by
  constructor
  · intro inj
    exact (by decide : cell 0 ≠ cell 1) (inj rfl)
  intro onto
  obtain ⟨x,e⟩ := onto (cell 0)
  have ne (v : Bool) : endpoint v ≠ cell 0 := by cases v <;> decide
  cases x <;> exact ne _ e

theorem collapse_respects (k : Int) (b : Bool × Bool × Bool) :
    Respects (model k).act (collapse b) := by
  intro x y
  have fixed (a : Point) (v : Bool) : (model k).act a (endpoint v) = endpoint v := by
    cases a <;> cases v <;> rfl
  have e : collapse b ((model k).act x y) = collapse b y := by
    rcases stay_or_step k x y with stay|step
    · rw [stay]
    rw [step]
    cases y <;> rfl
  rw [e]
  cases y <;> exact (fixed _ _).symm

private theorem fixed_endpoint (x : Point) (fix : shift 1 x = x) :
    ∃ b, x = endpoint b := by
  cases x with
  | low => exact ⟨false,rfl⟩
  | high => exact ⟨true,rfl⟩
  | cell i => simp [shift] at fix; omega

/-- Positive offsets make the diagonal the unit shift. Every
endomorphism therefore intertwines that shift on the entire chain. -/
theorem positive_iff (pos : 0 < k) (F : Point → Point) :
    Respects (model k).act F ↔
    (∃ d, F = shift d) ∨ (∃ b, F = collapse b) := by
  constructor
  · intro h
    have diag (x) : (model k).act x x = shift 1 x :=
      (diagonal k x).trans (ite_eq_left pos)
    have sync (x) : F (shift 1 x) = shift 1 (F x) := by rw [← diag x,h,diag]
    have step (i) : F (cell (i+1)) = shift 1 (F (cell i)) := sync (cell i)
    have chain (i) : F (cell i) = shift i (F (cell 0)) := by simpa using translate step 0 i
    have flat (fix : shift 1 (F (cell 0)) = F (cell 0)) : ∃ b, F = collapse b := by
      obtain ⟨a,ha⟩ := fixed_endpoint _ (sync low).symm
      obtain ⟨b,hb⟩ := fixed_endpoint _ fix
      obtain ⟨c,hc⟩ := fixed_endpoint _ (sync high).symm
      refine ⟨(a,b,c),?_⟩
      funext x
      cases x with
      | low => exact ha
      | high => exact hc
      | cell i => rw [chain,hb]; cases b <;> rfl
    cases hz : F (cell 0) with
    | cell d =>
      refine .inl ⟨d,extend_cells h d ?_⟩
      intro i
      rw [chain,hz]
      exact congrArg cell (Int.add_comm d i)
    | low | high => exact .inr (flat (by rw [hz]; rfl))
  rintro (⟨d,rfl⟩|⟨b,rfl⟩)
  · exact respects k d
  exact collapse_respects k b

theorem positive_anchored (pos : 0 < k) (h : Respects (model k).act F)
    (fix : F anchor = anchor) : F = id := by
  rcases (positive_iff pos F).mp h with ⟨d,rfl⟩|⟨b,rfl⟩
  · exact anchored h (.inr fun x => ⟨shift (-d) x,restore d x⟩) fix
  change endpoint b.2.1 = cell 0 at fix
  cases e : b.2.1 <;> rw [e] at fix <;> contradiction

theorem anchored_iff (k : Int) :
    (∀ F : Point → Point, Respects (model k).act F → F anchor = anchor → F = id) ↔
    0 < k := by
  constructor
  · intro rigid
    by_cases pos : 0 < k
    · exact pos
    have flat : Respects (model k).act (fun _ => anchor) := by
      intro _ _
      exact ((diagonal k anchor).trans (ite_eq_right pos)).symm
    have e : anchor = high := congrFun (rigid _ flat rfl) high
    contradiction
  exact fun pos _ h fix => positive_anchored pos h fix

/-- At offset zero even a retraction onto a proper infinite subset
preserves the action. It sends high to the new greatest cell. -/
def clip (t : Int) : Point → Point
  | low => low
  | high => cell t
  | cell i => cell (min i t)

theorem clip_iff (k t : Int) : Respects (model k).act (clip t) ↔ k = 0 := by
  constructor
  · intro h
    have top : clip t (law k high high) = law k (clip t high) (clip t high) := h high high
    have below : clip t (law k high (cell (t-1))) =
        law k (clip t high) (clip t (cell (t-1))) := h high (cell (t-1))
    simp only [law,shift,applyAt,clip,Point.cell.injEq,Int.min_self,Int.sub_add_cancel] at top below
    omega
  rintro rfl x y
  change clip t (law 0 x y) = law 0 (clip t x) (clip t y)
  cases x <;> cases y <;> simp [law,shift,applyAt,clip] <;> omega

theorem irreversible (t : Int) :
    Respects (model 0).act (clip t) ∧ (∀ x, clip t (clip t x) = clip t x) ∧
    ¬ Function.Injective (clip t) ∧ ¬ Function.Surjective (clip t) := by
  refine ⟨(clip_iff 0 t).mpr rfl,?_,?_,?_⟩
  · intro x
    cases x <;> simp [clip] <;> omega
  · intro inj
    have e : high = cell t := inj (by simp [clip])
    contradiction
  intro onto
  obtain ⟨x,e⟩ := onto high
  cases x <;> contradiction

#print axioms respects
#print axioms compose
#print axioms unique
#print axioms classify
#print axioms automorphism_iff
#print axioms surjective_iff
#print axioms anchored
#print axioms command_iff
#print axioms collapse_unique
#print axioms collapse_irreversible
#print axioms collapse_respects
#print axioms positive_iff
#print axioms positive_anchored
#print axioms anchored_iff
#print axioms clip_iff
#print axioms irreversible
end UHM.ShiftGroup

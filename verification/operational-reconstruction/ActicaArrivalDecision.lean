import ActicaArrivalGeometry
set_option autoImplicit false

/-! A fresh event has an unknown launch offset. Only the selected receivers
are inputs to the writer. The query is revealed after the memory transition. -/
namespace UHM.Arrival
variable {X B M R Q A : Type}

def Band (e : Nat) (u v : B → Int) : Prop :=
  ∃ t : Int, ∀ b, - (e : Int) ≤ u b - v b - t ∧ u b - v b - t ≤ e

private theorem peak (f : B → Int) (bs : List B) (b : B) :
    ∃ k, (k = b ∨ k ∈ bs) ∧ f b ≤ f k ∧ ∀ i ∈ bs, f i ≤ f k := by
  induction bs with
  | nil => exact ⟨b,.inl rfl,Int.le_refl _,by simp⟩
  | cons a bs ih =>
    obtain ⟨k,h,hb,top⟩ := ih
    by_cases ha : f a ≤ f k
    · refine ⟨k, h.imp_right (List.mem_cons_of_mem _), hb, ?_⟩
      simpa only [List.forall_mem_cons] using And.intro ha top
    · have gt : f k ≤ f a := by omega
      refine ⟨a,.inr (by simp), Int.le_trans hb gt, ?_⟩
      rw [List.forall_mem_cons]
      exact ⟨Int.le_refl _,fun i t => Int.le_trans (top i t) gt⟩

variable {bs : List B} {e : Nat} {u v : B → Int}

/-- Eliminate a single common unknown launch, even with no receivers. -/
theorem band (full : ∀ i, i ∈ bs) :
    Band e u v ↔ ∀ i j, u i - v i - (u j - v j) ≤ 2 * (e : Int) := by
  constructor
  · rintro ⟨t,h⟩ i j
    have := h i
    have := h j
    omega
  intro h
  cases bs with
  | nil => exact ⟨0,fun i => by have := full i; contradiction⟩
  | cons b tail =>
    obtain ⟨k,_,hb,ht⟩ := peak (fun i => u i - v i) tail b
    refine ⟨u k - v k - e,?_⟩
    intro i
    have hi : u i - v i ≤ u k - v k := by
      rcases List.mem_cons.mp (full i) with rfl|mem
      · exact hb
      · exact ht i mem
    have := h k i
    constructor <;> omega

/-- Exact boundary, including touching intervals. The two launches may
differ, but within each history the launch is common to all receivers. -/
theorem overlap (full : ∀ i, i ∈ bs) :
    (∃ w, Band e w u ∧ Band e w v) ↔
      ∀ i j, u i - v i - (u j - v j) ≤ 4 * (e : Int) := by
  constructor
  · rintro ⟨w,h,k⟩ i j
    have := (band full).mp h j i
    have := (band full).mp k i j
    omega
  intro h
  obtain ⟨t,m⟩ := (band (e := 2*e) (u := u) (v := v) full).mpr
    (fun i j => by have := h i j; omega)
  refine ⟨fun i => max (u i) (v i+t) - e,⟨0,?_⟩,⟨t,?_⟩⟩ <;>
    intro i <;> dsimp only <;> have := m i <;> constructor <;> omega

def accepts (bs : List B) (e : Nat) (w v : B → Int) :=
  bs.all fun i => bs.all fun j => decide (w i - v i - (w j - v j) ≤ 2 * (e : Int))

theorem scan (full : ∀ i, i ∈ bs) :
    accepts bs e u v = true ↔ Band e u v := by
  rw [band full]
  simp only [accepts,List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun h i j => h i (full i) j (full j),fun h i _ j _ => h i j⟩

variable (T : X → X → Int) (port : B → X) (e : Nat)

def sample (x : X) (i : B) := T x (port i)

def Confusable (x y : X) : Prop :=
  ∀ i j, contrast T x y (port i) (port j) ≤ 4 * (e : Int)

theorem collision (full : ∀ i, i ∈ bs) (x y : X) :
    (∃ w, Band e w (sample T port x) ∧ Band e w (sample T port y)) ↔
    Confusable T port e x y := overlap full

/-- Pick any consistent template. No absolute origin, correct source
label or later task is an input to the writer. -/
def estimate (bs : List B) (xs : List X) (fallback : X) (w : B → Int) :=
  (xs.find? fun x => accepts bs e w (sample T port x)).getD fallback

theorem estimateSound (full : ∀ i, i ∈ bs) {xs : List X} {x : X}
    (mem : x ∈ xs) (fallback : X) {w : B → Int} (hw : Band e w (sample T port x)) :
    estimate T port e bs xs fallback w ∈ xs ∧
    Band e w (sample T port (estimate T port e bs xs fallback w)) := by
  unfold estimate
  cases h : xs.find? (fun y => accepts bs e w (sample T port y)) with
  | none =>
    have bad := List.find?_eq_none.mp h x mem
    simp [(scan full).mpr hw] at bad
  | some y =>
    refine ⟨List.mem_of_find?_eq_some h, ?_⟩
    exact (scan full).mp (List.find?_some (p := fun z => accepts bs e w (sample T port z)) h)

variable (xs : List X) (hold : M → R) (goal : X → Q → A)

def CanAct : Prop :=
  ∃ (write : (B → Int) → M) (read : R → Q → A),
    ∀ x ∈ xs, ∀ w, Band e w (sample T port x) → ∀ q, read (hold (write w)) q = goal x q

def CanStore : Prop :=
  ∃ (code : X → M) (read : R → Q → A), ∀ x ∈ xs, ∀ q, read (hold (code x)) q = goal x q

/-- Two independent obstructions. Physical ambiguity is pairwise. The
internal bottleneck depends on *whole* profiles of future actions. -/
theorem factor (full : ∀ i, i ∈ bs) (fallback : X) :
    CanAct T port e xs hold goal ↔
    (∀ x ∈ xs, ∀ y ∈ xs, Confusable T port e x y → ∀ q, goal x q = goal y q) ∧ CanStore xs hold goal := by
  constructor
  · rintro ⟨write,read,ok⟩
    constructor
    · intro x xm y ym h q
      obtain ⟨w,hx,hy⟩ := (collision T port e full x y).mpr h
      exact (ok x xm w hx q).symm.trans (ok y ym w hy q)
    · refine ⟨fun x => write (sample T port x),read,?_⟩
      intro x xm q
      exact ok x xm _ ⟨0,fun i => by constructor <;> omega⟩ q
  rintro ⟨same,code,read,recovers⟩
  refine ⟨fun w => code (estimate T port e bs xs fallback w),read,?_⟩
  intro x xm w hw q
  obtain ⟨ym,fit⟩ := estimateSound T port e full xm fallback hw
  exact (recovers _ ym q).trans (same _ ym x xm ((collision T port e full _ x).mp ⟨w,fit,hw⟩) q)

theorem mustRetain {code : X → M} {read : R → Q → A}
    (works : ∀ x ∈ xs, ∀ q, read (hold (code x)) q = goal x q) (x y : X) (xm : x ∈ xs) (ym : y ∈ xs)
    (same : hold (code x) = hold (code y)) (q : Q) : goal x q = goal y q := by
  rw [← works x xm,← works y ym,same]

end UHM.Arrival

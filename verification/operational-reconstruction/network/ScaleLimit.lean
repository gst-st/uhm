import ScaleBlocks
import ScaleImage
import ActicaTail
set_option autoImplicit false

/-! Agreement of partitions versus cardinality of images. A limit
compares the pairs identified by words, never the names of outputs. -/
namespace UHM.ScaleTail
open ScaleImage
variable {A X : Type} {f : A → X → X} {xs : List X} {n : Nat}

def Flat (f : A → X → X) (n : Nat) :=
  ∀ (w t : List A), n ≤ w.length → n ≤ t.length → ∀ x y,
    run f w x = run f w y → run f t x = run f t y

theorem flat (a : A) : Flat f n ↔ LimitAt f n := by
  constructor
  · intro h w le x y
    constructor
    · exact fun e => ⟨n,fun t big => h w t le big x y e⟩
    · rintro ⟨m,g⟩
      exact h (List.replicate (n+m) a) w (by simp) le x y (g _ (by simp))
  · exact fun lim w t l k x y e => (lim t k x y).mpr ((lim w l x y).mp e)

theorem classification [DecidableEq X] (M : Menu A) (a : A) (cover : ∀ x, x ∈ xs) :
    (∃ n, Flat f n) ↔ Flat f (xs.length-1) := by
  constructor
  · rintro ⟨n,h⟩
    exact (flat a).mpr ((M.depth f xs cover).limit.mp (enough ((flat a).mp h)))
  · exact fun h => ⟨_,h⟩

theorem test (s : Halt f n) :
    Common f ↔ ∀ a x y, By f n (f a x) (f a y) → By f n x y := by
  rw [collapse_iff]
  exact ⟨fun h a x y e => s.bound (h a x y ⟨_,e⟩),
    fun h a x y e => ⟨n,h a x y (s.bound e)⟩⟩

/-- Exact local criterion at a proposed scale on arbitrary carriers.
No finite state or alphabet bound is involved. A witness of cancellation
for just one depth already forces stabilization at that depth. -/
theorem at_scale (a : A) :
    Flat f n ↔ ∀ b x y, By f n (f b x) (f b y) → By f n x y := by
  rw [flat a]
  constructor
  · intro h b x y e
    have t := collapse_iff.mp (enough h) b x y ⟨n,e⟩
    exact fun w le => (h w le x y).mpr t
  · intro cancel
    have stop : Halt f n := fun x y e => cancel a x y (succ.mp e a)
    exact stop.limit.mp ((test stop).mpr cancel)

theorem uniform_iff (a : A) : Flat f n ↔ Common f ∧ Halt f n := by
  constructor
  · intro h
    exact ⟨enough ((flat a).mp h),fun x y e => (at_scale a).mp h a x y (succ.mp e a)⟩
  · exact fun h => (flat a).mpr (h.2.limit.mp h.1)

/-- Kernels of minimum-rank words may disagree. Under cancellation
they already equal the limit, even before the uniform threshold. -/
theorem kernel [DecidableEq X] {w : List A} (a : A)
    (cover : ∀ x, x ∈ xs) (minimum : Minimal f xs w) (h : Common f) (x y : X) :
    run f w x = run f w y ↔ Tail f x y := by
  refine ⟨fun e => h ⟨w,e⟩,?_⟩
  intro t
  have later (v : List A) (x y : X) (e : Tail f x y) :
      Tail f (run f v x) (run f v y) := by
    induction v generalizing x y with
    | nil => exact e
    | cons b v ih => exact ih _ _ (e.step b)
  obtain ⟨v,e⟩ := (later w x y t).can a
  exact minimum.injective v ((mem_image cover).mpr ⟨x,rfl⟩)
    ((mem_image cover).mpr ⟨y,rfl⟩) e

private def iter (g : X → X) : Nat → X → X
  | 0, x => x
  | n+1, x => g (iter g n x)

private theorem backwardStep (h : Common f) (a : A) (x : X) (i j : Nat) (lt : i < j)
    (e : Tail f (iter (f a) i x) (iter (f a) j x)) :
    ∃ y, Tail f (f a y) x := by
  induction i generalizing j with
  | zero =>
    cases j with
    | zero => exact False.elim (Nat.not_lt_zero _ lt)
    | succ j => exact ⟨iter (f a) j x,(Tail.eqv _).symm e⟩
  | succ i ih =>
    cases j with
    | zero => exact False.elim (Nat.not_lt_zero _ lt)
    | succ j => exact ih j (Nat.lt_of_succ_lt_succ lt) (collapse_iff.mp h a _ _ e)

theorem onto (cover : ∀ x, x ∈ xs) (h : Common f) (a : A) :
    Function.Surjective (onCore f a) := by
  intro z
  induction z using Quotient.ind with
  | _ x =>
    obtain ⟨i,j,lt,_,e⟩ := OperationalNetwork.Actica.Tail.repeatVisit xs cover
      (fun t => iter (f a) t x)
    obtain ⟨y,p⟩ := backwardStep h a x i j lt ⟨0,zero.mpr e⟩
    exact ⟨label f y,label_eq.mpr p⟩

theorem permutation (cover : ∀ x, x ∈ xs) :
    Common f ↔ ∀ a, Function.Injective (onCore f a) ∧ Function.Surjective (onCore f a) :=
  ⟨fun h a => ⟨core_iff.mp h a,onto cover h a⟩,fun h => core_iff.mpr (fun a => (h a).1)⟩

/-- An available injective step prevents uniform forgetting.
In its presence a common limit is possible only without any merger. -/
theorem idle (a : A) (inj : Function.Injective (f a)) :
    Common f ↔ ∀ b, Function.Injective (f b) := by
  constructor
  · exact fun h b _ _ e => persistent a inj (h ⟨[b],e⟩)
  · intro h
    rw [collapse_iff]
    intro b x y e
    exact ⟨0,zero.mpr (h b (persistent a inj e))⟩

end UHM.ScaleTail

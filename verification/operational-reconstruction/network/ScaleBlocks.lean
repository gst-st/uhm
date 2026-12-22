import ScaleDepth
set_option autoImplicit false

/-! Coarsening time and coarsening states are distinct operations.
A complete parsing need not be unique or have constant block length. -/
namespace UHM.ScaleTail
universe u v w
variable {A : Type u} {X : Type v} {Y B : Type w} {f : A → X → X}
  {g : A → Y → Y} {x y : X} {k n : Nat}

structure Parsing (code : B → List A) (k : Nat) : Prop where
  pos : ∀ b, 0 < (code b).length
  bound : ∀ b, (code b).length ≤ k
  front : ∀ w : List A, k ≤ w.length → ∃ b t, w = code b ++ t

def block (f : A → X → X) (code : B → List A) (b : B) := run f (code b)

theorem fixed (A : Type u) (pos : 0 < k) :
    Parsing (fun w : {v : List A // v.length = k} => w.val) k := by
  refine ⟨fun w => w.property.symm ▸ pos,fun w => Nat.le_of_eq w.property,?_⟩
  intro w le
  exact ⟨⟨w.take k,by simp [Nat.min_eq_left le]⟩,w.drop k,(List.take_append_drop k w).symm⟩

variable {code : B → List A} (P : Parsing code k)
namespace Parsing

theorem expand (f : A → X → X) (code : B → List A) (w : List B) (x : X) :
    run (block f code) w x = run f (w.flatMap code) x := by
  induction w generalizing x with
  | nil => rfl
  | cons b w ih =>
    rw [List.flatMap_cons,run_append]
    exact ih _

include P
theorem length (w : List B) : w.length ≤ (w.flatMap code).length := by
  induction w with
  | nil => exact Nat.le_refl _
  | cons b w ih =>
    rw [List.flatMap_cons,List.length_append,List.length_cons]
    have := P.pos b
    omega

theorem peel (n : Nat) (w : List A) (le : k*n ≤ w.length) :
    ∃ (bs : List B) (t : List A), bs.length = n ∧ w = bs.flatMap code ++ t := by
  induction n generalizing w with
  | zero => exact ⟨[],w,rfl,rfl⟩
  | succ n ih =>
    rw [Nat.mul_succ] at le
    obtain ⟨b,u,rfl⟩ := P.front w (by omega)
    rw [List.length_append] at le
    have := P.bound b
    obtain ⟨bs,t,len,e⟩ := ih u (by omega)
    exact ⟨b::bs,t,by simp [len],by rw [List.flatMap_cons,List.append_assoc,e]⟩

theorem tail : Tail (block f code) x y ↔ Tail f x y := by
  constructor
  · rintro ⟨n,h⟩
    refine ⟨k*n,fun w le => ?_⟩
    obtain ⟨bs,t,len,rfl⟩ := P.peel n w le
    have e := h bs (Nat.le_of_eq len.symm)
    rw [expand,expand] at e
    rw [run_append,run_append,e]
  · rintro ⟨n,h⟩
    refine ⟨n,fun w le => ?_⟩
    rw [expand,expand]
    exact h _ (Nat.le_trans le (P.length w))

theorem can (a : A) : Can (block f code) x y ↔ Can f x y := by
  constructor
  · rintro ⟨w,h⟩
    rw [expand,expand] at h
    exact ⟨_,h⟩
  · rintro ⟨w,h⟩
    let pad := List.replicate (k*w.length) a
    obtain ⟨bs,t,len,e⟩ := P.peel w.length (w ++ pad) (by simp [pad])
    have big : w.length ≤ (bs.flatMap code).length := len ▸ P.length bs
    have pre : List.IsPrefix w (bs.flatMap code) := by
      have take := congrArg (List.take w.length) e
      rw [List.take_left,List.take_append_of_le_length big] at take
      exact ⟨(bs.flatMap code).drop w.length,by exact (congrArg (fun a => a ++ (bs.flatMap code).drop w.length) take).trans (List.take_append_drop _ _)⟩
    obtain ⟨r,eq⟩ := pre
    refine ⟨bs,?_⟩
    rw [expand,expand,← eq,run_append,run_append,h]

theorem common (a : A) : Common (block f code) ↔ Common f :=
  ⟨fun h _ _ e => P.tail.mp (h ((P.can a).mpr e)),
   fun h _ _ e => P.tail.mpr (h ((P.can a).mp e))⟩
end Parsing

structure Map (f : A → X → X) (g : A → Y → Y) (q : X → Y) : Prop where
  step : ∀ a x, q (f a x) = g a (q x)

namespace Map
variable {q : X → Y} (Q : Map f g q)
include Q

theorem word (w : List A) (x : X) : q (run f w x) = run g w (q x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    change q (run f w (f a x)) = run g w (g a (q x))
    rw [ih,Q.step]

theorem pushes (e : Tail f x y) : Tail g (q x) (q y) := by
  obtain ⟨m,h⟩ := e
  refine ⟨m,fun w le => ?_⟩
  rw [← Q.word,← Q.word,h w le]

/-- Identify states before running the experiments. Reflection holds
exactly when the discarded distinctions are already transient. -/
theorem exact_iff (stop : Halt f n) :
    (∀ x y, Tail g (q x) (q y) → Tail f x y) ↔
    ∀ x y, q x = q y → Tail f x y := by
  constructor
  · exact fun h x y e => h x y ⟨0,zero.mpr e⟩
  · rintro h x y ⟨m,s⟩
    refine ⟨m+n,fun w le => ?_⟩
    have e := s (w.take m) (by simp [Nat.min_eq_left (show m ≤ w.length by omega)])
    rw [← Q.word,← Q.word] at e
    have d := stop.bound (h _ _ e) (w.drop m) (by rw [List.length_drop]; omega)
    rwa [← run_append,← run_append,List.take_append_drop] at d

theorem descends (cover : ∀ z, ∃ x, q x = z) (stop : Halt f n)
    (loss : ∀ x y, q x = q y → Tail f x y) (h : Common f) : Common g := by
  rw [collapse_iff] at h ⊢
  intro a i j e
  obtain ⟨x,rfl⟩ := cover i
  obtain ⟨y,rfl⟩ := cover j
  rw [← Q.step,← Q.step] at e
  exact Q.pushes (h a x y ((Q.exact_iff stop).mpr loss _ _ e))

theorem common_iff (cover : ∀ z, ∃ x, q x = z) (stop : Halt f n)
    (loss : ∀ x y, q x = q y → Tail f x y) : Common f ↔ Common g := by
  refine ⟨Q.descends cover stop loss,?_⟩
  rintro common x y ⟨w,e⟩
  apply (Q.exact_iff stop).mpr loss
  exact common ⟨w,by rw [← Q.word,← Q.word,e]⟩

/-- The isomorphism respects every labelled step, not just class count. -/
theorem conjugacy (cover : ∀ z, ∃ x, q x = z) (stop : Halt f n)
    (loss : ∀ x y, q x = q y → Tail f x y) :
    ∃ transport : Core f → Core g, Function.Injective transport ∧
      Function.Surjective transport ∧ (∀ x, transport (label f x) = label g (q x)) ∧
      ∀ a z, transport (onCore f a z) = onCore g a (transport z) := by
  let h : Core f → Core g := Quotient.lift (fun x => label g (q x))
    (fun _ _ e => label_eq.mpr (Q.pushes e))
  refine ⟨h,?_,?_,fun _ => rfl,?_⟩
  · intro i j
    induction i using Quotient.ind with
    | _ x =>
      induction j using Quotient.ind with
      | _ y => exact fun e => label_eq.mpr ((Q.exact_iff stop).mpr loss x y (label_eq.mp e))
  · intro i
    induction i using Quotient.ind with
    | _ z =>
      obtain ⟨x,rfl⟩ := cover z
      exact ⟨label f x,rfl⟩
  · intro a i
    induction i using Quotient.ind with
    | _ x => exact congrArg (label g) (Q.step a x)

end Map
end UHM.ScaleTail

import ScaleTail
set_option autoImplicit false

/-!
A word acts on a finite family of initial states. Its rank counts the distinct
outputs, so repetitions in the enumeration have no effect. A minimum freezes
the distinctions within its image, even if the image itself keeps moving.
-/
namespace UHM.ScaleImage

universe u v
variable {A : Type u} {X : Type v} {f : A → X → X} {xs : List X} {w v : List A}

open ScaleTail (run run_append)

private theorem other {x y : X} {l r : List X} (h : y ∈ l ++ x :: r) (ne : y ≠ x) :
    y ∈ l ++ r := by
  rcases List.mem_append.mp h with a | a
  · exact List.mem_append_left _ a
  exact List.mem_append_right _ ((List.mem_cons.mp a).resolve_left ne)

private theorem fit {s t : List X} (nd : s.Nodup) (sub : s ⊆ t) :
    s.length ≤ t.length := by
  induction s generalizing t with
  | nil => exact Nat.zero_le _
  | cons x s ih =>
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    have rem : s ⊆ l ++ r := by
      intro y hy
      exact other (sub (List.mem_cons_of_mem _ hy)) (fun eq => miss (eq ▸ hy))
    have le := ih tail rem
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

variable [DecidableEq X]

private theorem once (s : List X) : s.eraseDups.Nodup := by
  cases s with
  | nil => exact .nil
  | cons x s =>
    rw [List.eraseDups_cons,List.nodup_cons]
    exact ⟨by simp [List.mem_eraseDups], once _⟩
termination_by s.length
decreasing_by exact Nat.lt_succ_of_le (List.length_filter_le _ _)

def image (f : A → X → X) (xs : List X) (w : List A) : List X :=
  (xs.map (run f w)).eraseDups

def rank (f : A → X → X) (xs : List X) (w : List A) : Nat :=
  (image f xs w).length

def Minimal (f : A → X → X) (xs : List X) (w : List A) : Prop :=
  ∀ v, rank f xs w ≤ rank f xs v

theorem mem_image_iff {x : X} :
    x ∈ image f xs w ↔ ∃ y, y ∈ xs ∧ run f w y = x :=
  List.mem_eraseDups.trans List.mem_map

theorem mem_image (cover : ∀ x, x ∈ xs) {x : X} :
    x ∈ image f xs w ↔ ∃ y, run f w y = x := by
  rw [mem_image_iff]
  exact ⟨fun ⟨y,_,e⟩ => ⟨y,e⟩, fun ⟨y,e⟩ => ⟨y,cover y,e⟩⟩

theorem mem_image_append {t : List A} {z : X} :
    z ∈ image f xs (w ++ t) ↔ ∃ x, x ∈ image f xs w ∧ run f t x = z := by
  simp only [mem_image_iff,run_append]
  constructor
  · rintro ⟨x,hx,rfl⟩
    exact ⟨_,⟨x,hx,rfl⟩,rfl⟩
  · rintro ⟨_,⟨x,hx,rfl⟩,e⟩
    exact ⟨x,hx,e⟩

theorem rank_append_le (f : A → X → X) (xs : List X) (w t : List A) :
    rank f xs (w ++ t) ≤ rank f xs w := by
  have sub : image f xs (w ++ t) ⊆ (image f xs w).map (run f t) :=
    fun _ hz => List.mem_map.mpr (mem_image_append.mp hz)
  have le := fit (once _) sub
  rw [List.length_map] at le
  exact le

theorem rank_prepend_le (f : A → X → X) (cover : ∀ x, x ∈ xs) (p w : List A) :
    rank f xs (p ++ w) ≤ rank f xs w := by
  apply fit (once _)
  intro z hz
  obtain ⟨x,_,e⟩ := mem_image_append.mp hz
  exact (mem_image cover).mpr ⟨x,e⟩

theorem Minimal.of_rank_eq (h : Minimal f xs w) (e : rank f xs v = rank f xs w) :
    Minimal f xs v :=
  fun t => e.symm ▸ h t

theorem Minimal.rank_eq (h : Minimal f xs w) (g : Minimal f xs v) :
    rank f xs w = rank f xs v :=
  Nat.le_antisymm (h v) (g w)

theorem Minimal.append (h : Minimal f xs w) (t : List A) : Minimal f xs (w ++ t) :=
  fun v => Nat.le_trans (rank_append_le ..) (h v)

theorem Minimal.context (h : Minimal f xs w) (cover : ∀ x, x ∈ xs) (p t : List A) :
    Minimal f xs (p ++ w ++ t) :=
  Minimal.append (fun v => Nat.le_trans (rank_prepend_le f cover p w) (h v)) t

theorem Minimal.rank_context (h : Minimal f xs w) (cover : ∀ x, x ∈ xs) (p t : List A) :
    rank f xs (p ++ w ++ t) = rank f xs w :=
  (h.context cover p t).rank_eq h

/-- A collision would let us omit one representative while covering the new image. -/
theorem Minimal.injective (h : Minimal f xs w) (t : List A) {x y : X}
    (hx : x ∈ image f xs w) (hy : y ∈ image f xs w) (eq : run f t x = run f t y) :
    x = y := by
  by_cases e : x = y
  · exact e
  obtain ⟨l,r,split⟩ := List.append_of_mem hx
  rw [split] at hy
  have sub : image f xs (w ++ t) ⊆ (l ++ r).map (run f t) := by
    intro z hz
    obtain ⟨a,ha,rfl⟩ := mem_image_append.mp hz
    rw [split] at ha
    apply List.mem_map.mpr
    by_cases ax : a = x
    · exact ⟨y,other hy (Ne.symm e),ax.symm ▸ eq.symm⟩
    exact ⟨a,other ha ax,rfl⟩
  have bound := Nat.le_trans (h (w ++ t)) (fit (once _) sub)
  rw [rank,split,List.length_map,List.length_append,List.length_cons,List.length_append] at bound
  omega

/-- Restrict the continuation to the two actual images. -/
def forward (f : A → X → X) (xs : List X) (w t : List A)
    (x : {x // x ∈ image f xs w}) : {z // z ∈ image f xs (w ++ t)} :=
  ⟨run f t x.val, mem_image_append.mpr ⟨x.val,x.property,rfl⟩⟩

/-- Search the old image for a preimage, with totality supplied by the new image. -/
def preimage (f : A → X → X) (xs : List X) (w t : List A)
    (z : {z // z ∈ image f xs (w ++ t)}) :
    {x // x ∈ image f xs w ∧ run f t x = z.val} := by
  let p := fun x => decide (run f t x = z.val)
  let hit := (image f xs w).find? p
  have ok : hit.isSome := by
    obtain ⟨x,hx,e⟩ := mem_image_append.mp z.property
    exact List.find?_isSome.mpr ⟨x,hx,decide_eq_true e⟩
  have found : (image f xs w).find? p = some (hit.get ok) := (Option.some_get ok).symm
  exact ⟨_,List.mem_of_find?_eq_some found,of_decide_eq_true (List.find?_some (p := p) found)⟩

def backward (f : A → X → X) (xs : List X) (w t : List A)
    (z : {z // z ∈ image f xs (w ++ t)}) : {x // x ∈ image f xs w} :=
  ⟨(preimage f xs w t z).val,(preimage f xs w t z).property.1⟩

theorem Minimal.bijective (h : Minimal f xs w) (t : List A) :
    (∀ x, backward f xs w t (forward f xs w t x) = x) ∧
    (∀ z, forward f xs w t (backward f xs w t z) = z) := by
  constructor
  · intro x
    let z := forward f xs w t x
    exact Subtype.ext (h.injective t (preimage f xs w t z).property.1 x.property
      (preimage f xs w t z).property.2)
  · intro z
    exact Subtype.ext (preimage f xs w t z).property.2

/-! Existence by finite saturation. A representative is added only when
one more letter produces a previously unseen table of outputs. -/

section Tables
omit [DecidableEq X]

private def tables (xs : List X) : Nat → List (List X)
  | 0 => [[]]
  | n + 1 => xs.flatMap (fun x => (tables xs n).map (x :: ·))

private theorem listed (cover : ∀ x, x ∈ xs) (r : List X) :
    r ∈ tables xs r.length := by
  induction r with
  | nil => exact List.mem_cons_self
  | cons x r ih =>
    exact List.mem_flatMap.mpr ⟨x,cover x,List.mem_map.mpr ⟨r,ih,rfl⟩⟩

private def row (f : A → X → X) (xs : List X) (w : List A) := xs.map (run f w)

private theorem row_step (f : A → X → X) (xs : List X) (w : List A) (a : A) :
    row f xs (w ++ [a]) = (row f xs w).map (f a) := by
  simp only [row,List.map_map]
  exact List.map_congr_left fun x _ => run_append f w [a] x

end Tables

private theorem saturate (f : A → X → X) (cover : ∀ x, x ∈ xs)
    (letters : List A) (rep : ∀ a, ∃ b, b ∈ letters ∧ f a = f b)
    (ws : List (List A)) (start : [] ∈ ws) (nd : (ws.map (row f xs)).Nodup) :
    ∃ words : List (List A), ∀ w, row f xs w ∈ words.map (row f xs) := by
  by_cases add : ∃ w, w ∈ ws ∧ ∃ a, a ∈ letters ∧ row f xs (w ++ [a]) ∉ ws.map (row f xs)
  · obtain ⟨w,_,a,_,fresh⟩ := add
    have next : (((w ++ [a]) :: ws).map (row f xs)).Nodup :=
      List.nodup_cons.mpr ⟨fresh,nd⟩
    have sub : ((w ++ [a]) :: ws).map (row f xs) ⊆ tables xs xs.length := by
      intro r hr
      obtain ⟨u,_,rfl⟩ := List.mem_map.mp hr
      simpa only [row,List.length_map] using listed cover (row f xs u)
    have bound := fit next sub
    exact saturate f cover letters rep _ (List.mem_cons_of_mem _ start) next
  have closed (p : List A) (hp : row f xs p ∈ ws.map (row f xs)) (t : List A) :
      row f xs (p ++ t) ∈ ws.map (row f xs) := by
    induction t generalizing p with
    | nil => simpa only [List.append_nil] using hp
    | cons a t ih =>
      obtain ⟨w,hw,e⟩ := List.mem_map.mp hp
      obtain ⟨b,hb,same⟩ := rep a
      have known : row f xs (w ++ [b]) ∈ ws.map (row f xs) := by
        by_cases k : row f xs (w ++ [b]) ∈ ws.map (row f xs)
        · exact k
        exact False.elim (add ⟨w,hw,b,hb,k⟩)
      rw [row_step,e,← same,← row_step] at known
      simpa only [List.append_assoc,List.singleton_append] using ih (p ++ [a]) known
  exact ⟨ws,closed [] (List.mem_map_of_mem start)⟩
termination_by (tables xs xs.length).length - ws.length
decreasing_by
  rw [List.length_map,List.length_cons] at bound
  exact Nat.sub_lt_sub_left bound (Nat.lt_succ_self _)

private theorem least (r : List A → Nat) (ws : List (List A)) :
    ∃ m, ∀ w ∈ ws, r m ≤ r w := by
  induction ws with
  | nil => exact ⟨[],fun _ h => nomatch h⟩
  | cons w ws ih =>
    obtain ⟨m,h⟩ := ih
    by_cases le : r m ≤ r w
    · refine ⟨m,?_⟩
      intro t ht
      rcases List.mem_cons.mp ht with rfl | ht
      · exact le
      exact h t ht
    refine ⟨w,?_⟩
    intro t ht
    rcases List.mem_cons.mp ht with rfl | ht
    · exact Nat.le_refl _
    exact Nat.le_trans (Nat.le_of_not_ge le) (h t ht)

/-- The alphabet may be infinite when a finite list represents all its actions. -/
theorem exists_minimal_of_actions (f : A → X → X) (xs : List X) (cover : ∀ x, x ∈ xs)
    (letters : List A) (rep : ∀ a, ∃ b, b ∈ letters ∧ f a = f b) :
    ∃ w, Minimal f xs w := by
  obtain ⟨ws,h⟩ := saturate f cover letters rep [[]] List.mem_cons_self (by simp)
  obtain ⟨m,hm⟩ := least (rank f xs) ws
  refine ⟨m,fun w => ?_⟩
  obtain ⟨v,hv,e⟩ := List.mem_map.mp (h w)
  exact Nat.le_trans (hm v hv) (Nat.le_of_eq (congrArg (fun r => r.eraseDups.length) e))

theorem exists_minimal (f : A → X → X) (xs : List X) (cover : ∀ x, x ∈ xs)
    (letters : List A) (all : ∀ a, a ∈ letters) : ∃ w, Minimal f xs w :=
  exists_minimal_of_actions f xs cover letters (fun a => ⟨a,all a,rfl⟩)

/-! A new letter is any word of exactly k old letters. -/

abbrev Block (A : Type u) (k : Nat) := {w : List A // w.length = k}

def block (f : A → X → X) (k : Nat) (b : Block A k) : X → X := run f b.val

variable {k : Nat}

def unpack (bs : List (Block A k)) : List A := bs.flatMap Subtype.val

omit [DecidableEq X] in
theorem run_unpack (f : A → X → X) (bs : List (Block A k)) (x : X) :
    run (block f k) bs x = run f (unpack bs) x := by
  induction bs generalizing x with
  | nil => rfl
  | cons b bs ih =>
    change run (block f k) bs (run f b.val x) = run f (b.val ++ unpack bs) x
    rw [ih,run_append]

theorem rank_unpack (f : A → X → X) (xs : List X) (bs : List (Block A k)) :
    rank (block f k) xs bs = rank f xs (unpack bs) := by
  have eq : run (block f k) bs = run f (unpack bs) := funext (run_unpack f bs)
  rw [rank,image,eq]
  rfl

/-- The last incomplete block supplies its own padding letter, so the
empty alphabet is allowed. A complete final block requires no padding. -/
theorem pad (hk : 0 < k) (w : List A) :
    ∃ (bs : List (Block A k)) (t : List A), t.length < k ∧ unpack bs = w ++ t := by
  by_cases long : k ≤ w.length
  · obtain ⟨bs,t,short,e⟩ := pad hk (w.drop k)
    let b : Block A k := ⟨w.take k,by rw [List.length_take,Nat.min_eq_left long]⟩
    refine ⟨b :: bs,t,short,?_⟩
    change w.take k ++ unpack bs = w ++ t
    rw [e,← List.append_assoc,List.take_append_drop]
  cases w with
  | nil => exact ⟨[],[],hk,rfl⟩
  | cons a w =>
    let t := List.replicate (k - (a :: w).length) a
    have size : (a :: w ++ t).length = k := by
      simp only [t,List.length_cons,List.length_append,List.length_replicate] at *
      omega
    refine ⟨[⟨_,size⟩],t,?_,?_⟩
    · exact List.length_replicate ▸ Nat.sub_lt hk (Nat.succ_pos _)
    · exact List.append_nil _
termination_by w.length
decreasing_by rw [List.length_drop]; exact Nat.sub_lt (Nat.lt_of_lt_of_le hk long) hk

theorem minimal_block_iff (hk : 0 < k) (bs : List (Block A k)) :
    Minimal (block f k) xs bs ↔ Minimal f xs (unpack bs) := by
  constructor
  · intro h w
    obtain ⟨cs,t,_,e⟩ := pad hk w
    have le := h cs
    rw [rank_unpack,rank_unpack,e] at le
    exact Nat.le_trans le (rank_append_le ..)
  · intro h cs
    rw [rank_unpack,rank_unpack]
    exact h _

/-- The same numbers are attained as global minima at both scales. -/
theorem minimal_rank_iff (f : A → X → X) (xs : List X) (hk : 0 < k) (r : Nat) :
    (∃ bs, Minimal (block f k) xs bs ∧ rank (block f k) xs bs = r) ↔
    (∃ w, Minimal f xs w ∧ rank f xs w = r) := by
  constructor
  · rintro ⟨bs,h,e⟩
    exact ⟨unpack bs,(minimal_block_iff hk bs).mp h,(rank_unpack f xs bs).symm.trans e⟩
  · rintro ⟨w,h,rfl⟩
    obtain ⟨bs,t,_,e⟩ := pad hk w
    refine ⟨bs,(minimal_block_iff hk bs).mpr ?_,?_⟩
    · rw [e]
      exact h.append t
    · rw [rank_unpack,e]
      exact Nat.le_antisymm (rank_append_le ..) (h _)

end UHM.ScaleImage

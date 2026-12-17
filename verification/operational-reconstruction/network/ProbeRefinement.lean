import Std
set_option autoImplicit false

/-!
One extra binary probe on the seven nonzero binary words. A difference in
the refined observation is the original word together with the change bit
of the probe. No operation or measurement at site zero is used.
-/
namespace OperationalNetwork.ProbeRefinement

abbrev Word := Fin 8
abbrev Site := Fin 7
abbrev Probe := Site → Bool

def pos (x : Site) : Word := x.succ
def diff (x y : Site) : Word := pos x ^^^ pos y
def bit (a k : Word) : Bool :=
  let i := a.val &&& k.val
  (i % 2 + i / 2 % 2 + i / 4 % 2) % 2 == 1

def affineWord (a : Word) (c : Bool) : Probe := fun x => c ^^ bit a (pos x)
def Affine (p : Probe) : Prop := ∃ a c, p = affineWord a c

/-- At syndrome zero this leaves the entire probe unchanged. -/
def perturb (p : Probe) (s : Word) : Probe := fun x => p x ^^ (decide (pos x = s))

private def marked (p : Probe) (x : Site) : Word := if p x then pos x else 0

/-- XOR of all sites where the probe reads true. -/
def syndrome (p : Probe) : Word :=
  marked p 0 ^^^ marked p 1 ^^^ marked p 2 ^^^ marked p 3 ^^^
  marked p 4 ^^^ marked p 5 ^^^ marked p 6

/-- Recover the offset from 1+2=3, then the linear form from basis sites
    1, 2 and 4. The arguments to the probe are zero-based indices. -/
def offset (q : Probe) := q 0 ^^ q 1 ^^ q 2

def normal (q : Probe) : Word :=
  let d := offset q
  Fin.ofNat 8 ((q 0 ^^ d).toNat + 2 * (q 1 ^^ d).toNat + 4 * (q 3 ^^ d).toNat)

private def rows (a b c d e f g : Bool) : Probe
  | 0 => a
  | 1 => b
  | 2 => c
  | 3 => d
  | 4 => e
  | 5 => f
  | 6 => g

private theorem dataZero : ∀ a b c d e f g : Bool,
    let q := rows a b c d e f g
    syndrome q = 0 → ∀ x, q x = affineWord (normal q) (offset q) x := by decide

theorem zero_affine {q : Probe} (h : syndrome q = 0) :
    q = affineWord (normal q) (offset q) := by
  have eq : q = rows (q 0) (q 1) (q 2) (q 3) (q 4) (q 5) (q 6) := by
    funext x
    revert x
    simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
    repeat' first | apply And.intro | exact True.intro | rfl
  rw [eq] at h ⊢
  exact funext (dataZero _ _ _ _ _ _ _ h)

theorem affine_syndrome : ∀ a c, syndrome (affineWord a c) = 0 := by decide

private theorem affine_coordinates : ∀ a c,
    normal (affineWord a c) = a ∧ offset (affineWord a c) = c := by decide

theorem perturb_twice (p : Probe) (s : Word) : perturb (perturb p s) s = p := by
  funext x
  unfold perturb
  cases p x <;> cases decide (pos x = s) <;> rfl

theorem perturb_zero (p : Probe) : perturb p 0 = p := by
  funext x
  have h : ∀ y : Site, (decide (pos y = 0)) = false := by decide
  simp only [perturb, h, Bool.xor_false]

theorem syndrome_perturb (p : Probe) (s : Word) :
    syndrome (perturb p s) = syndrome p ^^^ s := by
  have change (x) : marked (perturb p s) x =
      marked p x ^^^ (if decide (pos x = s) then pos x else 0) := by
    unfold marked perturb
    have zero : ∀ k : Word, (0 ^^^ k) = k ∧ (k ^^^ 0) = k ∧ (k ^^^ k) = 0 := by decide
    cases p x <;> cases decide (pos x = s) <;> simp [(zero _).1, (zero _).2.1, (zero _).2.2]
  have check : ∀ k : Word,
      let v := fun i : Site => if decide (pos i = k) then pos i else 0
      v 0 ^^^ v 1 ^^^ v 2 ^^^ v 3 ^^^ v 4 ^^^ v 5 ^^^ v 6 = k := by decide
  unfold syndrome
  simp only [change]
  conv => rhs; rhs; rw [← check s]
  dsimp only
  letI : Std.Associative (α := Word) (· ^^^ ·) := ⟨by decide⟩
  letI : Std.Commutative (α := Word) (· ^^^ ·) := ⟨by decide⟩
  ac_rfl

def corrected (p : Probe) : Probe := perturb p (syndrome p)

theorem corrects (p : Probe) : syndrome (corrected p) = 0 := by
  rw [corrected, syndrome_perturb]
  exact (show ∀ s : Word, s ^^^ s = 0 by decide) _

/-- A constructive Hamming decomposition. It also covers affine probes
    themselves, in which case the exceptional site is absent. -/
theorem decompose (p : Probe) :
    p = perturb (affineWord (normal (corrected p)) (offset (corrected p))) (syndrome p) := by
  rw [← zero_affine (corrects p), corrected, perturb_twice]

theorem unique (p : Probe) {a s : Word} {c : Bool}
    (h : p = perturb (affineWord a c) s) :
    syndrome p = s ∧ normal (corrected p) = a ∧ offset (corrected p) = c := by
  have hs : syndrome p = s := by
    rw [h, syndrome_perturb, affine_syndrome]
    exact (show ∀ z : Word, 0 ^^^ z = z by decide) _
  refine ⟨hs, ?_⟩
  rw [corrected, hs, h, perturb_twice]
  exact affine_coordinates _ _

theorem affine_iff_zero (p : Probe) : Affine p ↔ syndrome p = 0 := by
  constructor
  · rintro ⟨a, c, rfl⟩
    exact affine_syndrome _ _
  · intro h
    exact ⟨_, _, zero_affine h⟩

/-- The only extra bit available to an observer of the difference. -/
def changeBit (p : Probe) (x y : Site) : Bool := p x ^^ p y

def Seen (p : Probe) (k : Word) (b : Bool) : Prop :=
  ∃ x y, diff x y = k ∧ changeBit p x y = b

def Stable (p : Probe) (k : Word) : Prop :=
  ∀ x y u v, diff x y = k → diff u v = k → changeBit p x y = changeBit p u v

def Split (p : Probe) (k : Word) : Prop := Seen p k false ∧ Seen p k true

private def hit (s : Word) (x y : Site) := (decide (pos x = s)) ^^ (decide (pos y = s))

/-- Every difference can avoid any marked site. It can cross the
    singleton cut exactly when the nonzero difference misses another site. -/
private theorem avoid : ∀ s k, ∃ x y, diff x y = k ∧ hit s x y = false := by decide

private theorem across : ∀ s k : Word,
    (∃ x y, diff x y = k ∧ hit s x y = true) ↔ k ≠ 0 ∧ s ≠ 0 ∧ k ≠ s := by decide

def baseline (p : Probe) (k : Word) := bit (normal (corrected p)) k

theorem response (p : Probe) (x y : Site) :
    changeBit p x y = (baseline p (diff x y) ^^ hit (syndrome p) x y) := by
  have linear : ∀ a i j, (bit a (pos i) ^^ bit a (pos j)) = bit a (diff i j) := by decide
  have algebra : ∀ a b c d e : Bool,
      ((a ^^ b ^^ d) ^^ (a ^^ c ^^ e)) = ((b ^^ c) ^^ (d ^^ e)) := by decide
  conv => lhs; rw [decompose p]
  unfold changeBit perturb affineWord baseline hit
  rw [algebra, linear]

theorem seen_iff (p : Probe) (k : Word) (b : Bool) :
    Seen p k b ↔ b = baseline p k ∨ (k ≠ 0 ∧ syndrome p ≠ 0 ∧ k ≠ syndrome p) := by
  constructor
  · rintro ⟨x, y, h, e⟩
    rw [response, h] at e
    cases hx : hit (syndrome p) x y with
    | true => exact Or.inr ((across _ _).mp ⟨x,y,h,hx⟩)
    | false => rw [hx, Bool.xor_false] at e; exact Or.inl e.symm
  · intro h
    by_cases same : b = baseline p k
    · obtain ⟨x,y,d,e⟩ := avoid (syndrome p) k
      exact ⟨x,y,d, by rw [response, d, e, Bool.xor_false, same]⟩
    · obtain ⟨x,y,d,e⟩ := (across (syndrome p) k).mpr (h.resolve_left same)
      refine ⟨x,y,d,?_⟩
      rw [response, d, e]
      exact (show ∀ i j : Bool, i ≠ j → (j ^^ true) = i by decide) _ _ same

theorem split_iff (p : Probe) (k : Word) :
    Split p k ↔ k ≠ 0 ∧ syndrome p ≠ 0 ∧ k ≠ syndrome p := by
  rw [Split, seen_iff, seen_iff]
  constructor
  · rintro ⟨h₁ | h, h₂ | h⟩
    · exact False.elim (Bool.false_ne_true (h₁.trans h₂.symm))
    all_goals exact h
  · exact fun h => ⟨.inr h, .inr h⟩

theorem stable_iff (p : Probe) (k : Word) :
    Stable p k ↔ k = 0 ∨ syndrome p = 0 ∨ k = syndrome p := by
  constructor
  · intro h
    by_cases hk : k = 0
    · exact .inl hk
    by_cases hs : syndrome p = 0
    · exact .inr (.inl hs)
    by_cases he : k = syndrome p
    · exact .inr (.inr he)
    obtain ⟨⟨x,y,d,e⟩,⟨u,v,f,g⟩⟩ := (split_iff p k).mpr ⟨hk,hs,he⟩
    exact False.elim (Bool.false_ne_true (e.symm.trans ((h x y u v d f).trans g)))
  · intro h x y u v d f
    have same (i j) (e : diff i j = k) : changeBit p i j = baseline p k := by
      refine ((seen_iff p k _).mp ⟨i,j,e,rfl⟩).resolve_right ?_
      rintro ⟨a,b,c⟩
      exact h.elim a (fun rest => rest.elim b c)
    exact (same x y d).trans (same u v f).symm

theorem affine_iff_stable (p : Probe) : Affine p ↔ ∀ k, Stable p k := by
  rw [affine_iff_zero]
  constructor
  · exact fun h k => (stable_iff p k).mpr (.inr (.inl h))
  · intro h
    have other : ∀ s : Word, ∃ k : Word, k ≠ 0 ∧ k ≠ s := by decide
    obtain ⟨k,hk,ne⟩ := other (syndrome p)
    exact (((stable_iff p k).mp (h k)).resolve_left hk).resolve_right ne

instance (p : Probe) (k : Word) (b : Bool) : Decidable (Seen p k b) := by
  unfold Seen
  infer_instance

/-- Count distinct refined differences directly over the possible pairs,
    retaining exactly the ones produced by at least one ordered input pair. -/
def symbols : List (Word × Bool) :=
  (List.finRange 8).flatMap fun k => [(k,false), (k,true)]

def realized (p : Probe) := symbols.filter fun t => decide (Seen p t.1 t.2)

theorem exactSymbols (p : Probe) : (realized p).Nodup ∧
    ∀ k b, (k,b) ∈ realized p ↔ Seen p k b := by
  have uniqueSymbols : symbols.Nodup := by decide
  have allSymbols (k b) : (k,b) ∈ symbols := by
    apply List.mem_flatMap.mpr
    exact ⟨k, List.mem_finRange k, by cases b <;> simp⟩
  exact ⟨uniqueSymbols.filter _, fun k b => by simp [realized, allSymbols]⟩

private def size (s : Word) : Nat :=
  ((List.finRange 8).map fun k => if k = 0 ∨ s = 0 ∨ k = s then 1 else 2).sum

theorem count (p : Probe) :
    (realized p).length = if syndrome p = 0 then 8 else 14 := by
  have one (k : Word) :
      ([(k,false), (k,true)].filter fun t => decide (Seen p t.1 t.2)).length =
      if k = 0 ∨ syndrome p = 0 ∨ k = syndrome p then 1 else 2 := by
    by_cases exception : k = 0 ∨ syndrome p = 0 ∨ k = syndrome p
    · have none : ¬ (k ≠ 0 ∧ syndrome p ≠ 0 ∧ k ≠ syndrome p) :=
        fun ⟨a,b,c⟩ => exception.elim a (fun x => x.elim b c)
      cases h : baseline p k <;> simp [seen_iff, none, exception, h]
    · have both : k ≠ 0 ∧ syndrome p ≠ 0 ∧ k ≠ syndrome p := by
        simpa using exception
      simp [seen_iff, both]
  have sum (ks : List Word) :
      ((ks.flatMap fun k => [(k,false), (k,true)]).filter
        fun t => decide (Seen p t.1 t.2)).length =
      (ks.map fun k => if k = 0 ∨ syndrome p = 0 ∨ k = syndrome p then 1 else 2).sum := by
    induction ks with
    | nil => rfl
    | cons k ks ih =>
      rw [List.flatMap_cons, List.filter_append, List.length_append, ih, one,
          List.map_cons, List.sum_cons]
  have sizes : ∀ s, size s = if s = 0 then 8 else 14 := by decide
  exact (sum (List.finRange 8)).trans (sizes _)

theorem nonAffine (p : Probe) (h : ¬ Affine p) :
    syndrome p ≠ 0 ∧ (realized p).length = 14 ∧
    ∀ k : Word, k ≠ 0 → (Stable p k ↔ k = syndrome p) ∧ (Split p k ↔ k ≠ syndrome p) := by
  have ne : syndrome p ≠ 0 := fun e => h ((affine_iff_zero p).mpr e)
  exact ⟨ne, by rw [count, ite_eq_right ne], fun k hk => by simp [stable_iff, split_iff, hk, ne]⟩

end OperationalNetwork.ProbeRefinement

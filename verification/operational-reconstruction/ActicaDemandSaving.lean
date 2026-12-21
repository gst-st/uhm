import ActicaDirectDemand
set_option autoImplicit false

/-! Count how many actual direct moves can be saved when fulfilling
two final demands together. Each separate trial starts in the same state.
The combined trial must leave both demands satisfied at a single endpoint. -/
namespace UHM.DemandSaving
open BondTree DirectDemand

variable {V : Type}

def join (p q : Field V) : Field V := fun i => p i || q i
def both (p q : Field V) : Field V := fun i => p i && q i

theorem combine (a b c d y : Field V) :
    Meets (join a c) (join b d) y ↔ Meets a b y ∧ Meets c d y := by
  constructor
  · rintro ⟨p,q⟩
    exact ⟨⟨fun i e => p i (by simp [join,e]),fun i e => q i (by simp [join,e])⟩,
           ⟨fun i e => p i (by simp [join,e]),fun i e => q i (by simp [join,e])⟩⟩
  rintro ⟨⟨p,q⟩,⟨u,v⟩⟩
  exact ⟨fun i e => (Bool.or_eq_true_iff.mp e).elim (p i) (u i),
         fun i e => (Bool.or_eq_true_iff.mp e).elim (q i) (v i)⟩

private theorem sum_masks (vs : List V) (p q x : Field V) :
    mass vs (join p q) x + mass vs (both p q) x = mass vs p x + mass vs q x := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    have cons (u : Field V) : mass (i::vs) u x = (u i && x i).toNat + mass vs u x := by
      simp [mass]
    rw [cons,cons,cons,cons]
    change ((p i || q i) && x i).toNat + _ + (((p i && q i) && x i).toNat + _) = _
    cases p i <;> cases q i <;> cases x i <;> simp <;> omega

private theorem empty (vs : List V) (x : Field V) {a c : Field V} (h : Disjoint a c) :
    mass vs (both a c) x = 0 := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    have z : both a c i = false := by
      cases e : a i
      · simp [both,e]
      simp [both,e,h i e]
    simp [mass,z] at ih ⊢
    exact ih

/-- Each move has a sending and a receiving end. Slack counts how many
ends of one kind are not needed for the outstanding demands of that kind. -/
def slack (u v : Nat) := max u v - u

def gain (vs : List V) (a b c d x : Field V) :=
  let l := mass vs a (vacant x)
  let r := mass vs b x
  let k := mass vs c (vacant x)
  let t := mass vs d x
  min (slack l r + slack k t + mass vs (both a c) (vacant x))
      (slack r l + slack t k + mass vs (both b d) x)

/-- A counting identity for masks. Its operational interpretation requires
feasibility, as in `execution` below. -/
theorem saving (vs : List V) (a b c d x : Field V) :
    distance vs (join a c) (join b d) x + gain vs a b c d x =
      distance vs a b x + distance vs c d x := by
  have add := sum_masks vs a c (vacant x)
  have sub := sum_masks vs b d x
  dsimp [distance,gain,slack]
  rw [Nat.max_comm (mass vs b x),Nat.max_comm (mass vs d x)]
  omega

/-- Without overlapping like requirements all savings come from matching
the excess of one kind in one demand to the opposite excess in the other. -/
theorem opposite (vs : List V) (x : Field V) {a b c d : Field V}
    (filled : Disjoint a c) (cleared : Disjoint b d) :
    let l := mass vs a (vacant x)
    let r := mass vs b x
    let k := mass vs c (vacant x)
    let t := mass vs d x
    gain vs a b c d x = min (l-r) (t-k) + min (r-l) (k-t) := by
  dsimp [gain,slack]
  rw [empty vs _ filled,empty vs _ cleared]
  omega

variable [DecidableEq V] {vs : List V} (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
include nd all

theorem execution (a b c d x : Field V) (n : Nat) :
    Attain (join a c) (join b d) x n ↔
    Fits vs (join a c) (join b d) x ∧
      distance vs a b x + distance vs c d x ≤ n + gain vs a b c d x := by
  rw [criterion nd all,← saving]
  exact and_congr Iff.rfl Nat.add_le_add_iff_right.symm

theorem separately {a b c d x : Field V} (h : Fits vs (join a c) (join b d) x) :
    Fits vs a b x ∧ Fits vs c d x := by
  obtain ⟨y,w,ok⟩ := optimal nd all h
  obtain ⟨p,q⟩ := (combine _ _ _ _ _).mp ok
  exact ⟨(lower nd all w p).1,(lower nd all w q).1⟩

theorem strict {a b c d x : Field V} (h : Fits vs (join a c) (join b d) x)
    (filled : Disjoint a c) (cleared : Disjoint b d) :
    let l := mass vs a (vacant x)
    let r := mass vs b x
    let k := mass vs c (vacant x)
    let t := mass vs d x
    (∃ n, Attain (join a c) (join b d) x n ∧ n < distance vs a b x + distance vs c d x) ↔
      (r < l ∧ k < t) ∨ (l < r ∧ t < k) := by
  have eq := opposite vs x filled cleared
  have add := saving vs a b c d x
  dsimp only at eq ⊢
  constructor
  · rintro ⟨n,ok,lt⟩
    have le := ((criterion nd all _ _ _ n).mp ok).2
    by_cases lr : mass vs b x < mass vs a (vacant x)
    · exact .inl ⟨lr,by omega⟩
    exact .inr ⟨by omega,by omega⟩
  intro p
  refine ⟨_,(criterion nd all _ _ _ _).mpr ⟨h,Nat.le_refl _⟩,?_⟩
  rcases p with ⟨_,_⟩|⟨_,_⟩ <;> omega

end UHM.DemandSaving

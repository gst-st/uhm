import ActicaContactPanel
set_option autoImplicit false

/-! Capacity is counted in retained two-tap routes, not bits. The
ambient carriers need not be finite or have decidable equality. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} {L : X → X → X} {lamp : X → Bool}

def visible (L : X → X → X) (lamp : X → Bool) (p : List (Device X)) (z : X) :=
  lit (report L lamp p z)

def Keeps (L : X → X → X) (lamp : X → Bool) (p q : List (Device X)) :=
  ∀ z w, report L lamp q z = report L lamp q w → report L lamp p z = report L lamp p w

def tally (f : X → Bool) : List X → Nat
  | [] => 0
  | x::xs => (if f x then 1 else 0) + tally f xs

theorem positive (f : X → Bool) (xs : List X) :
    0 < tally f xs ↔ ∃ x, x ∈ xs ∧ f x = true := by
  induction xs with
  | nil => simp only [tally,List.not_mem_nil,false_and,exists_false,Nat.lt_irrefl]
  | cons x xs ih =>
    rw [tally]
    constructor
    · intro pos
      cases e : f x with
      | true => exact ⟨x,List.mem_cons_self,e⟩
      | false =>
        rw [e] at pos
        obtain ⟨y,m,t⟩ := ih.mp (by simpa only [Bool.false_eq_true,ite_false,Nat.zero_add] using pos)
        exact ⟨y,List.mem_cons_of_mem _ m,t⟩
    · rintro ⟨y,m,t⟩
      rcases List.mem_cons.mp m with rfl | tail
      · rw [t]; exact Nat.add_pos_left (by decide) _
      · exact Nat.add_pos_right _ (ih.mpr ⟨y,tail,t⟩)

/-- Repeated samples cannot certify the loss of two distinct values. -/
theorem oneAtMost (f : X → Bool) (xs : List X) (once : xs.Nodup) :
    tally f xs ≤ 1 ↔ ∀ x, x ∈ xs → ∀ y, y ∈ xs → f x = true → f y = true → x = y := by
  induction xs with
  | nil =>
    exact ⟨fun _ _ m => False.elim (List.not_mem_nil m),fun _ => Nat.zero_le _⟩
  | cons x xs ih =>
    obtain ⟨fresh,rest⟩ := List.nodup_cons.mp once
    rw [tally]
    constructor
    · intro h u m v n fu fv
      have noOther (y : X) (inList : y ∈ xs) (yes : f y = true) (litX : f x = true) : False := by
        have pos := (positive f xs).mpr ⟨y,inList,yes⟩
        simp only [litX,ite_true] at h
        omega
      rcases List.mem_cons.mp m with h1|hm <;> rcases List.mem_cons.mp n with h2|hn
      · exact h1.trans h2.symm
      · exact False.elim (noOther _ hn fv (h1 ▸ fu))
      · exact False.elim (noOther _ hm fu (h2 ▸ fv))
      · exact (ih rest).mp (by omega) _ hm _ hn fu fv
    · intro unique
      cases e : f x with
      | false =>
        simp only [Bool.false_eq_true,ite_false,Nat.zero_add]
        exact (ih rest).mpr fun u m v n => unique u (List.mem_cons_of_mem _ m)
          v (List.mem_cons_of_mem _ n)
      | true =>
        have z : ¬ 0 < tally f xs := by
          intro pos
          obtain ⟨y,m,t⟩ := (positive f xs).mp pos
          have eq := unique x List.mem_cons_self y (List.mem_cons_of_mem _ m) e t
          exact fresh (eq.symm ▸ m)
        simp only [ite_true]
        omega

theorem complement (f : X → Bool) (xs : List X) :
    tally f xs + tally (fun x => !f x) xs = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [tally,tally,List.length_cons]
    cases f x <;> simp only [Bool.not_true,Bool.not_false,Bool.false_eq_true,ite_false,ite_true] <;> omega

theorem union (f g : X → Bool) (xs : List X) :
    tally (fun x => f x || g x) xs ≤ tally f xs + tally g xs := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    rw [tally,tally,tally]
    cases f x <;> cases g x <;> simp only [Bool.or_true,Bool.or_false,Bool.false_eq_true,ite_true,ite_false] <;> omega

variable (law : Law L) (single : Single lamp)
include law single

theorem capacity (p : List (Device X)) (xs : List X) (once : xs.Nodup) :
    tally (visible L lamp p) xs ≤ 2*p.length := by
  induction p with
  | nil =>
    have empty : ¬ 0 < tally (visible L lamp []) xs := by
      intro pos
      obtain ⟨_,_,h⟩ := (positive _ _).mp pos
      cases h
    exact Nat.le_of_not_gt empty
  | cons s p ih =>
    let f := effect L s.head
    let g := effect L s.drive ∘ f
    have tap (v : X → X) (h : Function.Injective v) :
        tally (lamp ∘ v) xs ≤ 1 :=
      (oneAtMost _ xs once).mpr fun x _ y _ litX litY => h (single _ _ litX litY)
    have l := tap f (faithful law _)
    have r := tap g ((faithful law _).comp (faithful law _))
    apply Nat.le_trans (union (fun z => lamp (f z) || lamp (g z)) (visible L lamp p) xs)
    have add := union (lamp ∘ f) (lamp ∘ g) xs
    rw [List.length_cons]
    exact Nat.le_trans (Nat.add_le_add add ih) (by omega)

theorem lower (p : List (Device X)) (xs : List X) (once : xs.Nodup)
    (separates : Function.Injective (report L lamp p)) :
    xs.length ≤ 2*p.length+1 := by
  have h := capacity law single p xs once
  have k : tally (fun x => !visible L lamp p x) xs ≤ 1 := by
    refine (oneAtMost _ xs once).mpr ?_
    intro x _ y _ l r
    exact separates (dark lamp p (Bool.not_eq_true' _ |>.mp l) (Bool.not_eq_true' _ |>.mp r))
  have total := complement (visible L lamp p) xs
  omega

theorem keepsIff (p q : List (Device X)) :
    Keeps L lamp p q ↔ ∀ x y, visible L lamp q x = false → visible L lamp q y = false →
      x = y ∨ (visible L lamp p x = false ∧ visible L lamp p y = false) := by
  constructor
  · exact fun h x y u v => (partition lamp law single p x y).mp (h x y (dark lamp q u v))
  · intro h x y e
    rcases (partition lamp law single q x y).mp e with rfl|⟨u,v⟩
    · rfl
    · exact (partition lamp law single p x y).mpr (h _ _ u v)

end UHM.ContactTrace.Panel

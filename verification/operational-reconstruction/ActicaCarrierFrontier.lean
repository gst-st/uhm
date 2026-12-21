import ActicaCarrierCycle
set_option autoImplicit false

namespace UHM.CarrierNeed
open LearningLoop

variable {F W : Table} {V : Type} {E : V → V → Prop}
  {p q : V → Slot} {n : Nat}

def Uniform (p : V → Slot) :=
  ∀ i j x y, p i = some x → p j = some y → x = y

/-- Exact reprinting and no spare site. Every event leaves either
one occupied site or two equal ones. -/
theorem together {E : Bool → Bool → Prop} {p q : Bool → Slot}
    (h : Step E F Eq p q) : Uniform q := by
  obtain ⟨i,j,ne,_,on,_⟩ := h
  have same {a b c d : Slot} (t : Contact F Eq a b c d) {x y}
      (u : c = some x) (v : d = some y) : x = y := by
    cases t with
    | write eq => exact ((Option.some.inj u).symm.trans eq).trans (Option.some.inj v)
    | join _ _ => contradiction
  intro a b x y u v
  cases i <;> cases j <;> cases a <;> cases b <;>
    first | contradiction | exact Option.some.inj (u.symm.trans v) |
      exact same on u v | exact (same on v u).symm

theorem on_equal (agree : Uniform p) (e : Step E F Eq p q) :
    Step E (fun x y => y ≤ x) Eq p q := by
  obtain ⟨i,j,ne,edge,on,off⟩ := e
  refine ⟨i,j,ne,edge,?_,off⟩
  have localize {a b c d}
      (same : ∀ x y, a = some x → b = some y → x = y) (h : Contact F Eq a b c d) :
      Contact (fun x y => y ≤ x) Eq a b c d := by
    cases h with
    | write eq => exact .write eq
    | join _ _ =>
      obtain rfl := same _ _ rfl rfl
      exact .join (Nat.le_refl _) (Nat.le_refl _)
  exact localize (agree i j) on

theorem two_sites {E : Bool → Bool → Prop} {p : Bool → Slot}
    (h : Walk E F Eq p (n+1) p) : False := by
  have start : Uniform p := by
    cases h with
    | next _ last => exact together last
  have carry {q m} (path : Walk E F Eq p m q) :
      Uniform q ∧ Walk E (fun x y => y ≤ x) Eq p m q := by
    induction path with
    | nil => exact ⟨start,.nil⟩
    | next _ e ih => exact ⟨together e,.next ih.2 (on_equal ih.1 e)⟩
  exact excludes (F := fun x y => y ≤ x) (fun _ _ => Iff.rfl) Bool [false,true]
    (by decide) (by intro i; cases i <;> decide) E Eq p n (carry h).2

/-- A lower bound on the maximum at the END of the path, even if
levels were temporarily higher. The witness gives a new binary test. -/
theorem new_test (xs : List V) (nd : xs.Nodup) (all : ∀ v, v ∈ xs)
    (law : UnitLaw F) (path : Walk E F W p n q)
    (B : Nat) (long : xs.length * scale B < sum xs (fun i => weight (p i)) + n) :
    ∃ v i, q v = some i ∧ B < i ∧ refused i i ≠ refused i (i+1) ∧
      ∀ b, b ≤ B → refused b i = refused b (i+1) := by
  have scan (ys : List V) :
      (∀ v ∈ ys, ∀ i, q v = some i → i ≤ B) ∨
        (∃ v i, q v = some i ∧ B < i) := by
    induction ys with
    | nil => exact .inl (by intro v h; contradiction)
    | cons v vs ih =>
      rcases ih with a|a
      · have split : (∀ i, q v = some i → i ≤ B) ∨ (∃ i, q v = some i ∧ B < i) := by
          cases q v with
          | none => exact .inl (by intro i e; contradiction)
          | some i =>
            rcases Nat.lt_or_ge B i with lt|le
            · exact .inr ⟨i,rfl,lt⟩
            exact .inl (by intro j e; cases e; exact le)
        rcases split with ok|⟨i,eq,lt⟩
        · left
          intro u hu
          rcases List.mem_cons.mp hu with rfl|mem
          · exact ok
          exact a u mem
        exact .inr ⟨v,i,eq,lt⟩
      exact .inr a
  rcases scan xs with limit|⟨v,i,eq,lt⟩
  · exact False.elim (Nat.not_le_of_gt long
      (capacity xs nd all law path B (fun v => limit v (all v))))
  refine ⟨v,i,eq,lt,(erasure i).2,?_⟩
  intro b le
  have h := Nat.lt_of_le_of_lt le lt
  exact ((bit b i).mpr h).trans ((bit b (i+1)).mpr (Nat.lt_succ_of_lt h)).symm

end UHM.CarrierNeed

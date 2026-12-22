import EndogenousCarrier
import OrderFeedback
set_option autoImplicit false

/-! Infer from an autonomous map whether the ordering of two known
pulses needs a signal. Multiple explanations of a tie stay admissible.
Independently classify local reversible binary contacts. -/
namespace UHM.EndogenousCells
open OrderFeedback

abbrev Pair := Bool × Bool
def stock (x : Pair) := x.1.toNat + x.2.toNat

theorem localLaw (C : Pair → Pair) (preserve : ∀ x, stock (C x) = stock x)
    (separate : C (true,false) ≠ C (false,true)) : C = id ∨ C = Prod.swap := by
  have zeros : ∀ x, stock x = stock (false,false) → x = (false,false) := by
    rintro ⟨(_|_),(_|_)⟩ <;> decide
  have ones : ∀ x, stock x = stock (true,true) → x = (true,true) := by
    rintro ⟨(_|_),(_|_)⟩ <;> decide
  have cross : ∀ x y, stock x = stock (true,false) → stock y = stock (false,true) →
      x ≠ y → (x = (true,false) ∧ y = (false,true)) ∨
        (x = (false,true) ∧ y = (true,false)) := by
    rintro ⟨(_|_),(_|_)⟩ ⟨(_|_),(_|_)⟩ <;> decide
  have a := zeros _ (preserve _)
  have b := ones _ (preserve _)
  rcases cross _ _ (preserve _) (preserve _) separate with h|h
  · left
    funext x
    rcases x with ⟨(_|_),(_|_)⟩
    · exact a
    · exact h.2
    · exact h.1
    · exact b
  · right
    funext x
    rcases x with ⟨(_|_),(_|_)⟩
    · exact a
    · exact h.2
    · exact h.1
    · exact b

theorem transfer (C : Pair → Pair) (preserve : ∀ x, stock (C x) = stock x)
    (separate : C (true,false) ≠ C (false,true)) (active : ∃ x, C x ≠ x) :
    C = Prod.swap := by
  rcases localLaw C preserve separate with h|h
  · obtain ⟨x,ne⟩ := active
    exact False.elim (ne (congrFun h x))
  · exact h

variable {X O : Type} (F A B : X → X)
def Takes (x : X) (b : Bool) := order A B b x = F x
def Admits := ∀ x, Takes F A B x false ∨ Takes F A B x true

variable (h : X → O)
/-- No pair sharing a reading forces opposite orders. -/
def Clear := ∀ x y, h x = h y → x ≠ y → ¬ Takes F A B x false → Takes F A B y true

theorem constant_iff [DecidableEq X] (xs : List X) (cover : ∀ x, x ∈ xs) :
    (¬ ∃ b, ∀ x, Takes F A B x b) ↔
    ∃ x y, ¬ Takes F A B x false ∧ ¬ Takes F A B y true := by
  have missed (b : Bool) (e : ¬ ∀ x, Takes F A B x b) : ∃ x, ¬ Takes F A B x b := by
    unfold Takes at *
    by_cases found : ∃ x ∈ xs, order A B b x ≠ F x
    · obtain ⟨x,_,bad⟩ := found
      exact ⟨x,bad⟩
    exact False.elim (e (fun x => Decidable.byContradiction (fun bad => found ⟨x,cover x,bad⟩)))
  constructor
  · intro no
    obtain ⟨x,a⟩ := missed false (fun w => no ⟨_,w⟩)
    obtain ⟨y,b⟩ := missed true (fun w => no ⟨_,w⟩)
    exact ⟨x,y,a,b⟩
  · rintro ⟨x,y,a,b⟩ ⟨(_|_),c⟩
    · exact a (c _)
    · exact b (c _)

variable [DecidableEq X] [DecidableEq O] (xs : List X)
def selector (o : O) : Bool :=
  xs.any fun x => decide (h x = o ∧ order A B false x ≠ F x)

theorem inferred (cover : ∀ x, x ∈ xs) (possible : Admits F A B) (clear : Clear F A B h) :
    loop (order A B) h (selector F A B h xs) = F := by
  funext x
  unfold loop selector
  cases e : xs.any (fun y => decide (h y = h x ∧ order A B false y ≠ F y)) with
  | true =>
    obtain ⟨y,_,yes⟩ := List.any_eq_true.mp e
    obtain ⟨same,forced⟩ := of_decide_eq_true yes
    by_cases d : y = x
    · subst y; exact (possible x).resolve_left forced
    exact clear y x same d forced
  | false =>
    by_cases yes : order A B false x = F x
    · exact yes
    · have hit := List.any_eq_true.mpr
        (show ∃ y ∈ xs, decide (h y = h x ∧ order A B false y ≠ F y) = true from
          ⟨x,cover x,decide_eq_true ⟨rfl,yes⟩⟩)
      rw [e] at hit
      contradiction

theorem characterization (cover : ∀ x, x ∈ xs) :
    (∃ rule, loop (order A B) h rule = F) ↔ Admits F A B ∧ Clear F A B h := by
  constructor
  · rintro ⟨rule,ok⟩
    have actual (x : X) : Takes F A B x (rule (h x)) := congrFun ok x
    constructor
    · intro x
      have a := actual x
      cases e : rule (h x) with
      | false => rw [e] at a; exact .inl a
      | true => rw [e] at a; exact .inr a
    · intro x y e _ bad
      have a := actual x
      have b := actual y
      rw [e] at a
      cases u : rule (h y) with
      | false => rw [u] at a; exact False.elim (bad a)
      | true => rw [u] at b; exact b
  · rintro ⟨p,c⟩
    exact ⟨_,inferred F A B h xs cover p c⟩

end UHM.EndogenousCells

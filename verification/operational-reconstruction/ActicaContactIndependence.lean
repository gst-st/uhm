import ActicaSingleContact
set_option autoImplicit false

/-! Independently remove each of the three operational laws. Even requiring
conservation in advance would not repair any of the three failures. -/
namespace UHM.ContactIndependence
open BondTree SingleContact

variable {V : Type}

def Preserves (vs : List V) (F : Field V → Field V) :=
  ∀ x, mass vs (fun _ => true) (F x) = mass vs (fun _ => true) x

def Elementary [DecidableEq V] (F : Field V → Field V) :=
  F = id ∨ ∃ a b, a ≠ b ∧ F = exchange (a,b)

private theorem compare (vs : List V) (x y : Field V) (h : Below x y) :
    mass vs (fun _ => true) x ≤ mass vs (fun _ => true) y ∧
    (mass vs (fun _ => true) x = mass vs (fun _ => true) y → ∀ i ∈ vs, x i = y i) := by
  induction vs with
  | nil => exact ⟨Nat.le_refl _,by simp⟩
  | cons i vs ih =>
    have row (z : Field V) : mass (i::vs) (fun _ => true) z =
        (z i).toNat + mass vs (fun _ => true) z := by simp [mass]
    rw [row,row]
    have ht := h i
    have le : (x i).toNat ≤ (y i).toNat := by
      cases a : x i <;> cases b : y i <;> simp [a,b] at ht ⊢
    refine ⟨Nat.add_le_add le ih.1,?_⟩
    intro e j mem
    rcases List.mem_cons.mp mem with rfl|inside
    · have bit : (x j).toNat = (y j).toNat := by omega
      cases a : x j <;> cases b : y j <;> simp [a,b] at bit ⊢
    exact ih.2 (by omega) j inside

/-- On a single weight layer the inclusion test accepts every map,
even if the map itself does not preserve the layer. -/
theorem layer (vs : List V) (all : ∀ i, i ∈ vs) (F : Field V → Field V)
    (x y : Field V) (same : mass vs (fun _ => true) x = mass vs (fun _ => true) y)
    (le : Below x y) : Below (F x) (F y) := by
  have e : x = y := funext fun i => (compare vs x y le).2 same i (all i)
  rw [e]
  exact fun _ h => h

abbrev Three := Option Bool
def triangle : List Three := [none,some false,some true]

private theorem full (i : Three) : i ∈ triangle := by
  cases i with
  | none => decide
  | some b => cases b <;> decide

def gated (x : Field Three) : Field Three :=
  if x none then exchange (some false,some true) x else x

theorem without_order :
    Preserves triangle gated ∧ (∀ x, gated (gated x) = x) ∧ OneLoss gated ∧
    ¬ SingleContact.Monotone gated ∧ ¬ Elementary gated := by
  have fail : ¬ SingleContact.Monotone gated := by
    let x : Field Three := atom (some false)
    let y : Field Three := fun i => decide (i ≠ some true)
    intro h
    have le : Below x y := by
      intro i e
      have eq : i = some false := of_decide_eq_true e
      rw [eq]
      rfl
    have bad : false = true := h _ _ le (some false) rfl
    contradiction
  have swap := (criterion triangle full _).mpr
    (.inr ⟨some false,some true,by decide,rfl⟩)
  refine ⟨?_,?_,?_,fail,fun h => fail ((criterion triangle full _).mpr h).1⟩
  · intro x
    unfold gated
    split
    · exact conserved triangle (by decide) full _ swap x
    rfl
  · intro x
    have control : exchange (some false,some true) x none = x none := rfl
    cases e : x none <;> simp [gated,e,control]
  intro x i j a b c d
  cases e : x none with
  | false => simp [gated,e,a] at c
  | true =>
    simp only [gated,e,ite_true] at c d
    exact swap.2.2 x i j a b c d

def next : Three → Three
  | none => some false
  | some false => some true
  | some true => none

def rotate (x : Field Three) : Field Three := fun i => x (next i)

private theorem near (i j : Three) : i = j ∨ next i = j ∨ next j = i := by
  rcases i with _|(_|_) <;> rcases j with _|(_|_) <;> decide

theorem without_return :
    Preserves triangle rotate ∧ SingleContact.Monotone rotate ∧ OneLoss rotate ∧
    ¬ (∀ x, rotate (rotate x) = x) ∧ ¬ Elementary rotate := by
  have fail : ¬ (∀ x, rotate (rotate x) = x) := by
    intro h
    have bad : false = true := congrFun (h (atom none)) none
    contradiction
  refine ⟨?_,fun _ _ h i => h (next i),?_,fail,
    fun h => fail ((criterion triangle full _).mpr h).2.1⟩
  · intro x
    simp [mass,triangle,rotate,next]
    omega
  intro x i j a b c d
  unfold rotate at c d
  rcases near i j with e|e|e
  · exact e
  · rw [e,b] at c
    contradiction
  rw [e,a] at d
  contradiction

abbrev Four := Bool × Bool
def square : List Four := [(false,false),(false,true),(true,false),(true,true)]
def twin (x : Field Four) : Field Four := fun i => x (i.1,!i.2)

theorem without_bound :
    Preserves square twin ∧ SingleContact.Monotone twin ∧ (∀ x, twin (twin x) = x) ∧
    ¬ OneLoss twin ∧ ¬ Elementary twin := by
  have fail : ¬ OneLoss twin := by
    intro h
    have e := h (fun i => !i.2) (false,false) (true,false) rfl rfl rfl rfl
    contradiction
  have cover (i : Four) : i ∈ square := by
    rcases i with ⟨a,b⟩
    cases a <;> cases b <;> decide
  refine ⟨?_,fun _ _ h i => h (i.1,!i.2),?_,fail,
    fun h => fail ((criterion square cover _).mpr h).2.2⟩
  · intro x
    simp [mass,square,twin]
    omega
  intro x
  funext i
  simp [twin]

end UHM.ContactIndependence

import ActicaContactRow
set_option autoImplicit false

/-! A test for a state energy on the full cube of two-way interventions.
The computed primitive erases coordinates in any covering list. -/
namespace UHM.ContactField
open ContactRow

abbrev State (V : Type) := V → Bool
abbrev Reading (V : Type) := State V → V → Int
abbrev Table (V : Type) := State V → V → Row
variable {V : Type} [DecidableEq V]

def toggle (x : State V) (i : V) : State V := fun j => if j = i then !x j else x j

@[simp] theorem twice (x : State V) (i : V) : toggle (toggle x i) i = x := by
  funext j
  by_cases h : j = i <;> simp [toggle,h]

theorem commute (x : State V) (i j : V) : toggle (toggle x i) j = toggle (toggle x j) i := by
  funext k
  by_cases a : k = i <;> by_cases b : k = j <;> simp [toggle,a,b] <;> split <;> simp

def fee (T : Table V) : Reading V := fun x i => cost (T x i)

def Exact (g : Reading V) (E : State V → Int) :=
  ∀ x i, g x i = E (toggle x i) - E x

def Closed (g : Reading V) :=
  (∀ x i, g x i + g (toggle x i) i = 0) ∧
    ∀ x i j, g x i + g (toggle x i) j = g x j + g (toggle x j) i

def erase (x : State V) (i : V) := if x i then toggle x i else x
def paid (g : Reading V) (x : State V) (i : V) := if x i then g x i else 0

def potential (g : Reading V) : List V → State V → Int
  | [], _ => 0
  | j::js, x => potential g js (erase x j) - paid g x j

variable {g : Reading V} {E : State V → Int}

theorem necessary (h : Exact g E) : Closed g := by
  constructor
  · intro x i
    rw [h,h,twice]
    omega
  intro x i j
  rw [h,h,h,h,commute x i j]
  omega

theorem integrate (h : Closed g) (vs : List V) (i : V) (mem : i ∈ vs) (x : State V) :
    g x i = potential g vs (toggle x i) - potential g vs x := by
  induction vs generalizing x with
  | nil => contradiction
  | cons j js ih =>
    rw [potential,potential]
    by_cases eq : j = i
    · subst j
      have a := h.1 x i
      have b : toggle x i i = !x i := by simp [toggle]
      cases t : x i <;> simp [erase,paid,b,t] <;> omega
    have a := ih (List.mem_of_ne_of_mem (Ne.symm eq) mem) (erase x j)
    have b : toggle x i j = x j := by simp [toggle,eq]
    have c := h.2 x i j
    cases t : x j <;> simp [erase,paid,b,t,commute x i j] at a ⊢ <;> omega

theorem criterion (vs : List V) (all : ∀ i, i ∈ vs) :
    (∃ E, Exact g E) ↔ Closed g :=
  ⟨fun ⟨_,h⟩ => necessary h, fun h => ⟨potential g vs,fun x i => integrate h vs i (all i) x⟩⟩

/-- Invariance on flips outside a set implies determination by that set. -/
theorem depends {Y : Type} (f : State V → Y) (keep : V → Prop)
    (free : ∀ x i, ¬keep i → f (toggle x i) = f x)
    (vs : List V) {x y : State V} (h : ∀ i, x i ≠ y i → i ∈ vs ∧ ¬keep i) : f x = f y := by
  induction vs generalizing x with
  | nil =>
    have same : x = y := funext fun i => by
      by_cases a : x i = y i
      · exact a
      exact False.elim (List.not_mem_nil (h i a).1)
    rw [same]
  | cons j js ih =>
    by_cases e : x j = y j
    · exact ih fun i ne => ⟨List.mem_of_ne_of_mem (by rintro rfl; contradiction) (h i ne).1,(h i ne).2⟩
    rw [← free x j (h j e).2]
    apply ih
    intro i ne
    by_cases a : i = j
    · subst i
      cases b : x j <;> cases c : y j <;> simp [toggle,b,c] at e ne
    simp [toggle,a] at ne
    exact ⟨List.mem_of_ne_of_mem a (h i ne).1,(h i ne).2⟩

theorem unique_offset (vs : List V) (all : ∀ i, i ∈ vs) {D : State V → Int}
    (a : Exact g E) (b : Exact g D) (x y : State V) : E x - D x = E y - D y := by
  apply depends (fun z => E z - D z) (fun _ => False) _ vs (fun i _ => ⟨all i,id⟩)
  intro z i _
  have e := a z i
  have d := b z i
  omega

def difference (g : Reading V) (x : State V) (i j : V) := g (toggle x i) j - g x j

theorem reciprocity (h : Closed g) (x : State V) (i j : V) :
    difference g x i j = difference g x j i := by
  unfold difference
  have a := h.2 x i j
  omega

theorem contact (T : Table V) (x : State V) (i j : V) :
    reply (T (toggle x i) j) = reply (T x j) ↔
      difference (fee T) x i j = 0 ∧ reserve (T (toggle x i) j) = reserve (T x j) := by
  rw [components]
  unfold difference fee
  exact and_congr (by constructor <;> intro a <;> omega) Iff.rfl

end UHM.ContactField

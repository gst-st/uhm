import ActicaContactField
set_option autoImplicit false

/-! A cut can separate the inferred energy exactly when no contextual
price change crosses it. Residual start-up requirements are tested separately. -/
namespace UHM.ContactCut
open ContactRow ContactField
variable {V : Type} [DecidableEq V]

def mix (s : V → Bool) (x y : State V) : State V :=
  fun i => if s i then x i else y i

def Separate (s : V → Bool) (E : State V → Int) :=
  ∀ x y, E x + E y = E (mix s x y) + E (mix s y x)

def Local {Y : Type} (s : V → Bool) (f : State V → V → Y) :=
  ∀ x y i, (∀ j, s j = s i → x j = y j) → f x i = f y i

theorem locality {Y : Type} (vs : List V) (all : ∀ i, i ∈ vs)
    (s : V → Bool) (f : State V → V → Y) :
    Local s f ↔ ∀ x i j, s j ≠ s i → f (toggle x j) i = f x i := by
  constructor
  · intro h x i j d
    apply h
    intro k e
    have a : k ≠ j := by rintro rfl; contradiction
    simp [toggle,a]
  intro h x y i a
  apply depends (fun z => f z i) (fun j => s j = s i) (fun z j d => h z i j d) vs
  exact fun j ne => ⟨all j,fun eq => ne (a j eq)⟩

variable {g : Reading V} {E : State V → Int} {s : V → Bool}

private theorem mixed (x y : State V) (i : V) (h : s i = true) :
    mix s (toggle x i) y = toggle (mix s x y) i ∧ mix s y (toggle x i) = mix s y x := by
  constructor <;> funext j <;> by_cases a : j = i <;> simp [mix,toggle,a,h]

private theorem other (x y : State V) (i : V) (h : s i = false) :
    mix s (toggle x i) y = mix s x y ∧ mix s y (toggle x i) = toggle (mix s y x) i := by
  constructor <;> funext j <;> by_cases a : j = i <;> simp [mix,toggle,a,h]

theorem split_iff (vs : List V) (all : ∀ i, i ∈ vs) (h : Exact g E) :
    Separate s E ↔ Local s g := by
  constructor
  · intro a x y i agree
    have b := a x y
    have c := a (toggle x i) y
    rw [h,h]
    cases t : s i with
    | true =>
      have e : mix s x y = y := by
        funext j
        simp only [mix]
        cases u : s j
        · rfl
        exact agree j (u.trans t.symm)
      rw [(mixed x y i t).1,(mixed x y i t).2,e] at c
      rw [e] at b
      omega
    | false =>
      have e : mix s y x = y := by
        funext j
        simp only [mix]
        cases u : s j
        · exact agree j (u.trans t.symm)
        rfl
      rw [(other x y i t).1,(other x y i t).2,e] at c
      rw [e] at b
      omega
  intro a x y
  let D := fun z => E (mix s z y) + E (mix s y z) - E z
  have step (z : State V) (i : V) (_ : ¬False) : D (toggle z i) = D z := by
    dsimp [D]
    cases t : s i with
    | true =>
      rw [(mixed z y i t).1,(mixed z y i t).2]
      have e := a z (mix s z y) i (fun j b => by simp [mix,b,t])
      rw [h,h] at e
      omega
    | false =>
      rw [(other z y i t).1,(other z y i t).2]
      have e := a z (mix s y z) i (fun j b => by simp [mix,b,t])
      rw [h,h] at e
      omega
  have e : D x = D y := depends D (fun _ => False) step vs (fun i _ => ⟨all i,id⟩)
  have z : mix s y y = y := by funext i; simp [mix]
  dsimp [D] at e
  rw [z] at e
  omega

theorem energy_cut (vs : List V) (all : ∀ i, i ∈ vs) (h : Exact g E) :
    Separate s E ↔ ∀ x i j, s j ≠ s i → difference g x j i = 0 := by
  rw [split_iff vs all h, locality vs all]
  unfold difference
  constructor <;> intro a x i j d <;> have v := a x i j d <;> omega

theorem device_cut (vs : List V) (all : ∀ i, i ∈ vs) (T : Table V) (h : Exact (fee T) E) :
    Local s (fun x i => reply (T x i)) ↔
      Separate s E ∧ Local s (fun x i => reserve (T x i)) := by
  rw [split_iff vs all h]
  constructor
  · intro a
    have equal (x y : State V) (i : V) (b : ∀ j, s j = s i → x j = y j) :=
      (components (T x i) (T y i)).mp (a x y i b)
    exact ⟨fun x y i b => (equal x y i b).1,fun x y i b => (equal x y i b).2⟩
  rintro ⟨p,q⟩ x y i b
  exact (components _ _).mpr ⟨p x y i b,q x y i b⟩

end UHM.ContactCut

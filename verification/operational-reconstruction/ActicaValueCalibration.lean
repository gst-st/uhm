import ActicaValueTrace
set_option autoImplicit false

/-! The switch sees only a stored trace and a new return signal.
The encoding can change at every engagement, including reversing
the polarity. No distinguished member of the alphabet is provided. -/
namespace UHM.InternalValue
open LearningLoop Recontact

variable {A M : Type} {g : Nat → Nat}

def separates (c : Nat → Bool → A) := ∀ m, c m false ≠ c m true

/-- Effective policy after projecting away the register. A real
implementation without access to the first argument is given below. -/
def policy (c : Nat → Bool → A) (store : A → M) (read : M → A → Bool) : Policy :=
  fun _ m s => read (store (c m false)) (c m (refused s m))

def Robust (g : Nat → Nat) (store : A → M) (read : M → A → Bool) :=
  ∀ c, separates c → Productive g (policy c store read)

theorem return_bit {i r : Nat} (le : r ≤ i) :
    refused (r+1) (i+1) = false ↔ r = i := by
  rw [Bool.eq_false_iff,Ne,bit]
  exact ⟨fun _ => by omega,fun _ => by omega⟩

/-- Exactly the rows the source reaches matter. No polarity is
constrained off these rows. -/
theorem channel (retain : ∀ i, g i ≤ i) (c : Nat → Bool → A)
    (store : A → M) (read : M → A → Bool) :
    Productive g (policy c store read) ↔
      (∀ i, read (store (c (i+1) false)) (c (i+1) false) = true) ∧
      (∀ i, g i < i → read (store (c (i+1) false)) (c (i+1) true) = false) := by
  rw [criterion]
  constructor
  · intro h
    constructor
    · intro i
      have eq := ((h i).2 i (retain i) (Nat.le_refl _)).mpr rfl
      unfold policy at eq
      rwa [(return_bit (Nat.le_refl _)).mpr rfl] at eq
    intro i lt
    have n := mt ((h i).2 (g i) (Nat.le_refl _) (retain i)).mp (Nat.ne_of_lt lt)
    unfold policy at n
    rw [(bit _ _).mpr (Nat.succ_lt_succ lt)] at n
    exact Bool.eq_false_iff.mpr n
  rintro ⟨on,off⟩ i
  refine ⟨retain i,?_⟩
  intro r lo hi
  unfold policy
  rcases Nat.eq_or_lt_of_le hi with e|l
  · rw [(return_bit hi).mpr e,on]
    exact ⟨fun _ => e,fun _ => rfl⟩
  rw [(bit _ _).mpr (Nat.succ_lt_succ l),off i (Nat.lt_of_le_of_lt lo l)]
  exact ⟨fun e => False.elim (Bool.false_ne_true e),fun e => False.elim (Nat.ne_of_lt l e)⟩

/-- Without loss, mismatches never occur. A single partial loss
anywhere in the history forces every off-diagonal decision. -/
theorem calibration (retain : ∀ i, g i ≤ i) (rich : ∀ u : A, ∃ v, u ≠ v)
    (store : A → M) (read : M → A → Bool) :
    Robust g store read ↔
      (∀ u, read (store u) u = true) ∧
      ((∃ i, g i < i) → ∀ u v, u ≠ v → read (store u) v = false) := by
  have probe (u v : A) (ne : u ≠ v) (h : Robust g store read) :
      read (store u) u = true ∧ ∀ i, g i < i → read (store u) v = false := by
    let c := fun (_ : Nat) (b : Bool) => if b then v else u
    have ok := (channel retain c store read).mp (h c (fun _ => ne))
    exact ⟨ok.1 0,ok.2⟩
  constructor
  · intro h
    constructor
    · intro u
      obtain ⟨v,ne⟩ := rich u
      exact (probe u v ne h).1
    rintro ⟨i,lt⟩ u v ne
    exact (probe u v ne h).2 i lt
  rintro ⟨same,diff⟩ c sep
  exact (channel retain c store read).mpr
    ⟨fun _ => same _,fun i lt => diff ⟨i,lt⟩ _ _ (sep _)⟩

theorem memory (retain : ∀ i, g i ≤ i) (rich : ∀ u : A, ∃ v, u ≠ v)
    (loss : ∃ i, g i < i) {store : A → M} {read : M → A → Bool}
    (ok : Robust g store read) [DecidableEq A] : Function.Injective store := by
  obtain ⟨same,diff⟩ := (calibration retain rich _ _).mp ok
  intro u v eq
  by_cases e : u = v
  · exact e
  have off := diff loss _ _ e
  rw [eq,same] at off
  exact False.elim (Bool.false_ne_true off.symm)

theorem matching [DecidableEq A] (retain : ∀ i, g i ≤ i) :
    Robust g (id : A → A) (fun u v => decide (u = v)) := by
  intro c sep
  refine (channel retain c _ _).mpr ⟨fun _ => decide_eq_true rfl,?_⟩
  exact fun i _ => decide_eq_false (sep (i+1))

theorem no_loss (A : Type) :
    Robust id (fun _ : A => ()) (fun _ _ => true) := by
  intro c _
  exact (channel (g := id) (fun i => Nat.le_refl i) c _ _).mpr
    ⟨fun _ => rfl,fun i lt => False.elim (Nat.lt_irrefl i lt)⟩

/-- Repeating the forward query on the post-shift pair would always
return the same successful reply, even when the next mode must flip. -/
theorem wrong_port (loss : ∃ i, g i < i) (c : Nat → Bool → A)
    (read : Nat → A → Bool) :
    ¬ Productive g (fun _ m s => read m (c m (refused m s))) := by
  rintro h
  obtain ⟨i,l⟩ := loss
  obtain ⟨lo,row⟩ := criterion.mp h i
  have a := (row i lo (Nat.le_refl _)).mpr rfl
  have b := (row (g i) (Nat.le_refl _) lo).mp
  have off (r : Nat) (le : r ≤ i) : refused (i+1) (r+1) = false :=
    Bool.eq_false_iff.mpr (mt (bit _ _).mp (Nat.not_lt_of_ge (Nat.succ_le_succ le)))
  dsimp only at a b
  rw [off i (Nat.le_refl _)] at a
  rw [off _ lo] at b
  exact Nat.ne_of_lt l (b a)

end UHM.InternalValue

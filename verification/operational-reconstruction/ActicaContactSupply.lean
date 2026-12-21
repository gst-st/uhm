import ActicaContactOrder
set_option autoImplicit false

/-! Identical units on loan to active requests. Local hosts serve at most
one request each. Count *unserved* requests only after all local vacancies
have been used. All costs below follow from this rule and conservation. -/
namespace UHM.ContactSupply
open ContactField ContactOrder ContactRow

def Packed (k n localCount onLoan : Nat) :=
  localCount + onLoan = n ∧ localCount ≤ k ∧ (localCount = k ∨ onLoan = 0)

theorem packing (k n a b : Nat) :
    Packed k n a b ↔ a = min k n ∧ b = n-k := by
  unfold Packed
  constructor
  · rintro ⟨h,t,e⟩
    exact ⟨by omega,by omega⟩
  rintro ⟨h,t⟩
  by_cases le : k ≤ n
  · exact ⟨by omega,by omega,.inl (by omega)⟩
  exact ⟨by omega,by omega,.inr (by omega)⟩

def load (k n : Nat) : Int := ((n-k : Nat) : Int)

def increment (k n : Nat) : Int := load k (n+1) - load k n

theorem entry (k n : Nat) :
    increment k n = if n < k then 0 else 1 := by
  unfold increment load
  split <;> omega

/-- Two additional demands interact precisely at the last local vacancy. -/
theorem kink (k n : Nat) :
    increment k (n+1) - increment k n = if n+1 = k then 1 else 0 := by
  rw [entry,entry]
  split <;> split <;> split <;> omega

/- The two probes can have arbitrary eligibility lists, with repeats.
Each list is nonempty. Others, if any, keep their hosts throughout.
Reassignment of these two probes is permitted before each reading. -/
variable {P : Type} [DecidableEq P]

def separate (a b : List P) : Bool :=
  a.any fun i => b.any fun j => i != j

theorem apart (a b : List P) :
    separate a b = true ↔ ∃ i ∈ a, ∃ j ∈ b, i ≠ j := by
  simp [separate,List.any_eq_true]

def seats (a b : List P) : Nat := if separate a b then 2 else 1

theorem shared (a b : List P) (ha : a ≠ []) (hb : b ≠ []) :
    seats a b = 1 ↔ ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r) := by
  constructor
  · intro h
    have equal (i) (hi : i ∈ a) (j) (hj : j ∈ b) : i = j := by
      by_cases e : i = j
      · exact e
      have s := (apart a b).mpr ⟨i,hi,j,hj,e⟩
      simp [seats,s] at h
    obtain ⟨i,hi⟩ := List.exists_mem_of_ne_nil a ha
    obtain ⟨j,hj⟩ := List.exists_mem_of_ne_nil b hb
    exact ⟨i,fun t ht => (equal _ ht j hj).trans (equal i hi j hj).symm,
      fun t ht => (equal i hi _ ht).symm⟩
  rintro ⟨r,u,v⟩
  have no : ¬separate a b = true := by
    intro yes
    obtain ⟨i,hi,j,hj,e⟩ := (apart a b).mp yes
    exact e ((u i hi).trans (v j hj).symm)
  simp [seats,no]

/-- A microscopic contact either moves one unit, returns one, or passes
the register through. No energy appears in the executable rule. -/
def count (x : State Bool) := (x false).toNat + (x true).toNat

def device (k : Nat) (x : State Bool) (i : Bool) : Row :=
  if x i then (if k < count x then (0,1) else (0,0))
  else (if count x < k then (0,0) else (1,0))

def occupied (k : Nat) (x : State Bool) := load k (count x)

theorem change (x : State Bool) (i : Bool) :
    (x i = true → count x = count (toggle x i) + 1) ∧
    (x i = false → count (toggle x i) = count x + 1) := by
  cases i <;> simp [count,toggle] <;> cases a : x false <;> cases b : x true <;> decide

theorem device_exact (k : Nat) : Exact (fee (device k)) (occupied k) := by
  intro x i
  have a := change x i
  simp only [fee,device,cost,occupied,load]
  cases t : x i <;> simp [t] at a ⊢ <;> split <;> simp <;> omega

theorem back (k : Nat) : Reversible (device k) := by
  intro x i
  have a := change x i
  have e : toggle x i i = !x i := by simp [toggle]
  unfold device
  rw [e]
  cases h : x i <;> simp [h] at a ⊢ <;> split <;> split <;> first | rfl | omega

theorem transfer (k : Nat) (x : State Bool) (i : Bool) (n m u v a b : Nat)
    (before : Packed k (count x) u a) (after : Packed k (count (toggle x i)) v b) :
    reply (device k x i) n = some m ↔ n+a = m+b := by
  have z := change x i
  have old := ((packing _ _ _ _).mp before).2
  have new := ((packing _ _ _ _).mp after).2
  rw [balance]
  unfold cost device
  cases e : x i <;> simp [e] at z ⊢ <;> split <;> simp <;> constructor <;> intro r <;>
    first | exact ⟨by omega,by omega⟩ | omega

def vacant : State Bool := fun _ => false
def single : State Bool := fun i => !i

theorem signal (k : Nat) :
    difference (fee (device k)) vacant false true = (if k = 1 then 1 else 0) := by
  have a := kink k 0
  rw [difference,device_exact k,device_exact k]
  change load k 2 - load k 1 - (load k 1 - load k 0) = _
  simpa only [increment,eq_comm] using a

theorem cause (a b : List P) (ha : a ≠ []) (hb : b ≠ []) :
    difference (fee (device (seats a b))) vacant false true = 1 ↔
    ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r) := by
  rw [signal,← shared a b ha hb]
  split <;> simp [*]

/-- Transfer the single active request from the first to the second port. -/
theorem release (k n : Nat) :
    run (device k) single n [false,true] = some (toggle (toggle single false) true,n) := by
  rw [two]
  have h : pair (device k) single false true = (0,0) := by
    cases k <;> rfl
  simp [h,reply]

theorem priority (k n : Nat) :
    run (device k) single n [true,false] = none ↔ k ≤ 1 ∧ n = 0 := by
  rw [two]
  have e : pair (device k) single true false =
      if k ≤ 1 then (1,1) else (0,0) := by
    simp [pair,device,count,single,toggle,chain]
    repeat' first | rfl | omega | split
  rw [e]
  split <;> simp [reply] <;> omega

end UHM.ContactSupply

import PulseOrigin
set_option autoImplicit false

/-! Maximality among arbitrary private memories. Their state type, update
and initialization are unrestricted. The return dynamics forces a cyclic
factor on the attained values, even for an irreversible ambient source. -/
namespace UHM.PulseCounter
open PulseOrigin
variable {X I Y : Type}

def iterate (T : Y → Y) : Nat → Y → Y
  | 0, y => y
  | n+1, y => T (iterate T n y)

private theorem add (T : Y → Y) (m n : Nat) (y : Y) :
    iterate T (m+n) y = iterate T n (iterate T m y) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg T ih

variable {T : Y → Y} {y : Y} {m n : Nat}
private theorem reduce (h : iterate T m y = y) (n : Nat) :
    iterate T n y = iterate T (n%m) y := by
  have fixed (k : Nat) : iterate T (m*k) y = y := by
    induction k with
    | zero => rfl
    | succ k ih => rw [Nat.mul_succ,add,ih,h]
  exact calc
    _ = iterate T (m * (n / m) + n%m) y := by rw [Nat.div_add_mod]
    _ = _ := by rw [add,fixed]

private theorem meet (u : iterate T m y = y) (v : iterate T n y = y) :
    iterate T (Nat.gcd m n) y = y := by
  induction m using Nat.strongRecOn generalizing n with
  | ind m ih =>
    cases m with
    | zero => rw [Nat.gcd_zero_left]; exact v
    | succ m =>
      rw [Nat.gcd_rec]
      exact ih (n%(m+1)) (Nat.mod_lt _ (Nat.succ_pos _)) ((reduce u n).symm.trans v) u

private theorem allMeet (l : List Nat) (fixed : ∀ k ∈ l, iterate T k y = y) :
    iterate T (combine l) y = y := by
  induction l with
  | nil => rfl
  | cons d l ih =>
    exact meet (fixed d List.mem_cons_self)
      (ih fun k mem => fixed k (List.mem_cons_of_mem _ mem))

variable [DecidableEq I] {P : I → X → X} {s : X} {a : I} {c : X → Y}

/-- A single autonomous response to a, and silence under all other pulses. -/
def Private (P : I → X → X) (a : I) (c : X → Y) (T : Y → Y) :=
  ∀ i x, c (P i x) = if i = a then T (c x) else c x

theorem evolution (h : Private P a c T) (x : X) (w : List I) :
    c (run P x w) = iterate T (w.count a) (c x) := by
  induction w generalizing x with
  | nil => rfl
  | cons i w ih =>
    change c (run P (P i x) w) = _
    rw [ih,h i]
    by_cases e : i = a
    · subst i
      rw [List.count_cons_self,ite_eq_left rfl,Nat.add_comm,add]; rfl
    · rw [List.count_cons_of_ne e,ite_eq_right e]

variable (r : Routes P s) (xs : List X) (labels : List I)
theorem fixed (h : Private P a c T) :
    iterate T (modulus r a xs labels) (c s) = c s := by
  apply allMeet
  intro k mem
  obtain ⟨x,_,p⟩ := List.mem_flatMap.mp mem
  obtain ⟨i,_,rfl⟩ := List.mem_map.mp p
  apply meet
  · rw [← evolution h,append,r.arrives,r.returns]
  · rw [← evolution h,append,append,r.arrives]
    exact congrArg c (r.returns _)

theorem factor (h : Private P a c T) (x : X) :
    c x = iterate T (read r a (modulus r a xs labels) x) (c s) := by
  exact ((congrArg c (r.arrives x)).symm.trans (evolution h s _)).trans
    (reduce (fixed r xs labels h) _)

def prepare (labels : List I) (z : I → Nat) :=
  labels.flatMap fun i => List.replicate (z i) i

private theorem multiplicity (labels : List I) (z : I → Nat) (nd : labels.Nodup) (i : I) :
    (prepare labels z).count i = if i ∈ labels then z i else 0 := by
  induction labels with
  | nil => simp [prepare]
  | cons j js ih =>
    obtain ⟨no,rest⟩ := List.nodup_cons.mp nd
    change (List.replicate (z j) j ++ prepare js z).count i = _
    rw [List.count_append,ih rest,List.count_replicate]
    by_cases eq : j = i
    · subst j
      simp [no]
    · simp [eq,Ne.symm eq]

def joint (r : Routes P s) (xs : List X) (labels : List I) (x : X) (i : I) :=
  read r i (modulus r i xs labels) x

variable (allX : ∀ x, x ∈ xs) (allI : ∀ i, i ∈ labels)
include allX allI

theorem maximal (i : I) :
    Cell P s i (modulus r i xs labels) (fun x => joint r xs labels x i) :=
  build r (positive r xs labels allX allI i)
    ((localIff r xs labels allX allI).mp (Nat.dvd_refl _))

theorem product (nd : labels.Nodup) (z : I → Nat)
    (fits : ∀ i, z i < modulus r i xs labels) :
    joint r xs labels (run P s (prepare labels z)) = z := by
  funext i
  exact ((maximal r xs labels allX allI i).path _).trans (by
    rw [multiplicity labels z nd i,ite_eq_left (allI i),Nat.mod_eq_of_lt (fits i)])

theorem present (i : I) : 1 < modulus r i xs labels ↔
    ∃ (q : X → Nat) (f : Nat → Nat), Private P i q f ∧ q s ≠ q (P i s) := by
  let m := modulus r i xs labels
  have pos := positive r xs labels allX allI i
  constructor
  · intro nontrivial
    let q := fun x => joint r xs labels x i
    have h : Cell P s i m q := maximal r xs labels allX allI i
    refine ⟨q,fun v => (v+1)%m,?_,?_⟩
    · intro j x
      rw [h.step]
      by_cases e : j = i
      · rw [ite_eq_left e,ite_eq_left e]
      · rw [ite_eq_right e,ite_eq_right e,Nat.add_zero,Nat.mod_eq_of_lt (h.range _)]
    · rw [h.step,h.base,ite_eq_left rfl,Nat.zero_add,Nat.mod_eq_of_lt nontrivial]
      exact Nat.zero_ne_one
  · rintro ⟨q,f,law,apart⟩
    apply Nat.lt_of_le_of_ne pos
    intro eq
    have h := fixed r xs labels (s := s) law
    rw [← eq] at h
    rw [law,ite_eq_left rfl] at apart
    exact apart h.symm

end UHM.PulseCounter

import ActicaTrials
set_option autoImplicit false

/-! A readout may hide a physical failure of square cancellation.
Work throughout with agreement in all programs (Trial.complete). -/
namespace OperationalNetwork.Actica.ReturnLoop
open Cycles
variable {A B : Type} {G : Arena A} {r : A → B}
local infixl:70 " ◇ " => G.mul
local infix:50 " ≈ₒ " => Feedback G (Trial.Future G r)

/-- Each round feeds the preceding output to both inputs. -/
def step (G : Arena A) (x : A) : Nat → A
  | 0 => x
  | n+1 => let y := step G x n; G.mul y y

def AtIdle (G : Arena A) (r : A → B) :=
  ∀ x, Feedback G (Trial.Future G r) (G.mul x x) G.e → Feedback G (Trial.Future G r) x G.e

def Cancels (G : Arena A) (r : A → B) :=
  ∀ x y, Feedback G (Trial.Future G r) (G.mul x x) (G.mul y y) → Feedback G (Trial.Future G r) x y

def Uniform (G : Arena A) (r : A → B) :=
  ∃ k, ∀ x, Feedback G (Trial.Future G r) (step G x (k+1)) x

private theorem tied : Equivalence (Feedback G (Trial.Future G r)) :=
  Feedback.equivalence Trial.eqv

/-- Remove one occurrence per visit. Each name is still on the list
or has already occurred. This works even without decidable equality. -/
private theorem collision (G : Arena A) (f : Nat → A) :
    ∃ i j, i < j ∧ j ≤ G.names.length ∧ f i = f j := by
  have aux (n : Nat) : (∃ i j, i < j ∧ j ≤ G.names.length ∧ f i = f j) ∨
      ∃ xs : List A, xs.length + n = G.names.length ∧
        ∀ x, x ∈ xs ∨ ∃ i, i < n ∧ f i = x := by
    induction n with
    | zero => exact .inr ⟨G.names,rfl,fun x => .inl (G.full x)⟩
    | succ n ih =>
      rcases ih with done|⟨xs,size,cover⟩
      · exact .inl done
      rcases cover (f n) with mem|⟨i,lt,eq⟩
      · obtain ⟨l,s,rfl⟩ := List.append_of_mem mem
        right
        refine ⟨l ++ s,?_,fun x => ?_⟩
        · rw [List.length_append,List.length_cons,Nat.add_succ,Nat.succ_add] at size
          rw [List.length_append,Nat.add_succ,size]
        rcases cover x with h|⟨i,lt,eq⟩
        · rcases List.mem_append.mp h with a|b
          · exact .inl (List.mem_append_left _ a)
          rcases List.mem_cons.mp b with eq|a
          · exact .inr ⟨n,Nat.lt_succ_self _,eq.symm⟩
          exact .inl (List.mem_append_right _ a)
        exact .inr ⟨i,Nat.lt_succ_of_lt lt,eq⟩
      exact .inl ⟨i,n,lt,size ▸ Nat.le_add_left n xs.length,eq⟩
  rcases aux (G.names.length+1) with done|⟨xs,size,_⟩
  · exact done
  have le := Nat.le_add_left (G.names.length+1) xs.length
  rw [size] at le
  exact False.elim (Nat.not_succ_le_self _ le)

/-- The factorial is a common multiple of all possible positive gaps. -/
def lengthBound : Nat → Nat
  | 0 => 1
  | n+1 => (n+1) * lengthBound n

theorem lengthBoundPos (n : Nat) : 0 < lengthBound n := by
  induction n with
  | zero => exact Nat.zero_lt_one
  | succ n ih => exact Nat.mul_pos (Nat.succ_pos _) ih

private theorem divides {d n : Nat} (pos : 0 < d) (le : d ≤ n) : d ∣ lengthBound n := by
  induction n with
  | zero => exact False.elim (Nat.not_lt_of_ge le pos)
  | succ n ih =>
    rw [lengthBound]
    rcases Nat.lt_or_eq_of_le le with lt|rfl
    · exact Nat.dvd_trans (ih (Nat.le_of_lt_succ lt)) (Nat.dvd_mul_left _ _)
    exact Nat.dvd_mul_right _ _

/-- When a single step preserves and reflects ties, cancel the common
prefix of two equal states and repeat the resulting positive gap. -/
private theorem orbitBound (f : Nat → A)
    (next : ∀ i j, f (i+1) ≈ₒ f (j+1) ↔ f i ≈ₒ f j) :
    f (lengthBound G.names.length) ≈ₒ f 0 := by
  have shift (n i j : Nat) : f (n+i) ≈ₒ f (n+j) ↔ f i ≈ₒ f j := by
    induction n with
    | zero => rw [Nat.zero_add,Nat.zero_add]
    | succ n ih => rw [Nat.succ_add,Nat.succ_add,next,ih]
  obtain ⟨i,j,lt,le,eq⟩ := collision G f
  have gap : f (j-i) ≈ₒ f 0 := by
    apply (shift i _ _).mp
    rw [Nat.add_sub_of_le (Nat.le_of_lt lt),Nat.add_zero,eq]
    exact tied.refl _
  obtain ⟨k,mul⟩ := divides (Nat.sub_pos_of_lt lt) (Nat.le_trans (Nat.sub_le _ _) le)
  rw [mul]
  clear mul
  induction k with
  | zero => exact tied.refl _
  | succ k ih =>
    rw [Nat.mul_succ]
    exact tied.trans ((shift _ _ _).mpr gap) ih

/-- Left multiplication has a physical left inverse. Apply the orbit
bound to powers, then halve every even return on the observed record. -/
theorem oddReturn (h : AtIdle G r) : ∃ m, ∀ x, rep G x (2*m+1) ≈ₒ G.e := by
  have all (x : A) : rep G x (lengthBound G.names.length) ≈ₒ G.e := by
    apply orbitBound (rep G x)
    intro i j
    rw [Nat.add_comm i,Nat.add_comm j,add,add,one]
    refine ⟨?_,Feedback.left Trial.shift x⟩
    intro t
    obtain ⟨b,undo⟩ := G.access x
    have k := Feedback.left Trial.shift b t
    rwa [← G.assoc,← G.assoc,undo,G.left,G.left] at k
  have pos := lengthBoundPos G.names.length
  generalize lengthBound G.names.length = n at pos all
  induction n using Nat.strongRecOn with
  | ind n ih =>
    have decomp := Nat.div_add_mod n 2
    rcases Nat.mod_two_eq_zero_or_one n with even|odd
    · rw [even,Nat.add_zero,Nat.mul_comm] at decomp
      have smaller : 0 < n/2 := by
        apply Nat.pos_of_ne_zero
        intro zero
        rw [zero,Nat.zero_mul] at decomp
        exact Nat.ne_of_gt pos decomp.symm
      refine ih (n/2) (Nat.div_lt_self pos (by decide)) smaller (fun x => h _ ?_)
      rw [← two,← times,decomp]
      exact all x
    rw [odd] at decomp
    exact ⟨n/2,fun x => decomp.symm ▸ all x⟩

theorem idleIffCancels : AtIdle G r ↔ Cancels G r := by
  constructor
  · intro h x y same
    obtain ⟨m,ret⟩ := oddReturn h
    have back (z : A) : rep G (z ◇ z) (m+1) ≈ₒ z := by
      rw [← two,← times,Nat.mul_succ,rep]
      have t := Feedback.right z _ _ (ret z)
      rwa [G.left] at t
    have power (n : Nat) : rep G (x ◇ x) n ≈ₒ rep G (y ◇ y) n := by
      induction n with
      | zero => exact tied.refl _
      | succ n ih => exact Feedback.compose Trial.eqv Trial.shift ih same
    exact tied.trans (tied.symm (back x)) (tied.trans (power _) (back y))
  intro h x same
  apply h x G.e
  rwa [G.left]

theorem uniformBound (h : Cancels G r) (x : A) :
    step G x (lengthBound G.names.length) ≈ₒ x :=
  orbitBound (step G x) fun _ _ =>
    ⟨h _ _,fun t => Feedback.compose Trial.eqv Trial.shift t t⟩

theorem cancelsIffUniform : Cancels G r ↔ Uniform G r := by
  constructor
  · intro h
    obtain ⟨k,eq⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt (lengthBoundPos G.names.length))
    change lengthBound G.names.length = k+1 at eq
    exact ⟨k,fun x => eq ▸ uniformBound h x⟩
  rintro ⟨k,back⟩ x y same
  have loop (n : Nat) : step G x (n+1) ≈ₒ step G y (n+1) := by
    induction n with
    | zero => exact same
    | succ n ih => exact Feedback.compose Trial.eqv Trial.shift ih ih
  exact tied.trans (tied.symm (back x)) (tied.trans (loop k) (back y))

theorem idleIffUniform : AtIdle G r ↔ Uniform G r :=
  idleIffCancels.trans cancelsIffUniform

#print axioms oddReturn
#print axioms idleIffCancels
#print axioms uniformBound
#print axioms cancelsIffUniform
#print axioms idleIffUniform
end OperationalNetwork.Actica.ReturnLoop

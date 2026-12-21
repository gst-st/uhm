import ActicaReturnTest
set_option autoImplicit false

/-! From the infinite tail comparison to a finite experiment.
The cover radius can be certified by observing the finite catalogue
of adjacent pairs once. It is independent of the tested memory. -/
namespace UHM.ReturnWindow
open ReturnOrbit ReturnCriterion ReturnPairs DepthKernel

variable {X : Type} (l r : X → X) (q : Nat → X)
  (left : ∀ i, q (2*i+1) = l (q i)) (right : ∀ i, q (2*i+2) = r (q i))

def Covers (q : Nat → X) (m : Nat) :=
  ∀ a, ∃ b < m, q a = q b ∧ q (a+1) = q (b+1)

include left right

theorem cover [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs) :
    ∃ m, Covers q m := by
  let ps := catalogue l r (q 0) xs
  have occ := occurs l r q left right xs full
  have finite (ys : List (X × X)) (sub : ∀ z ∈ ys, z ∈ ps) :
      ∃ m : Nat, ∀ z ∈ ys, ∃ i < m, z = (q i,q (i+1)) := by
    induction ys with
    | nil => exact ⟨0,by simp⟩
    | cons z zs ih =>
      obtain ⟨i,h⟩ := (occ z).mp (sub _ List.mem_cons_self)
      obtain ⟨m,w⟩ := ih (fun t ht => sub t (.tail _ ht))
      refine ⟨m+i+1,fun t ht => ?_⟩
      rcases List.mem_cons.mp ht with rfl|mem
      · exact ⟨i,by omega,h⟩
      obtain ⟨b,lt,e⟩ := w t mem
      exact ⟨b,by omega,e⟩
  obtain ⟨m,w⟩ := finite ps (fun _ h => h)
  refine ⟨m,fun a => ?_⟩
  obtain ⟨b,lt,e⟩ := w _ ((occ _).mpr ⟨a,rfl⟩)
  exact ⟨b,lt,(Prod.mk.inj e).1,(Prod.mk.inj e).2⟩

private theorem copy (k a b : Nat) (h : q a = q b) (next : q (a+1) = q (b+1))
    (d : Nat) (lt : d < 2^k + 2^k) :
    q (2^k*(a+1)-1+d) = q (2^k*(b+1)-1+d) := by
  have one (i j : Nat) (e : q i = q j) :=
    spread l r q left right k i j (by rw [e]; exact (same_equivalence _ _ _).refl _)
  by_cases first : d < 2^k
  · exact one _ _ h _ first
  have carry (u : Nat) : 2^k*(u+1)-1+d = 2^k*(u+1+1)-1+(d-2^k) := by
    rw [Nat.mul_succ (2^k) (u+1)]
    have aux (a b : Nat) (pos : 0 < a) (hb : b ≤ d) : a-1+d = a+b-1+(d-b) := by omega
    exact aux _ _ (Nat.mul_pos (Nat.pow_pos (by decide)) (Nat.succ_pos _)) (by omega)
  rw [carry a,carry b]
  exact one _ _ next _ (by omega)

/-- Test a lag at the start of each possible pair of adjacent blocks.
Agreement on this single interval implies agreement on the whole tail. -/
theorem window {m k p : Nat} (cov : Covers q m) (small : p ≤ 2^k)
    (same : ∀ i, 2^k ≤ i+1 → i+1 < 2^k*(m+1) → q i = q (i+p)) :
    ∀ i, 2^k ≤ i+1 → q i = q (i+p) := by
  intro i ge
  let a := (i+1)/(2^k)
  let d := (i+1)%(2^k)
  have pos : 0 < (2^k) := Nat.pow_pos (by decide)
  have lt : d < (2^k) := Nat.mod_lt _ pos
  have large : 1 ≤ a := (Nat.le_div_iff_mul_le pos).mpr (by simpa)
  have sum : d+(2^k)*a=i+1 := Nat.mod_add_div _ _
  obtain ⟨b,early,e,f⟩ := cov (a-1)
  have first := copy l r q left right k _ _ e f d (by omega)
  have last := copy l r q left right k _ _ e f (d+p) (by omega)
  have mul := Nat.mul_pos pos large
  have back : 2^k*(a-1+1)-1+d = i := by rw [show a-1+1=a by omega]; omega
  rw [back] at first
  rw [← Nat.add_assoc,back,← Nat.add_assoc] at last
  have low : (2^k) ≤ (2^k)*(b+1) := by rw [Nat.mul_succ]; omega
  have high : 2^k*(b+1) ≤ 2^k*m := Nat.mul_le_mul_left _ early
  apply first.trans
  refine Eq.trans (same _ (by omega) ?_) last.symm
  rw [Nat.mul_succ (2^k) m]
  omega

/-- A bound for an actual finite-prefix mimic, even if nothing is
required of its output beyond that prefix. -/
theorem finite_cost {M : Type} (F : M → M) (o : M → X) (s : M)
    (states : List M) (full : ∀ t, Nat.repeat F t s ∈ states)
    {m k n : Nat} (cov : Covers q m) (size : n < 2^k)
    (openEnd : ¬ Repeats Eq q)
    (exactPrefix : ∀ i, i+1 < 2^k*(m+2) → o (Nat.repeat F i s) = q i) :
    n+1 ≤ states.length := by
  apply Nat.le_of_not_lt
  intro few
  obtain ⟨i,p,hp,le,hit⟩ := PersistentCuts.collision states full
  have tail (j : Nat) (ge : i ≤ j) :
      Nat.repeat F j s = Nat.repeat F (j+p) s := by
    induction ge with
    | refl => exact hit
    | step _ ih =>
      rw [Nat.succ_add]
      exact congrArg F ih
  apply openEnd
  refine ⟨2^k-1,p,hp,fun j hj => window l r q left right cov (by omega : p ≤ 2^k) ?_ j (by omega)⟩
  intro a lo up
  have lim : 2^k*(m+2) = 2^k*(m+1) + 2^k := Nat.mul_succ _ _
  rw [← exactPrefix a (by omega),← exactPrefix (a+p) (by omega),tail a (by omega)]

end UHM.ReturnWindow

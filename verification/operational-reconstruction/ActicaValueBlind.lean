import ActicaValueTrace
import ActicaFibreCost
set_option autoImplicit false

/-! A blind generator advances only on a switch query. No free clock,
join flag or measurement enters the generator. Charge states, not bits. -/
namespace UHM.InternalValue
open Recontact

def erased (_ : Nat) := 0
def tri (n : Nat) := offset erased n

theorem plus (n : Nat) : tri (n+1) = tri n + n + 1 := by
  change offset erased n + (n-0+1) = _
  rw [Nat.sub_zero,Nat.add_assoc]
  rfl

theorem formula (n : Nat) : 2*tri n = n*(n+1) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [plus,Nat.add_mul,Nat.one_mul,Nat.mul_succ n (n+1)]
    omega

theorem mono {i j : Nat} (le : i ≤ j) : tri i ≤ tri j := by
  induction j with
  | zero =>
    obtain rfl : i = 0 := Nat.eq_zero_of_le_zero le
    exact Nat.le_refl _
  | succ j ih =>
    rcases Nat.eq_or_lt_of_le le with e|l
    · exact Nat.le_of_eq (congrArg tri e)
    have := ih (Nat.le_of_lt_succ l)
    rw [plus]
    omega

def Pattern (w : Nat → Bool) (N : Nat) :=
  ∀ i, i ≤ N → ∀ r, r ≤ i → (w (tri i + r) = true ↔ r = i)

def BlindTrial (w : Nat → Bool) (N : Nat) :=
  run erased (fun t _ _ => w t) 0 (ready 0) (N+1 + tri (N+1) + 2)

theorem transcript (w : Nat → Bool) (N : Nat) : BlindTrial w N ↔ Pattern w N := by
  unfold BlindTrial tri
  rw [through erased _ (N+1) 0]
  constructor
  · rintro ⟨rows,_⟩ i le r hi
    exact (rows i (Nat.lt_succ_of_le le)).2 r (Nat.zero_le _) hi
  intro bits
  exact ⟨fun i lt => ⟨Nat.zero_le _,fun r _ hi => bits i (Nat.le_of_lt_succ lt) r hi⟩,
    two_ready (Nat.zero_le _)⟩

/-- Every earlier start sees a high bit strictly before the end
of the final run of N low bits. -/
theorem earlier {N : Nat} {w : Nat → Bool} (pat : Pattern w N) (k : Nat)
    (lt : k < tri N) : ∃ r, r < N ∧ w (k+r) = true := by
  induction N with
  | zero => exact False.elim (Nat.not_lt_zero _ lt)
  | succ n ih =>
    by_cases small : k < tri n
    · obtain ⟨r,l,e⟩ := ih (fun i h => pat i (Nat.le_succ_of_le h)) small
      exact ⟨r,Nat.lt_succ_of_lt l,e⟩
    rw [plus] at lt
    refine ⟨tri n+n-k,by omega,?_⟩
    rw [show k+(tri n+n-k) = tri n+n by omega]
    exact (pat n (Nat.le_succ _) n (Nat.le_refl _)).mpr rfl

variable {X : Type} {N : Nat}

def stream (next : X → X) (out : X → Bool) (x : X) (t : Nat) :=
  out (Nat.repeat next t x)

theorem propagate (next : X → X) (x : X) {i j : Nat}
    (e : Nat.repeat next i x = Nat.repeat next j x) (r : Nat) :
    Nat.repeat next (i+r) x = Nat.repeat next (j+r) x := by
  induction r with
  | zero => exact e
  | succ r ih => exact congrArg next ih

theorem distinct {next : X → X} {out : X → Bool} {x : X}
    (ok : BlindTrial (stream next out x) N) :
    Function.Injective (fun i : Fin (tri N+1) => Nat.repeat next i.val x) := by
  have pat := (transcript _ _).mp ok
  have sep (i j : Nat) (lt : i < j) (le : j ≤ tri N)
      (eq : Nat.repeat next i x = Nat.repeat next j x) : False := by
    have same := propagate _ _ eq (tri N-j)
    rw [Nat.add_sub_of_le le] at same
    obtain ⟨r,l,e⟩ := earlier pat (i+(tri N-j)) (by omega)
    have wave : stream next out x (tri N+r) = true :=
      (congrArg out (propagate _ _ same r)).symm.trans e
    exact Nat.ne_of_lt l ((pat N (Nat.le_refl _) r (Nat.le_of_lt l)).mp wave)
  intro i j eq
  apply Fin.ext
  rcases Nat.lt_trichotomy i.val j.val with lt|e|gt
  · exact False.elim (sep _ _ lt (Nat.le_of_lt_succ j.isLt) eq)
  · exact e
  exact False.elim (sep _ _ gt (Nat.le_of_lt_succ i.isLt) eq.symm)

theorem lower {M : Nat} {next : Fin M → Fin M} {out : Fin M → Bool} {x : Fin M}
    (ok : BlindTrial (stream next out x) N) : tri N+1 ≤ M := by
  let f := fun i : Fin (tri N+1) => Nat.repeat next i.val x
  have inj : Function.Injective f := distinct ok
  have bound := FibreCost.lower (List.finRange (tri N+1)) (List.nodup_finRange _)
    (fun _ => ()) () (fun i => ((),f i))
    (fun _ _ eq => inj (congrArg Prod.snd eq)) (fun _ => rfl)
  change ((List.finRange (tri N+1)).filter (fun _ => true)).length ≤ M at bound
  rwa [List.filter_eq_self.mpr (fun _ _ => rfl),List.length_finRange] at bound

end UHM.InternalValue

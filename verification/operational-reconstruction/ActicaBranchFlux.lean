import ActicaBranchSampling
set_option autoImplicit false

/-! A local transfer balance suffices even if no state ever recurs.
The stock and payment law are hypotheses on the physical dynamics.
The specific two-port driver realizes them with unit transfers. -/
namespace UHM.BranchFlux
open MathFoundations.Autogeny BranchDriver BranchSampling
open ActionFrequency (hits Limit)
universe u
variable {X : Type u} (D : X → X) (E : X → Bool) (V : X → Nat)
variable (a b : Nat) (x : X)

/-- A positive report pays a units. Its complement returns b units. -/
def Transfer := ∀ i : Nat,
  let y := Nat.repeat D i x
  if E y then V (D y)+a = V y else V (D y) = V y+b

theorem account (law : Transfer D E V a b x) (i n : Nat) :
    V (Nat.repeat D (i+n) x) + (a+b)*hits D E (Nat.repeat D i x) n =
      V (Nat.repeat D i x) + n*b := by
  induction n with
  | zero => simp [hits]
  | succ n ih =>
    have eq := law (i+n)
    dsimp only at eq
    have f : Nat.repeat D n (Nat.repeat D i x) = Nat.repeat D (i+n) x := by
      clear eq ih
      induction n with
      | zero => rfl
      | succ n h => exact congrArg D h
    rw [ActionFrequency.append D E _ n 1,f,hits,hits,Nat.add_zero,Nat.mul_add,
        Nat.succ_mul,Nat.add_succ,Nat.repeat.eq_2]
    cases w : E (Nat.repeat D (i+n) x) <;>
      simp only [w,Bool.false_eq_true,↓reduceIte] at eq ⊢ <;> omega

/-- Uniform sublinear stock drift. Neither stationarity nor a
finite state space nor any law on initial states is assumed. -/
def NoDrift := ∀ k : Nat, ∃ N : Nat, ∀ i n : Nat, N ≤ n →
  k * V (Nat.repeat D (i+n) x) ≤ k * V (Nat.repeat D i x) + n ∧
  k * V (Nat.repeat D i x) ≤ k * V (Nat.repeat D (i+n) x) + n

theorem criterion (cost : 0 < a+b) (law : Transfer D E V a b x) :
    Limit D E x b (a+b) ↔ NoDrift D V x := by
  have eq (k i n : Nat) := congrArg (k * ·) (account D E V a b x law i n)
  constructor
  · rintro ⟨_,lim⟩ k
    obtain ⟨N,h⟩ := lim k
    refine ⟨N,fun i n big => ?_⟩
    have u := h i n big
    have v := eq k i n
    rw [Nat.mul_add,Nat.mul_add k (V _)] at v
    constructor <;> omega
  · intro lim
    refine ⟨cost,fun k => ?_⟩
    obtain ⟨N,h⟩ := lim k
    refine ⟨N,fun i n big => ?_⟩
    have u := h i n big
    have v := eq k i n
    rw [Nat.mul_add,Nat.mul_add k (V _)] at v
    constructor <;> omega

theorem bounded {B : Nat} (bound : ∀ i, V (Nat.repeat D i x) ≤ B) : NoDrift D V x := by
  refine fun k => ⟨k*B,fun i n big => ?_⟩
  have t (j) := Nat.le_trans (Nat.mul_le_mul_left k (bound j)) big
  exact ⟨Nat.le_trans (t _) (Nat.le_add_left _ _),Nat.le_trans (t _) (Nat.le_add_left _ _)⟩

/-- While the left has excess, the common store fills. During the
return the right excess empties. Both count the same transferred units. -/
def credit (s : Stock) := if s.right < s.left then s.store else s.right-s.left
def right (s : Stock) := decide (pick s = some true)

theorem creditStep (s : Stock) (ne : s.left ≠ s.right) :
    if right s then credit (tick s)+1 = credit s else credit (tick s) = credit s+1 := by
  rcases s with ⟨l,r,z⟩
  change l ≠ r at ne
  by_cases e : r < l
  · by_cases w : l = r+1
    · subst l
      have lo : ¬ r+(z+1) < r := by omega
      have bit : right ⟨r+1,r,z⟩ = false := by simp [right,pick]
      simp only [bit,Bool.false_eq_true,↓reduceIte,tick,pick,credit,debit,Nat.lt_succ_self,lo]
      omega
    · simp [right,tick,pick,e,credit,debit,w,show r < l-1 by omega]
  · have lt : l < r := by omega
    by_cases w : r = l+1
    · simp [right,tick,pick,credit,debit,mirror,w,show ¬ l+1 < l by omega]
    · simp [right,tick,pick,credit,debit,mirror,w,e,lt,show ¬r-1 < l by omega]
      omega

theorem balanced (s : Stock) (ne : s.left ≠ s.right) :
    Limit tick right s 1 2 ∧
    ∀ i n, let H := hits tick right (advance i s) n
           2*H ≤ n+width s ∧ n ≤ 2*H+width s := by
  have law : Transfer tick right credit 1 1 s := fun i => creditStep _ (active s ne i).1
  have bound (i : Nat) : credit (Nat.repeat tick i s) ≤ width s := by
    apply Nat.le_trans _ (Nat.le_of_eq (active s ne i).2)
    unfold credit width advance
    split <;> omega
  refine ⟨(criterion tick right credit 1 1 s (by decide) law).mpr (bounded _ _ _ bound),?_⟩
  intro i n
  have f := account tick right credit 1 1 s law i n
  have l := bound i
  have r := bound (i+n)
  dsimp only [advance]
  rw [Nat.mul_one] at f
  constructor <;> omega

/-- A local balance identity alone cannot prove a fair frequency.
The store can grow linearly, with every tick returning one unit. -/
theorem drift :
    Transfer Nat.succ (fun _ => false) id 1 1 0 ∧
    ¬ Limit Nat.succ (fun _ => false) 0 1 2 := by
  have law : Transfer Nat.succ (fun _ => false) id 1 1 0 := fun _ => by simp
  refine ⟨law,fun h => ?_⟩
  obtain ⟨N,u⟩ := (criterion _ _ _ _ _ _ (by decide) law).mp h 2
  have f (n : Nat) : Nat.repeat Nat.succ n 0 = n := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg Nat.succ ih
  have e := (u 0 (N+1) (by omega)).1
  simp only [id,f] at e
  omega

end UHM.BranchFlux

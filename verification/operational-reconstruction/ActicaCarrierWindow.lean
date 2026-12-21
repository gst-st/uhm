import ActicaReturnLocal
import ActicaCarrierSupply
set_option autoImplicit false

/-! A local square gives a finite-horizon memory witness independent
of the alphabet size. Only the first B+1 predictor states are charged. -/
namespace UHM.CarrierWindow
open ReturnOrbit ReturnQueue ReturnSelection

variable {X : Type} {l r : X → X} {s : X} {E : X → X → Prop}

theorem block (H : Returns l r E (q l r s)) (k a b : Nat) :
    E (q l r s a) (q l r s b) ↔
      ∀ j, j < 2^k → E (q l r s (2^k*(a+1)-1+j)) (q l r s (2^k*(b+1)-1+j)) := by
  induction k generalizing a b with
  | zero =>
    simp only [Nat.pow_zero,Nat.one_mul,Nat.add_sub_cancel]
    constructor
    · intro h j lt
      rwa [Nat.eq_zero_of_le_zero (Nat.le_of_lt_succ lt),Nat.add_zero,Nat.add_zero]
    exact fun h => h 0 (by decide)
  | succ k ih =>
    rw [H.stable,← H.left,← H.left,← H.right,← H.right,
      ih (2*a+1) (2*b+1),ih (2*a+2) (2*b+2)]
    have low (n : Nat) : 2^(k+1)*(n+1)-1 = 2^k*(2*n+1+1)-1 := by
      rw [Nat.pow_succ,Nat.mul_assoc,show 2*(n+1)=2*n+1+1 by omega]
    have high (n : Nat) : 2^(k+1)*(n+1)-1+2^k = 2^k*(2*n+2+1)-1 := by
      have h : 0 < 2^k*(2*n+2) := Nat.mul_pos (Nat.two_pow_pos _) (by omega)
      rw [low,show 2*n+1+1=2*n+2 by omega,Nat.mul_succ (2^k) (2*n+2)]
      exact (Nat.sub_add_comm h).symm
    rw [Nat.pow_succ 2 k] -- normalize the range, keeping offsets aligned below
    constructor
    · rintro ⟨first,second⟩ j lt
      rw [← Nat.pow_succ]
      by_cases h : j < 2^k
      · rw [low,low]; exact first _ h
      have e : j = 2^k+(j-2^k) := (Nat.add_sub_of_le (by omega)).symm
      rw [e,← Nat.add_assoc,← Nat.add_assoc,high,high]
      exact second _ (by omega)
    intro all
    constructor
    · intro j lt
      have t := all j (by omega)
      rwa [← Nat.pow_succ,low,low] at t
    intro j lt
    have t := all (2^k+j) (by omega)
    rwa [← Nat.pow_succ,← Nat.add_assoc,← Nat.add_assoc,high,high] at t

/-- If the first B+1 states collide, a block of B consecutive tests
at any later position sees every phase of the eventual cycle. -/
theorem transport {M : Type} (z : Nat → M)
    (step : ∀ i j, z i = z j → z (i+1) = z (j+1))
    (B t : Nat) (start : B ≤ t+1) (states : List M)
    (cover : ∀ i, i ≤ B → z i ∈ states) (small : states.length ≤ B)
    (P : M → M → Prop) (tests : ∀ j, j < B → P (z (t+j)) (z (t+j+B))) :
    ∀ i, B ≤ i+1 → P (z i) (z (i+B)) := by
  obtain ⟨a,p,pos,le,e⟩ := PersistentCuts.collision states
    (fun i => cover (min i B) (Nat.min_le_right _ _))
  rw [Nat.min_eq_left (by omega),Nat.min_eq_left (by omega)] at e
  have cycle (i : Nat) (h : a ≤ i) : z i = z (i+p) := by
    induction h with
    | refl => exact e
    | step _ ih => rw [Nat.succ_add]; exact step _ _ ih
  have shift (i u : Nat) (h : a ≤ i) : z (i+p*u) = z i := by
    induction u with
    | zero => simp
    | succ u ih =>
      rw [Nat.mul_succ,← Nat.add_assoc,← cycle _ (by omega),ih]
  intro i hi
  let j := (i+p*t-t)%p
  have lt : j < B := Nat.lt_of_lt_of_le (Nat.mod_lt _ pos) (by omega)
  have move (d : Nat) : z (t+j+d) = z (i+d) := by
    have big : t ≤ p*t := Nat.le_mul_of_pos_left t pos
    have eq : t+j+d+p*((i+p*t-t)/p) = i+d+p*t := by
      have div := Nat.mod_add_div (i+p*t-t) p
      unfold j
      omega
    exact ((shift (t+j+d) ((i+p*t-t)/p) (by omega)).symm.trans (congrArg z eq)).trans
      (shift (i+d) t (by omega))
  have fst := move 0
  simp only [Nat.add_zero] at fst
  rw [← fst,← move B]
  exact tests j lt

variable {M : Type} (F : M → M) (o : M → X) (z : M)

/-- Once two consecutive symbols agree at u ≥ 1, a changing root
forces a finite separation. E need only satisfy the two-way block law. -/
theorem witness (H : Returns l r E (q l r s)) {u : Nat} (pos : 1 ≤ u)
    (pair : E (q l r s u) (q l r s (u+1))) (moves : ¬ Rest l r E s)
    (k : Nat) (states : List M)
    (cover : ∀ i, i ≤ 2^k → Nat.repeat F i z ∈ states)
    (exactPrefix : ∀ i, i+1 < 2^k*(u+3) → o (Nat.repeat F i z) = q l r s i) :
    2^k < states.length := by
  apply Nat.lt_of_not_ge
  intro small
  let B := 2^k
  have good : 0 < B := Nat.two_pow_pos _
  let t := B*(u+1)-1
  have lo : B ≤ t+1 := by unfold t; rw [Nat.mul_succ]; omega
  have top : 2^k*(u+3) = t+1+B+B := by
    change B*(u+1+1+1) = _
    unfold t
    rw [Nat.mul_succ,Nat.mul_succ B (u+1),
      Nat.sub_add_cancel (Nat.mul_pos good (Nat.succ_pos _))]
  have enough : 2*B ≤ t+1 := by
    have := Nat.mul_le_mul_left B (show 2 ≤ u+1 by omega)
    unfold t
    omega
  rw [top] at exactPrefix
  have groups (a j : Nat) : 2^k*(a+1+1)-1+j = 2^k*(a+1)-1+j+B := by
    have h := Nat.mul_pos good (Nat.succ_pos a)
    change B*(a+1+1)-1+j = B*(a+1)-1+j+B
    rw [Nat.mul_succ B (a+1),Nat.sub_add_comm h,Nat.add_right_comm _ B j]
  have tests (j : Nat) (hj : j < B) :
      E (o (Nat.repeat F (t+j) z)) (o (Nat.repeat F (t+j+B) z)) := by
    rw [exactPrefix _ (by omega),exactPrefix _ (by omega)]
    have here := (block H k u (u+1)).mp pair j hj
    rw [groups] at here
    exact here
  have every := transport (fun i => Nat.repeat F i z)
    (fun _ _ e => congrArg F e) B t lo states cover small (fun x y => E (o x) (o y)) tests
  have near (a : Nat) (ha : a ≤ 1) : E (q l r s a) (q l r s (a+1)) := by
    apply (block H k _ _).mpr
    intro j hj
    rw [groups]
    let i := 2^k*(a+1)-1+j
    have bound : B ≤ i+1 ∧ i+1 < t+1+B := by
      have ub := Nat.mul_le_mul_left B ha
      change B ≤ B*(a+1)-1+j+1 ∧ B*(a+1)-1+j+1 < t+1+B
      rw [Nat.mul_succ]
      change j < B at hj
      constructor <;> omega
    have e := every i bound.1
    change E (o (Nat.repeat F i z)) (o (Nat.repeat F (i+B) z)) at e
    rw [exactPrefix _ (by omega),exactPrefix _ (by omega)] at e
    exact e
  have a := near 0 (by decide)
  have b := near 1 (by decide)
  apply moves
  exact ⟨by rw [← q_zero l r s,← q_left l r s 0]; exact a,
         by rw [← q_zero l r s,← q_right l r s 0]; exact H.eqv.trans a b⟩

end UHM.CarrierWindow

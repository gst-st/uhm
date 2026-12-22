import ActicaContactTransfer
import ActicaReturnFamily
set_option autoImplicit false

/-! Sharp worst-case cost on every odd ring, including composite sizes.
The mark and the counter occur in the analysis, never in the controller. -/
namespace UHM.ContactTrace.Ring
open ActicaReturnFamily
variable {n : Nat} [NeZero n]

def sensor (n : Nat) [NeZero n] (x : Fin n) := decide (x = mark n 0)

theorem spot : Single (sensor n) := by
  intro x y hx hy
  exact Eq.trans (of_decide_eq_true hx) (of_decide_eq_true hy).symm

def shift (n : Nat) [NeZero n] := reflect (mark n 1) ∘ reflect (mark n 0)

theorem atIndex (i : Int) (j : Nat) :
    Nat.repeat (shift n) j (reflect (mark n i) (reflect (mark n 0) (mark n 0))) =
      mark n (2*i + 2*(j : Int)) := by
  induction j with
  | zero =>
    rw [Nat.repeat,mirror,mirror]
    exact congrArg (mark n) (by omega)
  | succ j ih =>
    change reflect (mark n 1) (reflect (mark n 0) (Nat.repeat (shift n) j _)) = _
    rw [ih,mirror,mirror]
    exact congrArg (mark n) (by omega)

theorem cover (x : Fin n) {r : Nat} (budget : n ≤ 2*(r+1)) :
    Covers (sensor n) (shift n) (reflect x (reflect (mark n 0) (mark n 0))) r := by
  let j := if x.val = 0 then 0 else n - x.val
  have lt : j < n := by unfold j; split <;> omega
  refine ⟨j,by omega,decide_eq_true ?_⟩
  conv => lhs; arg 3; arg 1; rw [← ActicaReturnFamily.repr x]
  rw [atIndex]
  by_cases h : x.val = 0
  · simp [j,h]
  · have e : 2*(x.val : Int) + 2*(j : Int) = 0 + (n : Int)*2 := by
      simp only [j,ite_eq_right h]
      omega
    rw [e]
    apply Fin.ext
    exact congrArg Int.toNat (Int.add_mul_emod_self_left 0 n 2)

theorem worst (k : Nat) (half : k+k=n+1) (r : Nat) :
    Covers (sensor n) (shift n) (reflect (mark n 1) (reflect (mark n 0) (mark n 0))) r ↔
      n ≤ 2*(r+1) := by
  refine ⟨?_,cover _⟩
  rintro ⟨j,lt,yes⟩
  have eq := of_decide_eq_true yes
  rw [atIndex] at eq
  by_cases h : n ≤ 2*(r+1)
  · exact h
  · have e : expand (mark n 0) (mark n (1+j)) = expand (mark n 0) (mark n 0) := by
      unfold expand
      rw [mirror,mirror,show (1 : Int)+j+(1+j)-0 = 2*1+2*j by omega,eq]
      rfl
    have v := congrArg Fin.val ((laws k half).2.cancel _ e)
    change ((1+(j : Int)) % (n : Int)).toNat = ((0 : Int) % n).toNat at v
    rw [Int.emod_eq_of_lt (by omega) (by omega),Int.zero_emod] at v
    omega

theorem restored (k : Nat) (half : k+k=n+1) (x : Fin n)
    (s : Device (Fin n)) (ds : List Pause) (budget : n ≤ 2*(ds.length+1))
    (later other : List Pause) (d e : Pause) (y : Fin n) :
    let a := mark n 0
    let u := run reflect (sensor n) a (start reflect a (mark n 1) x s) ds
    test reflect (sensor n) a (idle reflect (run reflect (sensor n) a u later) d) x =
      test reflect (sensor n) a (idle reflect (run reflect (sensor n) a u other) e) y ↔
      x = y := by
  refine (acquired (sensor n) (laws k half).1 spot (mark n 0) (mark n 1) x
    (involution _) (involution _) s ds (cover x budget) later other d e y).trans ?_
  exact ⟨fun e => (laws k half).2.cancel (reflect (mark n 0) (mark n 0)) e,fun h => h ▸ rfl⟩

end UHM.ContactTrace.Ring

import ActicaLawPaths
set_option autoImplicit false

/-! Scale resonance. The same advancing rule can be uniformly stable at
every even width and unstable at every odd width. No change of origin is
used to select the successful scales. -/
namespace UHM.LawPaths
open UHM.LawScale

variable {p : Int → Int} {b : Nat} {x u c : Int}

/-- An upper barrier propagates under one block. Its excess over the
reference level gives a bound independent of composition depth. -/
theorem barrier (live : ∀ i, i < p i) (hb : 0 < b)
    (q : Int → Int) (range : ∀ i, i ≤ q i ∧ q i ≤ i+c)
    (close : ∀ i j, j < q i+b → p j ≤ q (i+b)) : Stable p b c := by
  apply (criterion live hb).mpr
  intro u x w
  suffices x ≤ q u from Int.le_trans this (range u).2
  induction w with
  | start h => exact Int.le_trans h (range _).1
  | @step a i _ _ t ht can ih => exact Int.le_trans can (close a (i+t) (by omega))

/-- A fixed stride can be repeated any number of times without changing
the excess. -/
theorem cruise (live : ∀ i, i < p i) (hb : 0 < b) (w : Walk p b u x) (n : Nat) :
    Walk p b (u+n*b) (x+n*b) := by
  induction n with
  | zero => simpa using w
  | succ n ih =>
    have step := live (x+↑n*b+↑(b-1))
    rw [Int.natCast_succ,Int.add_mul,Int.one_mul,←Int.add_assoc,←Int.add_assoc]
    exact .step ih (b-1) (by omega) (by omega)

/-- The path may wait for an enhancing block by taking ordinary strides.
A recurrent set of such opportunities destroys every finite bound. -/
theorem pump (live : ∀ i, i < p i) (hb : 0 < b) (A : Int → Prop)
    (seed : ∃ x, A x)
    (next : ∀ i, A i → ∃ (n t : Nat) (z : Int), t < b ∧
      z ≤ p (i+n*b+t) ∧ i+n*b+b < z ∧ A z) :
    ¬ Stable p b c := by
  intro limit
  have grow (d : Nat) : ∃ u x, Walk p b u x ∧ A x ∧ u+d ≤ x := by
    induction d with
    | zero =>
      obtain ⟨i,h⟩ := seed
      exact ⟨i,i,.start (Int.le_refl _),h,by omega⟩
    | succ d ih =>
      obtain ⟨a,i,w,inA,gap⟩ := ih
      obtain ⟨n,t,z,ht,ok,over,hz⟩ := next i inA
      exact ⟨_,z,.step (cruise live hb w n) t ht ok,hz,by omega⟩
  obtain ⟨_,_,w,_,gap⟩ := grow (c.toNat+1)
  have := (criterion live hb).mp limit w
  omega

/-- For unit bonuses, one missing phase suffices. Any reference boundary
can be raised by at most d-1 to reach a protected cut. -/
theorem missing (live : ∀ i, i < p i) (hb : 0 < b)
    (unit : ∀ i, p i ≤ i+2) {d : Int} (pos : 0 < d) (period : (b:Int) % d = 0)
    (a : Int) (clear : ∀ j, (j+1-a) % d = 0 → p j ≤ j+1) :
    Stable p b (d-1) := by
  let q := fun i => i+(a-i)%d
  apply barrier live hb q
  · intro i
    have lo := Int.emod_nonneg (a-i) (show d ≠ 0 by omega)
    have hi := Int.emod_lt_of_pos (a-i) pos
    unfold q
    constructor <;> omega
  intro i j lt
  have shift : q (i+b) = q i+b := by
    unfold q
    rw [show a-(i+b)=(a-i)-b by omega, Int.sub_emod,period,Int.sub_zero,Int.emod_emod]
    omega
  rw [shift]
  by_cases e : j+1=q i+b
  · apply Int.le_trans (clear j _) (Int.le_of_eq e)
    rw [e, show q i+b-a=(a-i)%d-(a-i)+b by unfold q;omega,
      Int.add_emod,Int.sub_emod,Int.emod_emod,Int.sub_self,Int.zero_emod,period]
    simp
  have := unit j
  omega

def alternating (i : Int) := i+1+(if i%2 = 0 then 1 else 0)

/-- Even widths give an error at most one divided by the width, uniformly
in depth. At odd widths even a width-dependent finite bound is impossible. -/
theorem resonance (hb : 0 < b) :
    (b%2 = 0 → Stable alternating b 1) ∧
    (b%2 = 1 → ∀ c, ¬ Stable alternating b c) := by
  have live (i : Int) : i < alternating i := by unfold alternating;split <;> omega
  constructor
  · intro even
    exact missing live hb (fun i => by unfold alternating;split <;> omega)
      (d := 2) (by decide) (by omega) 0 (by intro j h;unfold alternating;split <;> omega)
  intro odd c
  apply pump live hb (fun x => x%2 = 0) ⟨0,rfl⟩
  intro i hi
  refine ⟨0,b-1,i+b+1,by omega,?_,?_,?_⟩
  · rw [Int.natCast_zero,Int.zero_mul,Int.add_zero]
    unfold alternating
    split <;> omega
  · rw [Int.natCast_zero,Int.zero_mul];omega
  · omega

end UHM.LawPaths

import TriplePositive
import TripleLeastSquares

/-! Collision-free homogeneous coding and transfer to an ordered field. -/
set_option autoImplicit false
namespace UHM.Triples.Poly
open Lean.Grind Semiring Axis
attribute [local instance] Semiring.natCast Semiring.npow

def localKey := vec 0 1 12 144 1728 20736 248832
def globalKey := vec 0 1 4 16 64 256 1024

def Faithful (k : M) (d : Nat) : Prop :=
  ∀ x y : M, degree x = d → degree y = d → index k x = index k y → x = y

private theorem digit {i j s t b : Nat} (hi : i < b) (hj : j < b)
    (h : i + b*s = j + b*t) : i = j ∧ s = t := by
  have eq := congrArg (· % b) h
  simp only [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt hi,Nat.mod_eq_of_lt hj] at eq
  subst j
  exact ⟨rfl,Nat.eq_of_mul_eq_mul_left (by omega) (Nat.add_left_cancel h)⟩

theorem faithful (b0 : Nat) (hb : 1 < b0) :
    Faithful (vec 0 1 b0 (b0*b0) (b0*b0*b0) (b0*b0*b0*b0) (b0*b0*b0*b0*b0)) (b0-1) := by
  intro x y hx hy he
  unfold degree at hx hy
  let rest := fun z : M => z c + b0*(z d + b0*(z e + b0*(z f + b0*z g)))
  have packed (z : M) :
      index (vec 0 1 b0 (b0*b0) (b0*b0*b0) (b0*b0*b0*b0) (b0*b0*b0*b0*b0)) z =
        z b + b0 * rest z := by
    simp only [index,vec,rest,Nat.mul_add,Nat.mul_assoc,Nat.add_assoc,Nat.zero_mul,
      Nat.one_mul,Nat.zero_add]
  rw [packed,packed] at he
  obtain ⟨cb,he⟩ := digit (by omega) (by omega) he
  unfold rest at he
  obtain ⟨cc,he⟩ := digit (by omega) (by omega) he
  obtain ⟨cd,he⟩ := digit (by omega) (by omega) he
  obtain ⟨ce,he⟩ := digit (by omega) (by omega) he
  obtain ⟨cf,cg⟩ := digit (by omega) (by omega) he
  funext i
  cases i <;> omega

theorem local_injective : Faithful localKey 11 := faithful 12 (by decide)
theorem global_injective : Faithful globalKey 3 := faithful 4 (by decide)

/-- The number of digits is also checked. No missing high terms are
allowed even when a variable is linear only because of the input circuit. -/
def check (k : M) (deg n : Nat) (p q : P) : Bool :=
  let x := p.eval (encode k)
  let y := q.eval (encode k)
  p.hom && q.hom && p.grade == deg && q.grade == deg &&
    p.eval (fun _ => (1 : Nat)) < Radix.H &&
    q.eval (fun _ => (1 : Nat)) < Radix.H &&
    x < Radix.B^n && y < Radix.B^n &&
    ((x + Radix.mask n - y) &&& Radix.mask n == Radix.mask n)

variable {F : Type} [Field F]

private def lookup (k : M) (v : Vec F) (i : Nat) : List M → F
  | [] => 0
  | x::xs => if index k x = i then mon v x else lookup k v i xs

private theorem lookup_at (k : M) (v : Vec F) (deg : Nat) (faith : Faithful k deg)
    {xs : List M} (hxs : ∀ m ∈ xs, degree m = deg) {x : M} (hx : x ∈ xs) :
    lookup k v (index k x) xs = mon v x := by
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    rw [lookup]
    split
    next h => rw [faith y x (hxs y List.mem_cons_self) (hxs x hx) h]
    next h =>
      apply ih (fun z hz => hxs z (List.mem_cons_of_mem y hz))
      rcases List.mem_cons.mp hx with rfl|hm
      · exact False.elim (h rfl)
      · exact hm

private theorem readback (k : M) (v : Vec F) (xs : List M) (w : Nat → F)
    (h : ∀ m ∈ xs, w (index k m) = mon v m) :
    Radix.value w (xs.map (index k)) = accum (mon v) xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.map_cons,Radix.value,h x List.mem_cons_self,accum,
      ih (fun m hm => h m (List.mem_cons_of_mem x hm))]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

private theorem power_nn {x : F} (hx : 0 ≤ x) (n : Nat) : 0 ≤ x ^ n := by
  induction n with
  | zero => rw [Semiring.pow_zero]; exact Preorder.le_of_lt OrderedRing.zero_lt_one
  | succ n ih => rw [Semiring.pow_succ]; exact nonneg_prod ih hx

private theorem lookup_nn (k : M) (v : Vec F) (hv : ∀ i, 0 ≤ v i) (i : Nat) (xs : List M) :
    0 ≤ lookup k v i xs := by
  induction xs with
  | nil => exact Std.IsPreorder.le_refl _
  | cons x xs ih =>
    rw [lookup]; split
    · unfold mon
      repeat' first | apply nonneg_prod | exact power_nn (hv _) _
    · exact ih

theorem sound {k : M} {deg n : Nat} {p q : P} (faith : Faithful k deg)
    (h : check k deg n p q = true) (v : Vec F) (hv : ∀ i, 0 ≤ v i) :
    q.eval v ≤ p.eval v := by
  simp only [check,Bool.and_eq_true,beq_iff_eq,decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨hp,hq⟩,dp⟩,dq⟩,lp⟩,lq⟩,xp⟩,xq⟩,bits⟩ := h
  rw [count] at lp lq
  let all := p.expand ++ q.expand
  let w := fun i => lookup k v i all
  have hh : ∀ m ∈ all, degree m = deg := by
    intro m hm
    rcases List.mem_append.mp hm with l|r
    · exact (homogeneous p hp m l).trans dp
    · exact (homogeneous q hq m r).trans dq
  have ok : ∀ m ∈ all, w (index k m) = mon v m :=
    fun _ hm => lookup_at k v deg faith hh hm
  rw [eval_expand,eval_expand,
    ← readback k v q.expand w (fun m hm => ok m (List.mem_append_right _ hm)),
    ← readback k v p.expand w (fun m hm => ok m (List.mem_append_left _ hm))]
  apply Radix.lift (n := n) (by rw [List.length_map]; exact lp)
    (by rw [List.length_map]; exact lq) _ (fun i => lookup_nn k v hv i all)
  rw [← packed, ← packed]
  exact ⟨xp,xq,bits⟩

end UHM.Triples.Poly

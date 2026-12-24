import ActicaResetCircuit
set_option autoImplicit false

/-! The input and output convention belongs to the apparatus.
If the same word can represent both a fresh and a used cell, even an
idle machine can pretend to implement a reset. -/
namespace UHM.ResetBoundary
open ResetCircuit
variable {X I : Type} [DecidableEq I]

/-- Channel 0 is an incoming dirty tape and channel 1 a supplied
blank tape. Both have size given by the number of elementary strings.
The code and readout are fixed across settings, including all gains. -/
structure Bank (X I : Type) (b : Nat) where
  h : Nat
  live : 0 < h
  initial : ∀ n, Fin (h*b^n) → (I → X)
  separate : ∀ n, Function.Injective (initial n)
  final : ∀ n, Fin (h*b^n) → (I → X)
  read : ∀ n, (I → X) → Fin (h*b^n)
  dirty : ∀ n x m y, initial n x = final m y → x.val < h

variable {b : Nat} (B : Bank X I b) (z : X) (D : X → X → X)

/-- After k uses of one setting the full output lies in the declared
support. All update controls, records and auxiliary states count. -/
def Fits (gs : List (Gate X I)) (k i o : Nat) :=
  ∀ a, let y := run z D gs (B.initial (k*o) a)
       B.final (k*i) (B.read (k*i) y) = y

def Service (a c : Int) := ∃ i o k : Nat, a = (i:Int) ∧ c = (o:Int) ∧ 0 < k ∧
    ∃ gs : List (Gate X I), Fits B z D gs k i o

theorem test (hb : 1 < b) {a c : Int} (h : Service B z D a c) :
    Nonempty (Trial I z D b a c) := by
  obtain ⟨i,o,k,rfl,rfl,pos,gs,g⟩ := h
  have large : B.h < B.h*b^k := by
    have t := Nat.pow_le_pow_right (by omega : 0 < b) (show 1 ≤ k by omega)
    rw [Nat.pow_one] at t
    simpa only [Nat.mul_one] using Nat.mul_lt_mul_of_pos_left (Nat.lt_of_lt_of_le hb t) B.live
  exact ⟨⟨B.h,B.h,k,i,o,rfl,rfl,B.live,large,gs,B.initial _,B.separate _,
    B.final _,B.read _,g⟩⟩

theorem idle (hb : 1 < b) {k i o : Nat} (hk : 0 < k) (ho : 0 < o) :
    ¬ Fits B z D [] k i o := by
  intro fit
  have t := Nat.pow_le_pow_right (by omega : 0 < b) (show 1 ≤ k*o from Nat.mul_pos hk ho)
  rw [Nat.pow_one] at t
  have q : B.h < B.h*b^(k*o) := by
    simpa only [Nat.mul_one] using Nat.mul_lt_mul_of_pos_left (Nat.lt_of_lt_of_le hb t) B.live
  have e := B.dirty _ ⟨B.h,q⟩ _ _ (fit ⟨B.h,q⟩).symm
  exact Nat.lt_irrefl _ e

/-- A real non-empty bank on two unbounded integer registers. An
input word occupies the first register and is absent from the second.
The encoding is fixed; it cannot be picked from the observed answer. -/
def dual (hb : 1 < b) : Bank Int Bool b where
  h := 1
  live := Nat.zero_lt_one
  initial _ x i := if i then 0 else x.val
  separate := by
    intro n x y e
    have h : (x.val : Int) = y.val := congrFun e false
    exact Fin.ext (Int.ofNat_inj.mp h)
  final _ x i := if i then x.val else 0
  read n y := ⟨(y true).toNat % (1*b^n),Nat.mod_lt _
    (Nat.mul_pos Nat.zero_lt_one (Nat.pow_pos (by omega : 0 < b)))⟩
  dirty := by
    intro n x m y eq
    have e : (x.val : Int) = 0 := congrFun eq false
    omega

def move : List (Gate Int Bool) :=
  [⟨true,fun x => -(x false)⟩,⟨false,fun x => x true⟩]

theorem moves (hb : 1 < b) {i o : Nat} (le : o ≤ i) :
    Fits (dual hb) 0 Int.sub move 1 i o := by
  intro x
  have bound : x.val < 1*b^(1*i) := Nat.lt_of_lt_of_le x.isLt
    (Nat.mul_le_mul_left 1 (Nat.pow_le_pow_right (by omega : 0 < b) (Nat.mul_le_mul_left 1 le)))
  have e : 0 - (-(x.val : Int)) = x.val := by omega
  funext j
  cases j
  · change 0 = (x.val : Int) - (0 - (-(x.val : Int)))
    rw [e,Int.sub_self]
  · change (((0 - (-(x.val : Int))).toNat % (1*b^(1*i)) : Nat) : Int) = 0 - (-(x.val : Int))
    rw [e,Int.toNat_natCast,Nat.mod_eq_of_lt bound]

theorem available (hb : 1 < b) {a c : Int} (hc : 0 ≤ c) (le : c ≤ a) :
    Service (dual hb) 0 Int.sub a c :=
  ⟨a.toNat,c.toNat,1,(Int.toNat_of_nonneg (Int.le_trans hc le)).symm,
    (Int.toNat_of_nonneg hc).symm,Nat.zero_lt_one,move,moves hb (by omega)⟩

end UHM.ResetBoundary

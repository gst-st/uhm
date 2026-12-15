import EndogenousActions
set_option autoImplicit false

/-!
A dimension-parametric control family. The same one-step and circuit
laws hold across sizes. Only the independent order-effect test selects
one size. Addresses are used to build examples, never in the criterion.
-/
namespace UHM.EndogenousExamples
open EndogenousActions
open OperationalNetwork.Refusal
open OperationalNetwork.ChangeSpectrum

abbrev Point (k : Nat) := Fin (2^k - 1)

def census (k : Nat) : Census (Point k) where
  states := List.finRange _
  once := List.nodup_finRange _
  all := List.mem_finRange

variable {k : Nat}

def code (x : Point k) : BitVec k :=
  BitVec.ofFin ⟨x.val + 1,by have := x.isLt; omega⟩

theorem injective {x y : Point k} (e : code x = code y) : x = y :=
  Fin.ext (Nat.succ.inj (congrArg BitVec.toNat e))

theorem nonzero (x : Point k) : code x ≠ 0#k :=
  fun e => Nat.succ_ne_zero x.val (congrArg BitVec.toNat e)

def decode (a : BitVec k) (nz : a ≠ 0#k) : Point k :=
  ⟨a.toNat - 1,by
    have := a.isLt
    have positive : a.toNat ≠ 0 := fun h => nz (BitVec.eq_of_toNat_eq h)
    omega⟩

theorem encode (a : BitVec k) (nz : a ≠ 0#k) : code (decode a nz) = a := by
  apply BitVec.eq_of_toNat_eq
  change a.toNat - 1 + 1 = a.toNat
  have positive : a.toNat ≠ 0 := fun h => nz (BitVec.eq_of_toNat_eq h)
  omega

theorem diff {x y : Point k} (h : x ≠ y) : code x ^^^ code y ≠ 0#k := fun e =>
  h (injective ((BitVec.xor_left_inj (code y)).mp (e.trans BitVec.xor_self.symm)))

def step (p x : Point k) : Point k :=
  if h : p = x then x else decode (code p ^^^ code x) (diff h)

theorem success {p x : Point k} (h : p ≠ x) : code (step p x) = code p ^^^ code x := by
  rw [step,dite_eq_right h,encode]

theorem refusal (p x : Point k) : step p x = x ↔ p = x := by
  constructor
  · intro e
    by_cases h : p = x
    · exact h
    have same := (success h).symm.trans (congrArg code e)
    exact False.elim (nonzero p ((BitVec.xor_left_inj (code x)).mp
      (same.trans BitVec.zero_xor.symm)))
  · intro e
    rw [step,dite_eq_left e]

theorem separated (x y : Point k) (h : x ≠ y) :
    ∃ p, ¬ (step p x = x ↔ step p y = y) :=
  ⟨x,fun same => h ((refusal x y).mp (same.mp ((refusal x x).mpr rfl)))⟩

theorem direct (k : Nat) : Direct (@step k) := by
  intro x y h
  let p := decode (code y ^^^ code x) (diff h.symm)
  have pc : code p = code y ^^^ code x := encode _ _
  have ne : p ≠ x := by
    intro e
    rw [e] at pc
    exact nonzero y ((BitVec.xor_left_inj (code x)).mp (pc.symm.trans BitVec.zero_xor.symm))
  refine ⟨p,injective ?_⟩
  rw [success ne,pc,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]

private theorem mark {p x y : Point k} (e : Edge step p x y) :
    code p = code y ^^^ code x := by
  have h : p ≠ x := fun eq => e.moves (((refusal p x).mpr eq).symm.trans e.to)
  rw [← e.to,success h,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]

theorem checks (k : Nat) : Checks (@step k) := by
  constructor
  · intro p q x y a b
    apply injective
    rw [mark a,mark b,BitVec.xor_comm]
  · intro p q s x y z w a b c t
    have atW : code w = (code y ^^^ code x) ^^^ code z := by
      rw [← mark a,mark c,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]
    apply injective
    rw [mark b,mark t,atW,← BitVec.xor_assoc,BitVec.xor_comm (code y) (code x),
      ← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor,BitVec.xor_comm]

theorem active (large : 2 ≤ k) : Active (@step k) := by
  have bound : 4 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) large
  let a : Point k := ⟨0,by omega⟩
  let b : Point k := ⟨1,by omega⟩
  have ab : a ≠ b := fun e => Nat.zero_ne_one (congrArg Fin.val e)
  intro p
  by_cases h : p = a
  · exact ⟨b,fun e => ab (h.symm.trans ((refusal p b).mp e))⟩
  exact ⟨a,fun e => h ((refusal p a).mp e)⟩

theorem size (k n : Nat) : Count (Point k) n ↔ 2^k - 1 = n := by
  have len : (census k).states.length = 2^k - 1 := List.length_finRange
  constructor
  · rintro ⟨l,nd,e,all⟩
    have a := Gap.subsetLength (census k).once (show (census k).states ⊆ l from fun {_} _ => all _)
    have b := Gap.subsetLength nd (show l ⊆ (census k).states from fun {_} _ => (census k).all _)
    exact len.symm.trans ((Nat.le_antisymm a b).trans e)
  · exact fun e => ⟨_,(census k).once,len.trans e,(census k).all⟩

theorem focused (k : Nat) : Focus (@step k) ↔ k = 3 := by
  rw [sevenActive (census k) (direct k) (checks k),size]
  constructor
  · rintro ⟨_,e⟩
    rcases Nat.lt_trichotomy k 3 with low | rfl | high
    · have bound : 2^k ≤ 4 := Nat.pow_le_pow_right (by decide : 0 < 2) (show k ≤ 2 by omega)
      omega
    · rfl
    · have bound : 16 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) (show 4 ≤ k from high)
      omega
  · rintro rfl
    exact ⟨active (by decide),rfl⟩

open Lean Elab Command in
run_cmd
  for decl in [``injective, ``nonzero, ``encode, ``diff, ``success, ``refusal,
      ``separated, ``direct, ``mark, ``checks, ``active, ``size, ``focused] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms checks
#print axioms focused
end UHM.EndogenousExamples

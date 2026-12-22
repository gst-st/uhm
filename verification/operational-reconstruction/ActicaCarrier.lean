import ActicaCountermodels
import MathFoundations.Autogeny.Autopoiema
import CarrierWidth

/-! The same strict Actica and Autogeny requirements admit a carrier
with arbitrary horizontal signs, including no sign change at all. -/
set_option autoImplicit false
namespace UHM.ActicaCarrier
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open UHM.ActicaCountermodels UHM.ActionPolarity

variable {k : Nat}
abbrev Label (k : Nat) := BitVec k × Bool

structure Law (k : Nat) where
  f : BitVec k → BitVec k → Bool
  rest : ∀ x, f 0 x = false
  seed : ∀ i, f i 0 = false

namespace Law
variable (L : Law k)

def horizontal : Table (Label k) where
  idle := (0,false)
  apply a x := (a.1 ^^^ x.1, a.2 ^^ L.f a.1 x.1 ^^ x.2)
  rest x := by
    change ((0 : BitVec k) ^^^ x.1, false ^^ L.f 0 x.1 ^^ x.2) = x
    rw [L.rest]
    simp

abbrev plant : AutRealObj where
  S := Nat × Label k
  P := Nat × Label k
  R := Nat
  O := Label k
  ev a x := some ((source L.horizontal).act a x)
  prod x a r := if 0 < r then some ((source L.horizontal).act a x) else none
  desc _ := (1,L.horizontal.idle)
  sem := Prod.snd
  Valid _ := True
  Goal _ := True
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Label k
  obs := Prod.snd
  baseTier := .linAct
  grade n := 0 < n
  grade_mono h hm := Nat.lt_of_lt_of_le hm h

theorem advances (x : Nat × Label k) :
    L.plant.prod x (L.plant.desc x) 1 = some (x.1+1,x.2) := by
  change some (x.1+1,L.horizontal.apply L.horizontal.idle x.2) = _
  rw [L.horizontal.rest]

def cert : SelfReproCert L.plant where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_succ _
  defined_next x _ := ⟨_,L.advances x,trivial,rfl⟩

theorem joint :
    SatAll13Act (source L.horizontal) ∧ SatA5_inj (source L.horizontal) ∧
    SatTEpsHom (source L.horizontal) ∧ Nonempty (SelfReproCert L.plant) :=
  ⟨allThirteen _,injective _,homogeneous _,⟨L.cert⟩⟩

theorem probe (n : Nat) (i x : BitVec k) :
    L.plant.prod (n,x,false) (0,i,false) 1 = some (n,i ^^^ x,L.f i x) := by
  change some (n,i ^^^ x,false ^^ L.f i x ^^ false) = _
  simp

private theorem drive : ∀ a b c : Bool, (((b ^^ c ^^ a) ^^ c) ^^ a) = b := by decide

theorem reaches (x y : Label k) : ∃ a, L.horizontal.apply a x = y := by
  let i := y.1 ^^^ x.1
  exact ⟨(i,y.2 ^^ L.f i x.1 ^^ x.2), Prod.ext
    (show (y.1 ^^^ x.1) ^^^ x.1 = y.1 by
      rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]) (drive _ _ _)⟩

/-- The controls witnessing mobility belong to the same source. -/
def apparatus : Apparatus (Label k) k where
  port := Prod.fst
  level x := x.2.toNat
  separates := by
    rintro ⟨a,b⟩ ⟨c,d⟩ e h
    change a = c at e
    subst c
    cases b <;> cases d <;> first | rfl | contradiction
  mobile := by
    intro x y
    obtain ⟨a,hit⟩ := L.reaches x y
    refine ⟨L.horizontal.apply a,hit,?_⟩
    rintro ⟨_,b⟩ ⟨_,d⟩ ⟨_,f⟩ ⟨_,_,h⟩
    cases b <;> cases d <;> cases f <;> simp at h
  start b := (0,b)
  initial _ := rfl
  contrast h := Bool.noConfusion (congrArg Prod.snd h)
  step i := L.horizontal.apply (i,false)
  idle := L.horizontal.rest
  visible _ _ := rfl
  faithful := by
    rintro i ⟨x,b⟩ ⟨y,c⟩ h
    have e := (BitVec.xor_right_inj i).mp (congrArg Prod.fst h)
    change x = y at e
    subst y
    have eq : (false ^^ L.f i x ^^ b) = (false ^^ L.f i x ^^ c) := congrArg Prod.snd h
    cases b <;> cases c <;> first | rfl | simp at eq

theorem measured : L.apparatus.phase = L.f := by
  funext i x
  have repr (u : BitVec k) : L.apparatus.lift u false = (u,false) := by
    change (u ^^^ 0,false ^^ L.f u 0 ^^ false) = (u,false)
    rw [L.seed]
    simp
  rw [Apparatus.phase, repr, repr]
  change decide ((i ^^^ x,false ^^ L.f i x ^^ false) ≠ (i ^^^ x,false)) = L.f i x
  cases L.f i x <;> simp

end Law

def plain (k : Nat) : Law k := ⟨fun _ _ => false, fun _ => rfl, fun _ => rfl⟩

theorem unsigned (positive : 0 < k) : ¬ (plain k).apparatus.Recover := by
  intro h
  have diff : (0 : BitVec k) ≠ 1 :=
    fun e => (Nat.ne_of_lt positive).symm (by simpa using congrArg BitVec.toNat e)
  have bad := (plain k).apparatus.criterion.mp h 0 1 0 diff
  rw [Law.measured] at bad
  exact bad rfl

open SignRigidity ReportCode

/-- All sixteen choices are actual laws of the same construction. -/
def signed (t : Parameters) : Law 3 :=
  ⟨encode t, (encode_valid t).1, (encode_valid t).2.1⟩

theorem recovers (t : Parameters) : (signed t).apparatus.Recover :=
  (signed t).apparatus.three.mpr (by rw [Law.measured]; exact encode_valid t)

/-- The unordered pair recovers the command. Separately, one defective
line in the measured calibration still allows the entire law to be read. -/
theorem realized (t : Parameters) :
    let L := signed t
    let A := L.apparatus
    SatAll13Act (source L.horizontal) ∧ Nonempty (SelfReproCert L.plant) ∧
    (∀ a b u v, A.restore a b u v = A.restore a b v u) ∧
    (∀ i a b, A.restore a b (A.step i a) (A.step i b) = i) ∧
    (∀ g, CarrierWidth.Channel A.phase g → recover (read g) = t) := by
  refine ⟨(signed t).joint.1,⟨(signed t).cert⟩,Apparatus.symmetric _ (recovers t),
    Apparatus.restored _,?_⟩
  intro g bad
  have exactTable := CarrierWidth.attained _ (recovers t) bad
  rw [Law.measured] at exactTable
  change encode (recover (read g)) = encode t at exactTable
  simpa only [decode_encode] using congrArg decode exactTable

/-- Repeat the actual paid command on its own output, without a reset.
The resource for each successful call is supplied separately. -/
def stroke (t : Parameters) (i : Grade) (z : Nat × Label 3) :=
  (signed t).plant.prod z (0,i,false) 1

def twice (t : Parameters) (i : Grade) (z : Nat × Label 3) :=
  (stroke t i z).bind (stroke t i)

theorem reverse (t : Parameters) (i : Grade) (hi : i ≠ 0)
    (n : Nat) (x : Grade) (b : Bool) :
    twice t i (n,x,b) = some (n,x,!b) := by
  have h := (encode_valid t).2.2 i 0 x hi
  have z : x ^^^ 0 = x := BitVec.xor_zero
  simp only [SignRigidity.Rectangle,z,(encode_valid t).1,Bool.xor_false,
    BitVec.xor_comm x i] at h
  have flip : ∀ a c d : Bool, a ≠ c →
      (false ^^ a ^^ (false ^^ c ^^ d)) = !d := by decide
  change some (n,i ^^^ (i ^^^ x),
    false ^^ encode t i (i ^^^ x) ^^ (false ^^ encode t i x ^^ b)) = _
  rw [flip _ _ _ h, ← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]

theorem retry (t : Parameters) (i : Grade) (hi : i ≠ 0) (n : Nat) (x : Grade) :
    let start := (n,x,false)
    let returned := (twice t i start).bind (twice t i)
    returned = some start ∧
      returned.bind (stroke t i) = some (n,i ^^^ x,encode t i x) := by
  have back : (twice t i (n,x,false)).bind (twice t i) = some (n,x,false) := by
    rw [reverse t i hi, Option.bind_some, reverse t i hi]
    rfl
  refine ⟨back,?_⟩
  rw [back,Option.bind_some]
  exact (signed t).probe n i x

end UHM.ActicaCarrier

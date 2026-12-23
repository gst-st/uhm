import ActicaBornReadout
set_option autoImplicit false

/-! A returning two-port implementation. The raw channel deposits a,b
are supplied independently of the report history. No table of labels,
period indices or probability parameter enters the switch. -/
namespace UHM.BornSource
open BornTransfer BornChannel OperationalNetwork.SevenReadout
open MathFoundations.Autogeny ActionFrequency
open FreeLaw (embed lift Joint)
variable (a b : Nat)

def drum : Recorder Nat Bool where
  step y := (y+b) % (a+b)
  report y := decide (a ≤ y % (a+b))
  packet := a+b

def fee (i : Bool) : Int := if i then b else a

theorem position (n : Nat) :
    Nat.repeat (drum a b).step n 0 = (n*b) % (a+b) := by
  induction n with
  | zero => simp [Nat.repeat.eq_1]
  | succ n ih =>
    rw [Nat.repeat.eq_2,ih,Nat.succ_mul]
    exact Nat.mod_add_mod _ _ _

theorem cycle : Nat.repeat (drum a b).step (a+b) 0 = 0 := by
  rw [position,Nat.mul_mod_right]

def meter (i : Bool) (y : Nat) : Int :=
  if i then ↑(y % (a+b)) else ↑(a+b) - ↑(y % (a+b))

private theorem update (t : Nat) (small : t < a+b) (i : Bool) :
    (if i then Int.ofNat ((t+b) % (a+b)) else Int.ofNat (a+b) - Int.ofNat ((t+b) % (a+b))) +
      ((if decide (a ≤ t) = i then Int.ofNat a + Int.ofNat b else 0) - fee a b i) =
    (if i then Int.ofNat t else Int.ofNat (a+b) - Int.ofNat t) := by
  unfold fee
  by_cases e : a ≤ t
  · rw [decide_eq_true e]
    rw [Nat.mod_eq_sub_mod (show t + b ≥ a+b by omega),
      Nat.mod_eq_of_lt (show t + b - (a+b) < a+b by omega)]
    cases i <;> simp <;> omega
  · rw [decide_eq_false e]
    rw [Nat.mod_eq_of_lt (show t + b < a+b by omega)]
    cases i <;> simp <;> omega

theorem transfer (pos : 0 < a+b) (i : Bool) :
    ActionTransfer.Potential (edge (drum a b) (fee a b) i) (meter a b i) := by
  rintro y z d ⟨rfl,rfl⟩
  have h := update a b _ (Nat.mod_lt y pos) i
  rw [Nat.mod_add_mod] at h
  simp only [meter,drum,Nat.mod_mod]
  exact h

theorem repeated (pos : 0 < a+b) : Repeatable (drum a b) 0 (fee a b) :=
  fun i => (ActionTransfer.repeatCriterion _ _).mpr
    (ActionTransfer.closedOfPotential _ _ (transfer a b pos i))

theorem counts (pos : 0 < a+b) (i : Bool) :
    count (drum a b) 0 (a+b) i = fee a b i := by
  have e := path (drum a b) 0 (fee a b) (a+b) i
  rw [cycle] at e
  have f := Int.sub_eq_zero.mp
    ((ActionTransfer.repeatCriterion _ _).mp (repeated a b pos i) _ e)
  rw [Int.mul_comm _ (fee a b i)] at f
  exact Int.eq_of_mul_eq_mul_right (show ((a+b : Nat) : Int) ≠ 0 by omega) f

/-- Feed the very same autonomous rule to a realized action. The
second probe is read by refusal, without inspecting any state name. -/
def pulse (u y : Nat) : Nat :=
  if u = 0 then (drum a b).step y else if (drum a b).report y then y else y+1

theorem realized :
    Joint (lift (pulse a b)) ∧
    (∀ y, (lift (pulse a b)).act (embed 0) (embed y) = embed ((drum a b).step y)) ∧
    ∀ y, (ActicaCountermodels.full (ActicaRealization.table (pulse a b))).read
      (embed 1) (embed y) = (drum a b).report y := by
  refine ⟨FreeLaw.liftJoint _,fun _ => rfl,fun y => ?_⟩
  unfold embed
  rw [ActicaRealization.localRead]
  change decide (pulse a b 1 y = y) = _
  cases e : (drum a b).report y with
  | false =>
    have f : pulse a b 1 y = y+1 := by simp only [pulse,Nat.one_ne_zero,e,Bool.false_eq_true,↓reduceIte]
    exact decide_eq_false (fun h => Nat.succ_ne_self y (f.symm.trans h))
  | true =>
    have f : pulse a b 1 y = y := by simp only [pulse,Nat.one_ne_zero,e,↓reduceIte]
    exact decide_eq_true f

theorem first (ha : 0 < a) (hb : 0 < b) :
    (lift (pulse a b)).act (embed 0) (embed 0) ≠ embed 0 := by
  rw [(realized a b).2.1]
  change embed ((0+b) % (a+b)) ≠ embed 0
  rw [Nat.zero_add,Nat.mod_eq_of_lt (by omega)]
  exact fun e => Nat.ne_of_gt hb (Option.some.inj (congrArg Prod.snd e))

/-- A stroboscope can turn the same returning record into a constant
false reading. The unrestricted instrument still records b hits. -/
theorem lock (ha : 0 < a) (n : Nat) :
    hits (Nat.repeat (drum a b).step (a+b)) (bit (drum a b) true) 0 n = 0 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have f : bit (drum a b) true 0 = false := by simp [bit,drum,Nat.not_le_of_gt ha]
    rw [hits,cycle,ih,f]
    rfl

/-- Fix the measured deposits a,b. With only the total preserved, a
switch can realize *any* split u,v of the same amount, even in a
thirteen-condition source. The componentwise test accepts exactly one. -/
theorem aggregate (u v : Nat) (pos : 0 < u+v) (same : u+v = a+b) :
    (drum u v).packet = fee a b false + fee a b true ∧
    count (drum u v) 0 (u+v) true = v ∧
    (Repeatable (drum u v) 0 (fee a b) ↔ u = a ∧ v = b) := by
  have size : (drum u v).packet = ((u+v : Nat) : Int) := (Int.natCast_add u v).symm
  refine ⟨by rw [size,same,Int.natCast_add]; rfl,counts u v pos true,?_,?_⟩
  · intro h
    have e := path (drum u v) 0 (fee a b) (u+v) true
    rw [cycle,counts _ _ pos,size] at e
    have f := Int.sub_eq_zero.mp ((ActionTransfer.repeatCriterion _ _).mp (h true) _ e)
    rw [Int.mul_comm _ (fee a b true)] at f
    have eq := Int.eq_of_mul_eq_mul_right (show ((u+v : Nat) : Int) ≠ 0 by omega) f
    change (v : Int) = b at eq
    constructor <;> omega
  · rintro ⟨rfl,rfl⟩
    exact repeated _ _ pos

/-- All prefixes of all phases obey a strict one-packet error bound.
No return assumption on the sampling window. -/
theorem errorBound (pos : 0 < a+b) (x n : Nat) :
    let err := count (drum a b) x n true * ((a+b : Nat) : Int) - (n : Int)*b;
    -((a+b : Nat) : Int) < err ∧ err < ((a+b : Nat) : Int) := by
  have h := ActionTransfer.accountPath _ (transfer a b pos true)
    (path (drum a b) x (fee a b) n true)
  let y := Nat.repeat (drum a b).step n x
  have size : (drum a b).packet = ((a+b : Nat) : Int) := (Int.natCast_add a b).symm
  rw [size] at h
  change ((y % (a+b) : Nat) : Int) + (count (drum a b) x n true * ((a+b : Nat) : Int) -
    (n : Int)*b) = ((x % (a+b) : Nat) : Int) at h
  have lo := Nat.mod_lt x pos
  have hi := Nat.mod_lt y pos
  constructor <;> omega

/-- No discrepancy or return hypothesis for this implementation.
The meter is applied before constructing the switch. -/
theorem prediction (w : G → Int) (test : Tests w) (z : Bool → G)
    (positive : 0 < w (z false) + w (z true)) (i : Bool) :
    let u := (w (z false)).toNat
    let v := (w (z true)).toNat
    count (drum u v) 0 (u+v) i * (sq (z false) + sq (z true)) =
      ((u+v : Nat) : Int) * sq (z i) := by
  have nonneg (j : Bool) : 0 ≤ w (z j) := by
    rw [square w test]
    apply Int.mul_nonneg (Int.le_of_lt test.2.1)
    have p (t : Int) : 0 ≤ t*t := by
      have h := Int.sq_nonneg t
      rw [Int.pow_succ,Int.pow_one] at h
      exact h
    exact Int.add_nonneg (p _) (p _)
  let u := (w (z false)).toNat
  let v := (w (z true)).toNat
  have pos : 0 < u+v := by unfold u v; omega
  have rates : fee u v = fun j => w (z j) := by
    funext j
    cases j
    · exact Int.toNat_of_nonneg (nonneg false)
    · exact Int.toNat_of_nonneg (nonneg true)
  have h := repeated u v pos
  rw [rates] at h
  have cover : Ports [false,true] := by unfold Ports; decide
  have f := BornReadout.pure _ _ _ w test z cover h pos (cycle u v) i
  simpa only [total,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,Int.add_zero] using f

end UHM.BornSource

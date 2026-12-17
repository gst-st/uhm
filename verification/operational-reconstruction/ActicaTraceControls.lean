import ActicaSelfTrace
import ActicaStart
set_option autoImplicit false

namespace UHM.TraceControls
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open Threshold Point Carry Provision
open UHM.ActicaProduction UHM.FirstSource UHM.ActicaSupport SelfTrace

abbrev D (x : Point) := (model 1).act x x
abbrev A := ((model 1).eval high).obj
abbrev R := Arrow (model 1)
abbrev seed : State (plant 1) := ⟨anchor,trivial⟩
abbrev place (x : State (plant 1)) : (model 1).C.Obj := x.val

theorem agrees (x : State (plant 1)) :
    place (update (cert 1) x) = D (place x) :=
  (Option.some.inj (executes (cert 1) x).2.1).symm

theorem calibrated : Calibration R A D anchor := by
  have eq : D = A := funext active
  rw [eq]
  have chain' : Cofinal.Chain R (Carry.orbit A anchor) := by
    have same : Carry.orbit A anchor = stages (model 1) high anchor := by
      funext n
      induction n with
      | zero => rfl
      | succ n ih => exact congrArg A ih
    rw [same]
    exact ActicaSupport.chain (X := Point) (R := arrow) (refl := Threshold.refl) (trans := @Threshold.trans) rfl ⟨show (0 : Int) ≤ 1 by decide⟩ (no_rep 1 _)
  have mono : Preserves R A := by
    rintro x y ⟨f⟩
    exact ⟨((model 1).eval high).map1 f⟩
  exact ⟨chain',mono,mono,chain'.down 0,fun _ => chain'.refl _,fun _ => chain'.refl _⟩

theorem paid (B r : Nat) :
    (∀ i, ∃ z, run (book (cert 1) (fun _ => 1) (fun _ => r)) i seed B = some z ∧
      org z.1 = org seed ∧ ∀ j, R (place z.1) (Carry.orbit D anchor j) ↔ j ≤ i) ↔
      1 ≤ B ∧ 1 ≤ r := by
  have test : R (D anchor) (A anchor) := ⟨(model 1).C.id1 _⟩
  have top : R (A anchor) (D anchor) := ⟨(model 1).C.id1 _⟩
  exact joint (cert 1) place D agrees seed rfl calibrated (p := 1) (q := 1) test top
    (fun _ => 1) (fun _ => r) B

theorem unrenewed (B n : Nat) :
    (∃ z, run (book (cert 1) (fun _ => 1) (fun _ => 0)) n seed B = some z) ↔ n ≤ B := by
  rw [sufficient]
  cases n with
  | zero => exact Iff.rfl
  | succ n =>
    rw [stationary _ _ _ (fun _ => rfl) (fun _ => rfl)]
    change 1 + n * (1 - 0) ≤ B ↔ _
    rw [Nat.sub_zero,Nat.mul_one,Nat.add_comm]

/-- Moving straight to the roof passes every lower trial. There is no
finite upper calibration. The update commutes with A and is monotone. -/
def roof (_ : Point) := high

theorem skips :
    Calibration R A roof anchor ∧ R (roof anchor) (A anchor) ∧
    (∀ n, ¬ R (Carry.orbit A anchor n) (roof anchor)) ∧
    roof (roof anchor) = roof anchor := by
  have h := calibrated
  have top : ∀ x, R high x := fun _ => ⟨⟨trivial⟩⟩
  refine ⟨⟨h.ref,h.monoA,fun _ _ _ => top _,top _,fun _ => top _,fun _ => top _⟩,
    top _,?_,rfl⟩
  have eq (n) : Carry.orbit A anchor n = cell n := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg A ih
  intro n bad
  rw [eq] at bad
  exact bad.elim fun f => f.down

section Late
open UHM.InquirySource UHM.ActicaCountermodels

/-- Static saturation, no clock or commands from a caller. The same
carrier is the address and operand. Every individual address is an
involution, including the identity at the cap. -/
def limit (k x : Nat) : Nat := min (x+1) k

theorem trajectory (k n : Nat) : Nat.repeat (limit k) n 0 = min n k := by
  induction n with
  | zero => exact (Nat.zero_min _).symm
  | succ n ih =>
    change limit k (Nat.repeat (limit k) n 0) = _
    rw [ih,limit]
    rcases Nat.le_total n k with le|le
    · rw [Nat.min_eq_left le]
    rw [Nat.min_eq_right le,Nat.min_eq_right (Nat.le_succ _),
      Nat.min_eq_right (Nat.le.step le)]

theorem boundary (k : Nat) :
    let law := Start.direct (limit k)
    Start.Certified law ∧
    (∀ n, (source (Loom.table law)).act (Loom.loc n) (Loom.loc n) =
      Loom.loc (limit k n)) ∧
    (∀ n, Nat.repeat (Start.step law) n 0 = min n k) ∧
    (∀ n, n ≤ k → Nat.repeat (Start.step law) n 0 = n) ∧
    limit k (k+1) ≠ limit k k + 1 := by
  intro law
  have run (n : Nat) : Nat.repeat (Start.step law) n 0 = min n k :=
    (Start.direct_run _ _ _).trans (trajectory k n)
  refine ⟨Start.direct_certified _,fun n =>
    (Start.actual law n).trans (congrArg Loom.loc (Start.direct_step _ _)),
    run,fun n le => (run n).trans (Nat.min_eq_left le),?_⟩
  rw [limit,limit,Nat.min_eq_right (Nat.le.step (Nat.le_succ _)),
    Nat.min_eq_right (Nat.le_succ _)]
  exact Nat.ne_of_lt (Nat.lt_succ_self k)
end Late
section Return
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open UHM.InquirySource UHM.ActicaCountermodels

abbrev Carrier := Bool × Bool
def flip (x : Carrier) := (x.1,!x.2)
abbrev law := Start.direct flip
abbrev machine : AutRealObj where
  S := Carrier
  P := Carrier
  R := Nat
  O := Bool
  ev a x := some (Loom.eval law a x)
  prod x a r := if r = 0 then none else some (Loom.eval law a x)
  desc x := x
  sem := Prod.fst
  Valid _ := True
  Goal x := x.1 = true
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Carrier
  obs := id
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

def proofOfCopy : SelfReproCert machine where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_succ _
  defined_next x _ := ⟨flip x,congrArg some (Start.direct_step flip x),trivial,rfl⟩

theorem flip_step (x : State machine) :
    (update proofOfCopy x).val = flip x.val :=
  (Option.some.inj (executes proofOfCopy x).2.1).symm.trans (Start.direct_step flip _)

/-- Both physical changes are non-identity. The full carrier and the
reusable single unit of stock return to their preparation. -/
theorem returns (x : State machine) :
    Start.Certified law ∧
    (source (Loom.table law)).act (Loom.loc x.val) (Loom.loc x.val) =
      Loom.loc (flip x.val) ∧
    update proofOfCopy x ≠ x ∧
    run (book proofOfCopy (fun _ => 1) (fun _ => 1)) 2 x 1 = some (x,1) ∧
    ¬ ∃ seen : State machine × Nat → Bool, seen (x,1) = false ∧
        ∀ z, run (book proofOfCopy (fun _ => 1) (fun _ => 1)) 2 x 1 = some z →
          seen z = true := by
  have both : update proofOfCopy (update proofOfCopy x) = x := by
    apply Subtype.ext
    rw [flip_step,flip_step]
    change (x.val.1,!(!x.val.2)) = x.val
    rw [Bool.not_not]
  have paid : run (book proofOfCopy (fun _ => 1) (fun _ => 1)) 2 x 1 = some (x,1) :=
    congrArg (fun y => some (y,1)) both
  refine ⟨Start.direct_certified _,(Start.actual law _).trans
    (congrArg Loom.loc (Start.direct_step flip _)),?_,paid,?_⟩
  · intro eq
    have bad := congrArg Prod.snd ((flip_step x).symm.trans (congrArg Subtype.val eq))
    change (!x.val.2) = x.val.2 at bad
    cases h : x.val.2 <;> rw [h] at bad <;> contradiction
  rintro ⟨seen,before,after⟩
  exact Bool.noConfusion (before.symm.trans (after _ paid))

end Return
end UHM.TraceControls

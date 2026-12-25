import ActicaDivisionRule
import ActicaAccessMinimum
import ActicaAccessWitness
import ActicaSurvivor
set_option autoImplicit false

/-! The comparison is a physical action on the same two registers
that witness self-application. Cross the inputs (x,y) and (y,x) to
compare x with y. On the diagonal both laws exchange the registers. -/
namespace UHM.DivisionSource
open StockScale DivisionRule FreeLaw
open MathFoundations.Autogeny.Autopoiema

def wins (large : Bool) (x y : Nat) : Bool :=
  if large then decide (y < x) else decide (0 < x ∧ (y = 0 ∨ x < y))

def rule (large : Bool) (x y : Nat) := wins large x y = true

def act (large : Bool) (u v : Nat × Nat) :=
  if u.1 = v.1 then (v.2,v.1) else
    if wins large u.1 v.1 then (u.1,v.1) else (v.1,u.1)

def source (large : Bool) : ExistenceLaw.Source (Nat × Nat) 2 :=
  ⟨act large,fun p i => if i = 0 then p.1 else p.2⟩

theorem diagonal (large : Bool) (p : Nat × Nat) :
    act large p p = (p.2,p.1) := ite_eq_left rfl

theorem organization (large : Bool) :
    Joint (lift (act large)) ∧
    Nonempty (SelfReproCert (Survivor.source (source large) (fun p => p.1 ≠ p.2))) := by
  refine ⟨liftJoint _,(Survivor.correspondence _ _).mpr ?_⟩
  intro p ne
  have d : ExistenceLaw.tick (source large) p = (p.2,p.1) := diagonal large p
  rw [d]
  exact ⟨fun e => ne (congrFun e 0),Ne.symm ne⟩

theorem contact (large : Bool) {x y : Nat} (ne : x ≠ y) :
    (lift (act large)).act (embed (x,y)) (embed (y,x)) =
      embed (if wins large x y then (x,y) else (y,x)) ∧
    (act large (x,y) (y,x)).1 + (act large (x,y) (y,x)).2 = x+y := by
  have crossed : act large (x,y) (y,x) = if wins large x y then (x,y) else (y,x) :=
    ite_eq_right ne
  refine ⟨congrArg embed crossed,?_⟩
  rw [crossed]
  cases wins large x y
  · exact Nat.add_comm _ _
  · rfl

theorem larger (x y : Nat) : rule true x y ↔ Strict x y := by
  change decide (y < x) = true ↔ ¬ Fits x y
  rw [AccessMinimum.fits,decide_eq_true_eq,Nat.not_le]

theorem both (large : Bool) : Verdict (rule large) := by
  cases large
  · have get (x y) : rule false x y ↔ 0 < x ∧ (y = 0 ∨ x < y) :=
      ⟨of_decide_eq_true,decide_eq_true⟩
    refine ⟨?_,?_,?_⟩
    · intro x y u v
      rw [get] at u v
      omega
    · intro x y e
      by_cases h : x = 0
      · exact .inr ((get y x).mpr ⟨by omega,.inl h⟩)
      by_cases h' : y = 0
      · exact .inl ((get x y).mpr ⟨by omega,.inl h'⟩)
      rcases Nat.lt_or_gt_of_ne e with lt|gt
      · exact .inl ((get x y).mpr ⟨by omega,.inr lt⟩)
      exact .inr ((get y x).mpr ⟨by omega,.inr gt⟩)
    intro x y w
    exact Nat.ne_of_gt ((get _ _).mp w).1
  have e : rule true = Strict := funext fun x => funext fun y => propext (larger x y)
  rw [e]
  exact consistent AccessWitness.natural

theorem contrast : Unopposed (rule true) ∧ ¬ Unopposed (rule false) := by
  constructor
  · exact ((characterization AccessWitness.natural).mpr
      (show rule true = Strict from funext fun x => funext fun y => propext (larger x y))).2
  intro p
  exact sound AccessWitness.natural (both false) p (x:=1) (y:=2) rfl ⟨1,rfl⟩

theorem separation (x y : Nat) (pos : 0 < x) (lt : x < y) :
    act false (x,y) (y,x) = (x,y) ∧ act true (x,y) (y,x) = (y,x) := by
  have i : wins false x y = true := decide_eq_true ⟨pos,.inr lt⟩
  have j : wins true x y = false := decide_eq_false (Nat.not_lt_of_ge (Nat.le_of_lt lt))
  constructor
  · change (if x = y then (x,y) else if wins false x y then (x,y) else (y,x)) = _
    rw [ite_eq_right (Nat.ne_of_lt lt),i]
    rfl
  · change (if x = y then (x,y) else if wins true x y then (x,y) else (y,x)) = _
    rw [ite_eq_right (Nat.ne_of_lt lt),j]
    rfl

end UHM.DivisionSource

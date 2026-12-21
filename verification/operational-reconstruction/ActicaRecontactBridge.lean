import ActicaRecontactCapacity
import ActicaCarrierFrontier
set_option autoImplicit false

namespace UHM.Recontact
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open CarrierNeed SelfTrace InquirySource

/-- Project a dormant site to an available port. Its residual level is
still present in the physical pair. -/
def visible (z : Pair) : Bool → Slot
  | false => some z.main
  | true => if z.awake then some z.peer else none

def wire (x y : Bool) := x = false ∧ y = true

/-- Each of the two microscopic contacts realizes the corresponding
abstract transaction. There is no scheduler in the pair. -/
theorem projects (F : Table) (diag : ∀ i, F i i) (i : Nat) :
    Step wire F Eq (visible (ready i)) (visible (tick id (ready i))) ∧
    Step wire F Eq (visible (tick id (ready i))) (visible (tick id (tick id (ready i)))) := by
  rw [engage]
  change _ ∧ Step wire F Eq (visible (spent i i)) (visible (tick id (spent i i)))
  rw [wake _ _ _ (Nat.le_succ _)]
  constructor
  · exact ⟨false,true,Bool.false_ne_true,⟨rfl,rfl⟩,.join (diag _) (diag _),
      fun k u v => by cases k <;> contradiction⟩
  exact ⟨false,true,Bool.false_ne_true,⟨rfl,rfl⟩,.write rfl,
    fun k u v => by cases k <;> contradiction⟩

def clip (B i : Nat) := min B i

theorem indistinguishable (B t : Nat) (early : t ≤ 2*(B+1)) :
    orbit (clip B) t = orbit id t := by
  let i := t / 2
  have choices : t = 2*i ∨ t = 2*i+1 := by unfold i; omega
  have same : orbit (clip B) (2*i) = ready i :=
    (works _ _ (fun j lt => Nat.min_eq_right (by unfold i at *; omega : j ≤ B))).2
  have ideal := (works id i (fun _ _ => rfl)).2
  rcases choices with eq|eq
  · rw [eq,same,ideal]
  rw [eq,next,next id,same,ideal,engage,engage,clip,Nat.min_eq_right (by omega : i ≤ B)]
  rfl

theorem ends (B k : Nat) :
    orbit (clip B) (2*(B+1)+2+k) = ⟨B+2,B+1,true⟩ := by
  induction k with
  | zero =>
    rw [Nat.add_zero,next,next,indistinguishable _ _ (Nat.le_refl _),
      (works id (B+1) (fun _ _ => rfl)).2,engage,clip,Nat.min_eq_left (Nat.le_succ _),
      wake _ _ _ (by omega)]
  | succ k ih =>
    rw [← Nat.add_assoc,next,ih]
    exact stalled _ _ _ (by omega)

/-- The primary axioms and an actual certified production trajectory
are compatible with *each* storage law. The invariant here is explicitly
the single organization label Unit. It has no development requirement. -/
theorem compatible (g : Nat → Nat) :
    SatAll13Act (Rooted.rooted (tick g) (ready 0)) ∧
    SatA5_inj (Rooted.rooted (tick g) (ready 0)) ∧
    ∃ C : SelfReproCert (Rooted.realization (tick g) (fun _ => ())),
      ∀ n, let S := Rooted.rooted (tick g) (ready 0)
           let start : State (Rooted.realization (tick g) (fun _ => ())) := ⟨ready 0,trivial⟩
           (Nat.repeat (update C) n start).val = orbit g n ∧
           Nat.repeat (fun y => S.act y y) n (Loom.loc (ready 0)) = Loom.loc (orbit g n) := by
  have base := Rooted.axioms (tick g) (ready 0)
  refine ⟨base.1,base.2.1,Rooted.certificate _ _ (fun _ => rfl),fun n => ?_⟩
  exact ⟨(Rooted.same (tick g) (ready 0) (fun _ => ()) (fun _ => rfl) n).1,
    Rooted.iterate _ _ n⟩

end UHM.Recontact

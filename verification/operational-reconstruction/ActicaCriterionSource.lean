import ActicaCriterionRevision
set_option autoImplicit false

namespace UHM.Criterion
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

/-- The whole stream of comparisons factors precisely through today's
comparison and one observable bit of the last transition. -/
theorem quotient {r s : Book} (a : valid r) (b : valid s) :
    (∀ n, same (Nat.repeat step n r) (Nat.repeat step n s)) ↔ predictivelySame r s :=
  ⟨fun obs => ⟨obs 0,necessary a b (obs 0) (obs 1)⟩, predicts a b⟩

/-- Every permitted update, including ones that never change orientation,
preserves the grade of every earlier record and appends exactly one. -/
def producer (f : Book → Book) :=
  ∀ r, (∃ e, f r = e :: r) ∧ (valid r → ∃ a ≤ r.length, f r = record r.length a :: r)

def dry (r : Book) := record r.length 0 :: r

theorem constant_loss : producer dry :=
  fun _ => ⟨⟨_,rfl⟩,fun _ => ⟨0,Nat.zero_le _,rfl⟩⟩

theorem misses (n : Nat) : ¬ can (Nat.repeat dry n []) 0 1 := by
  induction n with
  | zero => exact fun ⟨_,mem,_⟩ => List.not_mem_nil mem
  | succ n ih =>
    change ¬ can (dry _) 0 1
    rw [dry,measured (Nat.zero_le _)]
    rintro ⟨e,inside,u,v⟩
    rcases List.mem_cons.mp inside with eq|old
    · subst e
      exact Nat.not_succ_le_zero _ v
    exact ih ⟨e,old,u,v⟩

theorem invariant {f : Book → Book} (law : producer f) (r : Book) :
    valid (f r) = valid r := by
  obtain ⟨⟨e,eq⟩,write⟩ := law r
  apply propext
  constructor
  · rw [eq,valid]
    exact And.right
  intro h
  obtain ⟨a,le,actual⟩ := write h
  rw [actual]
  exact (novel h le).1

theorem active : producer step := by
  intro r
  refine ⟨?_,fun h => supply h⟩
  cases r with
  | nil => exact ⟨_,rfl⟩
  | cons e t => exact ⟨_,rfl⟩

/-- Realization is on completed cycles. The semantic label tests the
rank of every record on the full carrier, including malformed histories.
This does not derive the controller, exposure geometry or material supply. -/
theorem primary {f : Book → Book} (law : producer f) :
    SatAll13Act (Rooted.rooted f []) ∧ SatA5_inj (Rooted.rooted f []) ∧
      ∃ C : SelfReproCert (Rooted.realization f valid),
        ∀ n, let S := Rooted.rooted f []
             let a : State (Rooted.realization f valid) := ⟨[],trivial⟩
             (Nat.repeat (update C) n a).val = Nat.repeat f n [] ∧
             Nat.repeat (fun y => S.act y y) n (Loom.loc []) = Loom.loc (Nat.repeat f n []) := by
  have h := Rooted.axioms f []
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ (invariant law),
    fun n => ⟨(Rooted.same f [] valid (invariant law) n).1,Rooted.iterate f [] n⟩⟩

end UHM.Criterion

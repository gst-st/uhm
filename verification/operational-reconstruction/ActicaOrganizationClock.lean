import ActicaAccumulationBudget
import ActicaContactTour
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {q : X × X} {n : Nat}

structure Period (L : X → X → X) (q : X × X) (n : Nat) : Prop where
  pos : 0 < n
  back : ∀ x, run L q x n = x
  distinct : ∀ x i j, i < n → j < n → run L q x i = run L q x j → i = j

theorem Period.reduce (c : Period L q n) (x : X) (i : Nat) :
    run L q x i = run L q x (i%n) := by
  induction i using Nat.strongRecOn with
  | ind i ih =>
    by_cases lt : i < n
    · rw [Nat.mod_eq_of_lt lt]
    have back : run L q x i = run L q x (i-n) := by
      conv => lhs; rw [← Nat.add_sub_of_le (Nat.le_of_not_gt lt),later,c.back]
    have pos := c.pos
    rw [back,ih (i-n) (Nat.sub_lt (by omega) pos),← Nat.mod_eq_sub_mod (Nat.le_of_not_gt lt)]

theorem Period.eq (c : Period L q n) (x : X) (i j : Nat) :
    run L q x i = run L q x j ↔ i%n = j%n := by
  rw [c.reduce x i,c.reduce x j]
  exact ⟨c.distinct x _ _ (Nat.mod_lt _ c.pos) (Nat.mod_lt _ c.pos),fun h => congrArg _ h⟩

theorem positive (q : X × X) (x y : X) :
    Accessible L x [q] y ↔ ∃ i, run L q x i = y := by
  constructor
  · rintro ⟨w,m,rfl⟩
    refine ⟨w.length,?_⟩
    induction w with
    | nil => rfl
    | cons p w ih =>
      have sub : Legal [q] w := fun z h => m z (List.mem_cons_of_mem _ h)
      rw [List.mem_singleton.mp (m p List.mem_cons_self)]
      exact congrArg (effect L q) (ih sub)
  rintro ⟨i,rfl⟩
  exact power (L := L) (w := [q]) (fun _ h => h) (root [q] x) i

theorem Period.range (c : Period L q n) (x y : X) :
    Accessible L x [q] y ↔ ∃ i, i < n ∧ run L q x i = y := by
  rw [positive]
  exact ⟨fun ⟨i,e⟩ => ⟨i%n,Nat.mod_lt _ c.pos,(c.reduce x i).symm.trans e⟩,
    fun ⟨i,_,e⟩ => ⟨i,e⟩⟩

end UHM.Organization

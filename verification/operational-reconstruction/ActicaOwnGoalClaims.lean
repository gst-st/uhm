import ActicaOwnGoalWindow
import ActicaOwnGoalSource
import ActicaReceiverRights
import ActicaAccessWitness
import ActicaIndividuationOrigin
set_option autoImplicit false

/-! Two independent local preparations with distinct blank places.
Only the stock for the final productions is shared. Preparation and
holding take time, with no further deposits into the pool. -/
namespace UHM.OwnGoal
open IndividuationBus InternalValue ReceiverRights
open NecessityBirth (filled)

/-- Run the local controller for n steps, then put the actual reading
after the writing pulse on the inherited production port. -/
def writeAt (a : Cell) (x z r n : Nat) :=
  issue x r none (pulse a (iterate (seek a x) z n)) = some (filled x)

def funded (a : Cell) (x z B n : Nat) :=
  ∃ r, Protected pool B [r] ∧ writeAt a x z r n

/-- Both bills must be drawable in either order from one stock.
Each is tied to the payment in the corresponding production step. -/
def together (a b : Cell) (x z y w B n : Nat) :=
  ∃ r s, Protected pool B [r,s] ∧ writeAt a x z r n ∧ writeAt b y w s n

theorem writeAtIff (a : Cell) (x z r n : Nat) :
    writeAt a x z r n ↔ r = 2 ∧ budgets a x z n := by
  have pre : ready a x (iterate (seek a x) z n) ↔ budgets a x z n :=
    attain (pulse a) (ready a x) z n
  rw [writeAt,accepted,← pre,writes]
  exact ⟨fun h => ⟨h.2.1,h.2.2.1⟩,fun h => ⟨rfl,h.1,h.2,rfl⟩⟩

private theorem stock (B : Nat) (bills : List Nat) :
    Protected pool B bills ↔ bills.sum ≤ B := by
  rw [protectedPool AccessWitness.natural]
  exact ⟨fun ⟨_,e⟩ => by omega,fun h => ⟨B-bills.sum,by omega⟩⟩

theorem fundedIff (a : Cell) (x z B n : Nat) :
    funded a x z B n ↔ 2 ≤ B ∧ budgets a x z n := by
  constructor
  · rintro ⟨r,f,h⟩
    obtain ⟨rfl,ok⟩ := (writeAtIff _ _ _ _ _).mp h
    exact ⟨(stock _ _).mp f,ok⟩
  rintro ⟨f,h⟩
  exact ⟨2,(stock _ _).mpr f,(writeAtIff _ _ _ _ _).mpr ⟨rfl,h⟩⟩

theorem togetherIff (a b : Cell) (x z y w B n : Nat) :
    together a b x z y w B n ↔ 4 ≤ B ∧ budgets a x z n ∧ budgets b y w n := by
  constructor
  · rintro ⟨r,s,f,l,h⟩
    obtain ⟨rfl,u⟩ := (writeAtIff _ _ _ _ _).mp l
    obtain ⟨rfl,v⟩ := (writeAtIff _ _ _ _ _).mp h
    exact ⟨(stock _ _).mp f,u,v⟩
  rintro ⟨f,u,v⟩
  exact ⟨2,2,(stock _ _).mpr f,(writeAtIff _ _ _ _ _).mpr ⟨rfl,u⟩,
    (writeAtIff _ _ _ _ _).mpr ⟨rfl,v⟩⟩

/-- On the calibrated channel, both local writes are implemented by
the same physical packet at the phases generated from the seed. -/
theorem fundedRelease (p : Pair) (quiet : Private p) (x B n : Nat) :
    together p.1 p.2 x x x x B n ↔
      Protected pool B [2,2] ∧
      release p x x (phasesAt p x n) = (some (filled x),some (filled x)) := by
  rw [togetherIff,stock,releaseIff p quiet,phasesAt]
  exact and_congr Iff.rfl (and_congr (attain (pulse p.1) (ready p.1 x) x n).symm
    (attain (pulse p.2) (ready p.2 x) x n).symm)

/-- Even one chosen payment order is impossible. The words may come
from arbitrary preparations at different times, under any policy. -/
theorem noDelay {B x y r s u v : Nat} (short : B < 4)
    (l : issue x r none u = some (filled x)) (h : issue y s none v = some (filled y)) :
    ¬ Pays pool B [r,s] := by
  intro p
  obtain ⟨_,rfl,_,_⟩ := (accepted _ _ _ _ _).mp l
  obtain ⟨_,rfl,_,_⟩ := (accepted _ _ _ _ _).mp h
  obtain ⟨t,e⟩ := cost AccessWitness.natural p
  change B = 4+t at e
  omega

private theorem priority {a : Cell} {x z n c : Nat} (h : budgets a x z n) (poor : c < 2) :
    funded a x z 2 n ∧ More (funded a x z 2) (funded a x z c) := by
  have yes := (fundedIff a x z 2 n).mpr ⟨Nat.le_refl _,h⟩
  have no (k : Nat) (bad : funded a x z c k) : False :=
    Nat.not_le_of_gt poor ((fundedIff _ _ _ _ _).mp bad).1
  exact ⟨yes,fun k p => False.elim (no k p),n,yes,no n⟩

/-- Either assignment covers the entire stock. Reversing priority
reverses which side strictly gains achievable deadlines. -/
theorem conflict (a b : Cell) (x z y w B n : Nat) (one : 2 ≤ B) (short : B < 4)
    (l : budgets a x z n) (r : budgets b y w n) :
    let L := (2,B-2)
    let R := L.swap
    Protected pool B [L.1,L.2] ∧ Protected pool B [R.1,R.2] ∧
    funded a x z L.1 n ∧ funded b y w R.2 n ∧
    (∀ k, ¬ together a b x z y w B k) ∧
    More (funded a x z L.1) (funded a x z R.1) ∧
    More (funded b y w R.2) (funded b y w L.2) := by
  have low : B-2 < 2 := by omega
  obtain ⟨u,betterL⟩ := priority l low
  obtain ⟨v,betterR⟩ := priority r low
  refine ⟨(stock _ _).mpr ?_,(stock _ _).mpr ?_,u,v,?_,betterL,betterR⟩
  · change 2+(B-2) ≤ B
    omega
  · change B-2+2 ≤ B
    omega
  exact fun k bad => Nat.not_le_of_gt short ((togetherIff _ _ _ _ _ _ _ k).mp bad).1

/-- The allocator observes only the two opportunity sets. Equal sets
force equal shares under exchange symmetry. With fewer than four
units, no such legal deterministic allocation can fund a winner. -/
theorem symmetric (a b : Cell) (x z y w B : Nat) (short : B < 4)
    (same : ∀ n, budgets a x z n ↔ budgets b y w n)
    (F : (Nat → Prop) × (Nat → Prop) → Nat × Nat)
    (symm : ∀ p, F p.swap = (F p).swap) :
    let shares := F (budgets a x z,budgets b y w)
    Protected pool B [shares.1,shares.2] →
    ∀ n, ¬ funded a x z shares.1 n ∧ ¬ funded b y w shares.2 n := by
  intro shares legal n
  have eq : shares.1 = shares.2 := by
    have e : budgets a x z = budgets b y w := funext fun k => propext (same k)
    unfold shares
    rw [e]
    exact IndividuationOrigin.diagonal F symm _
  have bound : shares.1 + shares.2 ≤ B := (stock _ _).mp legal
  rw [fundedIff,fundedIff]
  exact ⟨fun h => Nat.not_le_of_gt (show shares.1 < 2 by omega) h.1,
    fun h => Nat.not_le_of_gt (show shares.2 < 2 by omega) h.1⟩

end UHM.OwnGoal

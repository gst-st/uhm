import ActicaBranchExecution
import MathFoundations.Autogeny.ActionFrequency
set_option autoImplicit false

/-! Count on the actual trajectory. No choice of a measure on initial
states and no replacement of adjacent records by independent samples. -/
namespace UHM.BranchCounts
open BranchDriver BranchExecution MathFoundations.Autogeny
open ActionFrequency (hits Limit)

variable {h k : Nat}

/-- A port is active for h slots. The second query crosses the
exchange exactly in the last k slots of the first half orbit. -/
theorem pairAt (b : Bool) (q i : Nat) (hi : i < h) (hk : k ≤ h) :
    let s := advance i (port b q h 0)
    pick s = some b ∧
    pick (advance k s) = some (if i < h-k then b else !b) := by
  dsimp only
  constructor
  · rw [drain _ _ _ _ _ hi,picksPort _ _ _ _ (by omega)]
  rw [← append]
  split
  · rw [drain _ _ _ _ _ (by omega),picksPort _ _ _ _ (by omega)]
  · rw [show i+k = h+(i+k-h) by omega,append,reversePort _ _ _ _ (by omega),Nat.zero_add,
        drain _ _ _ _ _ (by omega),picksPort _ _ _ _ (by omega)]

def weight (n : Nat) (b : Bool) := if b then n else 0

theorem constant (E : Stock → Bool) (x : Stock) (n : Nat) (b : Bool)
    (same : ∀ i, i < n → E (advance i x) = b) :
    hits tick E x n = weight n b := by
  induction n generalizing x with
  | zero => simp [hits,weight]
  | succ n ih =>
    have rest : ∀ i, i < n → E (advance i (tick x)) = b := by
      intro i hi
      change E (advance i (advance 1 x)) = _
      rw [← append]
      exact same _ (by omega)
    have first : E x = b := same 0 (by omega)
    rw [hits,ih _ rest,first]
    cases b <;> simp [weight,Nat.add_comm]

/-- A post-processing law applies to every predicate at once, including
tests for missing events. It needs to hold only at successful comparisons. -/
def Realizes (k : Nat) (E : Stock → Bool) (F : Bool → Bool → Bool) :=
  ∀ s i j, pick s = some i → pick (advance k s) = some j → E s = F i j

theorem half {E : Stock → Bool} {F : Bool → Bool → Bool} (ok : Realizes k E F)
    (hk : k ≤ h) (b : Bool) (q : Nat) :
    hits tick E (port b q h 0) h =
      weight (h-k) (F b b) + weight k (F b (!b)) := by
  let x := port b q h 0
  have first : hits tick E x (h-k) = weight (h-k) (F b b) := by
    apply constant
    intro i hi
    obtain ⟨l,r⟩ := pairAt b q i (by omega : i < h) hk
    rw [ite_eq_left hi] at r
    exact ok _ _ _ l r
  have last : hits tick E (advance (h-k) x) k = weight k (F b (!b)) := by
    apply constant
    intro i hi
    rw [← append]
    obtain ⟨l,r⟩ := pairAt b q (h-k+i) (by omega : h-k+i < h) hk
    rw [ite_eq_right (by omega)] at r
    exact ok _ _ _ l r
  have u := ActionFrequency.append tick E x (h-k) k
  unfold advance at last
  rw [Nat.sub_add_cancel hk,first,last] at u
  exact u

def total (h k : Nat) (F : Bool → Bool → Bool) :=
  weight (h-k) (F false false) + weight k (F false true) +
  (weight (h-k) (F true true) + weight k (F true false))

theorem period {E : Stock → Bool} {F : Bool → Bool → Bool} (ok : Realizes k E F)
    (hp : 0 < h) (hk : k ≤ h) (b : Bool) (q : Nat) :
    hits tick E (port b q h 0) (h+h) = total h k F := by
  rw [ActionFrequency.append,half ok hk]
  change _ + hits tick E (advance h _) _ = _
  rw [reversePort _ _ _ _ hp,Nat.zero_add,half ok hk]
  cases b
  · rfl
  · exact Nat.add_comm _ _

/-- Every unequal initial stock, including a partly filled common
store, lies on the measured orbit. -/
theorem phase (s : Stock) (ne : s.left ≠ s.right) :
    ∃ b, 0 < width s ∧
      s = advance s.store (port b (floor s) (width s) 0) := by
  obtain ⟨b,p,i,r⟩ := represented s ne
  exact ⟨b,p,by rw [drain _ _ _ _ _ i,Nat.zero_add];exact r⟩

theorem cycle (s : Stock) (ne : s.left ≠ s.right) :
    advance (width s+width s) s = s := by
  obtain ⟨b,p,r⟩ := phase s ne
  exact (congrArg (advance (width s+width s)) r).trans
    ((ActionFrequency.returnAt tick _ (orbit b (floor s) (width s) p) s.store).trans r.symm)

theorem count {E : Stock → Bool} {F : Bool → Bool → Bool} (ok : Realizes k E F)
    (s : Stock) (ne : s.left ≠ s.right) (hk : k ≤ width s) :
    hits tick E s (width s+width s) = total (width s) k F := by
  obtain ⟨b,p,r⟩ := phase s ne
  exact (congrArg (fun x => hits tick E x (width s+width s)) r).trans
    ((ActionFrequency.shift tick E _ (orbit b (floor s) (width s) p) s.store).trans
      (period ok p hk b (floor s)))

theorem probability {E : Stock → Bool} {F : Bool → Bool → Bool} (ok : Realizes k E F)
    (s : Stock) (ne : s.left ≠ s.right) (hk : k ≤ width s) :
    Limit tick E s (total (width s) k F) (width s+width s) := by
  obtain ⟨_,p,_⟩ := phase s ne
  rw [← count ok s ne hk]
  exact ActionFrequency.frequency tick E s (by omega) (cycle s ne)

end UHM.BranchCounts

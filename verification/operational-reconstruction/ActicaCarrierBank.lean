import ActicaCarrierContact
import ActicaPathAddress
set_option autoImplicit false

/-! Partial carry along a prepared chain. No position, horizon or queue
index is an input to the device. None is a refused transition. -/
namespace UHM.CarrierBank
open CarrierContact PathAddress

def advance : List Cell → Option (List Cell)
  | [] => none
  | x :: xs =>
    if x = idle then some (load x :: xs)
    else if x = digit false then some (flip x :: xs)
    else if x = digit true then (advance xs).map (flip x :: ·)
    else none

theorem conserved {a b : List Cell} (h : advance a = some b) :
    b.map charge = a.map charge := by
  induction a generalizing b with
  | nil => cases h
  | cons x xs ih =>
    rw [advance] at h
    split at h
    · cases h; simp
    split at h
    · cases h; simp
    split at h
    · cases e : advance xs with
      | none => rw [e] at h; cases h
      | some ys =>
        rw [e] at h
        cases h
        simp [ih e]
    cases h

/-- Statement of the invariant. Only used on words that fit. -/
def pack (w : List Bool) (k : Nat) :=
  w.map digit ++ List.replicate (k-w.length) idle

theorem cons (b : Bool) (w : List Bool) (k : Nat) :
    pack (b::w) (k+1) = digit b :: pack w k := by simp [pack]

theorem carry (w : List Bool) (k : Nat) (fits : w.length ≤ k) :
    advance (pack w k) =
      if (next w).length ≤ k then some (pack (next w) k) else none := by
  induction w generalizing k with
  | nil =>
    cases k with
    | zero => rfl
    | succ k =>
      have e : pack [] (k+1) = idle :: pack [] k := by simp [pack,List.replicate_succ]
      rw [e,next,cons]
      simp [advance]
  | cons b w ih =>
    cases k with
    | zero => cases fits
    | succ k =>
      have le := Nat.le_of_succ_le_succ fits
      rw [cons]
      cases b
      · simp [advance,next,le,cons]
      rw [advance,next,cons]
      simp only [digit_ne_idle,digit_inj,Bool.true_eq_false,↓reduceIte,flip_digit,
        Bool.not_true,ih _ le,List.length_cons,Nat.succ_le_succ_iff]
      split <;> rfl

def word (i : Nat) : List Bool := Nat.repeat next i []

theorem index (i : Nat) : code (word i) = i+1 := by
  induction i with
  | zero => rfl
  | succ i ih => exact (code_next (word i)).trans (congrArg Nat.succ ih)

theorem room (i k : Nat) : (word i).length ≤ k ↔ i+1 < 2^(k+1) := by
  have h := bounds (word i)
  rw [index] at h
  constructor
  · exact fun le => Nat.lt_of_lt_of_le h.2 (Nat.pow_le_pow_right (by decide) (Nat.succ_le_succ le))
  intro lt
  apply Nat.le_of_not_lt
  intro gt
  exact (Nat.not_lt_of_ge (Nat.le_trans (Nat.pow_le_pow_right (by decide) gt) h.1)) lt

def run (k : Nat) : Nat → Option (List Cell)
  | 0 => some (List.replicate k idle)
  | i+1 => (run k i).bind advance

theorem frontier (k i : Nat) :
    run k i = if i+1 < 2^(k+1) then some (pack (word i) k) else none := by
  induction i with
  | zero =>
    have ok := (room 0 k).mp (Nat.zero_le k)
    rw [ite_eq_left ok,run]; rfl
  | succ i ih =>
    rw [run,ih]
    split
    · next h =>
      rw [Option.bind_some,carry _ _ ((room i k).mpr h)]
      split
      · next le => rw [ite_eq_left ((room (i+1) k).mp le)]; rfl
      next no => rw [ite_eq_right (fun lt => no ((room (i+1) k).mpr lt))]
    next h =>
      rw [ite_eq_right (Nat.not_lt.mpr (Nat.le_succ_of_le (Nat.not_lt.mp h)))]
      rfl

variable {X : Type} (l r : X → X) (s : X)

def read : List Cell → X
  | [] => s
  | x::xs =>
    if x = digit false then l (read xs)
    else if x = digit true then r (read xs)
    else read xs

theorem unpack (w : List Bool) (k : Nat) : read l r s (pack w k) = readout l r s w := by
  unfold pack
  generalize k-w.length = j
  induction w with
  | nil =>
    simp only [List.map_nil,List.nil_append,readout]
    induction j with
    | zero => rfl
    | succ j ih => simp [List.replicate_succ,read,ih]
  | cons b w ih =>
    cases b <;> simp [read,readout,ih]

theorem simulation (k i : Nat) :
    (run k i).map (read l r s) =
    if i+1 < 2^(k+1) then some (ReturnQueue.q l r s i) else none := by
  rw [frontier]
  split
  · simp [unpack,readout_eq_q,index]
  rfl

end UHM.CarrierBank

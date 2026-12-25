import ActicaYardstickChange
set_option autoImplicit false

/-! The source stores the phase that actually preceded a paid birth.
No point of the trial uses the phase formula, period of the orbit,
a forthcoming deadline or the date of a change. -/
namespace UHM.Yardstick
open OwnGoal IndividuationBus FreeLaw

variable {C : Type} [DecidableEq C]
variable (m x : Nat) (emit : Nat → Nat) {enc : Bool → C}

def learned (enc : Bool → C) (line : List Nat) : State C :=
  .held x line (enc true) (back (cell m emit line) x) x

theorem searching (hx : x < m) (sep : separates enc) (connect : Bool)
    (line : List Nat) (n : Nat) (early : n < span (cell m emit line)) :
    iterate (step m emit enc connect) (.scan x line (enc true) x) n =
      .scan x line (enc true) (track (cell m emit line) x n) := by
  let a := cell m emit line
  induction n with
  | zero => rfl
  | succ n ih =>
    have miss : ¬ ready a x (track a x n) :=
      fun h => Nat.not_le_of_gt early ((prepared a x n hx).mp h)
    rw [iterate,ih (Nat.lt_trans (Nat.lt_succ_self _) early)]
    change record enc x line (enc true) (track a x n) (pulse a (track a x n))
      (attempt a x (track a x n)) = .scan x line (enc true) (seek a x (track a x n))
    rw [recordIff sep,ite_eq_right miss,seek,pursue,ite_eq_right miss]

theorem formation (hx : x < m) (sep : separates enc) (connect : Bool)
    (line : List Nat) :
    iterate (step m emit enc connect) (.scan x line (enc true) x) (span (cell m emit line)) =
      learned m x emit enc line := by
  let a := cell m emit line
  let n := span a - 1
  have endAt : n + 1 = span a := Nat.sub_add_cancel (lengthPos a (Nat.zero_lt_of_lt hx))
  have early : n < span a := Nat.lt_of_succ_le (Nat.le_of_eq endAt)
  have hit := (prepared a x n hx).mpr (Nat.le_of_eq endAt.symm)
  have mark := (preimage a x _ hx (bounded a x n hx)).mp hit
  rw [← endAt,iterate,searching m x emit hx sep connect line n early]
  change record enc x line (enc true) (track a x n) (pulse a (track a x n))
    (attempt a x (track a x n)) = _
  rw [recordIff sep,ite_eq_left hit,mark]
  rfl

def nextLine (x : Nat) (connect : Bool) (line : List Nat) := join connect x line

theorem retry (hx : x < m) (sep : separates enc) (connect : Bool)
    (line : List Nat) :
    step m emit enc connect (learned m x emit enc line) =
      if connect = false ∨ m ∣ emit x then
        learned m x emit enc (nextLine x connect line)
      else .scan x (nextLine x connect line) (enc true) x := by
  let next := join connect x line
  let z := back (cell m emit line) x
  change record enc x next (enc true) z x (attempt (cell m emit next) x z) = _
  rw [recordIff sep]
  have test := changeAt m x hx emit line x connect
  by_cases ok : connect = false ∨ m ∣ emit x
  · rw [ite_eq_left (test.mpr ok),ite_eq_left ok]
    have keep := (unchanged m x hx emit line x connect).mpr ok
    unfold learned nextLine
    rw [keep]
  rw [ite_eq_right (mt test.mp ok),ite_eq_right ok]
  rfl

def elapsed (connect : Bool) (line : List Nat) :=
  if connect = false ∨ m ∣ emit x then 1 else span (cell m emit (nextLine x connect line)) + 1

theorem revision (hx : x < m) (sep : separates enc) (connect : Bool)
    (line : List Nat) :
    iterate (step m emit enc connect) (learned m x emit enc line) (elapsed m x emit connect line) =
      learned m x emit enc (nextLine x connect line) := by
  unfold elapsed
  split
  · rename_i ok
    exact (retry m x emit hx sep connect line).trans (ite_eq_left ok)
  rename_i miss
  rw [later,retry m x emit hx sep connect line,ite_eq_right miss]
  exact formation m x emit hx sep connect _

end UHM.Yardstick

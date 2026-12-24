import ActicaRebuilt
set_option autoImplicit false

/-! A stationary token can be dispensable or essential. No trace on
the unperturbed orbit distinguishes those alternatives. -/
namespace UHM.SeedTest
open ExistenceLaw SelfSupply StockWord

abbrev Body := Bool × Bool

def display (x : Body) (i : Fin 3) : Nat :=
  if i = 0 then (!x.1).toNat else if i = 1 then x.1.toNat else x.2.toNat

def switch (locked : Bool) : Source Body 3 where
  act a x := if !locked || a.2 then (!x.1,x.2) else x
  read := display

def wiring (locked : Bool) : Meter 3 where
  move s i j := if !locked || decide (0 < s 2) then
    if i = 0 ∧ j = 1 then s 0 else if i = 1 ∧ j = 0 then s 1 else 0 else 0
  leak _ _ := 0

theorem covered (locked : Bool) : Complete (switch locked) := by
  intro x y h
  have first := congrFun h 1
  have key := congrFun h 2
  have dec : ∀ a b c d : Bool, display (a,b) 1 = display (c,d) 1 →
      display (a,b) 2 = display (c,d) 2 → (a,b) = (c,d) := by decide
  have eq : x = y := dec _ _ _ _ first key
  rw [eq]

theorem funded (locked : Bool) : Checked (switch locked) (wiring locked) := by
  cases locked <;> constructor <;> rintro ⟨b,k⟩ <;> cases b <;> cases k <;> decide

def full : Body := (false,true)
def reduced : Body := (false,false)

theorem active (l : Bool) (x : Body) (start : (!l || x.2) = true) :
    selects (switch l) x = true := by
  have on (n : Nat) : (!l || (state (switch l) x n).2) = true := by
    induction n with
    | zero => exact start
    | succ n ih =>
      change (!l || (tick (switch l) (state (switch l) x n)).2) = true
      have keep (y : Body) : (tick (switch l) y).2 = y.2 := by
        simp only [tick,switch]
        split <;> rfl
      rwa [keep]
  have changeBit : ∀ b : Bool, b.toNat ≠ (!b).toNat := by decide
  apply (selection _ _ (covered l) (closed _ _ (account _ _ _ (funded l)))).mpr
  apply (allSteps _ _ (covered l)).mpr
  intro n eq
  have a := congrFun eq 1
  change (state (switch l) x n).1.toNat = (tick (switch l) (state (switch l) x n)).1.toNat at a
  have e := on n
  change (!l || (state (switch l) x n).2) = true at e
  unfold tick at a
  change _ = (if !l || (state (switch l) x n).2 then
    (!(state (switch l) x n).1,(state (switch l) x n).2) else (state (switch l) x n)).1.toNat at a
  rw [ite_eq_left e] at a
  exact changeBit _ a

theorem sameHistory (n : Nat) :
    state (switch true) full n = state (switch false) full n ∧
    (state (switch true) full n).2 = true := by
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    let y := state (switch true) full n
    change tick (switch true) y = tick (switch false) (state (switch false) full n) ∧
      (tick (switch true) y).2 = true
    rw [← ih.1]
    have key : y.2 = true := ih.2
    change tick (switch true) y = tick (switch false) y ∧ _
    simp only [tick,switch,key,Bool.or_true,ite_true,and_self]

theorem sameLedger (n : Nat) :
    (wiring true).move (stock (switch true) full n) =
      (wiring false).move (stock (switch false) full n) := by
  obtain ⟨eq,key⟩ := sameHistory n
  unfold stock
  rw [← eq]
  have f : ∀ b : Bool, ∀ i j, (wiring true).move (display (b,true)) i j =
      (wiring false).move (display (b,true)) i j := by decide
  let y := state (switch true) full n
  change (wiring true).move (display y) = (wiring false).move (display y)
  have pair : y = (y.1,true) := Prod.ext rfl key
  rw [pair]
  exact funext (fun i => funext (f _ i))

theorem minimal (l : Bool) :
    (∀ i, (summary (word (switch l) (wiring l) full i 0 2)).take = display reduced i) ∧
    (∀ i, Runs (word (switch l) (wiring l) full i 0 2) (display reduced i) (display reduced i)) := by
  have first : ∀ b i, (summary (word (switch b) (wiring b) full i 0 2)).take = display reduced i := by
    decide
  refine ⟨first l,fun i => ?_⟩
  have r := paid _ _ full (funded l) i 0 2
  have back : ∀ b, state (switch b) full 2 = full := by decide
  change Runs _ _ (display (state (switch l) full 2) i) at r
  rw [back] at r
  exact (returns r _).mpr (Nat.le_of_eq (first l i))

theorem intervention :
    selects (switch false) full = true ∧ selects (switch true) full = true ∧
    selects (switch false) reduced = true ∧ selects (switch true) reduced = false := by
  refine ⟨active _ _ rfl,active _ _ rfl,active _ _ rfl,?_⟩
  apply Bool.eq_false_iff.mpr
  intro s
  have h := (selection _ _ (covered true)
    (closed _ _ (account _ _ _ (funded true)))).mp s
  exact (allSteps _ _ (covered true)).mp h 0 rfl

end UHM.SeedTest

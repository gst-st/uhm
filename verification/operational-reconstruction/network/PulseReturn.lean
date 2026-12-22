import Std
set_option autoImplicit false

/-! A section of an uncoupled process can implement a conditional exchange.
The distinction from an interaction is experimentally visible at matched
delays. No clock pulse reads the payload, and no data pulse reads the clock. -/
namespace UHM.PulseReturn
variable {A B : Type} (T : A → A)

def tick (T : A → A) (x : A × B × B) := (T x.1, x.2.swap)

def step (f : A → A) : Nat → A → A
  | 0, x => x
  | n+1, x => f (step f n x)

theorem uncoupled (n : Nat) (a : A) (p : B × B) :
    step (tick T) n (a,p) = (step T n a,if 2 ∣ n then p else p.swap) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [step,ih,tick,step]
    split <;> split <;> first | rfl | (exfalso; omega)

theorem matched (n : Nat) (a b : A) (p : B × B) :
    (step (tick T) n (a,p)).2 = (step (tick T) n (b,p)).2 := by
  rw [uncoupled,uncoupled]

structure Section (T : A → A) (S : A → Prop) (a : A) (n : Nat) : Prop where
  starts : S a
  positive : 0 < n
  hits : S (step T n a)
  first : ∀ k, 0 < k → k < n → ¬ S (step T k a)

theorem first {S : A → Prop} {a : A} {n : Nat}
    (h : Section T S a n) (p : B × B) :
    Section (tick T) (fun x => S x.1) (a,p) n := by
  refine ⟨h.starts,h.positive,?_,?_⟩
  · rw [uncoupled]; exact h.hits
  · intro k pos lt
    rw [uncoupled]
    exact h.first _ pos lt

/-- Identical payloads can give different outputs under return sampling
exactly at mixed payloads and different parities. -/
theorem parity (m n : Nat) (a b : A) (u v : B) :
    (step (tick T) m (a,u,v)).2 ≠ (step (tick T) n (b,u,v)).2 ↔
      u ≠ v ∧ ¬(2 ∣ m ↔ 2 ∣ n) := by
  rw [uncoupled,uncoupled]
  by_cases l : 2 ∣ m <;> by_cases r : 2 ∣ n <;>
    simp [l,r,Prod.swap,eq_comm]

/-- A second exchange supplies the two delays. Its spare site starts
empty, and the section is the next observed vacancy there. -/
def delay (b : Bool) := if b then 2 else 1

def vacant (a : Bool × Bool) := a.2 = false

theorem returns (b : Bool) : Section Prod.swap vacant (b,false) (delay b) := by
  cases b
  · exact ⟨rfl,by decide,rfl,by intro k pos lt; change k < 1 at lt; omega⟩
  · refine ⟨rfl,by decide,rfl,?_⟩
    intro k pos lt
    change k < 2 at lt
    rw [show k=1 by omega]
    exact fun eq => Bool.false_ne_true eq.symm

theorem gated (b : Bool) (p : B × B) :
    let s := ((b,false),p)
    Section (tick Prod.swap) (fun x => vacant x.1) s (delay b) ∧
    step (tick Prod.swap) (delay b) s = ((b,false),if b then p else p.swap) := by
  exact ⟨first _ (returns b) p,by cases b <;> rfl⟩

theorem noCommonDelay (n : Nat) {u v : B} (apart : u ≠ v) :
    ¬ ∀ b : Bool, (step (tick Prod.swap) n ((b,false),u,v)).2 =
      (if b then (u,v) else (v,u)) := by
  intro both
  have e := (both true).symm.trans ((matched Prod.swap n (true,false) (false,false)
    (u,v)).trans (both false))
  exact apart (congrArg Prod.fst e)

end UHM.PulseReturn

import ActicaMotiveTransfer
import ActicaMotiveFork
set_option autoImplicit false

/-! A return channel does not in general reveal the significance of
the action. Derive the exact information needed by a delayed controller
from its performance at new contacts, with no report target. -/
namespace UHM.Motive
open MotiveFork OwnGoal IndividuationBus

theorem single (x : Nat) (e : Event) (b : Bool) :
    retained x [e] = some b ↔ decisive e b := by
  simp [acquired,covers,decisive]

/-- Even a perfectly reproduced description on one side leaves
ambiguous whether there was an advantage. -/
theorem oneSide (s x : Nat) (b : Bool) :
    ¬ ∃ f : Option Nat → Option Bool,
      ∀ e, f (relay e b x x) = retained x [e] := by
  rintro ⟨f,h⟩
  have p := h (probe s b (!b))
  have q := h (probe s true true)
  have yes := allPairs s b (!b)
  have both := allPairs s true true
  have u : decisive (probe s b (!b)) b := by
    cases b
    · exact ⟨congrArg Prod.snd yes,congrArg Prod.fst yes⟩
    exact ⟨congrArg Prod.fst yes,congrArg Prod.snd yes⟩
  rw [transmitted,u.1,ite_eq_left rfl,(single _ _ _).mpr u] at p
  have all (d : Bool) : pass (probe s true true) d = true := by
    cases d
    · exact congrArg Prod.snd both
    exact congrArg Prod.fst both
  rw [transmitted,all,ite_eq_left rfl,p] at q
  exact Bool.false_ne_true (((single _ _ _).mp q.symm).2.symm.trans (all (!b)))

/-- Only decisive histories are required to drive a future action.
The trace is observed after an arbitrary delay hidden from the reader. -/
structure Episode where
  src : Nat
  history : List Event
  delay : Nat
  uniqueArm : (retained src history).isSome = true

def sign (p : Episode) := (retained p.src p.history).get p.uniqueArm

theorem marked (p : Episode) : retained p.src p.history = some (sign p) :=
  (Option.some_get p.uniqueArm).symm

def traceAt {C : Type} (seed : Bool → C) (tick : C → C) (p : Episode) :=
  iterate tick (seed (sign p)) p.delay

/-- The physical output codes may be exchanged after the trace was formed.
The connector setting is known when emitting a command. -/
def drive (a : Cell) (x z n : Nat) (e : Event) (swap cmd : Bool) :=
  relay e (cmd ^^ swap) x (pulse a (iterate (seek a x) z n))

theorem delivery (a : Cell) (x z n : Nat) (e : Event) (swap b : Bool) :
    drive a x z n e swap (b ^^ swap) = some x ↔
      pass e b = true ∧ (b = true → budgets a x z n) := by
  unfold drive
  rw [Bool.xor_assoc,Bool.xor_self,Bool.xor_false]
  cases b
  · have eq : relay e false x (pulse a (iterate (seek a x) z n)) = relay e false x x := rfl
    rw [eq,transmitted]
    cases pass e false <;> simp
  rw [arrives,← writes]
  have h : ready a x (iterate (seek a x) z n) ↔ budgets a x z n :=
    attain (pulse a) (ready a x) z n
  rw [h]
  simp [and_comm]

/-- When the decisive trial is physically feasible, success specifies
one motor bit uniquely. The alternative cannot replace it. -/
theorem must (a : Cell) (x z n : Nat) (e : Event) (swap cmd b : Bool)
    (u : decisive e b) (ok : b = true → budgets a x z n) :
    drive a x z n e swap cmd = some x ↔ cmd = (b ^^ swap) := by
  have h := delivery a x z n e swap (cmd ^^ swap)
  rw [Bool.xor_assoc,Bool.xor_self,Bool.xor_false] at h
  constructor
  · intro hit
    have eq : (cmd ^^ swap) = b := by
      have hp := (h.mp hit).1
      have no := u.2
      cases b <;> cases c : (cmd ^^ swap) <;> first
      | rfl
      | rw [c] at hp; exact False.elim (Bool.false_ne_true (no.symm.trans hp))
    rw [← eq,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]
  rintro rfl
  exact (delivery _ _ _ _ _ _ _).mpr ⟨u.1,ok⟩

variable {C : Type} (code : Episode → C)

/-- The same readout must work at every novel contact that still makes
the retained action decisive. It sees neither the contact nor the delay. -/
def Transfers :=
  ∃ emit : Image code → Bool → Bool,
    ∀ p a z n e k, decisive e (sign p) →
      (sign p = true → budgets a p.src z n) →
      drive a p.src z n e k (emit (point code p) k) = some p.src

theorem accessIff :
    Transfers code ↔ ∀ p q, code p = code q → sign p = sign q := by
  constructor
  · rintro ⟨emit,h⟩
    have read (p : Episode) : emit (point code p) false = sign p := by
      let a : Cell := ⟨p.src+1,0⟩
      have ready : budgets a p.src p.src 0 := by
        refine ⟨0,Nat.le_refl 0,(writes _ _ _).mpr ?_⟩
        change (p.src + 0 * 1) % (p.src+1) = p.src
        simp [Nat.mod_eq_of_lt (Nat.lt_succ_self _)]
      obtain ⟨e,_,win⟩ := ((acquired _ _ _).mp (marked p)).2
      have m := (must _ _ _ _ _ _ _ _ win (fun _ => ready)).mp
        (h p a _ _ e false win (fun _ => ready))
      exact m.trans (Bool.xor_false _)
    intro p q same
    rw [← read p,← read q,(pointEq code p q).mpr same]
  intro sep
  let read : Image code → Bool := Quotient.lift sign sep
  exact ⟨fun u k => read u ^^ k,fun p a z n e k win ok =>
    (delivery a p.src z n e k (sign p)).mpr ⟨win.1,ok⟩⟩

end UHM.Motive

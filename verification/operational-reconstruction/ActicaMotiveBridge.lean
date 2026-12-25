import ActicaMotiveAccess
import ActicaMotiveAnchor
set_option autoImplicit false

/-! Storage, causal use, and the limits of interpreting even complete
relative reports. None of the physical transitions consumes an
experience label. -/
namespace UHM.Motive
open MotiveAnchor OwnGoal IndividuationBus

theorem realizable (s x t : Nat) (b : Bool) :
    ∃ p : Episode, p.src = x ∧ p.delay = t ∧ sign p = b := by
  have h := allPairs s b (!b)
  have ok : decisive (probe s b (!b)) b := by
    cases b
    · exact ⟨congrArg Prod.snd h,congrArg Prod.fst h⟩
    exact ⟨congrArg Prod.fst h,congrArg Prod.snd h⟩
  have tagEq := (single x _ _).mpr ok
  let p : Episode := ⟨x,[probe s b (!b)],t,by rw [tagEq]; rfl⟩
  exact ⟨p,rfl,rfl,Option.some.inj ((marked p).symm.trans tagEq)⟩

variable {C : Type}

/-- No clock input. The two entire forward orbits must be disjoint,
including comparisons between different delays. -/
theorem storage (seed : Bool → C) (tick : C → C) :
    Transfers (traceAt seed tick) ↔
      ∀ i j, iterate tick (seed false) i ≠ iterate tick (seed true) j := by
  rw [accessIff]
  constructor
  · intro h i j same
    obtain ⟨p,_,a,b⟩ := realizable 0 0 i false
    obtain ⟨q,_,c,d⟩ := realizable 0 0 j true
    have eq : traceAt seed tick p = traceAt seed tick q := by
      rw [traceAt,traceAt,a,b,c,d,same]
    exact Bool.false_ne_true (b.symm.trans ((h p q eq).trans d))
  intro h p q same
  unfold traceAt at same
  cases a : sign p <;> cases b : sign q
  · rfl
  · rw [a,b] at same; exact False.elim (h _ _ same)
  · rw [a,b] at same; exact False.elim (h _ _ same.symm)
  rfl

theorem bit (tick : Bool → Bool) :
    Transfers (traceAt id tick) ↔ ∀ b, tick b = b := by
  rw [storage]
  constructor
  · intro h b
    cases b
    · exact Bool.eq_false_iff.mpr (h 1 0)
    cases e : tick true
    · exact False.elim (h 0 1 e.symm)
    rfl
  intro h i j
  have stable (b : Bool) (n : Nat) : iterate tick b n = b := by
    induction n with
    | zero => rfl
    | succ n ih => exact (h _).trans ih
  rw [stable,stable]
  exact Bool.false_ne_true

/-- Both paths see the same natural trace. Either port can instead
take a second trace recomputed from the original histories. -/
def outlet (wired original clamp : Bool) := if wired then clamp else original

def ports (report motor : Bool) (p : Episode) (clamp swap : Bool) :=
  (outlet report (sign p) clamp, outlet motor (sign p) clamp ^^ swap)

theorem observational (report motor : Bool) (p : Episode) (k : Bool) :
    ports report motor p (sign p) k = (sign p,sign p ^^ k) := by
  simp [ports,outlet]

/-- On an opposite transplant a changed report tests one connection.
Failure of a previously feasible response tests the other independently. -/
theorem transplant (report motor : Bool) (p q : Episode) (opp : sign q ≠ sign p)
    (a : Cell) (z n : Nat) (e : Event) (k : Bool) (w : decisive e (sign p))
    (funded : sign p = true → budgets a p.src z n) :
    ((ports report motor p (sign q) k).1 ≠ sign p ↔ report = true) ∧
    (drive a p.src z n e k (ports report motor p (sign q) k).2 = some p.src ↔
      motor = false) := by
  rw [must _ _ _ _ _ _ _ _ w funded]
  cases report <;> cases motor <;> cases k <;> simp [ports,outlet,opp]

/-- Grant even the provisional link that two episodes have opposite
felt signs exactly when their natural reports differ. No absolute pin. -/
def comparisons : Graph Episode where
  edge p q b := relative sign p q = b
  pin _ _ := False

/-- Give the reader every physical intervention table, plus the
complete pairwise comparison relation. Neither changes on inversion. -/
theorem polarity (p : Episode) :
    ¬ ∃ read : (Bool → Bool → Episode → Bool → Bool → Bool × Bool) →
        (Episode → Episode → Bool) → Bool,
      ∀ q, Fits comparisons q → read ports (relative q) = q p :=
  noDecoder (p := sign) (G := comparisons)
    ⟨fun _ _ _ h => h,fun _ _ h => False.elim h⟩
    (fun _ _ h => h) p (fun _ => ports) rfl

end UHM.Motive

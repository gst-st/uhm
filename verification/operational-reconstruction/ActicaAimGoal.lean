import ActicaAimTiming
import ActicaAimReserve
set_option autoImplicit false

namespace UHM.Aim
open LearningLoop Recontact InternalValue

variable {g : Nat → Nat} {w : Nat → Bool}

theorem frontier (m t : Nat) :
    hit m t = t ∧ hit (hit m m) t ≠ t ↔ t = m+1 := by
  rw [self,response]
  constructor
  · intro h
    have lt := Nat.lt_of_not_ge (fun le => (response _ _).mpr le h.1)
    exact Nat.le_antisymm h.2 lt
  rintro rfl
  exact ⟨ite_eq_right (Nat.not_succ_le_self _),Nat.le_refl _⟩

/-- A test of a proposed beneficiary on copies. The actual update
does not read this predicate, or even the identity of the receiver. -/
def serves (g : Nat → Nat) (m d t : Nat) (own i : Bool) :=
  CanSignal g (if own then Priority.outcome g m i else receiver g m d t i)

theorem exclusive (low : ∀ k, g k ≤ k) (m d t : Nat)
    (within : d ≤ m+1-g m) (early : g m+d < t) (reachT : t ≤ m+1) (own i : Bool) :
    serves g m d t own i ↔ i = own := by
  cases own
  · change CanSignal g (receiver g m d t i) ↔ _
    obtain ⟨yes,no⟩ := (conflict low m d t within).mpr ⟨early,reachT⟩
    rw [signal_iff low]
    cases i
    · exact ⟨fun _ => rfl,fun _ => yes⟩
    exact ⟨fun a => False.elim (no a),fun e => False.elim (Bool.false_ne_true e.symm)⟩
  exact (signal_iff low _).trans (own_live low _ _)

theorem identified (low : ∀ k, g k ≤ k) (m x : Nat) (own : Bool) :
    serves g m 0 (m+1) own (localPort m x) ↔ own = decide (x ≤ m) := by
  rw [exclusive low m 0 (m+1) (Nat.zero_le _) (Nat.lt_succ_of_le (low _)) (Nat.le_refl _)]
  have eq : localPort m x = decide (x ≤ m) :=
    Bool.eq_iff_iff.mpr ((conducts _ _).trans decide_eq_true_iff.symm)
  rw [eq,eq_comm]

theorem handoff (low : ∀ k, g k ≤ k) {m : Nat} (first : First g w m) :
    let z := (path g w (elapsed g m+1)).1
    ¬ CanSignal g z ∧ Criterion.gate z.peer (m+1) = ready (m+1) ∧
    CanSignal g (Criterion.gate z.peer (m+1)) := by
  intro z
  have endAt : z = Priority.outcome g m false := ((switch_iff low).mp first).2
  rw [endAt,signal_iff low,own_live low]
  have eq : Criterion.gate (Priority.outcome g m false).peer (m+1) = ready (m+1) := by
    rw [(Priority.alternatives g m).2]
    exact congrArg (fun i => (⟨m+1,m+1,i⟩ : Pair)) ((conducts (m+1) (m+1)).mpr (Nat.le_refl _))
  exact ⟨Bool.false_ne_true,eq,(signal_iff low _).mpr
    ((conflict low m 0 (m+1) (Nat.zero_le _)).mpr
      ⟨Nat.lt_succ_of_le (low _),Nat.le_refl _⟩).1⟩

/-- Without labels or a common clock, looking only at the selected pair
after it becomes ready cannot identify which continuation was taken. -/
theorem same_tail (low : ∀ k, g k ≤ k) {m : Nat} (first : First g w m) (n : Nat) :
    Nat.repeat (coupled g) n (Criterion.gate (path g w (elapsed g m+1)).1.peer (m+1)) =
    Nat.repeat (coupled g) n (Nat.repeat (coupled g) (m-g m+1+1) (ready m)) := by
  rw [(handoff low first).2.1,automatic g m (low _)]

/-- Same mechanism, duration, primary pair and current wiring.
Reconnecting the sensors cannot change the immediate result. -/
theorem intervention (wNow : Nat → Bool) :
    let f := fun _ : Nat => 0
    let a := path f (fun t => decide (t = 2 ∨ t = 3)) 14
    let b := path f (fun t => decide (t = 3 ∨ t = 4)) 14
    a = (ready 4,5) ∧ b = (ready 4,3) ∧
    (micro f wNow a).1 = Priority.outcome f 4 false ∧
    (micro f wNow b).1 = Priority.outcome f 4 true ∧
    (micro f wNow (a.1,b.2)).1 = Priority.outcome f 4 true ∧
    (micro f wNow (b.1,a.2)).1 = Priority.outcome f 4 false := by
  exact ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

/-- With a fixed capability book and fixed offers, a larger book
of tests cannot newly authorize a previously rejected choice. -/
theorem no_extension {s t : Criterion.Book} (sub : ∀ z ∈ s, z ∈ t)
    (r : Criterion.Book) (u v : Bool → Nat × Nat)
    (old : ∀ i, Principle.law s r (u i) (v i) ↔ i = true)
    (next : ∀ i, Principle.law t r (u i) (v i) ↔ i = false) : False :=
  Bool.false_ne_true ((old false).mp (Principle.stricter sub r _ _ ((next false).mpr rfl)))

/-- Equal observations of the pair at every physical step before
the fork, even though the two registers need not agree. -/
theorem hidden_prefix {v : Nat → Bool} (low : ∀ k, g k ≤ k) {m : Nat}
    (l : clear g w m) (r : clear g v m) (i : Nat) (le : i ≤ elapsed g m) :
    (path g w i).1 = (path g v i).1 := by
  induction m with
  | zero =>
    have eq : i = 0 := Nat.eq_zero_of_le_zero le
    subst i
    rfl
  | succ m ih =>
    have a : clear g w m := fun j h => l _ (Nat.lt_succ_of_lt h)
    have b : clear g v m := fun j h => r _ (Nat.lt_succ_of_lt h)
    rcases Nat.eq_or_lt_of_le le with eq|lt
    · rw [eq,arrives low l,arrives low r]
    rcases Nat.lt_or_ge (elapsed g m) i with rel|early
    · rw [elapsed] at lt
      let j := i-(elapsed g m+1)
      have atJ : i = elapsed g m+j+1 := by omega
      have ok : g m+j ≤ m := by have bound := low m; omega
      rw [atJ,trace (arrives low a) (l m (Nat.lt_succ_self _)) _ ok,
        trace (arrives low b) (r m (Nat.lt_succ_self _)) _ ok]
    exact ih a b early

def sensors (a b t : Nat) := decide (t = a ∨ t = b)

/-- Even *two* connected thresholds suffice to hide all these
different registers behind one history of the original pair. -/
theorem prepare (m x : Nat) (large : 4 ≤ m) (bound : x ≤ m+1) :
    ∃ a b, 2 ≤ a ∧ a < b ∧ clear (fun _ => 0) (sensors a b) m ∧
      path (fun _ => 0) (sensors a b) (elapsed (fun _ => 0) m) = (ready m,x) := by
  have choose : ∃ a b : Nat, 2 ≤ a ∧ a < b ∧ m ≤ a+b-1 ∧
      (m+1-a)+(m+1-b) = x := by
    rcases Nat.lt_or_ge x m with less|ge
    · exact ⟨m+1-x,m+2,by omega,by omega,by omega,by omega⟩
    exact ⟨2,m+m-x,by omega,by omega,by omega,by omega⟩
  obtain ⟨a,b,lo,lt,h,eq⟩ := choose
  have ports (i : Nat) (_ : 2 ≤ i) : sensors a b i = true ↔ i = a ∨ i = b :=
    decide_eq_true_iff
  have cut := ((sharp_pair lo lt ports (a+b-1)).mpr rfl).2
  have safe : clear (fun _ => 0) (sensors a b) m :=
    fun j l => cut j (Nat.lt_of_lt_of_le l h)
  refine ⟨a,b,lo,lt,safe,?_⟩
  rw [arrives (fun _ => Nat.zero_le _) safe,pair_sum lo lt ports,eq]

private theorem append_steps {X : Type} (f : X → X) (s : X) (a b : Nat) :
    Nat.repeat f (a+b) s = Nat.repeat f b (Nat.repeat f a s) := by
  induction b with
  | zero => rfl
  | succ _ ih => exact congrArg f ih

private theorem two_writes (m : Nat) (large : 2 ≤ m) :
    tally (sensors 2 3) 0 m = 2 := by
  have h (k : Nat) : tally (sensors 2 3) 0 (k+2) = 2 := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [tally,ih]
      have no : sensors 2 3 (0+(k+2)+2) = false :=
        decide_eq_false (by omega)
      rw [no]
      rfl
  exact (show m-2+2 = m from Nat.sub_add_cancel large) ▸ h (m-2)

private theorem cycle_writes (m x : Nat) (large : 2 ≤ m) (go : x ≤ m) :
    Nat.repeat (micro (fun _ => 0) (sensors 2 3)) (m+2) (ready m,x) =
      (ready (m+1),x+2) := by
  let f := micro (fun _ => 0) (sensors 2 3)
  have progress (j : Nat) (le : j ≤ m) : Nat.repeat f (j+1) (ready m,x) =
      (spent m j,x+tally (sensors 2 3) 0 j) := by
    induction j with
    | zero =>
      change micro _ _ (ready m,x) = _
      rw [depart,(conducts _ _).mpr go,(Priority.alternatives _ _).1]
      rfl
    | succ j ih =>
      change f (Nat.repeat f (j+1) (ready m,x)) = _
      rw [ih (Nat.le_of_succ_le le)]
      unfold f
      rw [middle _ _ _ _ _ le,tally,Nat.zero_add,Nat.add_assoc x]
  change f (Nat.repeat f (m+1) (ready m,x)) = _
  rw [progress m (Nat.le_refl _),two_writes m large]
  exact closing _ _ _ _

/-- After reconnecting 2 and 3, observe the actual pair at the
times at which successive encounters would begin without refusal. -/
def testTime (m : Nat) : Nat → Nat
  | 0 => 0
  | j+1 => testTime m j + (m+j+2)

def exposed (m x j : Nat) :=
  Nat.repeat (micro (fun _ => 0) (sensors 2 3)) (testTime m j) (ready m,x)

theorem test_run (m x j : Nat) (large : 2 ≤ m) (le : j ≤ m+1-x) :
    exposed m x j = (ready (m+j),x+2*j) := by
  induction j with
  | zero => rfl
  | succ j ih =>
    unfold exposed
    rw [testTime,append_steps]
    rw [show Nat.repeat _ _ _ = _ from ih (Nat.le_of_succ_le le),
      cycle_writes _ _ (by omega) (by omega),Nat.mul_succ,Nat.add_assoc x]
    rfl

def delay (m x k : Nat) :=
  (∀ j < k, localPort (exposed m x j).1.main (exposed m x j).2 = true) ∧
  localPort (exposed m x k).1.main (exposed m x k).2 = false

theorem exact_delay (m x k : Nat) (large : 2 ≤ m) :
    delay m x k ↔ k = m+1-x := by
  have first : delay m x (m+1-x) := by
    constructor
    · intro j h
      rw [test_run _ _ _ large (Nat.le_of_lt h),conducts]
      change x+2*j ≤ m+j
      omega
    rw [test_run _ _ _ large (Nat.le_refl _),reroutes]
    change m+(m+1-x) < x+2*(m+1-x)
    omega
  constructor
  · intro h
    apply Nat.le_antisymm
    · exact Nat.le_of_not_gt (fun lt => Bool.false_ne_true (first.2.symm.trans (h.1 _ lt)))
    exact Nat.le_of_not_gt (fun lt => Bool.false_ne_true (h.2.symm.trans (first.1 _ lt)))
  rintro rfl
  exact first

/-- The encoder may use any type. A decoder exact at every
preparable register must distinguish m+2 values. -/
theorem memory_bound {X : Type} (m : Nat) (large : 4 ≤ m)
    (encode : Nat → X) (decode : X → Nat)
    (correct : ∀ a b x, 2 ≤ a → a < b → clear (fun _ => 0) (sensors a b) m →
      path (fun _ => 0) (sensors a b) (elapsed (fun _ => 0) m) = (ready m,x) →
      delay m x (decode (encode x))) (x y : Nat)
    (l : x ≤ m+1) (r : y ≤ m+1) (same : encode x = encode y) : x = y := by
  have decodeAt (z : Nat) (le : z ≤ m+1) : decode (encode z) = m+1-z := by
    obtain ⟨a,b,lo,lt,h,p⟩ := prepare m z large le
    exact (exact_delay _ _ _ (by omega)).mp (correct a b z lo lt h p)
  have a := decodeAt x l
  have b := decodeAt y r
  rw [same] at a
  omega

end UHM.Aim

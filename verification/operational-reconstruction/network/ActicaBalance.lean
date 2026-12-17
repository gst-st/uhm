import Std
set_option autoImplicit false

/-! The observations are repeated binary outcomes. A count pair uses
only natural numbers. Declaring one pair of opposite outcomes silent
is a test on a channel. The sign convention labels the first outcome
positive and can be reversed throughout. -/
namespace OperationalNetwork.ActicaBalance

universe u
abbrev Counts := Nat × Nat

def add (x y : Counts) : Counts := (x.1 + y.1, x.2 + y.2)
def swap (x : Counts) : Counts := (x.2, x.1)
def stabilize (x : Counts) (n : Nat) : Counts := (x.1 + n, x.2 + n)
def Common (x y : Counts) := ∃ m n, stabilize x m = stabilize y n

def balance (x : Counts) : Int := (x.1 : Int) - (x.2 : Int)
def represent (z : Int) : Counts := (z.toNat, (-z).toNat)

theorem balance_add (x y : Counts) : balance (add x y) = balance x + balance y := by
  simp only [add,balance]
  omega

theorem balance_swap (x : Counts) : balance (swap x) = -balance x := by
  simp only [swap,balance]
  omega

theorem balance_stable (x : Counts) (n : Nat) : balance (stabilize x n) = balance x := by
  simp only [balance,stabilize]
  omega

/-- Every signed value has a concrete pair with at most one nonzero counter. -/
theorem balance_represent (z : Int) : balance (represent z) = z := by
  simp only [balance,represent]
  omega

/-- Padding on the two sides may require different numbers of pairs. -/
theorem balance_eq_iff (x y : Counts) : balance x = balance y ↔ Common x y := by
  constructor
  · intro e
    refine ⟨y.2,x.2,Prod.ext ?_ ?_⟩ <;> simp only [balance,stabilize] at * <;> omega
  · rintro ⟨m,n,e⟩
    rw [← balance_stable x m,e,balance_stable]

variable {Y : Type u} {r : Counts → Y}

def Stable (r : Counts → Y) := ∀ x, r (stabilize x 1) = r x

theorem Stable.pad (h : Stable r) (x : Counts) (n : Nat) : r (stabilize x n) = r x := by
  induction n with
  | zero => rfl
  | succ n ih => exact (h (stabilize x n)).trans ih

theorem Stable.same (h : Stable r) {x y : Counts} (e : balance x = balance y) :
    r x = r y := by
  obtain ⟨m,n,eq⟩ := (balance_eq_iff x y).mp e
  rw [← h.pad x m,eq,h.pad]

/-- The signed coordinate is universal even for a channel with no
algebra on its outputs. The decoding function is fixed at every integer. -/
theorem stable_iff (r : Counts → Y) :
    Stable r ↔ ∃ g : Int → Y, (∀ x, r x = g (balance x)) ∧
      ∀ t : Int → Y, (∀ x, r x = t (balance x)) → t = g := by
  constructor
  · intro h
    refine ⟨fun z => r (represent z),fun x => h.same (balance_represent _).symm,?_⟩
    intro t test
    funext z
    simpa only [balance_represent] using (test (represent z)).symm
  · rintro ⟨g,test,_⟩ x
    rw [test,balance_stable,test]

/-! Derive the linear readout directly on ordered records. No exchange
of adjacent trials or prior dependence on counts is assumed. -/

def tally (w : List Bool) : Counts := (w.count true,w.count false)

def execute (x : Counts) := List.replicate x.1 true ++ List.replicate x.2 false

theorem tally_execute (x : Counts) : tally (execute x) = x := by
  simp [tally,execute,List.count_append,List.count_replicate]

theorem tally_append (v w : List Bool) : tally (v ++ w) = add (tally v) (tally w) := by
  simp only [tally,List.count_append,add]

theorem tally_swap (w : List Bool) : tally (w.map Bool.not) = swap (tally w) := by
  induction w with
  | nil => rfl
  | cons b w ih =>
    change tally ([!b] ++ w.map Bool.not) = swap (tally ([b] ++ w))
    rw [tally_append,tally_append,ih]
    cases b <;> rfl

def TrialLaw (f : List Bool → Int) :=
  (∀ v w, f (v ++ w) = f v + f w) ∧ f [true,false] = 0

/-- Two raw tests suffice. In particular the opposite ordering of a
neutral pair is then also silent. -/
theorem trials_iff (f : List Bool → Int) :
    TrialLaw f ↔ ∃ k : Int, (∀ w, f w = k * balance (tally w)) ∧
      ∀ l : Int, (∀ w, f w = l * balance (tally w)) → l = k := by
  constructor
  · rintro ⟨append,neutral⟩
    have opposite : f [false] = -f [true] := by
      have eq : f [true,false] = f [true] + f [false] := append [true] [false]
      omega
    have letter (b : Bool) : f [b] = f [true] * balance (tally [b]) := by
      cases b
      · rw [show balance (tally [false]) = -1 from rfl,Int.mul_neg_one,opposite]
      · rw [show balance (tally [true]) = 1 from rfl,Int.mul_one]
    refine ⟨f [true],?_,?_⟩
    · intro w
      induction w with
      | nil =>
        have e : f [] = f [] + f [] := append [] []
        rw [show balance (tally []) = 0 from rfl,Int.mul_zero]
        omega
      | cons b w ih =>
        change f ([b] ++ w) = f [true] * balance (tally ([b] ++ w))
        rw [append,tally_append,balance_add,Int.mul_add,← letter,← ih]
    · intro l test
      simpa only [show balance (tally [true]) = 1 from rfl,Int.mul_one] using (test [true]).symm
  · rintro ⟨k,test,_⟩
    constructor
    · intro v w
      rw [test,test,test,tally_append,balance_add,Int.mul_add]
    · rw [test,show balance (tally [true,false]) = 0 from rfl,Int.mul_zero]

def Additive (f : Counts → Int) := ∀ x y, f (add x y) = f x + f y

variable {f : Counts → Int}

theorem linear_iff (f : Counts → Int) :
    Additive f ∧ Stable f ↔ ∃ k : Int, (∀ x, f x = k * balance x) ∧
      ∀ l : Int, (∀ x, f x = l * balance x) → l = k := by
  constructor
  · rintro ⟨a,h⟩
    have zero : f (0,0) = 0 := by
      have e : f (0,0) = f (0,0) + f (0,0) := a (0,0) (0,0)
      omega
    have law : TrialLaw (fun w => f (tally w)) :=
      ⟨fun v w => (congrArg f (tally_append v w)).trans (a _ _),(h (0,0)).trans zero⟩
    obtain ⟨k,test,unique⟩ := (trials_iff _).mp law
    exact ⟨k,fun x => by simpa only [tally_execute] using test (execute x),
      fun l cal => unique l (fun w => cal _)⟩
  · rintro ⟨k,test,_⟩
    constructor
    · intro x y
      rw [test,test,test,balance_add,Int.mul_add]
    · intro x
      rw [test,balance_stable,test]

theorem calibration (a : Additive f) (h : Stable f) (x : Counts) :
    f x = f (1,0) * balance x := by
  obtain ⟨k,test,_⟩ := (linear_iff f).mp ⟨a,h⟩
  rw [test x,test (1,0),show balance (1,0) = 1 from rfl,Int.mul_one]

theorem opposite (a : Additive f) (h : Stable f) (x : Counts) :
    f (swap x) = -f x := by
  rw [calibration a h (swap x),balance_swap,Int.mul_neg,← calibration a h]

/-- The exchange can be detected on exactly the imbalanced inputs of
an instrument that distinguishes the elementary outcomes. -/
theorem exchange_iff (a : Additive f) (h : Stable f) (x : Counts) :
    f (swap x) ≠ f x ↔ f (1,0) ≠ 0 ∧ x.1 ≠ x.2 := by
  rw [opposite a h]
  constructor
  · intro diff
    have ne : f x ≠ 0 := by omega
    rw [calibration a h] at ne
    constructor
    · exact fun zero => ne (by rw [zero,Int.zero_mul])
    · exact fun eq => ne (by rw [balance,eq,Int.sub_self,Int.mul_zero])
  · rintro ⟨live,neq⟩ eq
    have zero : f x = 0 := by omega
    rw [calibration a h] at zero
    have silent := (Int.mul_eq_zero.mp zero).resolve_left live
    unfold balance at silent
    omega

def Detects (r : Counts → Y) := ∃ x, r (swap x) ≠ r x

theorem detects_iff (a : Additive f) (h : Stable f) :
    Detects f ↔ f (1,0) ≠ f (0,1) := by
  constructor
  · rintro ⟨x,diff⟩
    have live := ((exchange_iff a h x).mp diff).1
    have e : f (0,1) = -f (1,0) := opposite a h (1,0)
    omega
  · exact fun diff => ⟨(1,0),Ne.symm diff⟩

theorem invariant_iff (a : Additive f) (h : Stable f) :
    (∀ x, f (swap x) = f x) ↔ ∀ x, f x = 0 := by
  constructor
  · intro same x
    have eq := same x
    rw [opposite a h] at eq
    omega
  · exact fun zero x => (zero _).trans (zero _).symm

/-- A nonzero instrument necessarily has actual inputs of both signs. -/
theorem bothSigns (a : Additive f) (h : Stable f) {x : Counts} (live : f x ≠ 0) :
    ∃ u v, 0 < f u ∧ f v < 0 := by
  have eq := opposite a h x
  by_cases pos : 0 < f x
  · exact ⟨x,swap x,pos,by omega⟩
  exact ⟨swap x,x,by omega,by omega⟩

/-- Enforcing a natural-valued additive readout under the same
neutrality test makes every reading zero. -/
theorem unsigned (g : Counts → Nat) (a : ∀ x y, g (add x y) = g x + g y)
    (h : Stable g) (x : Counts) : g x = 0 := by
  let t : Counts → Int := fun u => g u
  have lin : Additive t := fun u v => by simp only [t,a,Int.natCast_add]
  have stable : Stable t := fun u => congrArg Int.ofNat (h u)
  have eq := opposite lin stable x
  unfold t at eq
  omega

/-! Limitations of the observation channel. No arithmetic structure
or decision procedure is required on what is observed. -/

def Observable (r : Counts → Y) (f : Counts → Int) :=
  ∀ x y, r x = r y → f x = f y

/-- The exact information required for a nonzero linear reading is
preservation of every distinct balance. Merely seeing one asymmetric
trial need not supply that information. -/
theorem measurable_iff (r : Counts → Y) :
    (∃ f, Additive f ∧ Stable f ∧ Observable r f ∧ ∃ x, f x ≠ 0) ↔ Observable r balance := by
  constructor
  · rintro ⟨f,a,h,visible,x,diff⟩ u v eq
    have live : f (1,0) ≠ 0 := by
      intro zero
      exact diff (by rw [calibration a h,zero,Int.zero_mul])
    have same := visible u v eq
    rw [calibration a h u,calibration a h v] at same
    exact Int.eq_of_mul_eq_mul_left live same
  · exact fun keep => ⟨balance,balance_add,fun x => balance_stable x 1,
      keep,(1,0),by decide⟩

theorem invariant_blind (same : ∀ x, r (swap x) = r x)
    (a : Additive f) (h : Stable f) (visible : Observable r f) :
    ∀ x, f x = 0 :=
  (invariant_iff a h).mp fun x => visible _ _ (same x)

/-- Without additivity the full invariant is the unsigned magnitude.
This includes nonlinear observations such as the squared difference. -/
theorem magnitude_iff (h : Stable r) :
    (∀ x, r (swap x) = r x) ↔ ∃ g : Nat → Y, ∀ x, r x = g (balance x).natAbs := by
  constructor
  · intro same
    refine ⟨fun n => r (n,0),fun x => ?_⟩
    by_cases pos : 0 ≤ balance x
    · apply h.same
      unfold balance at *
      omega
    rw [← same x]
    apply h.same
    rw [balance_swap]
    unfold balance at *
    omega
  · rintro ⟨g,test⟩ x
    rw [test,test x,balance_swap,Int.natAbs_neg]

/-- Even for nonlinear channels, exchange detection reduces to two
one-sided records of the same length. -/
theorem detects_repeats (h : Stable r) :
    Detects r ↔ ∃ n : Nat, r (n,0) ≠ r (0,n) := by
  constructor
  · rintro ⟨x,diff⟩
    refine ⟨(balance x).natAbs,fun eq => diff ?_⟩
    by_cases pos : 0 ≤ balance x
    · have left : r (swap x) = r (0,(balance x).natAbs) := by
        apply h.same
        simp only [balance,swap] at *
        omega
      refine left.trans (eq.symm.trans (h.same ?_))
      unfold balance at *
      omega
    have left : r (swap x) = r ((balance x).natAbs,0) := by
      apply h.same
      simp only [balance,swap] at *
      omega
    refine left.trans (eq.trans (h.same ?_))
    unfold balance at *
    omega
  · exact fun ⟨n,diff⟩ => ⟨(0,n),diff⟩

/-- Detecting the orientation of a single pair does not ensure that
a nonzero additive, stable reading is observable. -/
theorem threshold_control :
    let sign := fun x : Counts => decide (x.2 < x.1)
    Stable sign ∧ Detects sign ∧ ¬ Observable sign balance := by
  intro sign
  refine ⟨?_,⟨(1,0),by decide⟩,?_⟩
  · intro x
    simp [sign,stabilize]
  · intro visible
    exact (by decide : balance (1,0) ≠ balance (2,0)) (visible _ _ rfl)

#print axioms balance_add
#print axioms balance_swap
#print axioms balance_stable
#print axioms balance_represent
#print axioms balance_eq_iff
#print axioms Stable.pad
#print axioms Stable.same
#print axioms stable_iff
#print axioms tally_execute
#print axioms tally_append
#print axioms tally_swap
#print axioms trials_iff
#print axioms linear_iff
#print axioms calibration
#print axioms opposite
#print axioms exchange_iff
#print axioms detects_iff
#print axioms invariant_iff
#print axioms bothSigns
#print axioms unsigned
#print axioms measurable_iff
#print axioms invariant_blind
#print axioms magnitude_iff
#print axioms detects_repeats
#print axioms threshold_control

end OperationalNetwork.ActicaBalance

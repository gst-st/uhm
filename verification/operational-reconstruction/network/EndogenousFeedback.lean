import EndogenousPhase
set_option autoImplicit false

/-! Recover the shortest nonempty predictive window from an autonomous
transition. Its coordinates are retrospective readings once the window
has filled. No order policy or update of a register is part of the data. -/
namespace UHM.EndogenousFeedback
open OperationalNetwork (scan scanBound scanWitness)
open OperationalNetwork.Actica.Autonomy (run append)
open OperationalNetwork.Actica.Recall (window windowIff horizon)
open OperationalNetwork.Bell (orbit)
variable {X B : Type} (F : X → X) (h : X → B)

def following (n : Nat) (x : X) := h (run F (n+1) x)
def middle (n : Nat) (x : X) := (window F h n x).tail
def Closes (n : Nat) :=
  ∀ x y, window F h n x = window F h n y → following F h n x = following F h n y

theorem splitWindow (n : Nat) (x : X) :
    window F h n x = h x :: middle F h n x := by cases n <;> rfl

theorem slide (n : Nat) (x : X) :
    window F h n (F x) = middle F h n x ++ [following F h n x] :=
  OperationalNetwork.Actica.Recall.shift F h n x

variable {F h} {n : Nat}

theorem stays (c : Closes F h n) (x y : X) (e : window F h n x = window F h n y) :
    window F h n (F x) = window F h n (F y) := by
  rw [slide,slide,c x y e]
  exact congrArg (fun z => z ++ [following F h n y]) (congrArg List.tail e)

theorem predictive (c : Closes F h n) (x y : X) :
    window F h n x = window F h n y ↔ ∀ i, h (run F i x) = h (run F i y) := by
  constructor
  · intro eq i
    induction i generalizing x y with
    | zero => exact (windowIff F h).mp eq 0 (Nat.zero_le _)
    | succ i ih => exact ih _ _ (stays c x y eq)
  · exact fun e => (windowIff F h).mpr (fun i _ => e i)

/-- Any deterministically updated record allowing exact readout must
distinguish all distinct predictive windows. -/
theorem necessary {Z : Type} (r : X → Z) (g : Z → Z) (out : Z → B)
    (step : ∀ x, r (F x) = g (r x)) (showing : ∀ x, out (r x) = h x)
    (d : Nat) (x y : X) (eq : r x = r y) :
    window F h d x = window F h d y := by
  apply (windowIff ..).mpr
  intro i le
  clear le
  induction i generalizing x y with
  | zero => exact (showing x).symm.trans ((congrArg out eq).trans (showing y))
  | succ i ih => exact ih (F x) (F y) (by rw [step,step,eq])

variable (states : List X) (F : X → X) (h : X → B)
def late (x : X) := h (run F (horizon states) x)

variable [DecidableEq B]
def passes (d : Nat) := states.all fun x => states.all fun y =>
  decide (window F h d x = window F h d y → following F h d x = following F h d y)
def depth := scan (passes states F h) (horizon states)

variable (cover : ∀ x, x ∈ states)
include cover

theorem passesIff (d : Nat) : passes states F h d = true ↔ Closes F h d := by
  simp only [passes,List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun k x y => k x (cover x) y (cover y),fun c x _ y _ => c x y⟩

theorem shortest :
    Closes F h (depth states F h) ∧ ∀ m, Closes F h m → depth states F h ≤ m := by
  have last : Closes F h (horizon states) := by
    intro x y eq
    have a := OperationalNetwork.Actica.Recall.stable states cover F h eq (horizon states+1)
    exact (windowIff ..).mp a _ (Nat.le_refl _)
  have ok := (passesIff states F h cover _).mpr last
  refine ⟨(passesIff states F h cover _).mp
    (scanWitness _ _ _ (Nat.le_refl _) ok).1,fun m c => ?_⟩
  rcases Nat.le_total m (horizon states) with le|le
  · exact (scanWitness _ _ _ le ((passesIff states F h cover m).mpr c)).2
  · exact Nat.le_trans (scanBound _ _) le

theorem failed {m : Nat} (tooShort : m < depth states F h) :
    ∃ x y, window F h m x = window F h m y ∧ following F h m x ≠ following F h m y := by
  by_cases yes : ∃ x ∈ states, ∃ y ∈ states,
      window F h m x = window F h m y ∧ following F h m x ≠ following F h m y
  · obtain ⟨x,_,y,_,hit⟩ := yes
    exact ⟨x,y,hit⟩
  have c : Closes F h m := by
    intro x y eq
    by_cases same : following F h m x = following F h m y
    · exact same
    exact False.elim (yes ⟨x,cover x,y,cover y,eq,same⟩)
  exact False.elim (Nat.not_le_of_lt tooShort ((shortest states F h cover).2 m c))

omit [DecidableEq B] in
theorem recurrentRead : ∃ p, ∀ x i,
    late states F h (run F (i+(p+1)) x) = late states F h (run F i x) := by
  obtain ⟨p,pos,r⟩ := OperationalNetwork.Actica.Recall.commonPeriod states cover F
  refine ⟨p-1,fun x i => ?_⟩
  unfold late
  rw [← append,← append,Nat.sub_add_cancel pos,Nat.add_right_comm i p]
  exact congrArg h (r x _ (Nat.le_add_left _ _))

local notation "g" => late states F h

omit [DecidableEq B] in
theorem restore (c : Closes F g n) (x y : X)
    (e : window F g n (F x) = window F g n (F y)) : g x = g y := by
  obtain ⟨p,r⟩ := recurrentRead states F h cover
  have back (z : X) : g (run F p (F z)) = g z := by
    have e := r z 0
    rw [Nat.zero_add] at e
    exact e
  exact (back x).symm.trans (((predictive c _ _).mp e p).trans (back y))

omit [DecidableEq B] in
/-- For each *attained* middle word, allowed oldest and next readings
are in bijection via the real trajectories. This also holds for sparse
alphabets and when the window fails to recover microscopic state. -/
theorem reversible (c : Closes F g n) (x y : X) (mid : middle F g n x = middle F g n y) :
    following F g n x = following F g n y ↔ g x = g y := by
  constructor
  · intro e
    apply restore states F h cover c
    rw [slide,slide,mid,e]
  · intro e
    apply c
    rw [splitWindow,splitWindow,e,mid]

/-- Shortest depth d+1 > 1 forces a pair with different endpoints
and an identical middle of length d. No selector is assumed. -/
theorem echo {d : Nat} (minimum : depth states F g = d+1) :
    ∃ x y, middle F g (d+1) x = middle F g (d+1) y ∧
      g x ≠ g y ∧ following F g (d+1) x ≠ following F g (d+1) y := by
  obtain ⟨a,b,e,bad⟩ := failed states F g cover (m := d) (by omega)
  obtain ⟨p,r⟩ := recurrentRead states F h cover
  have back (x : X) (i : Nat) : g (run F i (F (run F p x))) = g (run F i x) := by
    change g (run F (i+1) (run F p x)) = _
    rw [← append,show p+(i+1) = i+(p+1) by omega,r]
  let x := run F p a
  let y := run F p b
  have mid : middle F g (d+1) x = middle F g (d+1) y := by
    change window F g d (F (run F p a)) = window F g d (F (run F p b))
    apply (windowIff ..).mpr
    intro i le
    rw [back,back]
    exact (windowIff ..).mp e i le
  have split : following F g (d+1) x ≠ following F g (d+1) y := by
    change g (run F (d+1) (F (run F p a))) ≠ g (run F (d+1) (F (run F p b)))
    rw [back,back]
    exact bad
  have c := (shortest states F g cover).1
  rw [minimum] at c
  exact ⟨x,y,mid,fun start => split ((reversible states F h cover c x y mid).mpr start),split⟩

omit cover [DecidableEq B] in
theorem nextStep (n : Nat) (x : X) :
    window F g n x = window F h n (run F (horizon states) x) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [window,window,ih]
    have move : run F (horizon states) (F x) = F (run F (horizon states) x) :=
      append F (horizon states) 1 x
    rw [move]
    rfl

end UHM.EndogenousFeedback

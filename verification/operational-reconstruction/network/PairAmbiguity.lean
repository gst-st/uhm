import ActionPolarity

/-! Two known preparations and two unordered outputs.
The sender can label a command relative to the known pair. The decoder
uses only visible ports and the label, with no privileged input or
output ordering. A label shared across all preparations is a different
resource. -/
set_option autoImplicit false
namespace UHM.PairAmbiguity

open ActionPolarity

variable {X Y : Type} {k : Nat} (A : Apparatus X k)

def Compatible (a b u v : X) (i : BitVec k) : Prop :=
  (A.step i a = u ∧ A.step i b = v) ∨ (A.step i a = v ∧ A.step i b = u)

def gap (a b : X) := A.port a ^^^ A.port b

theorem gap_swap (a b : X) : gap A a b = gap A b a := BitVec.xor_comm _ _

private theorem cancel (i x : BitVec k) : (i ^^^ x) ^^^ x = i := by
  rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

theorem guess_step (a : X) (i : BitVec k) : A.guess a (A.step i a) = i := by
  rw [Apparatus.guess, A.visible, cancel]

/-- Even for malformed reports these two candidates contain every
possible command. The two guesses can coincide. -/
theorem at_most_two (a b u v : X) (i : BitVec k) (h : Compatible A a b u v i) :
    i = A.guess a u ∨ i = A.guess a v := by
  rcases h with ⟨rfl,_⟩ | ⟨rfl,_⟩
  · exact Or.inl (guess_step A a i).symm
  · exact Or.inr (guess_step A a i).symm

private theorem other (a b : X) (i : BitVec k) :
    A.guess a (A.step i b) = i ^^^ gap A a b := by
  rw [Apparatus.guess, A.visible, BitVec.xor_assoc, BitVec.xor_comm (A.port b), gap]

/-- All actual conflicts at a fixed pair join mates under the same
involution. Changing the carrier levels does not change the mate. -/
def Conflict (a b : X) (i j : BitVec k) : Prop :=
  i ≠ j ∧ Compatible A a b (A.step i a) (A.step i b) j

theorem mate {a b : X} {i j : BitVec k} (h : Conflict A a b i j) :
    j = i ^^^ gap A a b := by
  rcases at_most_two A _ _ _ _ _ h.2 with left | right
  · exact (h.1 (left.trans (guess_step A a i)).symm).elim
  exact right.trans (other A a b i)

/-- The label may depend on the known preparations and the command.
In particular a sender can compute any statistic of their two outputs. -/
structure Label (X : Type) (k : Nat) (Y : Type) where
  send : X → X → BitVec k → Y
  symmetric : ∀ a b i, send a b i = send b a i

/-- Both symmetries hold even on impossible or incorrectly tagged data. -/
structure Decoder (tag : Label X k Y) where
  receive : X → X → X → X → Y → BitVec k
  inputs : ∀ a b u v r, receive a b u v r = receive b a u v r
  outputs : ∀ a b u v r, receive a b u v r = receive a b v u r
  correct : ∀ a b i, receive a b (A.step i a) (A.step i b) (tag.send a b i) = i

def Separates (tag : Label X k Y) : Prop :=
  ∀ a b i j, Conflict A a b i j → tag.send a b i ≠ tag.send a b j

theorem necessary {tag : Label X k Y} (D : Decoder A tag) : Separates A tag := by
  intro a b i j h same
  apply h.1
  rw [← D.correct a b i, ← D.correct a b j, same]
  rcases h.2 with direct | crossed
  · rw [direct.1, direct.2]
  · rw [crossed.1, crossed.2, D.outputs]

/-- Even without decidable equality on carrier states, a label that
carries no command information could only work under Recover. -/
theorem no_information {tag : Label X k Y} (D : Decoder A tag)
    (constant : ∀ a b i j, tag.send a b i = tag.send a b j) : A.Recover := by
  intro i j a b obs
  by_cases eq : i = j
  · exact eq
  exact (necessary A D a b j i ⟨Ne.symm eq,obs⟩ (constant a b j i)).elim

/-- The binary label specifies whether the true command is the smaller
of the two candidates in unsigned binary order. It uses the visible
input gap alone in addition to the command. -/
def rankBit : Label X k Bool where
  send a b i := decide (i.toNat < (i ^^^ gap A a b).toNat)
  symmetric a b i := by rw [gap_swap]

private def select (i j : BitVec k) (r : Bool) : BitVec k :=
  if decide (i.toNat < j.toNat) = r then i else j

private theorem select_swap (i j : BitVec k) (r : Bool) :
    select i j r = select j i r := by
  by_cases eq : i = j
  · rw [eq]
  have ne : i.toNat ≠ j.toNat := fun h => eq (BitVec.eq_of_toNat_eq h)
  rcases Nat.lt_or_gt_of_ne ne with lt | gt
  · cases r <;> simp [select, lt, Nat.not_lt_of_ge (Nat.le_of_lt lt)]
  · cases r <;> simp [select, gt, Nat.not_lt_of_ge (Nat.le_of_lt gt)]

private theorem crossed_guess {a b u v : X} (eq : gap A a b = gap A u v) :
    A.guess b u = A.guess a v := by
  calc
    A.guess b u = A.guess a u ^^^ gap A a b := by
      unfold Apparatus.guess gap
      rw [← BitVec.xor_assoc, cancel]
    _ = A.guess a u ^^^ gap A u v := by rw [eq]
    _ = A.guess a v := by
      unfold Apparatus.guess gap
      rw [BitVec.xor_comm (A.port u) (A.port a), ← BitVec.xor_assoc, cancel,
        BitVec.xor_comm]

/-- Reject inconsistent visible gaps with the neutral command. At
matching gaps an input or output swap merely exchanges candidates. -/
def decodeBit (a b u v : X) (r : Bool) : BitVec k :=
  if gap A a b = gap A u v then select (A.guess a u) (A.guess a v) r else 0

def oneBit : Decoder A (rankBit A) where
  receive := decodeBit A
  inputs a b u v r := by
    unfold decodeBit
    rw [gap_swap A b a]
    split
    · next eq =>
      rw [crossed_guess A eq, crossed_guess A (eq.trans (gap_swap A u v)), select_swap]
    · rfl
  outputs a b u v r := by
    unfold decodeBit
    rw [gap_swap A v u, select_swap]
  correct a b i := by
    have eq : gap A a b = gap A (A.step i a) (A.step i b) := by
      unfold gap
      rw [A.visible, A.visible, BitVec.xor_comm i (A.port a), ← BitVec.xor_assoc, cancel]
    rw [decodeBit, ite_eq_left eq, guess_step, other]
    exact ite_eq_left rfl

/-- The bit works on either presentation of every actual report. -/
theorem restored (a b u v : X) (i : BitVec k) (h : Compatible A a b u v i) :
    decodeBit A a b u v ((rankBit A).send a b i) = i := by
  rcases h with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · exact (oneBit A).correct _ _ _
  exact ((oneBit A).outputs _ _ _ _ _).trans ((oneBit A).correct a b i)

/-- A label carried by the instruction alone has to work across all
preparations. -/
def fixed (t : BitVec k → Y) : Label X k Y where
  send _ _ i := t i
  symmetric _ _ _ := rfl

private theorem represent (a : X) (i : BitVec k) :
    ∃ p, a = A.lift (A.port (A.step i a) ^^^ i) p := by
  have e : A.port a = A.port (A.step i a) ^^^ i := by
    rw [A.visible, BitVec.xor_comm i, cancel]
  rcases A.exhaustive a e with left | right
  · exact ⟨false,left⟩
  · exact ⟨true,right⟩

/-- The graph seen by a command-only labelling has one edge for
each pair of rows with a failed rectangle somewhere. -/
theorem phase_conflict [DecidableEq X] (i j : BitVec k) (ne : i ≠ j) :
    (∃ a b, Conflict A a b i j) ↔
    ∃ x, (A.phase i (x ^^^ i) ^^ A.phase j (x ^^^ i)) =
         (A.phase i (x ^^^ j) ^^ A.phase j (x ^^^ j)) := by
  constructor
  · rintro ⟨a,b,_,direct | swap⟩
    · have eq := congrArg A.port direct.1
      rw [A.visible,A.visible] at eq
      exact (ne ((BitVec.xor_left_inj _).mp eq).symm).elim
    refine ⟨A.port (A.step i a), (A.collision _ _ _).mp ?_⟩
    obtain ⟨p,hp⟩ := represent A a i
    obtain ⟨q,hq⟩ := represent A b j
    rw [swap.2] at hq
    refine ⟨p,q,?_⟩
    rw [← hp, ← hq]
    exact ⟨swap.2.symm, swap.1.symm⟩
  · rintro ⟨x,fail⟩
    obtain ⟨p,q,first,second⟩ := (A.collision i j x).mpr fail
    exact ⟨A.lift (x ^^^ i) p, A.lift (x ^^^ j) q, ne, Or.inr ⟨second.symm,first.symm⟩⟩

/-- With zero phase, preparing the two instructions themselves on the
reference sheet gives an actual collision for every distinct pair. -/
theorem unsigned_conflict [DecidableEq X] (flat : ∀ i x, A.phase i x = false)
    (i j : BitVec k) (ne : i ≠ j) :
    Conflict A (A.lift i false) (A.lift j false) i j := by
  refine ⟨ne, Or.inr ?_⟩
  simp only [A.transport, flat, BitVec.xor_self, BitVec.xor_comm j i, and_self]

theorem command_injective [DecidableEq X] (flat : ∀ i x, A.phase i x = false)
    (t : BitVec k → Y) (D : Decoder A (fixed t)) : Function.Injective t := by
  intro i j eq
  by_cases same : i = j
  · exact same
  exact (necessary A D _ _ _ _ (unsigned_conflict A flat i j same) eq).elim

/-! For decidable equality the separation condition is also sufficient.
Test both assignments against the actual output states and the received
label. Invalid reports receive the neutral instruction. -/
section Synthesis

variable (tag : Label X k Y)

private def Accept (a b u v : X) (r : Y) (i : BitVec k) : Prop :=
  Compatible A a b u v i ∧ tag.send a b i = r

private theorem single (sep : Separates A tag) {a b u v : X} {r : Y}
    {i j : BitVec k} (hi : Accept A tag a b u v r i) (hj : Accept A tag a b u v r j) :
    i = j := by
  by_cases eq : i = j
  · exact eq
  have coincide : Compatible A a b (A.step i a) (A.step i b) j := by
    rcases hi.1 with direct | swap
    · rw [direct.1, direct.2]
      exact hj.1
    rw [swap.1, swap.2]
    exact Or.symm hj.1
  exact (sep a b i j ⟨eq,coincide⟩ (hi.2.trans hj.2.symm)).elim

variable [DecidableEq X] [DecidableEq Y]

private instance acceptDec (a b u v : X) (r : Y) (i : BitVec k) :
    Decidable (Accept A tag a b u v r i) := by
  unfold Accept Compatible
  infer_instance

private def search (a b u v : X) (r : Y) : BitVec k :=
  if Accept A tag a b u v r (A.guess a u) then A.guess a u
  else if Accept A tag a b u v r (A.guess a v) then A.guess a v else 0

private theorem found (sep : Separates A tag) {a b u v : X} {r : Y} {i : BitVec k}
    (hi : Accept A tag a b u v r i) : search A tag a b u v r = i := by
  unfold search
  split
  · next left => exact single A tag sep left hi
  · next noLeft =>
    split
    · next right => exact single A tag sep right hi
    · next noRight =>
      rcases at_most_two A _ _ _ _ _ hi.1 with rfl | rfl
      · exact (noLeft hi).elim
      · exact (noRight hi).elim

private theorem checked (a b u v : X) (r : Y) :
    search A tag a b u v r = 0 ∨ Accept A tag a b u v r (search A tag a b u v r) := by
  unfold search
  split
  · exact Or.inr (by assumption)
  split
  · exact Or.inr (by assumption)
  exact Or.inl rfl

private theorem invariant (sep : Separates A tag) {a b u v c d w z : X} {r : Y}
    (same : ∀ i, Accept A tag a b u v r i ↔ Accept A tag c d w z r i) :
    search A tag a b u v r = search A tag c d w z r := by
  rcases checked A tag a b u v r with zero | ok
  · rcases checked A tag c d w z r with other | ok
    · exact zero.trans other.symm
    exact found A tag sep ((same _).mpr ok)
  exact (found A tag sep ((same _).mp ok)).symm

def synthesize (sep : Separates A tag) : Decoder A tag where
  receive := search A tag
  inputs a b u v r := by
    apply invariant A tag sep
    intro i
    unfold Accept Compatible
    rw [tag.symmetric a b]
    exact and_congr (or_comm.trans (or_congr and_comm and_comm)) Iff.rfl
  outputs a b u v r := by
    apply invariant A tag sep
    intro i
    exact and_congr or_comm Iff.rfl
  correct a b i := found A tag sep ⟨Or.inl ⟨rfl,rfl⟩,rfl⟩

theorem criterion : Nonempty (Decoder A tag) ↔ Separates A tag :=
  ⟨fun ⟨D⟩ => necessary A D, fun sep => ⟨synthesize A tag sep⟩⟩

end Synthesis

/-- With no information in the label, the exact condition is the
original recovery axiom. In particular one bit is sharp whenever
recovery from the pair fails. -/
theorem silent_iff [DecidableEq X] :
    Nonempty (Decoder A (fixed (fun _ => ()))) ↔ A.Recover := by
  constructor
  · rintro ⟨D⟩
    exact no_information A D (fun _ _ _ _ => rfl)
  intro recover
  apply (criterion A _).mpr
  intro a b i j h _
  exact h.1 (recover j i a b h.2).symm

/-- For a command-only tag, only rows bearing the same label must
pass the rectangle test against one another. -/
theorem fixed_criterion [DecidableEq X] [DecidableEq Y] (t : BitVec k → Y) :
    Nonempty (Decoder A (fixed t)) ↔
    ∀ i j x, i ≠ j → t i = t j →
      (A.phase i (x ^^^ i) ^^ A.phase j (x ^^^ i)) ≠
      (A.phase i (x ^^^ j) ^^ A.phase j (x ^^^ j)) := by
  rw [criterion]
  constructor
  · intro sep i j x ne eq fail
    obtain ⟨a,b,clash⟩ := (phase_conflict A i j ne).mpr ⟨x,fail⟩
    exact sep a b i j clash eq
  · intro rectangles a b i j clash eq
    obtain ⟨x,fail⟩ := (phase_conflict A i j clash.1).mp ⟨a,b,clash⟩
    exact rectangles i j x clash.1 eq fail

theorem unsigned_iff [DecidableEq X] [DecidableEq Y] (flat : ∀ i x, A.phase i x = false)
    (t : BitVec k → Y) : Nonempty (Decoder A (fixed t)) ↔ Function.Injective t := by
  constructor
  · rintro ⟨D⟩
    exact command_injective A flat t D
  intro injective
  exact ⟨synthesize A (fixed t) (fun _ _ _ _ h eq => h.1 (injective eq))⟩

end UHM.PairAmbiguity

import ActicaSelectionLimit
set_option autoImplicit false

/-! Recover the sign of a transmission from two local encounter records.
The initial state of the recorder may be unknown. Its relevant preparation
is a parity, and can be correlated between devices. -/
namespace UHM.RecordBirth
open MeetingMemory ArrowAssembly SignLineage SelectionLimit

variable {V X : Type} [DecidableEq X] {R : V → X → X → Prop}
    {i j root : V} {p : Field V} {a b : X}

def seed (c : Cell) := c.1 ^^ c.2

structure Trace (S : X → X → Prop) (a b : X) where
  log : List X
  pair : Pair a b log ∨ Pair b a log
  forward : Pair a b log → S a b
  backward : Pair b a log → S b a

variable {S : X → X → Prop}

def mark (t : Trace S a b) (c : Cell) := (run a b t.log c).2

/-- The initial parity is the only preparation error that survives the read.
No law for the time between encounters is used. -/
theorem parity (ne : a ≠ b) (t : Trace S a b) (c : Cell) :
    mark t c = (seed c ^^ mark t blank) := by
  have swap : relevant b a = relevant a b := by
    funext x; exact Bool.or_comm _ _
  have ok := t.pair
  unfold Pair at ok
  rw [swap] at ok
  unfold mark
  rw [project,project a b t.log blank]
  rcases c with ⟨u,v⟩
  rcases ok with h|h <;> rw [h] <;> cases u <;> cases v <;>
    simp [seed,run,blank,fire,step,gate,ne,Ne.symm ne]

theorem recorded (ne : a ≠ b) (t : Trace S a b) :
    if mark t blank then S a b else S b a := by
  have readout := read a b ne t.log t.pair
  split
  · exact t.forward (readout.mp ‹_›)
  · rename_i h
    exact t.backward (t.pair.resolve_left (fun m => h (readout.mpr m)))

theorem measured (ne : a ≠ b) (u : Trace (R i) a b) (v : Trace (R j) a b) :
    overlap R i j (mark u blank ^^ mark v blank) := by
  have hu := recorded ne u
  have hv := recorded ne v
  cases e : mark u blank
  · refine ⟨b,a,Ne.symm ne,by simpa [e] using hu,?_⟩
    cases f : mark v blank <;> simpa [f] using hv
  refine ⟨a,b,ne,by simpa [e] using hu,?_⟩
  cases f : mark v blank <;> simpa [f] using hv

/-- Fresh local readouts agree after comparison exactly when the
preparations match in parity. Neither needs to be blank. -/
theorem born (hp : Valid R p) (ne : a ≠ b)
    (u : Trace (R i) a b) (v : Trace (R j) a b) (c d : Cell) :
    (mark u c ^^ p i) = (mark v d ^^ p j) ↔ seed c = seed d := by
  rw [parity ne u c,parity ne v d]
  have e := relative R hp i j _ (measured ne u v)
  revert e
  generalize p i = l
  generalize p j = r
  generalize mark u blank = s
  generalize mark v blank = t
  cases l <;> cases r <;> cases s <;> cases t <;> cases seed c <;> cases seed d <;> decide

/-- With the same pair of occurrences present everywhere, the gate
converts preparation parity agreement exactly into archive validity.
No common clock, common initial cell or common raw ordering is needed. -/
theorem simultaneous (root : V) (hp : Valid R p) (ne : a ≠ b)
    (t : ∀ i, Trace (R i) a b) (c : V → Cell) :
    Valid R (fun i => mark (t i) (c i)) ↔ ∀ i, seed (c i) = seed (c root) := by
  have reach : Reached R root :=
    fun i => ⟨_,.edge (measured ne (t root) (t i))⟩
  let y := fun i => mark (t i) (c i)
  rw [two R reach hp]
  constructor
  · intro good i
    apply (born hp ne (t i) (t root) (c i) (c root)).mp
    change (y i ^^ p i) = (y root ^^ p root)
    change y = p ∨ y = ArrowAssembly.flip p at good
    rcases good with h|h <;> simp [h,ArrowAssembly.flip]
  intro eq
  have same (i) : (y i ^^ p i) = (y root ^^ p root) :=
    (born hp ne (t i) (t root) (c i) (c root)).mpr (eq i)
  cases h : y root ^^ p root
  · left; apply funext; intro i
    have e := same i
    rw [h] at e
    change y i = p i
    cases s : y i <;> cases d : p i <;> simp [s,d] at e ⊢
  right; apply funext; intro i
  have e := same i
  rw [h] at e
  change y i = !p i
  cases s : y i <;> cases d : p i <;> simp [s,d] at e ⊢

/-- Number of matched ordered pairs minus mismatches in two independent
draws with replacement from one preparation pool. Label the more frequent
parity by count b+d. This comparison is symmetric under swapping labels. -/
theorem advantage (b d : Nat) :
    (b+d)*(b+d) + b*b = (b+d)*b + b*(b+d) + d*d := by
  simp only [Nat.add_mul,Nat.mul_add]
  ac_rfl

/-- Feed the previous active sign through the two local traces. This
specifies a visible read. Supplying the initial states and retaining
the overwritten data are separate implementation obligations. -/
def transfer (u : Trace (R i) a b) (v : Trace (R j) a b) (x : Bool) :=
  mark v (false,mark u (false,x))

theorem transport (ne : a ≠ b) (u : Trace (R i) a b) (v : Trace (R j) a b) (x : Bool) :
    transfer u v x = (x ^^ (mark u blank ^^ mark v blank)) := by
  unfold transfer
  rw [parity ne v,seed,Bool.false_xor,parity ne u (false,x),seed,Bool.false_xor,Bool.xor_assoc]

/-- Each output is either untouched or obtained from actual traces.
No calibrated global field is an input of this relation. -/
def Recorded (R : V → X → X → Prop) (t : Route V) : Prop :=
  ∀ i, (t.parent i = i ∧ t.mask i = false) ∨
    ∃ a b, a ≠ b ∧ ∃ (u : Trace (R (t.parent i)) a b) (v : Trace (R i) a b),
      ∀ x, transfer u v x = (x ^^ t.mask i)

theorem keeps (reach : Reached R root) (hp : Valid R p)
    (t : Route V) (ok : Recorded R t) : Stable R t := by
  apply localRule reach hp
  intro i
  rcases ok i with ⟨e,h⟩|⟨a,b,ne,u,v,h⟩
  · rw [e,h]; exact .nil
  have m := h false
  rw [transport ne,Bool.false_xor,Bool.false_xor] at m
  rw [← m]
  exact .edge (measured ne u v)

theorem emergence [DecidableEq V] [DecidablePred (Valid R)] (reach : Reached R root)
    (hp : Valid R p) (vs : List V) (full : ∀ i, i ∈ vs) (tickets : List (Route V))
    (nonempty : 0 < tickets.length) (raw : ∀ t ∈ tickets, Recorded R t) :
    Almost act (Valid R) tickets ↔ Mergeable tickets := by
  exact concentrating reach hp vs full nonempty (fun t ht => keeps reach hp t (raw t ht))

end UHM.RecordBirth

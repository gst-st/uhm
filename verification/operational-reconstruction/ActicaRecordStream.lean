import ActicaRecordLaw
set_option autoImplicit false

/-! The limit in which the order of the quantifiers matters. Allow
an arbitrary, fixed semi-infinite input instead of an eventually zero
one. Every finite observation still factors through the finite scan. -/
namespace UHM.RecordStream
open CorrelationFront ParityCycle RecordLaw

abbrev Feed := Nat → Site
abbrev World := Feed × Bank

def prepend (z : Site) (l : Feed) : Feed
  | 0 => z
  | n+1 => l n

def move (s : World) : World := (fun n => s.1 (n+1),roll s.2 (s.1 0))
def undo (s : World) : World := (prepend (tick (tick (heads s.2))) s.1,tail s.2)

def motion : FibreCost.Shuffle World where
  run := move
  undo := undo
  left := by
    rintro ⟨l,q⟩
    apply Prod.ext
    · funext n
      cases n <;> simp [undo,move,roll,prepend,cycle]
    simp [undo,move,roll]
  right := by
    rintro ⟨l,q⟩
    exact Prod.ext (funext fun _ => rfl) (by simp [undo,move,roll,prepend,cycle])

def seen (s : World) := showLast s.2
def atTime (s : World) (n : Nat) := seen (Nat.repeat move n s)

theorem retained : RecordLift.Lifts seen prev move :=
  fun s => pop (diff (s.1 0)) (seen s)

theorem prefixLaw (l : List Site) (rest : Feed) (p q : Bank) :
    atTime (l.foldr prepend rest,q) l.length =
      read (Nat.repeat step l.length (l.foldr pack p,q)) := by
  rw [ground]
  induction l generalizing q with
  | nil => rfl
  | cons z l ih =>
    unfold atTime
    rw [List.length_cons,Nat.add_comm,CorrelationAge.join]
    exact ih (roll q z)

theorem feed (s : World) (n k : Nat) : (Nat.repeat move n s).1 k = s.1 (k+n) := by
  induction n generalizing k with
  | zero => rfl
  | succ n ih =>
    change (Nat.repeat move n s).1 (k+1) = _
    rw [ih,Nat.add_right_comm,Nat.add_assoc]

theorem law (s : World) (n : Nat) :
    atTime s (n+1) = push (diff (s.1 n)) (atTime s n) := by
  change push (diff ((Nat.repeat move n s).1 0)) (atTime s n) = _
  rw [feed,Nat.zero_add]

/-- Exact image of the space of input streams at one fixed display.
The reference channel and the environmental channel remain free. -/
theorem paths (v : Nat → Nat) (q : Bank) (x e : Nat → Bool) :
    (∃ l : Feed, (∀ i, (l i).1 = x i ∧ bit (l i) = e i) ∧
      ∀ i, atTime (l,q) i = v i) ↔
    v 0 = showLast q ∧ ∀ i, prev (v (i+1)) = v i := by
  constructor
  · rintro ⟨l,_,h⟩
    refine ⟨(h 0).symm,fun i => ?_⟩
    rw [← h,← h]
    exact retained (Nat.repeat move i (l,q))
  rintro ⟨start,next⟩
  let l := fun i => (x i,x i ^^ lo (v (i+1)),e i)
  refine ⟨l,fun _ => ⟨rfl,rfl⟩,?_⟩
  intro i
  induction i with
  | zero => exact start.symm
  | succ i ih =>
    have h : diff (l i) = lo (v (i+1)) := by
      simp only [diff,l,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
    rw [law,ih]
    change push (diff (l i)) (v i) = _
    rw [h,← next i]
    exact recover _

/-- Any countable catalogue of preparations misses one whole
trajectory. An explicit input defeats its nth entry by contact n+1.
The catalogue can even contain states from another dynamics. -/
theorem diagonal (catalogue : Nat → Nat → Nat) (q : Bank) :
    ∃ l : Feed, ∀ n, atTime (l,q) (n+1) ≠ catalogue n (n+1) := by
  let l := fun n => (false,!lo (catalogue n (n+1)),false)
  refine ⟨l,?_⟩
  intro n eq
  rw [law] at eq
  have h := congrArg lo eq
  rw [low] at h
  change (false ^^ (!lo (catalogue n (n+1)))) = lo (catalogue n (n+1)) at h
  cases a : lo (catalogue n (n+1)) <;> rw [a] at h <;> contradiction

end UHM.RecordStream

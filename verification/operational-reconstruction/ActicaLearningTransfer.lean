import ActicaLearningSupply
set_option autoImplicit false

/-! The target handle is announced only after the learning episode.
The policy for a fresh copy receives no signals from that copy. -/
namespace UHM.LearningLoop
open ReciprocalChoice

def program (b : Nat) : (t : Nat) → Trial t
  | 0 => .done
  | t+1 => .ask b fun r => program (if r then hit b b else b) t

def save (p : Bool) (c : Nat) : List Bool → Nat
  | [] => c
  | r :: rs => save r (if r && p then hit c c else c) rs

theorem legal (b t : Nat) : Serial (program b t) b := by
  induction t generalizing b with
  | zero => trivial
  | succ t ih =>
    rw [program,Serial]
    refine ⟨Nat.le_refl _,?_⟩
    rw [Nat.max_eq_right (Nat.le_succ b),ite_eq_left rfl]
    unfold hit
    rw [ite_eq_left (Nat.le_refl _)]
    exact ih _

theorem execute (w i t : Nat) :
    let x := after w i
    save x.prev x.count (replies (program x.handle t) x.load) =
      (after w (i+t)).count := by
  induction t generalizing i with
  | zero => rfl
  | succ t ih =>
    rw [show i+(t+1) = (i+1)+t by omega]
    exact ih (i+1)

/-- True chooses self-contact. False chooses to probe the fresh load. -/
def Correct (b w : Nat) (choice : Bool) :=
  let f := Fires (fun i => i+1)
  (Grow f b w ↔ choice = true) ∧ (Probe f b w ↔ choice = false)

theorem answer (b w : Nat) (viable : b ≤ w) (choice : Bool) :
    Correct b w choice ↔ choice = refused b w := by
  have back : hit w b ≠ b := by
    unfold hit
    rw [ite_eq_left viable]
    exact Nat.succ_ne_self _
  constructor
  · intro h
    exact Bool.eq_iff_iff.mpr (h.1.symm.trans (route b w back).1)
  rintro rfl
  exact route b w back

theorem transfer (t w b : Nat) (early : b < t) (viable : b ≤ w) :
    Correct b w (refused b (save true 0 (replies (program 0 t) w))) := by
  have h : save true 0 (replies (program 0 t) w) = (after w t).count := by
    have e := execute w 0 t
    rw [Nat.zero_add] at e
    exact e
  rw [answer b w viable,h,reuse w t b early]

/-- A single tree and decoder must handle *all* admissible questions
through B, with the same initial handle, before seeing the target b. -/
def Ready (B t : Nat) :=
  ∃ q : Trial t, Serial q 0 ∧ ∃ decideMove : List Bool → Nat → Bool,
    ∀ w b, b ≤ B → b ≤ w → Correct b w (decideMove (replies q w) b)

theorem horizon (B t : Nat) : Ready B t ↔ B < t := by
  constructor
  · rintro ⟨q,legalQ,read,ok⟩
    apply Nat.lt_of_not_ge
    intro le
    have reach : frontier q ≤ B := by
      have := distance q 0 legalQ
      omega
    have eq := blind q B (B+1) reach (Nat.le_succ_of_le reach)
    have left := (answer _ _ (Nat.le_refl _) _).mp (ok B B (Nat.le_refl B) (Nat.le_refl B))
    have right := (answer _ _ (Nat.le_succ B) _).mp (ok (B+1) B (Nat.le_refl B) (Nat.le_succ B))
    rw [eq,right] at left
    exact (erasure B).2 left.symm
  intro gt
  exact ⟨program 0 t,legal 0 t,fun bits b => refused b (save true 0 bits),
    fun w b le ok => transfer t w b (Nat.lt_of_le_of_lt le gt) ok⟩

end UHM.LearningLoop

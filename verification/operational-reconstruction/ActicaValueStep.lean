import ActicaNeedOrbit
set_option autoImplicit false

/-! Separate the actual pair from the choice of the next mode.
Only physical changes count. A refused contact holds the current mode. -/
namespace UHM.InternalValue
open LearningLoop Recontact

def drive (g : Nat → Nat) (b : Bool) (z : Pair) : Pair :=
  if z.awake then tick g z
  else if refused z.main z.peer then z
  else ⟨z.main,hit z.main z.peer,b⟩

def wired (g : Nat → Nat) (q : Nat → Nat → Bool) (z : Pair) :=
  drive g (q z.main (hit z.main z.peer)) z

/-- The old autonomous map is exactly one wiring, including on faults. -/
theorem implements (g : Nat → Nat) (z : Pair) :
    wired g reciprocal z = coupled g z := by
  cases z with
  | mk m s b =>
    cases b <;> rfl

theorem push (g : Nat → Nat) (b : Bool) {m s : Nat} (lo : s ≤ m) :
    drive g b ⟨m,s,false⟩ = ⟨m,s+1,b⟩ := by
  have off := Bool.eq_false_iff.mpr (mt (bit m s).mp (Nat.not_lt_of_ge lo))
  simp only [drive,off,Bool.false_eq_true,ite_false]
  rw [show hit m s = s+1 from ite_eq_left lo]

theorem shift (g : Nat → Nat) (q : Nat → Nat → Bool) {m s : Nat} (lo : s ≤ m) :
    wired g q ⟨m,s,false⟩ = ⟨m,s+1,q m (s+1)⟩ := by
  unfold wired
  rw [push _ _ lo]
  rw [show hit m s = s+1 from ite_eq_left lo]

variable {g : Nat → Nat} {z : Pair} {n : Nat}

inductive Future (g : Nat → Nat) : Pair → Nat → Prop
  | stop (z : Pair) : Future g z 0
  | step {z : Pair} {n : Nat} (b : Bool) : drive g b z ≠ z → Future g (drive g b z) n → Future g z (n+1)

/-- State space of the projected raw contacts. This predicate is
used in proofs only. The machine does not test membership. -/
def Normal (z : Pair) :=
  z.peer ≤ z.main ∧ (z.awake = true ↔ z.peer = z.main)

theorem image (z : Pair) : Normal z ↔ ∃ a b, ContactCuts.view a b = z := by
  rw [ContactCuts.image]
  constructor
  · rcases z with ⟨m,s,b⟩
    intro h
    change s ≤ m ∧ (b = true ↔ s = m) at h
    rcases Nat.eq_or_lt_of_le h.1 with e|l
    · have eq := h.2.mpr e
      subst b s
      exact .inl ⟨m,rfl⟩
    have eq := Bool.eq_false_iff.mpr (mt h.2.mp (Nat.ne_of_lt l))
    subst b
    cases m with
    | zero => exact False.elim (Nat.not_lt_zero _ l)
    | succ i => exact .inr ⟨i,s,Nat.le_of_lt_succ l,rfl⟩
  rintro (⟨i,rfl⟩|⟨i,r,l,rfl⟩)
  · exact ⟨Nat.le_refl i,⟨fun _ => rfl,fun _ => rfl⟩⟩
  exact ⟨Nat.le_succ_of_le l,
    ⟨fun e => False.elim (Bool.false_ne_true e),
     fun e => False.elim (Nat.ne_of_lt (Nat.lt_succ_of_le l) e)⟩⟩

theorem continues (retain : ∀ i, g i ≤ i) (ok : Normal z) :
    coupled g z ≠ z ∧ Normal (coupled g z) := by
  rcases (ContactCuts.image _).mp ((image _).mp ok) with ⟨i,rfl⟩|⟨i,r,l,rfl⟩
  · change tick g (ready i) ≠ _ ∧ Normal (tick g (ready i))
    rw [engage]
    exact ⟨fun e => Bool.false_ne_true (congrArg Pair.awake e),
      (image _).mpr ((ContactCuts.image _).mpr (.inr ⟨i,g i,retain i,rfl⟩))⟩
  rw [← implements]
  unfold spent
  rw [shift _ _ (Nat.le_succ_of_le l)]
  refine ⟨fun e => Nat.succ_ne_self _ (congrArg Pair.peer e),?_⟩
  exact ⟨Nat.succ_le_succ l,(same_level _ _).trans eq_comm⟩

theorem horizon (retain : ∀ i, g i ≤ i) (ok : Normal z) (n : Nat) : Future g z n := by
  induction n generalizing z with
  | zero => exact .stop _
  | succ n ih =>
    have next := continues retain ok
    rw [← implements] at next
    exact .step _ next.1 (ih next.2)

theorem stuck (all : ∀ b, drive g b z = z) : ¬ Future g z (n+1) := by
  intro h
  cases h with
  | step b ne _ => exact ne (all b)

theorem overshoot (g : Nat → Nat) (m : Nat) :
    Future g ⟨m,m,false⟩ 1 ∧ ¬ Future g ⟨m,m,false⟩ 2 := by
  constructor
  · refine .step false ?_ (.stop _)
    rw [push _ _ (Nat.le_refl _)]
    exact fun e => Nat.succ_ne_self _ (congrArg Pair.peer e)
  intro two
  cases two with
  | step b _ more =>
    rw [push _ _ (Nat.le_refl _)] at more
    refine stuck (fun c => ?_) more
    cases b
    · simp only [drive,Bool.false_eq_true,ite_false,(bit m (m+1)).mpr (Nat.lt_succ_self _),ite_true]
    exact stalled g _ _ (Nat.ne_of_lt (Nat.lt_succ_self _))

theorem short (two : Future g z 2) : Normal z := by
  rcases z with ⟨m,s,b⟩
  cases b
  · have lo : s < m := by
      apply Nat.lt_of_not_ge
      intro le
      rcases Nat.eq_or_lt_of_le le with e|lt
      · subst s
        exact (overshoot g m).2 two
      exact stuck (fun c => by
        simp only [drive,Bool.false_eq_true,ite_false,(bit m s).mpr lt,ite_true]) two
    exact ⟨Nat.le_of_lt lo,⟨fun e => False.elim (Bool.false_ne_true e),
      fun e => False.elim (Nat.ne_of_lt lo e)⟩⟩
  have eq : m = s := by
    by_cases e : m = s
    · exact e
    exact False.elim (stuck (g := g) (z := ⟨m,s,true⟩) (fun _ => stalled g m s e) two)
  subst s
  exact ⟨Nat.le_refl m,⟨fun _ => rfl,fun _ => rfl⟩⟩

theorem exact_test (retain : ∀ i, g i ≤ i) (z : Pair) :
    (Future g z 2 ↔ Normal z) ∧ ((∀ n, Future g z n) ↔ Normal z) :=
  ⟨⟨short,fun h => horizon retain h 2⟩,⟨fun h => short (h 2),horizon retain⟩⟩

/-- The sign of forcing the SAME wire high reverses with context.
Past the recovery point neither setting helps. -/
theorem polarity (retain : ∀ i, g i ≤ i) (m s : Nat) :
    (Future g ⟨m,s,true⟩ 2 ↔ s = m) ∧ (Future g ⟨m,s,false⟩ 2 ↔ s < m) := by
  rw [(exact_test retain _).1,(exact_test retain _).1]
  constructor
  · refine ⟨fun h => h.2.mp rfl,?_⟩
    rintro rfl
    exact ⟨Nat.le_refl _,⟨fun _ => rfl,fun _ => rfl⟩⟩
  exact ⟨fun h => Nat.lt_of_le_of_ne h.1 (fun e => Bool.false_ne_true (h.2.mpr e)),
    fun l => ⟨Nat.le_of_lt l,⟨fun e => False.elim (Bool.false_ne_true e),
      fun e => False.elim (Nat.ne_of_lt l e)⟩⟩⟩

end UHM.InternalValue

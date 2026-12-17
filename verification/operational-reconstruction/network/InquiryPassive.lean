import InquiryWaiting
set_option autoImplicit false

/-! Adding the option to wait at the choice point preserves *every*
finite passive record, including those containing a signal. It changes
whether a signal must ever be recorded. -/
namespace OperationalNetwork.Inquiry.Waiting.Fork
open S
open OperationalNetwork.Inquiry.Occurrence (Complete)

def linger (x y : S) := Edge x y ∨ (x = choose ∧ y = choose)

theorem reach {x y} : Path linger x y ↔ Path Edge x y := by
  constructor
  · apply Path.expand
    rintro u v (e|⟨rfl,rfl⟩)
    · exact .single e
    exact .nil
  exact Path.expand (fun _ _ e => .single (.inl e))

theorem permits {x f} (h : Complete Edge x f) : Complete linger x f := by
  refine ⟨h.1,fun i => ?_⟩
  rcases h.2 i with e|⟨dead,eq⟩
  · exact .inl (.inl e)
  refine .inr ⟨?_,eq⟩
  rintro y (e|⟨start,_⟩)
  · exact dead y e
  exact dead (hold 0) (start.symm ▸ Edge.select 0)

private theorem beyond {x f} (h : Complete linger x f) (start : x ≠ choose) :
    Complete Edge x f := by
  have away (i : Nat) : f i ≠ choose := by
    induction i with
    | zero => rwa [h.1]
    | succ i ih =>
      rcases h.2 i with (e|⟨eq,_⟩)|⟨_,eq⟩
      · have dest {u v : S} (g : Edge u v) : v ≠ choose := by cases g <;> exact nofun
        exact dest e
      · exact False.elim (ih eq)
      rwa [eq]
  refine ⟨h.1,fun i => ?_⟩
  rcases h.2 i with (e|⟨eq,_⟩)|⟨dead,eq⟩
  · exact .inl e
  · exact False.elim (away i eq)
  exact .inr ⟨fun y e => dead y (.inl e),eq⟩

private theorem first_choice {f} (h : Complete Edge choose f) : ∃ k, f 1 = hold k := by
  have edge := h.2 0
  rw [h.1] at edge
  rcases edge with e|⟨dead,_⟩
  · have dest {v} (g : Edge choose v) : ∃ k, v = hold k := by cases g; exact ⟨_,rfl⟩
    exact dest e
  exact False.elim (dead _ (.select 0))

/-- Postponing the observable trace by one tick is possible by
lengthening the initial choice, without adding any real wait edge. -/
theorem postpone {f} (h : Complete Edge choose f) :
    ∃ g, Complete Edge choose g ∧ ∀ i, read (g (i+1)) = read (f i) := by
  obtain ⟨k,first⟩ := first_choice h
  let g : Nat → S
    | 0 => choose
    | 1 => hold (k+1)
    | i+2 => f (i+1)
  refine ⟨g,⟨rfl,?_⟩,?_⟩
  · rintro (_|(_|i))
    · exact .inl (.select _)
    · change Padded Edge (hold (k+1)) (f 1)
      rw [first]; exact .inl (.count _)
    exact h.2 (i+1)
  rintro (_|i)
  · rw [h.1]; rfl
  rfl

theorem match_prefix (n : Nat) (f : Nat → S) (run : Complete linger choose f) :
    ∃ g, Complete Edge choose g ∧ ∀ i, i ≤ n → read (g i) = read (f i) := by
  induction n generalizing f with
  | zero =>
    obtain ⟨g,h⟩ := possible choose
    exact ⟨g,h,fun i le => by rw [Nat.eq_zero_of_le_zero le,h.1,run.1]⟩
  | succ n ih =>
    let t := fun i => f (i+1)
    have h : Complete linger (f 1) t := ⟨rfl,fun i => run.2 (i+1)⟩
    have e := run.2 0
    rw [run.1] at e
    rcases e with (go|⟨_,stay⟩)|⟨dead,_⟩
    · have diff : f 1 ≠ choose := by
        intro eq
        rw [eq] at go
        cases go
      have tail := beyond h diff
      refine ⟨f,⟨run.1,?_⟩,fun _ _ => rfl⟩
      rintro (_|i)
      · rw [run.1]; exact .inl go
      exact tail.2 i
    · rw [stay] at h
      obtain ⟨g,hg,agree⟩ := ih t h
      obtain ⟨z,hz,after⟩ := postpone hg
      refine ⟨z,hz,?_⟩
      rintro (_|i) le
      · rw [hz.1,run.1]
      exact (after i).trans (agree i (Nat.le_of_succ_le_succ le))
    exact False.elim (dead _ (.inl (.select 0)))

def prefixOf (G : S → S → Prop) (n : Nat) (record : Nat → Bool) :=
  ∃ f, Complete G choose f ∧ ∀ i, i ≤ n → read (f i) = record i

theorem same_evidence (n : Nat) (record : Nat → Bool) :
    prefixOf Edge n record ↔ prefixOf linger n record := by
  constructor
  · rintro ⟨f,h,ok⟩
    exact ⟨f,permits h,ok⟩
  rintro ⟨f,h,ok⟩
  obtain ⟨g,hg,matchIt⟩ := match_prefix n f h
  exact ⟨g,hg,fun i le => (matchIt i le).trans (ok i le)⟩

theorem contrast :
    (∀ f, Complete Edge choose f → ∃ i, read (f i) ≠ read choose) ∧
    (∃ f, Complete linger choose f ∧ ∀ i, read (f i) = read choose) :=
  ⟨ends_visible terminates,fun _ => choose,⟨rfl,fun _ => .inl (.inr ⟨rfl,rfl⟩)⟩,fun _ => rfl⟩

/-- No exact predictor of inevitability can depend only on the entire
language of possible finite readings from this preparation. -/
theorem not_identifiable
    (predict : (Nat → (Nat → Bool) → Prop) → Prop) :
    ¬ ∀ G, predict (prefixOf G) ↔ ∀ f, Complete G choose f → ∃ i, read (f i) ≠ read choose := by
  intro exactness
  have eq : prefixOf Edge = prefixOf linger := funext fun n => funext fun r => propext (same_evidence n r)
  have predicted := (exactness Edge).mpr contrast.1
  rw [eq] at predicted
  obtain ⟨f,h,quiet⟩ := contrast.2
  obtain ⟨i,ne⟩ := (exactness linger).mp predicted f h
  exact ne (quiet i)

end OperationalNetwork.Inquiry.Waiting.Fork

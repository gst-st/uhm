import ActicaPriorityCycle
set_option autoImplicit false

namespace UHM.Priority

/-- The two incident contacts are not identified. -/
def seed (i : Bool) : Frame :=
  if i then ⟨0,1,0⟩ else ⟨0,0,1⟩

theorem incident (i : Bool) :
    ContactCuts.Path (fun a b => b ≤ a) 0 0 1 (seed i).x (seed i).y ∧
    prepared (seed i) i ∧ probe (seed i).x (seed i).y = (1,1) := by
  cases i
  · exact ⟨.right .start (Nat.le_refl 0),⟨rfl,by decide,by decide⟩,rfl⟩
  exact ⟨.left .start (Nat.le_refl 0),⟨rfl,by decide,by decide⟩,rfl⟩

def neutral (w : Bool → Bool) := ∀ i, w (!i) = !(w i)

theorem dichotomy (w : Bool → Bool) :
    neutral w ↔ (∀ i, w i = i) ∨ (∀ i, w i = !i) := by
  constructor
  · intro h
    have s : w false = !(w true) := h true
    cases e : w true
    · right
      rw [e] at s
      intro i
      cases i
      · exact s
      exact e
    left
    rw [e] at s
    intro i
    cases i
    · exact s
    exact e
  rintro (h|h) i <;> rw [h,h]

/-- A deterministic single destination cannot send an output to
another name equivariantly once there is a third name. -/
def transpose {I : Type} [DecidableEq I] (a b i : I) :=
  if i = a then b else if i = b then a else i

theorem rigidity {I : Type} [DecidableEq I] (w : I → I)
    (third : ∀ a b : I, a ≠ b → ∃ c, c ≠ a ∧ c ≠ b)
    (anon : ∀ a b i, w (transpose a b i) = transpose a b (w i)) (i : I) :
    w i = i := by
  by_cases same : w i = i
  · exact same
  obtain ⟨c,u,v⟩ := third (w i) i same
  have h := anon (w i) c i
  simp only [transpose,ite_eq_right (Ne.symm same),ite_eq_right (Ne.symm v),ite_true] at h
  exact False.elim (u h.symm)

theorem complement {w : Bool → Bool} (h : neutral w) (n : Nat) (i : Bool) :
    Nat.repeat w n (!i) = !(Nat.repeat w n i) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change w (Nat.repeat w n (!i)) = !(w _)
    rw [ih,h]

variable {g : Nat → Nat} {w : Bool → Bool}

/-- One history admits a decoder with no feedback at all. -/
theorem replay (low : ∀ m, g m ≤ m) (w : Bool → Bool) (i : Bool) (n : Nat) :
    let u := Nat.repeat (turn g w) n (seed i)
    u.level = n ∧ choice u = some (Nat.repeat w u.level i) := by
  have h := trajectory low w (incident i).2.1 n
  have eq : (Nat.repeat (turn g w) n (seed i)).level = n := by
    rw [h.1,show (seed i).level = 0 by cases i <;> rfl,Nat.zero_add]
  exact ⟨eq, by rw [eq]; exact h.2.1⟩

/-- Same pair, same elapsed number of releases. The distinction
survives every return exactly for the two bijections. -/
theorem identifiable (low : ∀ m, g m ≤ m) :
    neutral w ↔ ∀ n, ¬ ∃ d : Nat → Option Bool, ∀ i,
      let u := Nat.repeat (turn g w) n (seed i)
      d u.level = choice u := by
  constructor
  · rintro h n ⟨d,fit⟩
    have f (i : Bool) : d n = some (Nat.repeat w n i) := by
      have hi := fit i
      have e := replay low w i n
      dsimp only at hi
      rw [e.2,e.1] at hi
      exact hi
    have eq := Option.some.inj ((f (!true)).symm.trans (f true))
    rw [complement h] at eq
    cases s : Nat.repeat w n true <;> rw [s] at eq <;> contradiction
  intro obs i
  have ne : w (!i) ≠ w i := by
    intro eq
    apply obs 1
    refine ⟨fun _ => some (w i),fun k => ?_⟩
    have e := replay low w k 1
    dsimp only
    rw [e.2,e.1]
    change some (w i) = some (w k)
    cases i <;> cases k <;> first | rfl | exact congrArg some eq.symm
  cases a : w (!i) <;> cases b : w i <;> rw [a,b] at ne <;> first | rfl | exact False.elim (ne rfl)

end UHM.Priority

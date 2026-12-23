import ActicaAccumulationEntry
set_option autoImplicit false

/-! Scan the question orbit with one end of a new record fixed.
The resulting action is a power of the doubled question step. -/
namespace UHM.Accumulation
open ContactTransport ContactLearning ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {a b t : X} {d : X × X}

def stride (L : X → X → X) (d : X × X) (t : X) (i : Nat) : X × X :=
  (t,run L d t i)

theorem track [DecidableEq X] (e : Encounter L a b) (g : OrbitSupport.Chain L a b)
    (span : e.frame.Spans a) (d : X × X) (t x : X) (n : Nat) :
    effect L (stride L d t n) x = run L (stride L d t 1) x n := by
  induction n with
  | zero => exact g.twice _ _
  | succ n ih =>
    let y := run L d t n
    change L (effect L d y) (L t x) =
      effect L (t,effect L d t) (run L (stride L d t 1) x n)
    rw [← ih,doubling e g.faithful span d t,← doubling e g.faithful span d y]
    change _ = L (effect L d y) (L y (L y (L t x)))
    rw [g.twice]

/-- A finite budget permits an inconclusive answer. The zero step
would hide every nontrivial solution and is never tested. -/
def earliest (f : Nat → Bool) : Nat → Option Nat
  | 0 => none
  | n+1 => match earliest f n with
    | some i => some i
    | none => if f (n+1) then some (n+1) else none

theorem firstResult (f : Nat → Bool) (n : Nat) :
    match earliest f n with
    | none => ∀ j, 0 < j → j ≤ n → f j = false
    | some i => 0 < i ∧ i ≤ n ∧ f i = true ∧ ∀ j, 0 < j → j < i → f j = false := by
  induction n with
  | zero => exact fun _ _ _ => by omega
  | succ n ih =>
    rw [earliest]
    cases eq : earliest f n with
    | some i =>
      rw [eq] at ih
      exact ⟨ih.1,Nat.le.step ih.2.1,ih.2.2⟩
    | none =>
      rw [eq] at ih
      change ∀ j, 0 < j → j ≤ n → f j = false at ih
      by_cases yes : f (n+1) = true
      · simp only [yes,ite_true]
        exact ⟨by omega,Nat.le_refl _,True.intro,fun j pos lt => ih j pos (by omega)⟩
      simp only [ite_eq_right yes]
      intro j pos bound
      by_cases eq : j = n+1
      · subst j
        exact Bool.eq_false_iff.mpr yes
      exact ih j pos (by omega)

theorem captures (h : Flat L) (o : Odd L) (v : Visits L d t)
    {ps : Path X} {q : X × X} {i : Nat} (pos : 0 < i)
    (step : ∀ x, effect L q x = run L d x i)
    (minimal : ∀ j, 0 < j → j < i → ¬ Accessible L t ps (run L d t j))
    (present : Accessible L t ps (run L d t i)) :
    Simulates L ps [q] ∧ Simulates L [q] ps := by
  have recover (n : Nat) (ok : Accessible L t ps (run L d t n)) :
      Accessible L t [q] (run L d t n) := by
    induction n using Nat.strongRecOn with
    | ind n ih =>
      by_cases z : n = 0
      · subst n
        exact root _ _
      have ge : i ≤ n := Nat.le_of_not_gt fun lt => minimal n (by omega) lt ok
      have decomp : run L d t n = effect L q (run L d t (n-i)) := by
        rw [step,← later,Nat.sub_add_cancel ge]
      rw [decomp] at ok ⊢
      have here := (synthesizes h v (ps := ps) (p := q)).mp (by rw [step]; exact present)
      obtain ⟨w,m,e⟩ := here
      have reduce : Accessible L t ps (run L d t (n-i)) := by
        obtain ⟨k,per⟩ := o w
        have next := power m ok (2*k)
        rw [← e] at next
        have rep (j : Nat) (u : X) : Nat.repeat (play L w) j (play L w u) =
            Nat.repeat (play L w) (j+1) u := by
          induction j with
          | zero => rfl
          | succ j ih => exact congrArg (play L w) ih
        rwa [rep,per] at next
      exact add List.mem_cons_self (ih (n-i) (by omega) reduce)
  constructor
  · intro w m
    obtain ⟨n,eq⟩ := v (play L w t)
    have found := recover n (by rw [eq];exact ⟨w,m,rfl⟩)
    rw [eq] at found
    obtain ⟨u,ok,same⟩ := found
    exact ⟨u,ok,(oneWitness h v u w).mp same⟩
  intro w m
  have eq := (synthesizes h v (ps := ps) (p := q)).mp (by rw [step]; exact present)
  exact substitute q eq (fun p hp => List.mem_cons.mpr (.inl (List.mem_singleton.mp (m p hp))))

end UHM.Accumulation

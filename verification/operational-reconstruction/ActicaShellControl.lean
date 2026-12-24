import ActicaFibreCost
set_option autoImplicit false

/-! A is one sector of fixed total energy. An edge requires a command
that exchanges its two ends and fixes every other state in the sector.
A single word of commands must work on all specified initial states. -/
namespace UHM.ShellControl
open FibreCost

variable {A C I : Type} {step : C → A → A}

def run (step : C → A → A) (w : List C) (x : A) : A :=
  w.foldl (fun y c => step c y) x

theorem append (step : C → A → A) (u v : List C) (x : A) :
    run step (u ++ v) x = run step v (run step u x) :=
  List.foldl_append

theorem injective (rev : ∀ c, Function.Injective (step c)) (w : List C) :
    Function.Injective (run step w) := by
  induction w with
  | nil => exact fun _ _ eq => eq
  | cons c w ih => exact ih.comp (rev c)

variable [DecidableEq A] {a b d : A}

def Edge (step : C → A → A) (a b : A) : Prop :=
  ∃ c, ∀ x, step c x = exchange a b x

theorem Edge.symm (e : Edge step a b) : Edge step b a := by
  obtain ⟨c,h⟩ := e
  refine ⟨c,fun x => ?_⟩
  rw [h]
  by_cases eq : x = a
  · subst x
    by_cases ab : a = b <;> simp [exchange,ab]
  simp [exchange,eq]

inductive Path (step : C → A → A) (a : A) : A → Prop where
  | refl : Path step a a
  | snoc {b d : A} : Path step a b → Edge step b d → Path step a d

def Connected (step : C → A → A) : Prop := ∀ a b, Path step a b

private theorem idle (a x : A) : x = exchange a a x := by
  by_cases h : x = a <;> simp [exchange,h]

private theorem conjugate (ab : a ≠ b) (ad : a ≠ d) (bd : b ≠ d) (x : A) :
    exchange b d (exchange a b (exchange b d x)) = exchange a d x := by
  by_cases xa : x = a
  · subst x
    simp [exchange,ab,ad]
  by_cases xb : x = b
  · subst x
    simp [exchange,Ne.symm ad,Ne.symm bd,xa,bd]
  by_cases xd : x = d
  · subst x
    simp [exchange,xa,xb,Ne.symm ab,ab,ad]
  simp [exchange,xa,xb,xd]

/-- Conjugate the previous endpoint exchange by the last command.
Repeated vertices and self-loops need no assumption of a simple path. -/
theorem along (p : Path step a b) :
    ∃ w, ∀ x, run step w x = exchange a b x := by
  induction p with
  | refl => exact ⟨[],idle a⟩
  | @snoc b d _ edge ih =>
    obtain ⟨c,hc⟩ := edge
    obtain ⟨w,hw⟩ := ih
    by_cases ab : a = b
    · subst b
      exact ⟨[c],hc⟩
    by_cases ad : a = d
    · subst d
      exact ⟨[],idle a⟩
    by_cases bd : b = d
    · subst d
      exact ⟨w,hw⟩
    refine ⟨c :: (w ++ [c]),fun x => ?_⟩
    change run step (w ++ [c]) (step c x) = _
    rw [append,hw,hc]
    exact (hc _).trans (conjugate ab ad bd x)

theorem swap (conn : Connected step) (a b : A) :
    ∃ w, ∀ x, run step w x = exchange a b x :=
  along (conn a b)

/-- Each insertion in the finite completion acts on the current image
of the new input, after executing all earlier insertions. -/
theorem compile (conn : Connected step) (s t : I → A) (xs : List I) :
    ∃ w, ∀ x, run step w x = (complete s t xs).run x := by
  induction xs with
  | nil => exact ⟨[],fun _ => rfl⟩
  | cons i xs ih =>
    obtain ⟨u,hu⟩ := ih
    obtain ⟨v,hv⟩ := swap conn ((complete s t xs).run (s i)) (t i)
    refine ⟨u ++ v,fun x => ?_⟩
    rw [append,hu,hv]
    rfl

theorem encode (conn : Connected step) (s t : I → A)
    (hs : Function.Injective s) (ht : Function.Injective t)
    {xs : List I} (once : xs.Nodup) :
    ∃ w, Function.Injective (run step w) ∧ ∀ i ∈ xs, run step w (s i) = t i := by
  obtain ⟨w,hw⟩ := compile conn s t xs
  refine ⟨w,?_,fun i mem => (hw _).trans (completed s t hs ht once i mem)⟩
  intro x y eq
  rw [hw,hw] at eq
  exact (complete s t xs).injective eq

end UHM.ShellControl

import Std
set_option autoImplicit false

/-! Orientation at a specified origin. A reversible autonomous law pairs
centred histories. Weights at the origin and any later selection of trials
are independent inputs. All comparisons use unnormalised integer counts. -/
namespace UHM.OrientationBias

variable {X O : Type}

structure Motion (X : Type) where
  step : X → X
  back : X → X
  turn : X → X
  undo : ∀ x, back (step x) = x
  invol : ∀ x, turn (turn x) = x
  flip : ∀ x, turn (step x) = back (turn x)

variable (D : Motion X)

theorem flipBack (x : X) : D.turn (D.back x) = D.step (D.turn x) := by
  rw [← D.invol (D.step (D.turn x)), D.flip, D.invol]

theorem redo (x : X) : D.step (D.back x) = x := by
  rw [← D.invol (D.step (D.back x)), D.flip, flipBack D x, D.undo, D.invol]

theorem flipIterate (n : Nat) (x : X) :
    D.turn (Nat.repeat D.step n x) = Nat.repeat D.back n (D.turn x) ∧
    D.turn (Nat.repeat D.back n x) = Nat.repeat D.step n (D.turn x) := by
  induction n with
  | zero => exact ⟨rfl, rfl⟩
  | succ n ih => simp only [Nat.repeat, D.flip, flipBack, ih.1, ih.2, and_self]

/-- One observation at each time from -n through +n, including the origin once. -/
def trace (o : X → O) : Nat → X → List O
  | 0, x => [o x]
  | n+1, x => o (Nat.repeat D.back (n+1) x) ::
      (trace o n x ++ [o (Nat.repeat D.step (n+1) x)])

theorem traceTurn (o : X → O) (even : ∀ x, o (D.turn x) = o x) (n : Nat) (x : X) :
    trace D o n (D.turn x) = (trace D o n x).reverse := by
  induction n with
  | zero => simp [trace, even]
  | succ n ih =>
    rw [trace, trace, ← (flipIterate D (n+1) x).1, ← (flipIterate D (n+1) x).2,
      even, even, ih]
    simp

variable {xs : List X} {θ : X → X}

/-- The catalogue may have repetitions but must contain both partners with
equal multiplicity. Unequal preparation probabilities enter via w. -/
def Closed (xs : List X) (θ : X → X) : Prop := (xs.map θ).Perm xs

def restrict (w : X → Nat) (keep : X → Bool) (x : X) : Nat :=
  if keep x then w x else 0

def mass (xs : List X) (w : X → Nat) (event : X → Bool) : Nat :=
  (xs.map (restrict w event)).sum

/-- Natural subtraction takes the positive part. -/
def surplus (xs : List X) (θ : X → X) (w : X → Nat) : Nat :=
  (xs.map fun x => w x - w (θ x)).sum

def gap (a b : Nat) := (a - b) + (b - a)

private theorem reindex (closed : Closed xs θ) (f : X → Nat) :
    (xs.map fun x => f (θ x)).sum = (xs.map f).sum := by
  simpa only [List.map_map, Function.comp_def] using (List.Perm.map f closed).sum_nat

private theorem addSum (xs : List X) (f g : X → Nat) :
    (xs.map fun x => f x + g x).sum = (xs.map f).sum + (xs.map g).sum := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.map_cons, List.sum_cons, ih]; omega

theorem twiceSurplus (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x) (w : X → Nat) :
    (xs.map fun x => gap (w x) (w (θ x))).sum = 2 * surplus xs θ w := by
  have h := reindex closed (fun x => w x - w (θ x))
  simp only [inv] at h
  unfold gap surplus
  rw [addSum xs (fun x => w x - w (θ x)) (fun x => w (θ x) - w x), h]
  omega

theorem surplusZero (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x) (w : X → Nat) :
    surplus xs θ w = 0 ↔ ∀ x ∈ xs, w (θ x) = w x := by
  have h := twiceSurplus closed inv w
  have z : (xs.map fun x => gap (w x) (w (θ x))).sum = 0 ↔
      ∀ x ∈ xs, w (θ x) = w x := by
    clear closed h
    induction xs with
    | nil => simp
    | cons x xs ih =>
      rw [List.map_cons, List.sum_cons, Nat.add_eq_zero_iff, ih, List.forall_mem_cons]
      have eq : gap (w x) (w (θ x)) = 0 ↔ w (θ x) = w x := by
        rw [gap, Nat.add_eq_zero_iff, Nat.sub_eq_zero_iff_le, Nat.sub_eq_zero_iff_le]
        exact ⟨fun h => Nat.le_antisymm h.2 h.1,
          fun h => ⟨Nat.le_of_eq h.symm, Nat.le_of_eq h⟩⟩
      rw [eq]
  rw [← z, h]
  simp [Nat.mul_eq_zero]

private theorem reflectMass (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x)
    (w : X → Nat) (event : X → Bool) :
    mass xs w (event ∘ θ) = mass xs (w ∘ θ) event := by
  have h := (reindex closed (restrict w (event ∘ θ))).symm
  unfold mass restrict
  unfold restrict at h
  simpa only [Function.comp_def, inv] using h

private theorem oneSide (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x)
    (w : X → Nat) (event : X → Bool) :
    mass xs w event ≤ mass xs w (event ∘ θ) + surplus xs θ w := by
  rw [reflectMass closed inv]
  clear closed
  unfold mass surplus
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons]
    cases h : event x <;> simp only [restrict, h, Function.comp_def, Bool.false_eq_true,
      ↓reduceIte] at ih ⊢ <;> omega

theorem eventBound (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x)
    (w : X → Nat) (event : X → Bool) :
    gap (mass xs w event) (mass xs w (event ∘ θ)) ≤ surplus xs θ w := by
  have h := oneSide closed inv w event
  have k := oneSide closed inv w (event ∘ θ)
  simp only [Function.comp_def, inv] at k
  change mass xs w (event ∘ θ) ≤ mass xs w event + surplus xs θ w at k
  unfold gap
  omega

/-- Attainment for unrestricted microscopic tests. Such a sign test need
not be implementable from the observed word. -/
theorem signSharp (closed : Closed xs θ) (inv : ∀ x, θ (θ x) = x) (w : X → Nat) :
    let event := fun x => decide (w (θ x) < w x)
    mass xs w event = mass xs w (event ∘ θ) + surplus xs θ w := by
  dsimp only
  rw [reflectMass closed inv]
  clear closed
  unfold mass surplus
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    simp only [restrict, decide_eq_true_eq, Function.comp_def]
    split <;> omega

/-- Exact effect of arbitrary selection. One contribution comes from
the preparation on jointly retained pairs, the other from retained
trials whose partner the selector discarded. -/
theorem selectionSplit (xs : List X) (inv : ∀ x, θ (θ x) = x)
    (w : X → Nat) (keep : X → Bool) :
    surplus xs θ (restrict w keep) =
      surplus xs θ (restrict w (fun x => keep x && keep (θ x))) +
      mass xs w (fun x => keep x && !keep (θ x)) := by
  unfold surplus mass
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    cases a : keep x <;> cases b : keep (θ x) <;>
      simp [restrict, inv, a, b, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm]

theorem restrictBound (xs : List X) (w : X → Nat) (keep : X → Bool)
    (neutral : ∀ x, keep (θ x) = keep x) :
    surplus xs θ (restrict w keep) ≤ surplus xs θ w := by
  unfold surplus
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons]
    apply Nat.add_le_add _ ih
    cases a : keep x <;> simp [restrict, neutral, a]

theorem traceBound (closed : Closed xs D.turn) (o : X → O)
    (even : ∀ x, o (D.turn x) = o x) (n : Nat) (w : X → Nat)
    (keep : X → Bool) (event : List O → Bool) :
    gap (mass xs (restrict w keep) (event ∘ trace D o n))
        (mass xs (restrict w keep) (event ∘ List.reverse ∘ trace D o n)) ≤
      surplus xs D.turn (restrict w keep) := by
  simpa only [Function.comp_def, traceTurn D o even] using
    eventBound closed D.invol (restrict w keep) (event ∘ trace D o n)

theorem noBias (closed : Closed xs D.turn) (o : X → O)
    (even : ∀ x, o (D.turn x) = o x) (n : Nat)
    (w : X → Nat) (balanced : ∀ x ∈ xs, w (D.turn x) = w x)
    (keep : X → Bool) (neutral : ∀ x, keep (D.turn x) = keep x)
    (event : List O → Bool) :
    mass xs (restrict w keep) (event ∘ trace D o n) =
    mass xs (restrict w keep) (event ∘ List.reverse ∘ trace D o n) := by
  have h := Nat.le_trans (traceBound D closed o even n w keep event)
    (restrictBound xs w keep neutral)
  rw [(surplusZero closed D.invol w).mpr balanced] at h
  unfold gap at h
  omega

/-- A conserved observable hides every preparation asymmetry at every
radius, even if different starting states have different readings. -/
theorem conservedBlind (o : X → O) (same : ∀ x, o (D.step x) = o x) (n : Nat)
    (xs : List X) (w : X → Nat) (event : List O → Bool) :
    mass xs w (event ∘ trace D o n) =
    mass xs w (event ∘ List.reverse ∘ trace D o n) := by
  have back (x : X) : o (D.back x) = o x := (same (D.back x)).symm.trans
    (congrArg o (redo D x))
  have stays (f : X → X) (h : ∀ y, o (f y) = o y) (x : X) (k : Nat) :
      o (Nat.repeat f k x) = o x := by
    induction k with
    | zero => rfl
    | succ k ih => exact (h _).trans ih
  unfold mass
  apply congrArg List.sum
  apply List.map_congr_left
  intro x _
  have pal : (trace D o n x).reverse = trace D o n x := by
    induction n with
    | zero => simp [trace]
    | succ n ih =>
      rw [trace, stays _ back, stays _ same]
      simp [ih]
  simp only [restrict, Function.comp_apply, pal]

section Three

/-- A single three-cycle, reflected about its marked point. -/
def circle : Motion (Fin 3) where
  step x := x + 1
  back x := x + 2
  turn x := 0 - x
  undo := by decide
  invol := by decide
  flip := by decide

def mark (x : Fin 3) : Bool := decide (x = 0)

theorem circleValid : Closed [0,1,2] circle.turn ∧ ∀ x, mark (circle.turn x) = mark x :=
  ⟨List.Perm.cons 0 (List.Perm.swap 1 2 []), by decide⟩

/-- The same visible event at radius one attains the bound for all
preparations, including effective weights after selection. -/
theorem circleSharp (w : Fin 3 → Nat) :
    let test := fun s : List Bool => s.headD false
    let read := trace circle mark 1
    mass [0,1,2] w (test ∘ read) = w 1 ∧
    mass [0,1,2] w (test ∘ List.reverse ∘ read) = w 2 ∧
    gap (w 1) (w 2) = surplus [0,1,2] circle.turn w := by
  change 0 + (w 1 + (0 + 0)) = w 1 ∧ 0 + (0 + (w 2 + 0)) = w 2 ∧
    gap (w 1) (w 2) = w 0 - w 0 + (w 1 - w 2 + (w 2 - w 1 + 0))
  simp [gap]

/-- A neutral selector can magnify a gap of 1/(k+1) to 1. In contrast,
on a uniform preparation, a directional selector alone can create it. -/
theorem circleSelection (k : Nat) :
    let w := fun x : Fin 3 => if x = 0 then k else if x = 1 then 1 else 0
    let keep := fun x : Fin 3 => !mark x
    let pick := fun x : Fin 3 => decide (x = 1)
    (∀ x, keep (circle.turn x) = keep x) ∧
    mass [0,1,2] w (fun _ => true) = k + 1 ∧ surplus [0,1,2] circle.turn w = 1 ∧
    mass [0,1,2] w keep = 1 ∧ restrict w keep = restrict (fun _ => 1) pick ∧
    surplus [0,1,2] circle.turn (restrict w keep) = 1 ∧
    surplus [0,1,2] circle.turn (fun _ => 1) = 0 := by
  dsimp only
  refine ⟨by decide, rfl, ?_, rfl, ?_, rfl, rfl⟩
  · change k - k + 1 = 1
    omega
  · funext x
    revert x
    simp only [Fin.forall_fin_succ]
    exact ⟨rfl, rfl, rfl, fun i => Fin.elim0 i⟩

end Three

end UHM.OrientationBias

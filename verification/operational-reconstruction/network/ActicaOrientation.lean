import ActicaAutonomy
set_option autoImplicit false

/-! Clearing a cell and having a successful experiment do not ensure
that a controller can select the experiment equivariantly. The census
is available to the proof. Its enumeration order is not a sensor. -/
namespace OperationalNetwork.Actica.Orientation
open SingleRun.Inquiry Autonomy

abbrev A := Fin 4

def G : Arena A where
  names := List.finRange 4
  full := List.mem_finRange
  e := 0
  mul := (· + ·)
  left := by decide
  right := by decide
  assoc := by decide
  access := by decide

def lamp (x : A) := decide (x = 0)
def flip (x : A) : A := 0 - x

theorem symmetry : (∀ x, flip (flip x) = x) ∧ (∀ x, lamp (flip x) = lamp x) ∧
    (∀ x y, flip (G.mul x y) = G.mul (flip x) (flip y)) := by decide

theorem reset : ∀ x, step G none (step G none x) = G.e := by decide

/-- The hidden contrast is a genuine contrast of future tests. -/
theorem contexts (x y : A) : Same G lamp x y ↔ x = y := by
  constructor
  · intro h
    have test := Feedback.forget h (flip x)
    exact (by decide : ∀ u v, lamp (G.mul (flip u) u) = lamp (G.mul (flip u) v) →
      u = v) x y test
  rintro rfl
  exact (Feedback.equivalence Trial.eqv).refl _

theorem act (a : Option A) (x : A) :
    step G (a.map flip) (flip x) = flip (step G a x) := by
  cases a <;> exact (symmetry.2.2 _ _).symm

/-- The memory may include an unbounded transcript, a clock, or the
whole evolving wiring. Only the lamp and this memory enter the update.
The involution on memory need not fix all possible initializations. -/
structure Controller (M : Type) where
  turn : M → M
  twice : ∀ m, turn (turn m) = m
  issue : M → Bool → Option A
  store : M → Bool → M
  commands : ∀ m b, issue (turn m) b = (issue m b).map flip
  writes : ∀ m b, store (turn m) b = turn (store m b)

variable {M : Type} (C : Controller M)

def tick (s : M × A) : M × A :=
  (C.store s.1 (lamp s.2),step G (C.issue s.1 (lamp s.2)) s.2)

def visible (m : M) (x : A) (n : Nat) :=
  let s := run (tick C) n (m,x)
  (s.1,lamp s.2)

theorem paired (m : M) (fixed : C.turn m = m) (x : A) (n : Nat) :
    let s := run (tick C) n (m,x)
    C.turn s.1 = s.1 ∧ run (tick C) n (m,flip x) = (s.1,flip s.2) := by
  induction n generalizing m x with
  | zero => exact ⟨fixed,rfl⟩
  | succ n ih =>
    have cmd := C.commands m (lamp x)
    have wr := C.writes m (lamp x)
    rw [fixed] at cmd wr
    have move : tick C (m,flip x) =
        (C.store m (lamp x),flip (step G (C.issue m (lamp x)) x)) := by
      simp only [tick,symmetry.2.1]
      exact congrArg (Prod.mk _) ((congrArg (fun a => step G a (flip x)) cmd).trans (act _ _))
    rw [run,run,move]
    exact ih _ wr.symm _

/-- Equal entire streams rule out even a decoder with access to the
whole future. No stopping rule based on visible data can help. -/
theorem obstruction (m : M) (fixed : C.turn m = m) :
    ¬ Same G lamp 1 3 ∧ visible C m 1 = visible C m 3 := by
  refine ⟨fun h => (by decide : (1 : A) ≠ 3) ((contexts _ _).mp h),?_⟩
  funext n
  change visible C m 1 n = visible C m (flip 1) n
  simp only [visible,(paired C m fixed 1 n).2,symmetry.2.1]

/-- A mark supplies one command. The four pre-action readings are
written in order. Once the buffer is full the controller issues idle. -/
abbrev Buffer := A × List Bool

def scan : Controller Buffer where
  turn s := (flip s.1,s.2)
  twice s := Prod.ext (symmetry.1 s.1) rfl
  issue s _ := some (if s.2.length < 4 then s.1 else G.e)
  store s b := (s.1,if s.2.length < 4 then s.2 ++ [b] else s.2)
  commands s _ := by dsimp only; split <;> rfl
  writes _ _ := rfl

def decode (s : Buffer) : Option A :=
  match s.2 with
  | [true,false,false,false] => some 0
  | [false,true,false,false] => some (flip s.1)
  | [false,false,true,false] => some (G.mul s.1 s.1)
  | [false,false,false,true] => some s.1
  | _ => none

theorem readFlip (s : Buffer) : decode (scan.turn s) = (decode s).map flip := by
  obtain ⟨a,l⟩ := s
  change decode (flip a,l) = (decode (a,l)).map flip
  simp only [decode]
  split <;> revert a <;> decide

private theorem fourth : ∀ a x : A, a = 1 ∨ a = 3 →
    let s := run (tick scan) 4 ((a,[]),x)
    tick scan s = s ∧ s.2 = x ∧ decode s.1 = some x := by decide

theorem restored (a x : A) (mark : a = 1 ∨ a = 3) (n : Nat) (late : 4 ≤ n) :
    let s := run (tick scan) n ((a,[]),x)
    s.2 = x ∧ decode s.1 = some x := by
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le late
  clear late
  rw [append]
  have stays (s : Buffer × A) (h : tick scan s = s) : run (tick scan) k s = s := by
    induction k with
    | zero => rfl
    | succ k ih => rw [run,h]; exact ih
  rw [stays _ (fourth a x mark).1]
  exact (fourth a x mark).2

/-- Marking one element suffices exactly when it breaks inversion.
Initialization and decoding also commute with inversion. The time
to restore and retain may depend on the unknown state. -/
theorem markIff (a : A) :
    (∃ (N : Type) (D : Controller N) (seed : A → N) (report : N → Option A),
      (∀ d, seed (flip d) = D.turn (seed d)) ∧
      (∀ m, report (D.turn m) = (report m).map flip) ∧
      ∀ x, ∃ k, ∀ n ≥ k, let s := run (tick D) n (seed a,x)
        s.2 = x ∧ report s.1 = some x) ↔ a = 1 ∨ a = 3 := by
  constructor
  · rintro ⟨N,D,seed,report,natural,_,ok⟩
    by_cases h : a = 1 ∨ a = 3
    · exact h
    have fixed : D.turn (seed a) = seed a := by
      rw [← natural,(by decide : ∀ d : A, ¬ (d = 1 ∨ d = 3) → flip d = d) a h]
    obtain ⟨k,p⟩ := ok 1
    obtain ⟨l,q⟩ := ok 3
    have tie := congrFun (obstruction D _ fixed).2 (k+l)
    have eq := congrArg (fun v => report v.1) tie
    exact False.elim ((by decide : some (1 : A) ≠ some 3)
      ((p _ (Nat.le_add_right ..)).2.symm.trans (eq.trans (q _ (Nat.le_add_left ..)).2)))
  exact fun h => ⟨Buffer,scan,fun d => (d,[]),decode,fun _ => rfl,readFlip,
    fun x => ⟨4,restored a x h⟩⟩

#print axioms reset
#print axioms obstruction
#print axioms restored
#print axioms markIff
end OperationalNetwork.Actica.Orientation

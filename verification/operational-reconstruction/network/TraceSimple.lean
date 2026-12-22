import Std

/-! Nonzero binary addresses, with idempotent self-action. The command
alphabet contains every address. There is no sign or zero address. -/

set_option autoImplicit false
namespace UHM.TraceSimple

abbrev Addr (k : Nat) := {x : BitVec k // x ≠ 0}

variable {k : Nat} {O : Type}

def act (a x : Addr k) : Addr k :=
  if h : a = x then x
  else ⟨a.val ^^^ x.val, fun e => h (Subtype.ext (BitVec.xor_eq_zero_iff.mp e))⟩

theorem self (x : Addr k) : act x x = x := by simp [act]

theorem off {a x : Addr k} (h : a ≠ x) : (act a x).val = a.val ^^^ x.val := by
  simp [act, h]

theorem comm (a x : Addr k) : act a x = act x a := by
  by_cases h : a = x
  · rw [h]
  exact Subtype.ext (by rw [off h, off (Ne.symm h), BitVec.xor_comm])

theorem undo (a x : Addr k) : act a (act a x) = x := by
  by_cases h : a = x
  · rw [h, self, self]
  have different : a ≠ act a x := by
    intro e
    apply x.property
    calc
      x.val = a.val ^^^ (a.val ^^^ x.val) := by
        rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]
      _ = 0 := by rw [← off h, ← e, BitVec.xor_self]; rfl
  apply Subtype.ext
  rw [off different, off h, ← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]

def run (word : List (Addr k)) (x : Addr k) : Addr k :=
  word.foldl (fun s a => act a s) x

/-- Fix the common reference d = x XOR y. Every ordered pair (u,d) with
u ≠ d can be obtained from (x,y) in one or two commands on both inputs. -/
theorem focus {x y : Addr k} (ne : x ≠ y) (u : Addr k) (away : u ≠ act x y) :
    ∃ w : List (Addr k), w.length ≤ 2 ∧ run w x = u ∧ run w y = act x y := by
  by_cases ux : u = x
  · subst u
    exact ⟨[x], by simp, self x, rfl⟩
  let a := act u x
  have ax : act a x = u := by rw [comm, show a = act u x from rfl, comm u x, undo]
  have ay : a ≠ y := by
    intro h
    exact away (ax.symm.trans ((congrArg (fun z => act z x) h).trans (comm y x)))
  have diff : u ≠ act a y := by
    intro h
    have e := congrArg (act a) (ax.trans h)
    rw [undo, undo] at e
    exact ne e
  refine ⟨[a, u], by simp, ?_, ?_⟩
  · change act u (act a x) = u
    rw [ax, self]
  · change act u (act a y) = act x y
    apply Subtype.ext
    rw [off diff, off ay, show a.val = u.val ^^^ x.val from off ux, off ne,
      BitVec.xor_assoc u.val x.val y.val, ← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]

/-- No proper nontrivial equivalence survives all left translations. -/
theorem universal {R : Addr k → Addr k → Prop} (eq : Equivalence R)
    (stable : ∀ a x y, R x y → R (act a x) (act a y))
    {x y : Addr k} (ne : x ≠ y) (h : R x y) : ∀ u v, R u v := by
  have lift (w : List (Addr k)) : ∀ i j, R i j → R (run w i) (run w j) := by
    induction w with
    | nil => exact fun _ _ e => e
    | cons a ws ih => exact fun i j e => ih _ _ (stable a i j e)
  have all (u : Addr k) : R u (act x y) := by
    by_cases hu : u = act x y
    · rw [hu]
      exact eq.refl _
    obtain ⟨w, _, left, right⟩ := focus ne u hu
    rw [← left, ← right]
    exact lift w x y h
  exact fun u v => eq.trans (all u) (eq.symm (all v))

/-- The word can depend on the pair under test. It is the same for both
preparations. The bound is independent of the address width. -/
theorem separates [DecidableEq O] (read : Addr k → O)
    (varies : ∃ i j, read i ≠ read j) {x y : Addr k} (ne : x ≠ y) :
    ∃ w : List (Addr k), w.length ≤ 2 ∧ read (run w x) ≠ read (run w y) := by
  obtain ⟨i, j, h⟩ := varies
  have diff : ∃ u, read u ≠ read (act x y) := by
    by_cases e : read i = read (act x y)
    · exact ⟨j, fun f => h (e.trans f.symm)⟩
    exact ⟨i, e⟩
  obtain ⟨u, test⟩ := diff
  obtain ⟨w, bound, left, right⟩ := focus ne u (fun e => test (congrArg read e))
  exact ⟨w, bound, by rw [left, right]; exact test⟩

/-- The high bit cannot distinguish 1 from 2 after zero or one command.
The two commands 5 then 4 leave the outcomes 4 and 3. -/
theorem sharp : ∃ (read : Addr 3 → Bool) (x y a b : Addr 3),
    read x = read y ∧ (∀ c, read (act c x) = read (act c y)) ∧
    read (run [a,b] x) ≠ read (run [a,b] y) := by
  let high (x : Addr 3) := x.val.getLsbD 2
  let one : Addr 3 := ⟨1, by decide⟩
  let two : Addr 3 := ⟨2, by decide⟩
  have single : ∀ a : BitVec 3, ∀ h : a ≠ 0,
      high (act ⟨a,h⟩ one) = high (act ⟨a,h⟩ two) := by decide
  exact ⟨high, one, two, ⟨5, by decide⟩, ⟨4, by decide⟩, by decide,
    fun c => single c.val c.property, by decide⟩

/-- Production may change the carrier and the commands. Each old command
has one executable successor command working uniformly on every input.
Only one nonconstant reading has to be preserved. -/
theorem reflect {Y C : Type} (D : Addr k → Y) (read : Addr k → O) (later : Y → O)
    (fire : C → Y → Y) (varies : ∃ i j, read i ≠ read j)
    (keep : ∀ x, later (D x) = read x)
    (transport : ∀ a, ∃ c, ∀ x, D (act a x) = fire c (D x)) :
    Function.Injective D := by
  intro x y h
  by_cases ne : x = y
  · exact ne
  have stable (a i j : Addr k) (e : D i = D j) : D (act a i) = D (act a j) := by
    obtain ⟨c, sim⟩ := transport a
    rw [sim, sim, e]
  have collapse := universal (R := fun i j => D i = D j)
    ⟨fun _ => rfl, Eq.symm, Eq.trans⟩ stable ne h
  obtain ⟨i, j, diff⟩ := varies
  exact (diff ((keep i).symm.trans ((congrArg later (collapse i j)).trans (keep j)))).elim

end UHM.TraceSimple

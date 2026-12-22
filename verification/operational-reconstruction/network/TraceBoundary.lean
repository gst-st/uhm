import Std

/-! A finite causal cut for a family of experiments. Only a source may read
the preparation. A local gate reads earlier nodes, with arity zero for a
constant. The cut need not be a time slice. -/

set_option autoImplicit false
namespace UHM.TraceBoundary

variable {X B O W : Type} {k : Nat}

inductive Gate (X B : Type) (n : Nat) where
  | input (read : X → B)
  | op (arity : Nat) (parent : Fin arity → Fin n) (combine : (Fin arity → B) → B)

structure Graph (X B : Type) where
  size : Nat
  node : (v : Fin size) → Gate X B v.val

namespace Graph

variable (g : Graph X B)

def value (v : Fin g.size) (x : X) : B :=
  match g.node v with
  | .input f => f x
  | .op _ p c => c (fun i => value (Fin.castLE (Nat.le_of_lt v.isLt) (p i)) x)
termination_by v.val
decreasing_by exact (p i).isLt

/-- An input-to-node path missing all marked ports, including both endpoints. -/
inductive Bypass (port : Fin k → Fin g.size) : Fin g.size → Prop where
  | input {v : Fin g.size} {f : X → B} :
      (∀ i, port i ≠ v) → g.node v = .input f → Bypass port v
  | step {v : Fin g.size} {n : Nat} {p : Fin n → Fin v.val} {c : (Fin n → B) → B}
      (i : Fin n) : (∀ j, port j ≠ v) → g.node v = .op n p c →
      Bypass port (Fin.castLE (Nat.le_of_lt v.isLt) (p i)) → Bypass port v

theorem agree (port : Fin k → Fin g.size) (x y : X)
    (same : ∀ i, g.value (port i) x = g.value (port i) y)
    (v : Fin g.size) (blocked : ¬ g.Bypass port v) :
    g.value v x = g.value v y := by
  by_cases hit : ∃ i, port i = v
  · obtain ⟨i, rfl⟩ := hit
    exact same i
  have miss : ∀ i, port i ≠ v := fun i e => hit ⟨i, e⟩
  rw [value, value]
  cases rule : g.node v with
  | input f => exact (blocked (.input miss rule)).elim
  | op n p c =>
    apply congrArg c
    funext i
    exact agree port x y same _ (fun path => blocked (.step i miss rule path))
termination_by v.val
decreasing_by exact (p i).isLt

end Graph

/-- One experiment. Different experiments may use different graphs and
readouts, but the physical data at their marked nodes must be the same. -/
structure Through (cut : Fin k → X → B) (answer : X → O) where
  graph : Graph X B
  port : Fin k → Fin graph.size
  data : ∀ i x, graph.value (port i) x = cut i x
  width : Nat
  out : Fin width → Fin graph.size
  blocked : ∀ i, ¬ graph.Bypass port (out i)
  read : (Fin width → B) → O
  result : ∀ x, answer x = read (fun i => graph.value (out i) x)

theorem Through.agree {cut : Fin k → X → B} {answer : X → O}
    (t : Through cut answer) (x y : X) (same : ∀ i, cut i x = cut i y) :
    answer x = answer y := by
  rw [t.result, t.result]
  apply congrArg t.read
  funext i
  refine t.graph.agree t.port x y ?_ (t.out i) (t.blocked i)
  intro j
  rw [t.data, t.data, same]

theorem determines {cut : Fin k → X → B} {probe : W → X → O}
    (graphs : ∀ w, Through cut (probe w)) :
    ∀ x y : X, (∀ i : Fin k, cut i x = cut i y) → ∀ w : W, probe w x = probe w y :=
  fun x y same w => (graphs w).agree x y same

/-- An independent second input cannot be read through the first wire. -/
theorem missingWire :
    ¬ Nonempty (Through (fun _ : Fin 1 => @Prod.fst Bool Bool) (@Prod.snd Bool Bool)) := by
  rintro ⟨t⟩
  exact Bool.false_ne_true (t.agree (false, false) (false, true) (fun _ => rfl))

/-- Even across different experiments, two copies of a single bit give at
most two profiles. Of any three preparations at least two must agree. -/
theorem copies (b : X → Bool) {probe : W → X → O}
    (graphs : ∀ w, Through (fun _ : Fin 2 => b) (probe w)) (x y z : X) :
    (∀ w, probe w x = probe w y) ∨ (∀ w, probe w x = probe w z) ∨
      (∀ w, probe w y = probe w z) := by
  have two : b x = b y ∨ b x = b z ∨ b y = b z := by
    cases b x <;> cases b y <;> cases b z <;> simp
  rcases two with h | h | h
  · exact .inl (determines graphs x y (fun _ => h))
  · exact .inr (.inl (determines graphs x z (fun _ => h)))
  · exact .inr (.inr (determines graphs y z (fun _ => h)))

end UHM.TraceBoundary

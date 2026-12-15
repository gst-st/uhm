import ActionTime
set_option autoImplicit false

/-!
A command updates a full product of independently settable readings.
No distance, ordering of the probes or neighbourhood enters the update.
An edge records a possible one-command influence in some setting. Different
edges may need different commands or incompatible intermediate settings.
-/
namespace OperationalNetwork.InferredLocality
open ActionTime

abbrev Update (I A V : Type) := A → (I → V) → I → V

variable {I A V : Type} {i j : I} {a : A} {x y : I → V}
  {f : Update I A V} {g : Source I}

def Only (i : I) (x y : I → V) : Prop := ∀ k, k ≠ i → x k = y k

def Influence (f : Update I A V) (i j : I) : Prop :=
  ∃ a x y, Only i x y ∧ f a x j ≠ f a y j

/-- Include self-dependence in the input list of a local rule. -/
def Covers (f : Update I A V) (g : Source I) : Prop :=
  ∀ i j, Influence f i j → j ∈ g i

/-- Each output uses only the command and the input coordinates
made available to it by the candidate graph. -/
def Factors (f : Update I A V) (g : Source I) : Prop :=
  ∃ rule : A → (j : I) → ({i : I // j ∈ g i} → V) → V,
    ∀ a x j, f a x j = rule a j (fun i => x i.val)

/-- The head command runs first. Both preparations receive the same word. -/
def run (f : Update I A V) : List A → (I → V) → I → V
  | [], x => x
  | a :: w, x => run f w (f a x)

variable [DecidableEq I]

def write (x : I → V) (i : I) (v : V) (k : I) : V :=
  if k = i then v else x k

theorem only_write (x : I → V) (i : I) (v : V) : Only i x (write x i v) :=
  fun _ ne => (ite_eq_right ne).symm

theorem Only.write_eq (h : Only i x y) : write x i (y i) = y := by
  funext k
  by_cases eq : k = i
  · subst k
    exact ite_eq_left rfl
  · exact (ite_eq_right eq).trans (h k eq)

theorem Factors.covers (h : Factors f g) : Covers f g := by
  obtain ⟨rule, reads⟩ := h
  rintro i j ⟨a,x,y,only,diff⟩
  by_cases edge : j ∈ g i
  · exact edge
  apply False.elim
  apply diff
  rw [reads a x j, reads a y j]
  apply congrArg (rule a j)
  funext k
  exact only k.val (fun eq => edge (eq ▸ k.property))

variable [DecidableEq V]

/-- Replace the coordinates in the list successively. A changed output
identifies a single replacement that mattered, for the same command and
at a coordinate where the original preparations differ. -/
theorem isolate (nodes : List I) (outside : ∀ k, k ∉ nodes → x k = y k)
    (diff : f a x j ≠ f a y j) :
    ∃ i, x i ≠ y i ∧ ∃ u v, Only i u v ∧ f a u j ≠ f a v j := by
  induction nodes generalizing x with
  | nil =>
    have eq : x = y := funext fun k => outside k (by simp)
    exact False.elim (diff (eq ▸ rfl))
  | cons i t ih =>
    let z := write x i (y i)
    have only : Only i x z := only_write x i _
    have same : z i = y i := ite_eq_left rfl
    by_cases step : f a x j = f a z j
    · have rest : ∀ k, k ∉ t → z k = y k := by
        intro k absent
        by_cases eq : k = i
        · subst k
          exact same
        · exact (only k eq).symm.trans (outside k (by simp [eq, absent]))
      obtain ⟨k, changed, hit⟩ := ih rest (fun e => diff (step.trans e))
      have ne : k ≠ i := fun e => changed (e ▸ same)
      exact ⟨k, fun e => changed ((only k ne).symm.trans e), hit⟩
    · refine ⟨i, ?_, x, z, only, step⟩
      intro eq
      have xz : x = z := by
        funext k
        by_cases e : k = i
        · subst k
          exact eq.trans same.symm
        · exact only k e
      exact step (xz ▸ rfl)

/-- A fixed filler for missing inputs constructs the local rule. Its
value cannot affect a covered output. No finiteness of A or V is needed. -/
theorem factors_iff (nodes : List I) (all : ∀ i, i ∈ nodes) (base : V)
    (f : Update I A V) (g : Source I) : Factors f g ↔ Covers f g := by
  refine ⟨Factors.covers, fun cover => ?_⟩
  let fill (j : I) (z : {i : I // j ∈ g i} → V) (i : I) : V :=
    if e : j ∈ g i then z ⟨i,e⟩ else base
  refine ⟨fun a j z => f a (fill j z) j, ?_⟩
  intro a x j
  by_cases eq : f a x j = f a (fill j (fun i => x i.val)) j
  · exact eq
  obtain ⟨i, changed, hit⟩ := isolate nodes (fun k h => False.elim (h (all k))) eq
  exact False.elim (changed (by simp only [fill, dite_eq_left (cover i j ⟨a,hit⟩)]))

/-- Trace any final discrepancy back to an initial one. Retaining a
discrepancy at the same probe costs no move in ActionTime. -/
theorem trace (nodes : List I) (all : ∀ i, i ∈ nodes) (cover : Covers f g)
    (word : List A) (diff : run f word x j ≠ run f word y j) :
    ∃ i, x i ≠ y i ∧ ∃ n ≤ word.length, Walk g i j n := by
  induction word generalizing x y with
  | nil => exact ⟨j, diff, 0, Nat.le_refl _, .idle j⟩
  | cons a word ih =>
    obtain ⟨k, changed, n, le, walk⟩ := ih (x := f a x) (y := f a y) diff
    obtain ⟨i, start, hit⟩ := isolate nodes (fun k h => False.elim (h (all k))) changed
    refine ⟨i, start, ?_⟩
    by_cases eq : i = k
    · subst i
      exact ⟨n, Nat.le.step le, walk⟩
    · exact ⟨n+1, Nat.succ_le_succ le, .more ⟨cover i k ⟨a,hit⟩, eq⟩ walk⟩

theorem within_of_change (nodes : List I) (all : ∀ i, i ∈ nodes) (cover : Covers f g)
    (word : List A) (only : Only i x y) (diff : run f word x j ≠ run f word y j) :
    within g i j word.length = true := by
  obtain ⟨k, changed, path⟩ := trace nodes all cover word diff
  by_cases eq : k = i
  · subst k
    exact (withinIff g).mpr path
  exact False.elim (changed (only k eq))

/-! An executable census when the command and value alphabets are also
finite. The inventory contains no adjacency data. -/
structure Sweep (I A V : Type) where
  probes : List I
  commands : List A
  values : List V
  base : V
  allProbes : ∀ i, i ∈ probes
  allCommands : ∀ a, a ∈ commands
  allValues : ∀ v, v ∈ values

def settings (base : V) (values : List V) : List I → List (I → V)
  | [] => [fun _ => base]
  | i :: t => (settings base values t).flatMap fun x => values.map (write x i)

omit [DecidableEq V] in
private theorem realize (base : V) (values : List V) (full : ∀ v, v ∈ values)
    (nodes : List I) (x : I → V) :
    ∃ z ∈ settings base values nodes, ∀ i ∈ nodes, z i = x i := by
  induction nodes with
  | nil => exact ⟨fun _ => base, List.mem_cons_self, by simp⟩
  | cons i t ih =>
    obtain ⟨z,hz,matchTail⟩ := ih
    refine ⟨write z i (x i), ?_, ?_⟩
    · rw [settings, List.mem_flatMap]
      exact ⟨z, hz, List.mem_map.mpr ⟨x i, full _, rfl⟩⟩
    · intro k mem
      by_cases eq : k = i
      · subst k
        exact ite_eq_left rfl
      · exact (ite_eq_right eq).trans (matchTail k ((List.mem_cons.mp mem).resolve_left eq))

omit [DecidableEq V] in
theorem Sweep.complete (t : Sweep I A V) (x : I → V) :
    x ∈ settings t.base t.values t.probes := by
  obtain ⟨z,hz,same⟩ := realize t.base t.values t.allValues t.probes x
  have eq : z = x := funext fun i => same i (t.allProbes i)
  exact eq ▸ hz

def inferred (t : Sweep I A V) (f : Update I A V) : Source I :=
  fun i => t.probes.filter fun j => t.commands.any fun a =>
    (settings t.base t.values t.probes).any fun x => t.values.any fun v =>
      decide (f a x j ≠ f a (write x i v) j)

theorem mem_inferred_iff (t : Sweep I A V) (f : Update I A V) (i j : I) :
    j ∈ inferred t f i ↔ Influence f i j := by
  simp only [inferred, List.mem_filter, List.any_eq_true, decide_eq_true_iff]
  constructor
  · rintro ⟨_,a,_,x,_,v,_,diff⟩
    exact ⟨a, x, write x i v, only_write x i v, diff⟩
  · rintro ⟨a,x,y,only,diff⟩
    refine ⟨t.allProbes j, a, t.allCommands a, x, t.complete x, y i, t.allValues _, ?_⟩
    rwa [only.write_eq]

/-- The inferred graph factors the update and is contained in every
graph admitting such a factorization. -/
theorem least (t : Sweep I A V) (f : Update I A V) :
    Factors f (inferred t f) ∧ ∀ g, Factors f g → ∀ i, inferred t f i ⊆ g i := by
  constructor
  · exact (factors_iff t.probes t.allProbes t.base f _).mpr
      fun i j => (mem_inferred_iff t f i j).mpr
  · intro g ok i j edge
    exact ok.covers i j ((mem_inferred_iff t f i j).mp edge)

theorem within_inferred (t : Sweep I A V) (word : List A) (only : Only i x y)
    (diff : run f word x j ≠ run f word y j) :
    within (inferred t f) i j word.length = true :=
  within_of_change t.probes t.allProbes (least t f).1.covers word only diff

namespace Diamond

def inventory : Sweep (Fin 4) Unit Bool where
  probes := [0,1,2,3]
  commands := [()]
  values := [false,true]
  base := false
  allProbes := by
    intro i
    have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
    simpa only [List.mem_cons, List.not_mem_nil, or_false] using h
  allCommands := by intro a; cases a; exact List.mem_cons_self
  allValues := by intro v; cases v <;> simp

/-- Probes 1 and 2 receive copies of 0. Probe 3 reports their parity. -/
def gate : Update (Fin 4) Unit Bool := fun _ x j =>
  if j = 0 then false else if j = 3 then x 1 ^^ x 2 else x 0

theorem graph :
    inferred inventory gate 0 = [1,2] ∧ inferred inventory gate 1 = [3] ∧
    inferred inventory gate 2 = [3] ∧ inferred inventory gate 3 = [] := by decide

private theorem collapse (a b : Unit) (x : Fin 4 → Bool) :
    gate b (gate a x) = fun _ => false := by
  funext j
  simp +decide [gate]

/-- Two genuine shortest paths reach 3 from 0. The intermediate copies
always agree, so no command word can carry a variation from 0 to 3. -/
theorem cancellation :
    within (inferred inventory gate) 0 3 1 = false ∧
    within (inferred inventory gate) 0 3 2 = true ∧
    ∀ (x y : Fin 4 → Bool), Only 0 x y → ∀ word, run gate word x 3 = run gate word y 3 := by
  refine ⟨by decide, by decide, ?_⟩
  intro x y only word
  match word with
  | [] => exact only 3 (by decide)
  | [_] =>
    change (x 1 ^^ x 2) = (y 1 ^^ y 2)
    rw [only 1 (by decide), only 2 (by decide)]
  | _ :: _ :: _ => simp only [run, collapse]

end Diamond

#print axioms factors_iff
#print axioms trace
#print axioms mem_inferred_iff
#print axioms least
#print axioms within_inferred
#print axioms Diamond.graph
#print axioms Diamond.cancellation

end OperationalNetwork.InferredLocality

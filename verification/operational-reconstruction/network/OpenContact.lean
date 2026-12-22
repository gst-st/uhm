import Std
set_option autoImplicit false

/-! Read self-application from contacts of distinct inputs. The domain
of an open row excludes the diagonal, even during reconstruction. -/
namespace UHM.OpenContact
universe u
variable {X : Type u}

abbrev Row (a : X) := {b : X // b ≠ a} → X
abbrev Table (X : Type u) := (a : X) → Row a

def restrict (a : X) (f : X → X) : Row a := fun b => f b.val
def diagonal (L : X → X → X) (a : X) := L a a
def Permutes (f : X → X) := Function.Injective f ∧ Function.Surjective f

variable {a d : X} {r : Row a} {f : X → X}

def Seen (r : Row a) (y : X) := ∃ b, r b = y

/-- The omitted output is absent and every other output is attained.
This positive coverage condition also works on infinite carriers. -/
def Omission (r : Row a) (d : X) := ∀ y, Seen r y ↔ y ≠ d

theorem Permutes.omission (p : Permutes f) (a : X) :
    Omission (restrict a f) (f a) := by
  intro y
  constructor
  · rintro ⟨b,rfl⟩ e
    exact b.property (p.1 e)
  · intro ne
    obtain ⟨b,rfl⟩ := p.2 y
    exact ⟨⟨b,fun e => ne (congrArg f e)⟩,rfl⟩

theorem Permutes.openRow (p : Permutes f) (a : X) :
    Function.Injective (restrict a f) :=
  fun _ _ e => Subtype.ext (p.1 e)

theorem involution_permutes (inv : ∀ x, f (f x) = x) : Permutes f :=
  ⟨Function.LeftInverse.injective inv,fun y => ⟨f y,inv y⟩⟩

theorem return_iff (inv : ∀ x, f (f x) = x) (b : {b : X // b ≠ a}) :
    restrict a f b = a ↔ b.val = f a :=
  ⟨fun e => (inv b.val).symm.trans (congrArg f e),
   fun e => (congrArg f e).trans (inv a)⟩

variable [DecidableEq X]

theorem Omission.unique (h : Omission r d) (y : X) :
    ¬ Seen r y ↔ y = d :=
  ⟨fun no => Decidable.of_not_not (fun ne => no ((h y).mpr ne)),
   fun e seen => (h y).mp seen e⟩

theorem missing_iff {L : X → X → X} (p : ∀ a, Permutes (L a)) (a y : X) :
    ¬ Seen (restrict a (L a)) y ↔ y = diagonal L a :=
  ((p a).omission a).unique y

def fill (r : Row a) (d b : X) : X :=
  if h : b ≠ a then r ⟨b,h⟩ else d

theorem fill_open (r : Row a) (d : X) : restrict a (fill r d) = r := by
  funext b
  exact dite_eq_left b.property

theorem fill_self (r : Row a) (d : X) : fill r d a = d :=
  dite_eq_right (fun h => h rfl)

theorem fill_iff : Permutes (fill r d) ↔ Function.Injective r ∧ Omission r d := by
  constructor
  · intro p
    have openRow := p.openRow a
    have miss := p.omission a
    rw [fill_open] at openRow miss
    rw [fill_self] at miss
    exact ⟨openRow,miss⟩
  rintro ⟨inj,miss⟩
  have ne (b : {b : X // b ≠ a}) : r b ≠ d := (miss _).mp ⟨b,rfl⟩
  constructor
  · intro b c e
    unfold fill at e
    split at e <;> split at e
    · exact congrArg Subtype.val (inj e)
    · exact False.elim (ne _ e)
    · exact False.elim (ne _ e.symm)
    · exact (Decidable.of_not_not ‹¬ b ≠ a›).trans (Decidable.of_not_not ‹¬ c ≠ a›).symm
  · intro y
    by_cases e : y = d
    · exact ⟨a,(fill_self r d).trans e.symm⟩
    obtain ⟨b,rfl⟩ := (miss y).mpr e
    exact ⟨b.val,dite_eq_left b.property⟩

theorem row_iff (r : Row a) :
    (∃ f, Permutes f ∧ restrict a f = r) ↔
      Function.Injective r ∧ ∃ d, Omission r d := by
  constructor
  · rintro ⟨f,p,rfl⟩
    exact ⟨p.openRow a,f a,p.omission a⟩
  · rintro ⟨inj,d,miss⟩
    exact ⟨fill r d,fill_iff.mpr ⟨inj,miss⟩,fill_open r d⟩

/-- State the omissions as one function when completing the whole
table. No selection from a family of existential proofs is needed. -/
theorem table_iff (t : Table X) :
    (∃ L : X → X → X, ∀ a, Permutes (L a) ∧ restrict a (L a) = t a) ↔
      (∀ a, Function.Injective (t a)) ∧ ∃ D : X → X, ∀ a, Omission (t a) (D a) := by
  constructor
  · rintro ⟨L,h⟩
    refine ⟨fun a => ?_,diagonal L,fun a => ?_⟩
    · rw [← (h a).2]
      exact (h a).1.openRow a
    · rw [← (h a).2]
      exact (h a).1.omission a
  · rintro ⟨inj,D,miss⟩
    exact ⟨fun a => fill (t a) (D a),fun a =>
      ⟨fill_iff.mpr ⟨inj a,miss a⟩,fill_open _ _⟩⟩

theorem unique {L M : X → X → X} (p : ∀ a, Permutes (L a)) (q : ∀ a, Permutes (M a))
    (same : ∀ a b, b ≠ a → L a b = M a b) : L = M := by
  funext a b
  by_cases h : b = a
  · subst b
    apply (missing_iff q a (L a a)).mp
    rintro ⟨c,e⟩
    exact c.property ((p a).1 ((same a _ c.property).trans e))
  · exact same a b h

/-- For an involution a single return to a identifies the missing input.
If no return occurs, a is fixed. -/
theorem involution_readout (inv : ∀ x, f (f x) = x) (a : X) :
    (¬ Seen (restrict a f) a ∧ f a = a) ∨
    ∃ b : {b : X // b ≠ a}, restrict a f b = a ∧ f a = b.val ∧
      ∀ c, restrict a f c = a → c = b := by
  by_cases e : f a = a
  · exact .inl ⟨(((involution_permutes inv).omission a).unique a).mpr e.symm,e⟩
  · exact .inr ⟨⟨f a,e⟩,inv a,rfl,fun c h => Subtype.ext ((return_iff inv c).mp h)⟩

private def outputs (r : Row a) (sites : List X) :=
  sites.filterMap fun b => if h : b ≠ a then some (r ⟨b,h⟩) else none

/-- Scan a covering list, allowing repetitions. The only queries made
to the row are recorded in outputs. -/
def recover (r : Row a) (sites : List X) : Option X :=
  let seen := outputs r sites
  sites.find? fun y => !(seen.contains y)

variable {sites : List X}

theorem recover_eq (cover : ∀ x, x ∈ sites) (miss : Omission r d) :
    recover r sites = some d := by
  have mem (y : X) : y ∈ outputs r sites ↔ Seen r y := by
    rw [outputs,List.mem_filterMap]
    constructor
    · rintro ⟨b,_,e⟩
      split at e
      · exact ⟨⟨b,‹b ≠ a›⟩,Option.some.inj e⟩
      · contradiction
    · rintro ⟨⟨b,h⟩,rfl⟩
      exact ⟨b,cover b,dite_eq_left h⟩
  have test (y : X) : (!(outputs r sites).contains y) = true ↔ y = d := by
    rw [← miss.unique,← mem]
    simp
  unfold recover
  cases e : sites.find? _ with
  | some y =>
    have hit := List.find?_some e
    exact congrArg some ((test y).mp hit)
  | none => exact False.elim ((List.find?_eq_none.mp e) d (cover d) ((test d).mpr rfl))

/-- With a covering list, rowwise existence suffices even for a
simultaneous completion. The scan supplies the diagonal function. -/
theorem finite_table_iff (t : Table X) (cover : ∀ x, x ∈ sites) :
    (∃ L : X → X → X, ∀ a, Permutes (L a) ∧ restrict a (L a) = t a) ↔
      ∀ a, Function.Injective (t a) ∧ ∃ d, Omission (t a) d := by
  rw [table_iff]
  constructor
  · rintro ⟨inj,D,miss⟩ a
    exact ⟨inj a,D a,miss a⟩
  intro rows
  have found (a : X) : (recover (t a) sites).isSome := by
    obtain ⟨d,miss⟩ := (rows a).2
    rw [recover_eq cover miss]
    rfl
  refine ⟨fun a => (rows a).1,fun a => (recover (t a) sites).get (found a),fun a => ?_⟩
  obtain ⟨d,miss⟩ := (rows a).2
  simpa only [recover_eq cover miss,Option.get_some] using miss

/-- Losing just one more input can hide a transposition, even if all
admissible rows are involutions. -/
theorem one_more_hole {b : X} (ne : b ≠ a) :
    ∃ f g : X → X, (∀ x, f (f x) = x) ∧ (∀ x, g (g x) = x) ∧
      (∀ x, x ≠ a → x ≠ b → f x = g x) ∧ f a ≠ g a := by
  let swap (x : X) := if x = a then b else if x = b then a else x
  refine ⟨id,swap,fun _ => rfl,?_,?_,?_⟩
  · intro x
    by_cases h : x = a
    · simp [swap,h,ne]
    by_cases k : x = b
    · simp [swap,k,ne]
    simp [swap,h,k]
  · intro x h k
    simp [swap,h,k]
  · simpa [swap] using ne.symm

end UHM.OpenContact

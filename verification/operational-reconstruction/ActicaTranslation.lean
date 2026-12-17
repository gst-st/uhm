import FreeLayer
set_option autoImplicit false

/-!
Adjoin one neutral position to the calibrated table. Each original
command exchanges that position with its own label. On all other
original inputs the result is the original action. The separating
Boolean signals of the sector certify composition on every input.
-/
namespace UHM.ActicaTranslation
open UHM.EndogenousActions (Census)
open UHM.FreeLayer (Laws Signal)

variable {X : Type} [DecidableEq X] {m : X → X → X}

def add (m : X → X → X) : Option X → Option X → Option X
  | none, y => y
  | some a, none => some a
  | some a, some b => if a = b then none else some (m a b)

theorem zero_add (m : X → X → X) (x : Option X) : add m none x = x := rfl

theorem add_zero (m : X → X → X) (x : Option X) : add m x none = x := by
  cases x <;> rfl

theorem self (m : X → X → X) (x : Option X) : add m x x = none := by
  cases x <;> simp [add]

theorem original (m : X → X → X) {a b : X} (ne : a ≠ b) :
    add m (some a) (some b) = some (m a b) := by rw [add,ite_eq_right ne]

def bit (f : X → Bool) : Option X → Bool
  | none => false
  | some a => f a

theorem linear {f : X → Bool} (h : Signal m f) (x y : Option X) :
    bit f (add m x y) = (bit f x ^^ bit f y) := by
  cases x with
  | none => exact (Bool.false_xor _).symm
  | some a =>
    cases y with
    | none => exact (Bool.xor_false _).symm
    | some b =>
      by_cases eq : a = b
      · subst b
        rw [self,Bool.xor_self]
        rfl
      rw [original m eq]
      exact h a b eq

variable (c : Census X) (law : Laws m)
include c law

theorem detect {x y : Option X} (same : ∀ f, Signal m f → bit f x = bit f y) : x = y := by
  have s := FreeLayer.spectrum c law
  cases x with
  | none =>
    cases y with
    | none => rfl
    | some b =>
      obtain ⟨f,h,e⟩ := s.nonzero b
      exact False.elim (Bool.false_ne_true ((same f h).trans e))
  | some a =>
    cases y with
    | none =>
      obtain ⟨f,h,e⟩ := s.nonzero a
      exact False.elim (Bool.false_ne_true ((same f h).symm.trans e))
    | some b =>
      by_cases eq : a = b
      · exact congrArg some eq
      obtain ⟨f,h,e⟩ := s.separates a b eq
      exact False.elim (e (same f h))

theorem commute (a b : Option X) : add m a b = add m b a := by
  apply detect c law
  intro f h
  rw [linear h,linear h,Bool.xor_comm]

theorem assoc (a b x : Option X) : add m (add m a b) x = add m a (add m b x) := by
  apply detect c law
  intro f h
  simp only [linear h,Bool.xor_assoc]

/-- Keep the group local to its particular multiplication table. -/
@[instance_reducible] def group : Lean.Grind.AddCommGroup (Option X) where
  zero := none
  add := add m
  neg := id
  sub := add m
  add_zero := add_zero m
  add_comm := commute c law
  add_assoc := assoc c law
  neg_add_cancel := self m
  sub_eq_add_neg _ _ := rfl

theorem groupLaw : CompletedCycles.BooleanGroup (fun x y z => add m x y = z) := by
  refine ⟨fun _ _ => ⟨_,rfl⟩,fun h k => h.symm.trans k,zero_add m,self m,?_,?_⟩
  · intro u v w h
    exact (commute c law v u).trans h
  rintro u v w _ _ t rfl rfl
  rw [assoc c law]

theorem compose (a b : Option X) : add m (add m a b) = add m a ∘ add m b :=
  funext (assoc c law a b)

theorem undo (a x : Option X) : add m a (add m a x) = x := by
  rw [← assoc c law,self,zero_add]

theorem route (x y : Option X) : add m (add m x y) x = y := by
  rw [assoc c law,commute c law y x,undo c law]

theorem unique (a x y : Option X) : add m a x = y ↔ a = add m x y := by
  constructor
  · intro e
    rw [← e,commute c law a x,undo c law]
  intro e
  rw [e,route c law]

theorem move (a x : Option X) (ne : a ≠ none) : add m a x ≠ x := by
  intro e
  exact ne (((unique c law _ _ _).mp e).trans (self m x))

theorem direct (x y : Option X) (ne : x ≠ y) : ∃ a : X, add m (some a) x = y := by
  have step := route c law x y
  cases e : add m x y with
  | none =>
    rw [e,zero_add] at step
    exact False.elim (ne step)
  | some a => exact ⟨a,(unique c law _ _ _).mpr e.symm⟩

theorem exponentTwo :
    (∀ a, add m a ∘ add m a = id) ∧ ∃ a : X, add m (some a) ≠ id := by
  obtain ⟨a,_,_⟩ := law.many
  exact ⟨fun b => funext (undo c law b),a,
    fun eq => move c law (some a) none (Option.some_ne_none a) (congrFun eq none)⟩

#print axioms detect
#print axioms commute
#print axioms assoc
#print axioms group
#print axioms groupLaw
#print axioms compose
#print axioms undo
#print axioms route
#print axioms unique
#print axioms move
#print axioms direct
#print axioms exponentTwo
end UHM.ActicaTranslation

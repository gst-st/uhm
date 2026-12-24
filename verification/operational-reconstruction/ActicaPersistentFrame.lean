import ObservationDepth
import ActicaResetCircuit
set_option autoImplicit false

/-! One finite preparation for all subsequent controls. Distinctions
are those of the Autogeny action closure, including deferred tests.
The offline search compares descriptions, never reads which of the
two inputs is present. Only its output word has to be executed. -/
namespace UHM.PersistentFrame
open MathFoundations.Autogeny.ActionObservation

variable {X A O : Type} (S : System X A O Bool)

theorem append (p q : List A) (x : X) :
    run S (p ++ q) x = run S q (run S p x) := by
  induction p generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (S.step a x)

theorem carry (p : List A) {x y : X} (e : Equivalent S x y) :
    Equivalent S (run S p x) (run S p y) := by
  induction p generalizing x y with
  | nil => exact e
  | cons a _ ih => exact ih (equivalent_step S e a)

def same (p : List A) : Setoid X where
  r x y := Equivalent S (run S p x) (run S p y)
  iseqv := ⟨fun _ => equivalent_refl _ _,equivalent_symm _,equivalent_trans _⟩

abbrev Frame (p : List A) := Quotient (same S p)
def label (p : List A) (x : X) : Frame S p := Quotient.mk _ x

def Stable (p : List A) := ∀ x y q,
  Equivalent S (run S q (run S p x)) (run S q (run S p y)) →
    Equivalent S (run S p x) (run S p y)

/-- Compare with ANY preparation v. The name of the input is never
observed. Changing the representative has no effect on the result. -/
def send (p v : List A) : Frame S p → Frame S v :=
  Quotient.lift (fun x => label S v (run S p x)) (fun _ _ e => Quotient.sound (carry S v e))

theorem minimum {p : List A} (h : Stable S p) (v : List A) :
    Function.Injective (send S p v) := by
  intro x y
  refine Quotient.inductionOn₂ x y ?_
  intro a b e
  exact Quotient.sound (h a b v (Quotient.exact e))

/-- This includes p of rank one. At least two labels survive exactly
when a pair in the original system has no common merging word. -/
theorem nontrivial {p : List A} (h : Stable S p) :
    (∃ a b : Frame S p, a ≠ b) ↔
    ∃ x y, ∀ q, ¬Equivalent S (run S q x) (run S q y) := by
  constructor
  · rintro ⟨a,b,ne⟩
    revert ne
    refine Quotient.inductionOn₂ a b ?_
    intro x y ne
    exact ⟨run S p x,run S p y,fun q e => ne (Quotient.sound (h x y q e))⟩
  · rintro ⟨x,y,ne⟩
    exact ⟨label S p x,label S p y,fun e => ne p (Quotient.exact e)⟩

/-- Apply an ordinary word then return to the same preparation.
A prepared label is the class of an original input, so the last
application of p is already represented by the output label. -/
def localStep (p q : List A) : Frame S p → Frame S p :=
  Quotient.lift (fun x => label S p (run S q (run S p x)))
    (fun _ _ e => Quotient.sound (carry S p (carry S q e)))

theorem criterion (p : List A) :
    Stable S p ↔ ∀ q, Function.Injective (localStep S p q) := by
  constructor
  · intro h q x y
    refine Quotient.inductionOn₂ x y ?_
    intro a b e
    apply Quotient.sound
    apply h a b (q ++ p)
    rw [append,append]
    exact Quotient.exact e
  · intro h x y q e
    have t : localStep S p q (label S p x) = localStep S p q (label S p y) :=
      Quotient.sound (carry S p e)
    exact Quotient.exact (h q t)

theorem localLaw {p : List A} (h : Stable S p) (commands : Frame S p → List A) :
    ResetCircuit.Local (fun x t => localStep S p (commands t) x) :=
  fun t => (criterion S p).mp h (commands t)

structure Roster (X A O : Type) where
  states : List X
  actions : List A
  tests : List O
  full : ∀ x, x ∈ states
  available : ∀ a, a ∈ actions
  complete : ∀ o, o ∈ tests

variable (L : Roster X A O)

def pairs := L.states.flatMap fun x => L.states.map fun y => (x,y)

theorem listed (x y : X) : (x,y) ∈ pairs L :=
  List.mem_flatMap.mpr ⟨x,L.full x,List.mem_map.mpr ⟨y,L.full y,rfl⟩⟩

open ObservationDepth (search searchSound searchExact finiteStates)

/-- Detect equality of all futures, rather than one sensor collision. -/
def equal (x y : X) : Bool :=
  (search S L.tests L.actions (L.states.length-2) x y).isNone

theorem equalIff (x y : X) : equal S L x y = true ↔ Equivalent S x y := by
  rw [equal,Option.isNone_iff_eq_none]
  exact searchExact S _ _ (finiteStates S _ L.full) L.complete L.available

/-- A pair is compared against a permanently dark reference. Its
lamp fires exactly on reaching a common predictive class. -/
def detector : System (Option (X × X)) A Unit Bool where
  step a r := r.map fun xy => (S.step a xy.1,S.step a xy.2)
  read _ r := match r with
    | none => false
    | some (x,y) => equal S L x y

theorem dark (q : List A) : run (detector S L) q none = none := by
  induction q with
  | nil => rfl
  | cons _ _ ih => exact ih

theorem paired (q : List A) (x y : X) :
    run (detector S L) q (some (x,y)) = some (run S q x, run S q y) := by
  induction q generalizing x y with
  | nil => rfl
  | cons a _ ih => exact ih (S.step a x) (S.step a y)

def joinWord (x y : X) :=
  search (detector S L) [()] L.actions ((none :: (pairs L).map some).length-2)
    (some (x,y)) none

theorem hit {x y : X} {q : List A} (f : joinWord S L x y = some ((),q)) :
    Equivalent S (run S q x) (run S q y) := by
  have a := (searchSound _ _ _ f).2
  unfold ObservationDepth.Split at a
  rw [paired,dark] at a
  apply (equalIff S L _ _).mp
  change equal S L (run S q x) (run S q y) ≠ false at a
  cases e : equal S L (run S q x) (run S q y) with
  | false => exact False.elim (a e)
  | true => rfl

theorem miss {x y : X} (f : joinWord S L x y = none) (q : List A) :
    ¬Equivalent S (run S q x) (run S q y) := by
  have all : ∀ a, a ∈ none :: (pairs L).map some := by
    rintro (_ | ⟨a,b⟩)
    · exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨_,listed L a b,rfl⟩)
  have eq := (searchExact (detector S L) [()] L.actions (finiteStates _ _ all)
    (fun _ => List.mem_cons_self) L.available).mp f
  have off := (equivalent_iff_all_words _ _ _).mp eq () q
  rw [paired,dark] at off
  intro e
  exact Bool.noConfusion (((equalIff S L _ _).mpr e).symm.trans off)

/-- Scan each original pair once. The skipped pairs stay unmergeable
under extension, the joined pairs stay joined by congruence. -/
def scan : List (X × X) → List A → List A
  | [],p => p
  | (x,y)::xs,p =>
    match joinWord S L (run S p x) (run S p y) with
    | none => scan xs p
    | some (_,q) => scan xs (p ++ q)

theorem scanned (xs : List (X × X)) (p : List A) :
    (∃ r, scan S L xs p = p ++ r) ∧
    ∀ x y, (x,y) ∈ xs → ∀ q,
      Equivalent S (run S q (run S (scan S L xs p) x)) (run S q (run S (scan S L xs p) y)) →
      Equivalent S (run S (scan S L xs p) x) (run S (scan S L xs p) y) := by
  induction xs generalizing p with
  | nil => exact ⟨⟨[],(List.append_nil p).symm⟩,fun _ _ h => nomatch h⟩
  | cons xy xs ih =>
    obtain ⟨u,v⟩ := xy
    rw [scan]
    cases f : joinWord S L (run S p u) (run S p v) with
    | none =>
      obtain ⟨ext,rest⟩ := ih p
      refine ⟨ext,?_⟩
      intro x y mem q e
      rcases List.mem_cons.mp mem with eq|m
      · cases eq
        obtain ⟨r,hr⟩ := ext
        rw [hr,append,append] at e
        apply False.elim
        apply miss S L f (r ++ q)
        rwa [append,append]
      · exact rest x y m q e
    | some w =>
      obtain ⟨⟨⟩,t⟩ := w
      obtain ⟨⟨r,hr⟩,rest⟩ := ih (p ++ t)
      refine ⟨⟨t ++ r,hr.trans (List.append_assoc _ _ _)⟩,?_⟩
      intro x y mem q e
      rcases List.mem_cons.mp mem with eq|m
      · cases eq
        change Equivalent S (run S (scan S L xs (p ++ t)) u) (run S (scan S L xs (p ++ t)) v)
        simp only [hr,append]
        exact carry S r (hit S L f)
      · exact rest x y m q e

def prepare := scan S L (pairs L) []

theorem constructed : Stable S (prepare S L) :=
  fun x y => (scanned S L (pairs L) []).2 x y (listed L x y)

end UHM.PersistentFrame

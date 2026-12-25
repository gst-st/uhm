import ActicaReceiverBirth
set_option autoImplicit false

/-! Two groups of tests on one state space. Neither a pair of states
nor an address field in the actions is assumed. A local replacement
is a real word of the original system, uniform over reachable histories. -/
namespace UHM.ReceiverFactors
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y : Type} (S : System X A (Bool × I) Y) (o : X)

def view (i : Bool) : System X A I Y := ⟨S.step,fun k => S.read (i,k)⟩
abbrev key (i : Bool) := atWord (view S i) o

def Isolates (i : Bool) (u w : List A) :=
  ∀ p, key S o i (p++w) = key S o i (p++u) ∧ key S o (!i) (p++w) = key S o (!i) p

def Local := ∀ i a, ∃ w, Isolates S o i [a] w

def Separate := ∀ u v, ∃ w, ∀ p,
  key S o false (p++w) = key S o false (p++u) ∧ key S o true (p++w) = key S o true (p++v)

theorem stable {p q : List A} {i : Bool} (h : key S o i p = key S o i q) (w : List A) :
    key S o i (p++w) = key S o i (q++w) := by
  induction w generalizing p q with
  | nil => simpa only [List.append_nil] using h
  | cons a w ih =>
    have e := congrArg (push (view S i) o a) h
    simpa only [List.append_assoc,List.cons_append,List.nil_append] using
      ih (p:=p++[a]) (q:=q++[a]) e

theorem compile (h : Local S o) (i : Bool) (u : List A) : ∃ w, Isolates S o i u w := by
  induction u with
  | nil => exact ⟨[],fun p => ⟨rfl,by rw [List.append_nil]⟩⟩
  | cons a u ih =>
    obtain ⟨x,l⟩ := h i a
    obtain ⟨y,m⟩ := ih
    refine ⟨x++y,fun p => ?_⟩
    rw [← List.append_assoc]
    exact ⟨(m _).1.trans (by simpa only [List.append_assoc,List.cons_append,List.nil_append]
      using (stable S o (l p).1 u)),(m _).2.trans (l p).2⟩

theorem criterion : Local S o ↔ Separate S o := by
  constructor
  · intro h u v
    obtain ⟨x,l⟩ := compile S o h false u
    obtain ⟨y,m⟩ := compile S o h true v
    refine ⟨x++y,fun p => ?_⟩
    rw [← List.append_assoc]
    exact ⟨(m _).2.trans (l p).1,(m _).1.trans (stable S o (l p).2 v)⟩
  intro h i a
  cases i with
  | false =>
    obtain ⟨w,r⟩ := h [a] []
    exact ⟨w,fun p => ⟨(r p).1,by have k := r p; rw [List.append_nil] at k; exact k.2⟩⟩
  | true =>
    obtain ⟨w,r⟩ := h [] [a]
    exact ⟨w,fun p => ⟨(r p).2,by have k := r p; rw [List.append_nil] at k; exact k.1⟩⟩

theorem observe (i : Bool) (w : List A) (x : X) : run (view S i) w x = run S w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (S.step a x)

theorem future (i : Bool) (p q : List A) :
    key S o i p = key S o i q ↔ ∀ j w,
    S.read (i,j) (run S w (run S p o)) = S.read (i,j) (run S w (run S q o)) := by
  rw [AccessProfile.same,equivalent_iff_all_words,observe,observe]
  simp only [observe]
  rfl

theorem joint (p q : List A) :
    atWord S o p = atWord S o q ↔ ∀ i, key S o i p = key S o i q := by
  rw [AccessProfile.same,equivalent_iff_all_words]
  constructor
  · exact fun k i => (future S o i p q).mpr fun j => k (i,j)
  exact fun k i => (future S o i.1 p q).mp (k i.1) i.2

def parts : Reach S o → Reach (view S false) o × Reach (view S true) o :=
  Quotient.lift (fun w => (key S o false w,key S o true w)) fun p q e =>
    Prod.ext ((joint S o p q).mp (Quotient.sound e) false)
      ((joint S o p q).mp (Quotient.sound e) true)

theorem faithful : Function.Injective (parts S o) := by
  intro x y
  induction x using Quotient.inductionOn with
  | _ p =>
    induction y using Quotient.inductionOn with
    | _ q =>
      intro eq
      apply (joint S o p q).mpr
      intro i
      cases i
      · exact congrArg Prod.fst eq
      exact congrArg Prod.snd eq

/-- All pairs of local predictive classes can be prepared. The
initial hidden carrier can have any shape. -/
theorem onto (h : Local S o) : Function.Surjective (parts S o) := by
  rintro ⟨x,y⟩
  induction x using Quotient.inductionOn with
  | _ u =>
    induction y using Quotient.inductionOn with
    | _ v =>
      obtain ⟨w,k⟩ := (criterion S o).mp h u v
      exact ⟨atWord S o w,Prod.ext (k []).1 (k []).2⟩

end UHM.ReceiverFactors

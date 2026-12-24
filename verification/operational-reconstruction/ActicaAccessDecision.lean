import ActicaAccessProfile
import ActicaReturnWitness
set_option autoImplicit false

/-! Computing return on the prediction classes from a finite panel.
Decidable equality is required on replies, never on hidden states.
The bound on the number of histories is a separate input. -/
namespace UHM.AccessDecision
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y : Type}

def words (actions : List A) : Nat → List (List A)
  | 0 => []
  | n+1 => [] :: actions.flatMap fun a => (words actions n).map (a :: ·)

theorem listed (actions : List A) (all : ∀ a, a ∈ actions) (n : Nat) (w : List A) :
    w ∈ words actions n ↔ w.length < n := by
  induction n generalizing w with
  | zero => simp [words]
  | succ n ih =>
    cases w with
    | nil => exact ⟨fun _ => Nat.zero_lt_succ _,fun _ => .head _⟩
    | cons a w =>
      rw [words,List.mem_cons]
      constructor
      · rintro (h|h)
        · contradiction
        obtain ⟨b,_,m⟩ := List.mem_flatMap.mp h
        obtain ⟨t,mem,e⟩ := List.mem_map.mp m
        cases e
        exact Nat.succ_lt_succ ((ih _).mp mem)
      intro lt
      exact .inr (List.mem_flatMap.mpr ⟨a,all a,List.mem_map.mpr
        ⟨w,(ih _).mpr (Nat.lt_of_succ_lt_succ lt),rfl⟩⟩)

variable (S : System X A I Y) (o : X) (slots : List (Reach S o))
  (cover : AccessProfile.Covers S o slots) (actions : List A) (all : ∀ a, a ∈ actions)
  (tests : List I) (full : ∀ i, i ∈ tests) [DecidableEq Y]

def equality (cover : AccessProfile.Covers S o slots) (actions : List A) (all : ∀ a, a ∈ actions)
    (tests : List I) (full : ∀ i, i ∈ tests) : DecidableEq (Reach S o) := by
  let check (p q : List A) : Decidable ((histories S o).r p q) := by
    apply decidable_of_iff (∀ i ∈ tests, ∀ w ∈ words actions (slots.length * slots.length),
      S.read i (run S (p++w) o) = S.read i (run S (q++w) o))
    change _ ↔ Equivalent S (run S p o) (run S q o)
    rw [← AccessProfile.same,AccessProfile.finiteTest S o slots cover]
    exact ⟨fun h i w b => h i (full i) w ((listed _ all _ _).mpr b),
      fun h i _ w m => h i w ((listed _ all _ _).mp m)⟩
  exact @Quotient.decidableEq _ (histories S o) check

def failure (cover : AccessProfile.Covers S o slots) (actions : List A) (all : ∀ a, a ∈ actions)
    (tests : List I) (full : ∀ i, i ∈ tests) : Option (Reach S o) :=
  letI : DecidableEq (Reach S o) := equality S o slots cover actions all tests full
  ReachReturn.obstruction (ReachReturn.classes S o) (atWord S o []) slots actions

theorem exactDecision : failure S o slots cover actions all tests full = none ↔
    ∀ p, ∃ w, Equivalent S (run S w (run S p o)) o := by
  letI : DecidableEq (Reach S o) := equality S o slots cover actions all tests full
  rw [← ReachReturn.classReturn]
  exact ReachReturn.obstructionExact slots (fun x _ => Quotient.inductionOn x cover)
    (fun _ _ a => ⟨a,all a,rfl⟩)

end UHM.AccessDecision

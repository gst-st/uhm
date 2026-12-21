import ActicaIssuedContact
set_option autoImplicit false

/-! A local, reversible two-event recorder. Names denote occurrences,
not types of events. Neither a clock nor a direction bit is an input.
The blank cell and the once-only use of the two names are resources. -/
namespace UHM.MeetingMemory

abbrev Cell := Bool × Bool
def blank : Cell := (false,false)

/-- First port toggles the first bit. The other toggles the second
controlled by the first. Port selection depends only on the arrival. -/
def gate (first second : Bool) (x : Cell) : Cell :=
  (x.1 ^^ first, x.2 ^^ (x.1 && second))

theorem undo (first second : Bool) (x : Cell) :
    let y := gate first second x
    (y.1 ^^ first, y.2 ^^ ((y.1 ^^ first) && second)) = x := by
  rcases x with ⟨a,b⟩
  cases first <;> cases second <;> cases a <;> cases b <;> rfl

theorem orderSignal (x : Cell) :
    let ab := gate false true (gate true false x)
    let ba := gate true false (gate false true x)
    ab.1 = ba.1 ∧ ab.2 = !ba.2 := by
  rcases x with ⟨a,b⟩
  cases a <;> cases b <;> exact ⟨rfl,rfl⟩

/-- Unknown preparations can hide the order exactly. -/
theorem aliased :
    gate false true (gate true false blank) =
    gate true false (gate false true (false,true)) := rfl

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact

/-- Port settings are external contacts. The same map on the full
state, including the settings, realizes each completed transition. -/
abbrev Port := Bool × Bool × Cell
def step (p : Port) : Port := (p.1,p.2.1,gate p.1 p.2.1 p.2.2)
def setting (p : Port) := (p.1,p.2.1)
theorem stable (p : Port) : setting (step p) = setting p := rfl

theorem issued (p : Port) :
    let R := Rooted.rooted step p
    let A := Rooted.realization step setting
    let C := Rooted.certificate step setting stable
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc p) ∧
    (update C (⟨p,trivial⟩ : State A)).val = step p ∧
    R.act (Loom.loc p) (Loom.loc p) = Loom.loc (step p) ∧
    A.sem (step p) = A.sem p := by
  have h := bridge step setting p (fun _ => 1) stable 1
  rw [count] at h
  exact h

variable {X : Type} [DecidableEq X] (a b : X)

def relevant (e : X) : Bool := decide (e = a) || decide (e = b)
def fire (e : X) (x : Cell) : Cell :=
  (step (decide (e = a),decide (e = b),x)).2.2

def run : List X → Cell → Cell
  | [], x => x
  | e::es, x => run es (fire a b e x)

def Pair (w : List X) : Prop := w.filter (relevant a b) = [a,b]

theorem project (w : List X) (x : Cell) :
    run a b w x = run a b (w.filter (relevant a b)) x := by
  induction w generalizing x with
  | nil => rfl
  | cons e es ih =>
    by_cases i : e = a
    · simp [List.filter,relevant,i,run,ih]
    by_cases j : e = b
    · simp [List.filter,relevant,j,run,ih]
    have idle : fire a b e x = x := by simp [fire,gate,step,i,j]
    rw [run,idle,ih]
    simp [List.filter,relevant,i,j]

theorem disjoint (e d : X) (x : Cell)
    (out : relevant a b e = false ∨ relevant a b d = false) :
    fire a b e (fire a b d x) = fire a b d (fire a b e x) := by
  rcases out with h|h <;> simp [relevant] at h <;>
    simp [fire,step,gate,h.1,h.2]

theorem read (ne : a ≠ b) (w : List X) (ok : Pair a b w ∨ Pair b a w) :
    (run a b w blank).2 = true ↔ Pair a b w := by
  have swap : relevant b a = relevant a b := by
    funext x
    exact Bool.or_comm _ _
  unfold Pair at *
  rw [project]
  rw [swap] at ok
  rcases ok with h|h <;> rw [h] <;> simp [run,blank,fire,step,gate,ne,Ne.symm ne]

end UHM.MeetingMemory

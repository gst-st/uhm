import EchoPassivity
import EchoRank
set_option autoImplicit false

/-! Two raw device tests replace the double-pass law and a floor on all
programs. The direction-forgotten response commutes with copying one port.
The response after reversing a box transposes its individual pulse tests. -/
namespace OperationalNetwork.EchoSource
open WordResponse
variable {A I : Type}

namespace Menu
variable (M : Menu A I)

/-- Forget which of the two runs came first. This test involves one
device at a time, and no constructed word or product of contrasts. -/
def Unaddressed (o : I) :=
  ∀ a (v : I → Int) i, M.run a (fun _ => v i) o + M.run (M.back a) (fun _ => v i) o =
    M.run a v i + M.run (M.back a) v i

theorem circuitTest {o : I} (blind : M.Unaddressed o) (a : Circuit A) (v : I → Int) (i : I) :
    M.eval a (fun _ => v i) o + M.eval (M.rev a) (fun _ => v i) o =
    M.eval a v i + M.eval (M.rev a) v i := by
  induction a with
  | zero => rfl
  | atom a => exact blind a v i
  | diff a b p q =>
    simp only [eval,rev]
    omega

/-- The reversed double circuit is operationally equal to itself.
Each of its two reversed inputs supplies one minus sign. -/
theorem doubleCircuit (x : List A) (v : I → Int) (i : I) :
    let a := M.series (M.input x) (M.input x)
    M.eval a v i + M.eval (M.rev a) v i = 2 * M.drive x (M.drive x v) i := by
  intro a
  have neg (s : I → Int) : M.drive x (fun j => -s j) i = -M.drive x s i := by
    have e := M.linear x (fun j => -s j) s i
    have z := M.linear x (fun _ => 0) (fun _ => 0) i
    simp only [Int.add_left_neg] at e
    simp only [Int.add_zero] at z
    omega
  dsimp only [a]
  rw [M.compose,M.represent,M.represent,M.composeBack,M.invert,
    show M.eval (M.rev (M.input x)) v = (fun j => -M.drive x v j) from funext (M.invert x v),neg]
  omega

theorem copies {o : I} (blind : M.Unaddressed o)
    (x : List A) (v : I → Int) (i : I) :
    M.drive x (M.drive x (fun _ => v i)) o = M.drive x (M.drive x v) i := by
  have e := M.circuitTest blind (M.series (M.input x) (M.input x)) v i
  have f := M.doubleCircuit x v i
  have g := M.doubleCircuit x (fun _ => v i) o
  dsimp only at f g
  omega

variable [DecidableEq I]

def Reciprocal := ∀ a i j, M.run (M.back a) (pulse i) j = M.run a (pulse j) i

structure Source (M : Menu A I) where
  ports : List I
  full : ∀ i, i ∈ ports
  port : I
  reciprocal : M.Reciprocal
  unaddressed : M.Unaddressed port

/-- Test the direction-forgotten response on individual impulses.
Integer linearity then covers every input. -/
theorem unaddressedIff (ports : List I) (full : ∀ j, j ∈ ports) (o : I) :
    M.Unaddressed o ↔ ∀ a i j,
      M.run a (fun _ => pulse j i) o + M.run (M.back a) (fun _ => pulse j i) o =
        M.run a (pulse j) i + M.run (M.back a) (pulse j) i := by
  refine ⟨fun h a i j => h a (pulse j) i,?_⟩
  intro h a v i
  let f := fun (w : I → Int) => M.run a (fun _ => w i) o + M.run (M.back a) (fun _ => w i) o
  let g := fun (w : I → Int) => M.run a w i + M.run (M.back a) w i
  refine pulseExt ports full f g ?_ ?_ (h a i) v
  · intro u w
    unfold f
    rw [M.add a (fun _ => u i) (fun _ => w i),M.add (M.back a) (fun _ => u i) (fun _ => w i)]
    omega
  intro u w
  unfold g
  rw [M.add,M.add]
  omega

variable {M}

def Source.bench (s : M.Source) : Bench M.drive where
  port := s.port
  word := M.append
  add := M.linear
  copy := M.copies s.unaddressed
  ceiling := by
    refine ⟨0,fun x => ?_⟩
    have e := M.copies s.unaddressed x (pulse s.port) s.port
    rw [show (fun _ : I => pulse s.port s.port) = ones I from
      funext fun _ => by simp [pulse,ones]] at e
    rw [e]
    exact M.passive s.ports s.full s.reciprocal x s.port

/-- The same finite raw tests decide a whole family of comparisons.
All histories and observers use the same compiled action. -/
theorem Source.geometry (s : M.Source) (p : Plural s.bench.q)
    (labels : List A) (full : ∀ a, a ∈ labels)
    {v w : I → Int} {i j : I} (left : 0 < v i) (right : 0 < w j) :
    let q := observe M.drive v i
    let t := observe M.drive w j
    WordResponse.Experiment q ∧ WordResponse.Experiment t ∧
    AtScale q t (w j) (v i) ∧ SameGeometry q t ∧
    (∀ x y, (∀ z, q (x ++ z) = q (y ++ z)) ↔ ∀ z, t (x ++ z) = t (y ++ z)) ∧
    Growth q steps 3 ∧ Growth q (ball q) 3 ∧ Growth t steps 3 ∧ Growth t (ball t) 3 :=
  M.wiring.observers s.bench p labels full left right

#print axioms copies
#print axioms Source.geometry
end Menu
end OperationalNetwork.EchoSource

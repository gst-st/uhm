import EchoClosure
set_option autoImplicit false

/-! Convert two anticommuting raw devices into the scalar tests of
the compiled instrument. The factors come from signed reversal and
the two passes, with no calibration by a reference reading. -/
namespace OperationalNetwork.EchoSource.Menu
open WordResponse (effect)

variable {A I : Type} {M : Menu A I} {a b : A}

theorem Axis.signedDrive (x : M.Axis a) (v : I → Int) :
    M.drive [a] v = (fun i => M.run a v i + M.run a v i) := by
  funext i
  simp only [drive,x.flip]
  omega

theorem Axis.cascade (x : M.Axis a) (y : M.Axis b) (v : I → Int) (i : I) :
    M.drive [a] (M.drive [b] v) i = 4 * M.run a (M.run b v) i := by
  simp only [x.signedDrive,y.signedDrive,M.add]
  omega

theorem Axis.single (x : M.Axis a) (B : Bench M.drive) : B.q [a] = 4 := by
  rw [Bench.q,x.cascade x,x.square,ones]
  rfl

theorem Axis.orthogonal (x : M.Axis a) (y : M.Axis b) (p : M.Apart a b)
    (B : Bench M.drive) : effect B.q [a] [b] = 0 := by
  rw [B.expand,x.cascade y,y.cascade x,p]
  omega

theorem Axis.readout {A I : Type} [DecidableEq I] {M : Menu A I} {a b : A}
    (s : M.Source) (x : M.Axis a) (y : M.Axis b)
    (p : M.Apart a b) :
    s.bench.q [a] = 4 ∧ s.bench.q [b] = 4 ∧ s.bench.q [a,b] = 8 ∧
    determinant s.bench.q a b = 64 ∧ s.bench.q (M.wiring.turn [a] [b]) = 64 := by
  have qa := x.single s.bench
  have qb := y.single s.bench
  have ab := x.orthogonal y p s.bench
  have pair : s.bench.q [a,b] = 8 := by
    rw [effect,List.cons_append,List.nil_append,qa,qb] at ab
    omega
  refine ⟨qa,qb,pair,?_,?_⟩
  · rw [determinant,qa,qb,pair]
    rfl
  have turn := M.wiring.areaLaw s.bench [a] [b]
  rw [s.bench.twice,area,s.bench.twice,s.bench.twice,qa,qb,ab] at turn
  omega

#print axioms Axis.signedDrive
#print axioms Axis.cascade
#print axioms Axis.single
#print axioms Axis.orthogonal
#print axioms Axis.readout
end OperationalNetwork.EchoSource.Menu

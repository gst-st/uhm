import ActicaHistory
set_option autoImplicit false

/-! Passive equality histories of self-application in a regular sector. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy
variable {A : Type} [DecidableEq A] (G : Arena A)

def orbit (a : A) (n : Nat) := run (fun x => G.mul x x) n a

theorem mirror (x : A) (n : Nat) : orbit G (G.rev x) n = G.rev (orbit G x n) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    change orbit G (G.mul (G.rev x) (G.rev x)) n = G.rev (orbit G (G.mul x x) n)
    rw [← G.backward,ih]

theorem inverseTie (x : A) : Same (orbit G x) (orbit G (G.rev x)) := by
  intro i j
  rw [mirror,mirror]
  refine ⟨congrArg G.rev,fun h => ?_⟩
  have e := congrArg G.rev h
  rwa [G.twice,G.twice] at e

omit [DecidableEq A] in
private theorem idle (n : Nat) : orbit G G.e n = G.e := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change orbit G (G.mul G.e G.e) n = _
    rwa [G.left]

omit [DecidableEq A] in
private theorem collapse {x : A} (h : G.mul x x = G.e) (n : Nat) :
    orbit G x (n+1) = G.e := by
  change orbit G (G.mul x x) n = G.e
  rw [h,idle]

omit [DecidableEq A] in
theorem delayedTie (x y : A) (a : x ≠ G.e) (b : y ≠ G.e)
    (p : G.mul x x = G.e) (q : G.mul y y = G.e) :
    Same (orbit G x) (orbit G y) := by
  intro i j
  cases i <;> cases j
  · exact iff_of_true rfl rfl
  · rw [collapse G p,collapse G q]; exact iff_of_false a b
  · rw [collapse G p,collapse G q]; exact iff_of_false (Ne.symm a) (Ne.symm b)
  rw [collapse G p,collapse G p,collapse G q,collapse G q]

private theorem fixed (x : A) : orbit G x 0 = orbit G x 1 ↔ x = G.e := by
  change x = G.mul x x ↔ _
  exact ⟨fun h => G.sameLeft (h.symm.trans (G.right x).symm),
    by rintro rfl; exact (G.left _).symm⟩

/-- Exact, including the trivial sector. Either some inverse pair is
indistinguishable, or all nonidentity orbits reach idle in one step. -/
theorem sectorIff : (∀ x y, Same (orbit G x) (orbit G y) → x = y) ↔
    (∀ x y, x ≠ G.e → y ≠ G.e → x = y) := by
  constructor
  · intro split x y a b
    have sq (z : A) : G.mul z z = G.e := by
      calc
        _ = G.mul (G.rev z) z := congrArg (fun t => G.mul t z) (split _ _ (inverseTie G z))
        _ = _ := G.undo _
    exact split _ _ (delayedTie G x y a b (sq x) (sq y))
  intro small x y same
  have eq := (fixed G x).symm.trans ((same 0 1).trans (fixed G y))
  by_cases a : x = G.e
  · exact a.trans (eq.mp a).symm
  exact small x y a (fun b => a (eq.mpr b))

#print axioms sectorIff
#print axioms inverseTie
end OperationalNetwork.Actica.Temporal

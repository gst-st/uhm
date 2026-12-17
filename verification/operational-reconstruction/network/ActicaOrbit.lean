import ActicaMarker
set_option autoImplicit false

/-! A common moving value under self-application gives another
experiment on exactly the same set of regular actions. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy

variable {X : Type} [DecidableEq X] (G : Arena X) (x : X)

def beaconOf := beacon (fun a => G.mul a a) id

local notation "seen" => Hits (fun a => G.mul a a) x

omit [DecidableEq X] in
private theorem double (a b : X) (e : G.mul a b = G.mul b a) :
    G.mul a (G.mul b b) = G.mul (G.mul b b) a := by
  rw [← G.assoc,e,G.assoc,e,← G.assoc]

omit [DecidableEq X] in
private theorem forward (a b : X) (e : G.mul a b = G.mul b a) (n : Nat) :
    G.mul a (orbit G b n) = G.mul (orbit G b n) a := by
  induction n generalizing b with
  | zero => exact e
  | succ n ih => exact ih _ (double G a b e)

omit [DecidableEq X] in
theorem sameRay {a b : X} (p : seen a) (q : seen b) :
    G.mul a b = G.mul b a := by
  obtain ⟨i,rfl⟩ := p
  obtain ⟨j,rfl⟩ := q
  exact forward G _ _ (forward G x x rfl i).symm j

theorem touches (yes : (beaconOf G).Different x id) (i j : X) (ne : i ≠ j) :
    seen i ∨ seen j := by
  have law := (markerIff (fun a => G.mul a a) id x G.names G.full i j).mp
    (fun tie => ne (yes j i tie))
  exact law.2.1

private theorem central (yes : (beaconOf G).Different x id) {a : X}
    (p : seen a) (b : X) : G.mul a b = G.mul b a := by
  by_cases e : a = G.e
  · rw [e,G.left,G.right]
  have ne : b ≠ G.mul a b := by
    intro r
    exact e (G.sameRight (r.symm.trans (G.left b).symm))
  rcases touches G x yes _ _ ne with h|h
  · exact sameRay G x p h
  have eq := sameRay G x p h
  rw [G.assoc] at eq
  exact G.sameLeft eq

/-- Even allowing one unvisited line, every visited value must be
central. Thus a noncommuting pair obstructs full naming. -/
theorem abelian (yes : (beaconOf G).Different x id) (a b : X) : G.mul a b = G.mul b a := by
  by_cases e : a = b
  · rw [e]
  rcases touches G x yes a b e with p|q
  · exact central G x yes p b
  exact (central G x yes q a).symm

/-- The two possible obstructions are two never-visited sites
and a pair whose two lamps are always complementary. -/
theorem orbitIff : (beaconOf G).Different x id ↔
    ∀ i j, i ≠ j → Split (fun a => G.mul a a) x i j := by
  constructor
  · intro yes i j ne
    exact ((markerIff _ id x G.names G.full i j).mp fun t => ne (yes j i t)).2
  intro every i j tie
  apply Decidable.byContradiction
  intro ne
  exact (markerIff _ id x G.names G.full j i).mpr ⟨ne,every j i ne⟩ tie

#print axioms sameRay
#print axioms abelian
#print axioms orbitIff
end OperationalNetwork.Actica.Temporal

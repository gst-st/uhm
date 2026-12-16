import ActicaOrbit
import ActicaStartup
import ActicaWireExperiment
set_option autoImplicit false

/-! From the spatial coincidence of one internally moving element
to three acquisition orders. No order on the line names is given to
the selector. Positions of contacts are explicit structural data. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy Wire SquareMotion

abbrev Ring := Fin 11

def addition : Arena Ring where
  names := List.finRange 11
  full := List.mem_finRange
  e := 0
  mul := (· + ·)
  left := by decide
  right := by decide
  assoc := by decide
  access a := ⟨0-a,by revert a; decide⟩

def advance (a : Ring) := addition.mul a a

private theorem visits : ∀ x y : Ring, x ≠ 0 → y ≠ 0 →
    ∃ j : Fin 10, run advance j.val x = y := by decide

theorem covers (x : Ring) (nz : x ≠ 0) (y : Ring) (hy : y ≠ 0) : Hits advance x y := by
  obtain ⟨j,e⟩ := visits x y nz hy
  exact ⟨j.val,e⟩

private theorem third : ∀ i j : Ring, ∃ k : Ring, k ≠ 0 ∧ k ≠ i ∧ k ≠ j := by decide

theorem illuminated {I : Type} (pin : I → Ring) (x : Ring) (nz : x ≠ 0) :
    (beacon advance pin).Different x id ↔ ∀ i j, pin i = pin j → i = j := by
  constructor
  · intro names i j eq
    apply names j i
    intro s t
    simp only [Opening.trace,beacon,id,eq]
  intro inj i j tie
  apply inj
  apply Decidable.byContradiction
  intro ne
  apply (markerIff advance pin x addition.names addition.full j i).mpr _ tie
  obtain ⟨k,nonzero,a,b⟩ := third (pin j) (pin i)
  obtain ⟨t,e⟩ := covers x nz k nonzero
  refine ⟨ne,?_,t,by rw [e]; exact a,by rw [e]; exact b⟩
  by_cases h : pin j = 0
  · exact .inr (covers _ nz _ fun eq => ne (h.trans eq.symm))
  exact .inl (covers _ nz _ h)

variable {P A : Type} (pin : Line P A → Ring)

def Ports :=
  (∀ i j, pin (.inl i) = pin (.inl j) → i = j) ∧
  (∀ p q, pin (.inr (.inl p)) = pin (.inr (.inl q)) → p = q) ∧
  (∀ a b, pin (.inr (.inr a)) = pin (.inr (.inr b)) → a = b)

private theorem idle (n : Nat) : run advance n 0 = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem orderIff (x : Ring) : Ordered (beacon advance pin) x ↔ x ≠ 0 ∧ Ports pin := by
  by_cases nz : x = 0
  · subst x
    refine iff_of_false (fun h => ?_) (fun h => h.1 rfl)
    apply (by decide : (0 : Site) ≠ 1)
    apply h.1 1 0
    intro i j
    simp only [Opening.trace,beacon,idle]
  have ports : Ordered (beacon advance pin) x ↔ Ports pin :=
    and_congr (illuminated (fun i => pin (.inl i)) x nz)
      (and_congr (illuminated (fun p => pin (.inr (.inl p))) x nz)
        (illuminated (fun a => pin (.inr (.inr a))) x nz))
  exact ports.trans (and_iff_right nz).symm

/-- Same assembly controller for both order laws. Its clock is the
observed dynamics. No state count or oracle depth is passed to walk. -/
theorem experiment (layout : Line Letter State → Ring) (x : Ring) (X : Pair State)
    (width : Nat) (z : Site → State) :
    (∃ n, verdict (walk (beacon advance layout) (laboratory X width) G Prod.snd x z n)) ↔
      (x ≠ 0 ∧ Ports layout) ∧ X.G.mul X.a X.b ≠ X.G.mul X.b X.a ∧ 4 ≤ width := by
  have light : Contrast (fun q : State => q.2) := ⟨(false,0),(false,1),by decide⟩
  rw [launch _ _ _ _ _ _ addition.names addition.full light,orderIff,← squareTest]
  unfold Feasible
  rw [Bus.independentIff _ _ _ light,Bus.Viable]
  simp only [and_assoc]

#print axioms illuminated
#print axioms orderIff
#print axioms experiment
end OperationalNetwork.Actica.Temporal

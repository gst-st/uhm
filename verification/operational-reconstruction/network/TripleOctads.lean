import TripleStability

/-! Alternating eight-term contrasts on the transversals of three
disjoint pairs. For each omitted label there are 5 · 3 matchings.
Every inner product used below is checked against the actual incidence
table and transferred by an integer cast to the measurement field. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind

private abbrev Duo := Fin 7 × Fin 7
private abbrev Matching := Duo × Duo × Duo

-- Lexicographic by omitted label, then by the partner of the smallest
-- remaining label, recursively.
private def matching (j : Fin 105) : Matching :=
  #[((1,2),(3,4),(5,6)), ((1,2),(3,5),(4,6)), ((1,2),(3,6),(4,5)),
    ((1,3),(2,4),(5,6)), ((1,3),(2,5),(4,6)), ((1,3),(2,6),(4,5)),
    ((1,4),(2,3),(5,6)), ((1,4),(2,5),(3,6)), ((1,4),(2,6),(3,5)),
    ((1,5),(2,3),(4,6)), ((1,5),(2,4),(3,6)), ((1,5),(2,6),(3,4)),
    ((1,6),(2,3),(4,5)), ((1,6),(2,4),(3,5)), ((1,6),(2,5),(3,4)),
    ((0,2),(3,4),(5,6)), ((0,2),(3,5),(4,6)), ((0,2),(3,6),(4,5)),
    ((0,3),(2,4),(5,6)), ((0,3),(2,5),(4,6)), ((0,3),(2,6),(4,5)),
    ((0,4),(2,3),(5,6)), ((0,4),(2,5),(3,6)), ((0,4),(2,6),(3,5)),
    ((0,5),(2,3),(4,6)), ((0,5),(2,4),(3,6)), ((0,5),(2,6),(3,4)),
    ((0,6),(2,3),(4,5)), ((0,6),(2,4),(3,5)), ((0,6),(2,5),(3,4)),
    ((0,1),(3,4),(5,6)), ((0,1),(3,5),(4,6)), ((0,1),(3,6),(4,5)),
    ((0,3),(1,4),(5,6)), ((0,3),(1,5),(4,6)), ((0,3),(1,6),(4,5)),
    ((0,4),(1,3),(5,6)), ((0,4),(1,5),(3,6)), ((0,4),(1,6),(3,5)),
    ((0,5),(1,3),(4,6)), ((0,5),(1,4),(3,6)), ((0,5),(1,6),(3,4)),
    ((0,6),(1,3),(4,5)), ((0,6),(1,4),(3,5)), ((0,6),(1,5),(3,4)),
    ((0,1),(2,4),(5,6)), ((0,1),(2,5),(4,6)), ((0,1),(2,6),(4,5)),
    ((0,2),(1,4),(5,6)), ((0,2),(1,5),(4,6)), ((0,2),(1,6),(4,5)),
    ((0,4),(1,2),(5,6)), ((0,4),(1,5),(2,6)), ((0,4),(1,6),(2,5)),
    ((0,5),(1,2),(4,6)), ((0,5),(1,4),(2,6)), ((0,5),(1,6),(2,4)),
    ((0,6),(1,2),(4,5)), ((0,6),(1,4),(2,5)), ((0,6),(1,5),(2,4)),
    ((0,1),(2,3),(5,6)), ((0,1),(2,5),(3,6)), ((0,1),(2,6),(3,5)),
    ((0,2),(1,3),(5,6)), ((0,2),(1,5),(3,6)), ((0,2),(1,6),(3,5)),
    ((0,3),(1,2),(5,6)), ((0,3),(1,5),(2,6)), ((0,3),(1,6),(2,5)),
    ((0,5),(1,2),(3,6)), ((0,5),(1,3),(2,6)), ((0,5),(1,6),(2,3)),
    ((0,6),(1,2),(3,5)), ((0,6),(1,3),(2,5)), ((0,6),(1,5),(2,3)),
    ((0,1),(2,3),(4,6)), ((0,1),(2,4),(3,6)), ((0,1),(2,6),(3,4)),
    ((0,2),(1,3),(4,6)), ((0,2),(1,4),(3,6)), ((0,2),(1,6),(3,4)),
    ((0,3),(1,2),(4,6)), ((0,3),(1,4),(2,6)), ((0,3),(1,6),(2,4)),
    ((0,4),(1,2),(3,6)), ((0,4),(1,3),(2,6)), ((0,4),(1,6),(2,3)),
    ((0,6),(1,2),(3,4)), ((0,6),(1,3),(2,4)), ((0,6),(1,4),(2,3)),
    ((0,1),(2,3),(4,5)), ((0,1),(2,4),(3,5)), ((0,1),(2,5),(3,4)),
    ((0,2),(1,3),(4,5)), ((0,2),(1,4),(3,5)), ((0,2),(1,5),(3,4)),
    ((0,3),(1,2),(4,5)), ((0,3),(1,4),(2,5)), ((0,3),(1,5),(2,4)),
    ((0,4),(1,2),(3,5)), ((0,4),(1,3),(2,5)), ((0,4),(1,5),(2,3)),
    ((0,5),(1,2),(3,4)), ((0,5),(1,3),(2,4)), ((0,5),(1,4),(2,3))][j.val]

private def disjoint (u v : Duo) : Prop :=
  u.1 ≠ v.1 ∧ u.1 ≠ v.2 ∧ u.2 ≠ v.1 ∧ u.2 ≠ v.2

private instance (u v : Duo) : Decidable (disjoint u v) := by unfold disjoint; infer_instance

private def sign (b : Fin 35) (u : Duo) : Int :=
  (if has b u.1 then 1 else 0) - (if has b u.2 then 1 else 0)

private def entry (j : Fin 105) (b : Fin 35) : Int :=
  let m := matching j
  sign b m.1 * sign b m.2.1 * sign b m.2.2

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]

def octad (j : Fin 105) (b : Fin 35) : F := (entry j b : F)

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 4096 in
theorem octad_matchings : ∀ j : Fin 105,
    (let m := matching j
     let x := m.1
     let y := m.2.1
     let z := m.2.2
     x.1 < x.2 ∧ y.1 < y.2 ∧ z.1 < z.2 ∧ x.1 < y.1 ∧ y.1 < z.1 ∧
     disjoint x y ∧ disjoint x z ∧ disjoint y z) ∧
    (∀ i : Fin 105, matching j = matching i → j = i) := by
  decide +kernel

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 4096 in
private theorem norm_cert : ∀ j : Fin 105,
    total (fun b => entry j b * entry j b) = (8 : Int) := by
  decide +kernel

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 4096 in
private theorem node_cert : ∀ (j : Fin 105) (i : Fin 7),
    total (fun b => if has b i then entry j b else 0) = (0 : Int) := by
  decide +kernel

set_option maxHeartbeats 12000000 in
set_option maxRecDepth 4096 in
private theorem pair_cert : ∀ (j : Fin 105) (e : Fin 21),
    total (fun b => if hits e b then entry j b else 0) = (0 : Int) := by
  decide +kernel

set_option maxHeartbeats 12000000 in
set_option maxRecDepth 4096 in
private theorem inner_cert : ∀ b c : Fin 35,
    (∃ e : Fin 21, hits e b = true ∧ hits e c = true) →
    total (fun j => entry j b * entry j c) = (if b = c then 24 else -6 : Int) := by
  decide +kernel

private theorem transfer {n : Nat} (x : Fin n → Int) :
    total (fun i => (x i : F)) = ((total x : Int) : F) := by
  induction n with
  | zero => exact Ring.intCast_zero.symm
  | succ n ih =>
    rw [step, ih (fun i => x i.succ)]
    unfold total
    rw [Fin.foldr_succ (n := n)]
    exact (Ring.intCast_add (α := F) (x 0) (total (fun i : Fin n => x i.succ))).symm

theorem octad_node (j : Fin 105) (i : Fin 7) :
    nodeSum (octad j : Fin 35 → F) i = 0 := by
  have h := transfer (F := F) (fun b => if has b i then entry j b else 0)
  rw [node_cert, Ring.intCast_zero] at h
  refine Eq.trans (sum_eq ?_) h
  intro b
  cases has b i
  · exact Ring.intCast_zero.symm
  · rfl

theorem octad_pair (j : Fin 105) (e : Fin 21) :
    pairSum (octad j : Fin 35 → F) e = 0 := by
  have h := transfer (F := F) (fun b => if hits e b then entry j b else 0)
  rw [pair_cert, Ring.intCast_zero] at h
  refine Eq.trans (sum_eq ?_) h
  intro b
  cases hits e b
  · exact Ring.intCast_zero.symm
  · rfl

theorem octad_norm (j : Fin 105) : sqNorm (octad j : Fin 35 → F) = 8 := by
  unfold sqNorm octad
  simp only [← Ring.intCast_mul, transfer, norm_cert]
  exact (Ring.intCast_natCast (α := F) 8).trans (Semiring.natCast_eq_ofNat 8)

theorem octad_inner (b c : Fin 35) (e : Fin 21)
    (hb : hits e b = true) (hc : hits e c = true) :
    total (fun j => (octad j b : F) * octad j c) = (if b = c then 24 else -6) := by
  unfold octad
  simp only [← Ring.intCast_mul, transfer, inner_cert b c ⟨e,hb,hc⟩]
  by_cases h : b = c
  · rw [ite_eq_left h, ite_eq_left h]
    exact (Ring.intCast_natCast (α := F) 24).trans (Semiring.natCast_eq_ofNat 24)
  · rw [ite_eq_right h, ite_eq_right h]
    rw [Ring.intCast_neg]
    exact congrArg (fun x : F => -x) ((Ring.intCast_natCast (α := F) 6).trans (Semiring.natCast_eq_ofNat 6))

end UHM.Triples

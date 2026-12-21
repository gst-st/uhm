import ActicaControlCopy
import ActicaControlStock
set_option autoImplicit false

/-! Realize a fixed pair of disjoint transfers with the extra donor
inside the total stock. The admissible region is the actual Valid
predicate of Autogeny, and its preservation is proved at each step. -/
namespace UHM.ControlSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace BondTree ControlBit ControlOrder ControlStock ControlNetwork
open MotionSource (charge)

variable {V : Type} [DecidableEq V] {vs : List V} {K : Field V → Bool}
    {e : Edge V} {k : V}

def sites (vs : List V) := none :: vs.map some

omit [DecidableEq V] in
theorem complete (all : ∀ i, i ∈ vs) (j : Option V) : j ∈ sites vs := by
  cases j with
  | none => exact List.mem_cons_self
  | some i => exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨i,all _,rfl⟩)

omit [DecidableEq V] in
theorem distinct (nd : vs.Nodup) : (sites vs).Nodup :=
  List.nodup_cons.mpr ⟨by simp,nd.map some (fun _ _ h eq => h (Option.some.inj eq))⟩

theorem preserve (K : Field V → Bool) (e : Edge V) (k : V) :
    Safe (valid K) (tick K e k) :=
  fun x h => safe (valid K) (exchange (donor k)) _
    (safe (valid K) (exchange (pair e)) x h)

theorem conserved (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (z : Field (Option V)) :
    charge (sites vs) (tick K e k z) = charge (sites vs) z :=
  (ControlCopy.cost (distinct nd) (complete all) (valid K) (donor k)
    (act (valid K) (pair e) z)).trans
    (ControlCopy.cost (distinct nd) (complete all) (valid K) (pair e) z)

variable [DecidableEq (Field (Option V))]

abbrev source (vs : List V) (K : Field V → Bool) (e : Edge V) (k : V) : AutRealObj :=
  { Rooted.realization (tick K e k) (charge (sites vs)) with
    Valid := fun z => valid K z = true }

def certificate (nd : vs.Nodup) (all : ∀ i, i ∈ vs) :
    SelfReproCert (source vs K e k) where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next z h := ⟨_,congrArg some (Start.direct_step (tick K e k) z),
    preserve K e k z h,conserved nd all z⟩

theorem trajectory (nd : vs.Nodup) (all : ∀ i, i ∈ vs) {x : Field V} (h : Fork K e x k) :
    let z := load x
    let R := Rooted.rooted (tick K e k) z
    let M := source vs K e k
    let c : SelfReproCert M := certificate nd all
    let run := fun n => (Nat.repeat (update c) n (⟨z,h.2.2.1⟩ : State M)).val
    SatAll13Act R ∧ SatA5_inj R ∧ (∀ a, R.IsAnchor a ↔ a = Loom.loc z) ∧
      (∀ n, valid K (run n) = true ∧ charge (sites vs) (run n) = charge (sites vs) z ∧
        Nat.repeat (fun a => R.act a a) n (Loom.loc z) = Loom.loc (run n)) ∧
      run 3 = z ∧ run 1 ≠ z ∧ run 1 (some k) = false ∧ run 2 (some k) = true := by
  intro z R M c run
  have step (n : Nat) : run (n+1) = tick K e k (run n) :=
    (Option.some.inj (executes c (Nat.repeat (update c) n (⟨z,h.2.2.1⟩ : State M))).2.1).symm.trans
      (Start.direct_step _ _)
  obtain ⟨a,b,l⟩ := Rooted.axioms (tick K e k) z
  obtain ⟨⟨p,d⟩,_,_,_,off,on⟩ := readout h
  refine ⟨a,b,l,?_,?_,?_,?_,?_⟩
  · intro n
    induction n with
    | zero => exact ⟨h.2.2.1,rfl,rfl⟩
    | succ n ih =>
      rw [step,Nat.repeat,ih.2.2]
      exact ⟨preserve K e k _ ih.1,(conserved nd all _).trans ih.2.1,Rooted.closed _ _ _⟩
  · rw [step 2,step 1,step 0]; exact p
  · rw [step 0]; exact d
  · rw [step 0]; exact off
  rw [step 1,step 0]; exact on

end UHM.ControlSource

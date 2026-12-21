import ActicaSignLineage
import ActicaAncestorCount
import ActicaFibreCost
set_option autoImplicit false

/-! Relative amplification equals the minimum hidden alphabet for a
single prepared reversible implementation of the whole word, provided
the target is reachable. The archive may rule out every target. -/
namespace UHM.AgreementCost
open SignLineage ArrowAssembly AncestorCount

variable {V X : Type} {vs : List V}

def fieldEq (vs : List V) (all : ∀ i, i ∈ vs) : DecidableEq (Field V) := fun f g =>
  if h : vs.all (fun i => f i == g i) = true then
    .isTrue (funext fun i => eq_of_beq (List.all_eq_true.mp h i (all i)))
  else .isFalse (fun e => h (by simp [e]))

variable [DecidableEq V] (nd : vs.Nodup) (all : ∀ i, i ∈ vs)

def factor (vs : List V) (a : Route V) := 2 ^ (vs.length - k vs a.parent)

include nd all

/-- Translate by any one successful input. The whole fibre then
reduces to agreement with zero on the ancestors that are still used. -/
theorem multiplicity (a : Route V) (d : Field V) {test : Field V → Bool}
    (ok : ∀ x, test x = true ↔ act x a = act d a) :
    count vs test = factor vs a := by
  rw [← countShift nd all d test]
  apply countSign nd all a.parent false
  intro x
  rw [ok,funext_iff]
  have cancel (u v : Bool) : (u ^^ v) = v ↔ u = false := by
    cases u <;> cases v <;> decide
  simp only [translate,cancel]

variable {R : V → X → X → Prop} {p : Field V} {root : V}

/-- The two signs have identical preimage sizes. -/
theorem branch (a : Route V) (hp : Consistent a p) {test : Field V → Bool}
    (ok : ∀ x, test x = true ↔ act x a = p) : count vs test = factor vs a := by
  obtain ⟨d,rfl⟩ := (attainable vs all a p).mpr hp
  exact multiplicity nd all a d ok

omit nd all [DecidableEq V] in
private theorem shifted (a : Route V) (x d : Field V)
    (reach : Reached R root) (hp : Valid R (act d a)) :
    Valid R (act (fun i => x i ^^ d i) a) ↔ ∃ b, ∀ i, x (a.parent i) = b := by
  rw [two R reach hp]
  have cancel (u v : Bool) : (u ^^ v) = v ↔ u = false := by
    cases u <;> cases v <;> decide
  have inv (u v : Bool) : (u ^^ v) = !v ↔ u = true := by
    cases u <;> cases v <;> decide
  simp only [funext_iff,translate,ArrowAssembly.flip,cancel,inv]
  constructor
  · rintro (h|h)
    · exact ⟨false,h⟩
    exact ⟨true,h⟩
  rintro ⟨b,h⟩
  cases b
  · exact .inl h
  exact .inr h

theorem hits (reach : Reached R root) (hp : Valid R p) (a : Route V)
    (feasible : Consistent a p) {test : Field V → Bool}
    (ok : ∀ x, test x = true ↔ Valid R (act x a)) :
    count vs test = 2 * factor vs a ∧
      count vs test * 2 ^ (k vs a.parent - 1) = (assignments vs).length := by
  obtain ⟨d,rfl⟩ := (attainable vs all a p).mpr feasible
  rw [← countShift nd all d test]
  have eq (x) := (ok (fun i => x i ^^ d i)).trans (shifted a x d reach hp)
  exact ⟨countAgreement nd all root a.parent eq,agreementRate nd all root a.parent eq⟩

omit nd all [DecidableEq V] in
theorem incompatible (reach : Reached R root) (hp : Valid R p) (a : Route V)
    (bad : ¬ Consistent a p) (x : Field V) : ¬ Valid R (act x a) := by
  intro success
  rcases (two R reach hp).mp success with e|e
  · exact bad (e ▸ required a x)
  have same : act (ArrowAssembly.flip x) a = p := by rw [reverse,e]; funext i; simp [ArrowAssembly.flip]
  exact bad (same ▸ required a (ArrowAssembly.flip x))

variable [DecidableEq (Field V)]

theorem size (a : Route V) :
    FibreCost.width (assignments vs) (fun x => act x a) = factor vs a := by
  let m := fun x => act x a
  have occupied (d : Field V) :
      (FibreCost.fibre (assignments vs) m (m d)).length = factor vs a := by
    unfold FibreCost.fibre
    rw [← List.countP_eq_length_filter]
    exact multiplicity nd all a d (fun _ => decide_eq_true_iff)
  apply Nat.le_antisymm
  · apply (FibreCost.width_le _ _ _).mpr
    intro y _
    cases e : FibreCost.fibre (assignments vs) m y with
    | nil => exact Nat.zero_le _
    | cons d t =>
      have same : m d = y := (FibreCost.member.mp (show d ∈ FibreCost.fibre (assignments vs) m y
        from e.symm ▸ List.mem_cons_self)).2
      exact Nat.le_of_eq (e ▸ same ▸ occupied d)
  let y := m (fun _ => false)
  have h := (FibreCost.width_le (assignments vs) m _).mp (Nat.le_refl _) y (complete all y)
  rw [← occupied (fun _ => false)]
  exact h

theorem capacity (a : Route V) (m : Nat) :
    (∃ e : Fin m, ∃ q : FibreCost.Shuffle (Field V × Fin m),
      ∀ x, (q.run (x,e)).1 = act x a) ↔ factor vs a ≤ m := by
  rw [FibreCost.blank (assignments vs) (nodup nd) (complete all) (fun x => act x a),
    size nd all]
  have pos : 1 ≤ factor vs a := Nat.pow_pos (by decide)
  rw [Nat.max_eq_right pos]

/-- With consistent transport the gain in compatible starts gives the
exact auxiliary capacity threshold for reversible execution. -/
theorem exchangeRate (reach : Reached R root) (hp : Valid R p) (a : Route V)
    (feasible : Consistent a p) {test : Field V → Bool}
    (ok : ∀ x, test x = true ↔ Valid R (act x a)) (m : Nat) :
    (∃ e : Fin m, ∃ q : FibreCost.Shuffle (Field V × Fin m),
      ∀ x, (q.run (x,e)).1 = act x a) ↔ count vs test ≤ 2 * m := by
  rw [capacity nd all,(hits nd all reach hp a feasible ok).1]
  exact ⟨Nat.mul_le_mul_left 2, fun h => Nat.le_of_mul_le_mul_left h (by decide)⟩

end UHM.AgreementCost

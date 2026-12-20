import ActicaCausalPool
set_option autoImplicit false

/-! Counterfactual commands at a common signal. All horizon statements
below concern actual paired runs. No oracle about an infinite future
is used in a birth or in a finite decision. -/
namespace UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Brood

variable {r q : Rule} {m g : Table} {s i j t N : Nat}

/-- Each comparison holds the second input fixed. The common signal
can be either endpoint of the pair. -/
def Separates (r : Rule) (i j t : Nat) :=
  play r.act i j t ≠ play r.act j j t ∨ play r.act i i t ≠ play r.act j i t

private theorem shift_run (h : Follows m i j t) (d v : Nat) (le : d+v ≤ t) :
    play m (i+d) (j+d) v = i+d+v := by
  apply follows_run
  intro a lt
  rw [Nat.add_assoc,Nat.add_assoc j]
  exact h _ (by omega)

/-- A finite triangle of comparisons from just two return trials.
Time spent shifting the younger probe must be charged to the horizon. -/
theorem panel :
    Survives r.act s t ↔ ∀ i j v, s ≤ i → i < j → j+v ≤ s+t+1 → Separates r i j v := by
  constructor
  · intro ok i j v lo lt upper
    unfold Separates
    rw [r.law.self,r.law.self]
    rcases ok with slow|fast
    · left
      have run := shift_run ((r.law.neighbors (Or.inl rfl) t).mp slow)
        (j-(s+1)) v (by omega)
      rw [show s+(j-(s+1))=j-1 by omega,show s+1+(j-(s+1))=j by omega] at run
      have le := r.law.mono (show i ≤ j-1 by omega) (Nat.le_refl j) v
      omega
    right
    have run := shift_run ((r.law.neighbors (Or.inr rfl) t).mp fast) (i-s) v (by omega)
    rw [show s+1+(i-s)=i+1 by omega,show s+(i-s)=i by omega] at run
    have le := r.law.mono (show i+1 ≤ j by omega) (Nat.le_refl i) v
    omega
  intro all
  have e := all s (s+1) t (Nat.le_refl _) (Nat.lt_succ_self _) (by omega)
  unfold Separates at e
  rw [r.law.self,r.law.self] at e
  exact e.imp id Ne.symm

theorem profiles :
    Persists r s ↔ ∀ i j t, s ≤ i → i < j → Separates r i j t := by
  constructor
  · exact fun keep i j t lo lt => panel.mp (keep (j+t)) i j t lo lt (by omega)
  exact fun all t => panel.mpr fun i j v lo lt _ => all i j v lo lt

theorem settled_lock (settled : Settles r.act g) :
    Persists r s ↔ Locked r.act s := by
  constructor
  · intro keep
    apply (r.law.at_boundary settled).mp
    rintro ⟨a,b⟩
    obtain ⟨u,p⟩ := settled s (s+1)
    obtain ⟨v,q⟩ := settled (s+1) s
    have l := p (u+v) (by omega)
    have h := q (u+v) (by omega)
    rcases keep (u+v+1) with bad|bad <;> apply bad <;> omega
  intro lock t
  exact (r.law.endures.mp lock).imp (fun h => h t) (fun h => h t)

theorem scales (settled : Settles r.act g) (no : NoLastLoss r.act) :
    Persists r 0 ↔ Responds g := by
  rw [r.law.immediate settled no,r.law.exclusive_iff settled,settled_lock settled]

/-- Finite mode certificates are about the tracking predicate, not all
response magnitudes. Repeat a mode in the actual signal trajectory. -/
theorem pump (d : Modes m N) (h : Follows m i j N) : Tracks m i j := by
  obtain ⟨p,q,lt,le,eq⟩ := d.loop
  have shifted (k : Nat) : d.mode (p+k) = d.mode (q+k) := by
    induction k with
    | zero => exact eq
    | succ k ih => exact d.next _ _ ih
  intro u
  induction u using Nat.strongRecOn with
  | ind u ih =>
    by_cases small : u < q
    · exact h _ (by omega)
    let v := u-q+p
    have mode := shifted (j+(u-q))
    rw [show p+(j+(u-q))=j+v by unfold v;omega,show q+(j+(u-q))=j+u by omega] at mode
    exact (d.reads (i+v) (j+v) (i+u) (j+u) (by omega) mode).mp
      (ih v (by unfold v;omega))

theorem finite (d : Modes r.act N) :
    Persists r s ↔ Survives r.act s N := by
  refine ⟨fun keep => keep _,fun ok t => ?_⟩
  rcases ok with lag|lead
  · have tr := pump d ((r.law.neighbors (Or.inl rfl) N).mp lag)
    exact Or.inl ((r.law.neighbors (Or.inl rfl) t).mpr (fun a _ => tr a))
  have tr := pump d ((r.law.neighbors (Or.inr rfl) N).mp lead)
  exact Or.inr ((r.law.neighbors (Or.inr rfl) t).mpr (fun a _ => tr a))

theorem finite_loss (d : Modes r.act N) : Lost r s ↔ ¬ Survives r.act s N := by
  constructor
  · rintro ⟨t,hit⟩ ok
    exact hit ((finite d).mpr ok t)
  exact fun hit => ⟨N,hit⟩

theorem forecast {K : Nat} {xs : List Rule} (member : r ∈ xs) (other : q ∈ xs)
    (a : Modes r.act N) (b : Modes q.act K) (s : Nat) :
    Prevails (census xs s r) (census xs s q) ↔ Survives r.act s N ∧ ¬ Survives q.act s K := by
  rw [classification member other,finite a,finite_loss b]

end UHM.Source.Feedback.Pool

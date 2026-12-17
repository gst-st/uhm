import BellFork
set_option autoImplicit false

/-! Sharpness of the fork budget at every finite horizon. The stream
depends on the horizon. All echo witnesses already occur among the
first 1 + n*k starts, which cover the entire infinite stream. -/
namespace OperationalNetwork.Bell.Fork
open Clock

/-- For n positive, emit y at tick n*y-1 for y = 1,...,k. -/
def pulses (n k i : Nat) : Nat :=
  if i < n*k ∧ (i+1) % n = 0 then (i+1) / n else 0

def catalogue (n k : Nat) :=
  (List.range (1 + n*k)).map (fun i => block (pulses n k) i n)

private theorem quiet (n k x j : Nat) (lt : j < n) :
    block (pulses n k) (n*x) j = List.replicate j 0 := by
  refine List.eq_replicate_iff.mpr ⟨Clock.length ..,fun y h => ?_⟩
  obtain ⟨a,l,rfl⟩ := (Clock.mem ..).mp h
  unfold pulses
  rw [Nat.add_assoc,Nat.mul_add_mod,Nat.mod_eq_of_lt (show a+1 < n by omega)]
  simp

private theorem tailZero (n k i j : Nat) (le : n*k ≤ i) :
    block (pulses n k) i j = List.replicate j 0 := by
  refine List.eq_replicate_iff.mpr ⟨Clock.length ..,fun y h => ?_⟩
  obtain ⟨a,_,rfl⟩ := (Clock.mem ..).mp h
  exact ite_eq_right (fun h => (show ¬ i+a < n*k by omega) h.1)

theorem pulseEcho (n k : Nat) :
    Echo (fun i => i ≤ n*k) (pulses n k) (List.range (k+1)) n := by
  intro y hy j lt
  have start : block (pulses n k) 0 j = List.replicate j 0 := quiet n k 0 j lt
  rw [start]
  by_cases z : y = 0
  · refine ⟨n*k,Nat.le_refl _,?_⟩
    rw [z,tailZero _ _ _ _ (Nat.le_refl _),List.replicate_succ]
  have pos := Nat.zero_lt_of_lt lt
  have a := Nat.mul_pos pos (show 0 < y by omega)
  have b := Nat.mul_le_mul_left n (Nat.le_of_lt_succ (List.mem_range.mp hy))
  refine ⟨n*y-1,by omega,?_⟩
  rw [block,pulses,Nat.sub_add_cancel a,quiet n k y j lt,
    ite_eq_left ⟨by omega,Nat.mul_mod_right n y⟩,Nat.mul_div_cancel_left y pos]

theorem pulseCover (n k : Nat) :
    Covers (fun _ => True) (pulses n k) n (catalogue n k) := by
  intro i _
  apply List.mem_map.mpr
  by_cases l : i < n*k
  · exact ⟨i,List.mem_range.mpr (by omega),rfl⟩
  refine ⟨n*k,List.mem_range.mpr (by omega),?_⟩
  exact (tailZero n k _ n (Nat.le_refl _)).trans (tailZero n k i n (by omega)).symm

private theorem once (m : Nat) : (List.range m).Nodup := by
  induction m with
  | zero => exact .nil
  | succ m ih =>
    rw [List.range_succ]
    exact List.perm_append_comm.nodup (List.nodup_cons.mpr ⟨by simp,ih⟩)

/-- The exhibited catalogue attains the lower bound even when every
starting time is allowed. This includes n = 0 and k = 0. -/
theorem sharp (n k : Nat) :
    Echo (fun _ => True) (pulses n k) (List.range (k+1)) n ∧
    Covers (fun _ => True) (pulses n k) n (catalogue n k) ∧
    (catalogue n k).length = 1 + n*k ∧
    ∀ c, Covers (fun _ => True) (pulses n k) n c → 1 + n*k ≤ c.length := by
  have e : Echo (fun _ => True) (pulses n k) (List.range (k+1)) n := by
    intro y h j l
    obtain ⟨i,_,w⟩ := pulseEcho n k y h j l
    exact ⟨i,trivial,w⟩
  refine ⟨e,pulseCover n k,by simp [catalogue],fun c h => ?_⟩
  simpa only [List.length_range,Nat.add_sub_cancel] using
    budget trivial (fun _ _ => trivial) (once (k+1)) (by simp) e h

#print axioms pulseEcho
#print axioms pulseCover
#print axioms sharp
end OperationalNetwork.Bell.Fork

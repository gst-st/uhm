import ActicaEpochChoice
set_option autoImplicit false

/-! There is no simultaneous initialization. Each observer joins a
common trajectory at a possibly different frame, with arbitrary
detector memory and arbitrary prior recordings. A detected pulse
retains its own sample as the first entry of the new record. -/
namespace OperationalNetwork.Actica.Temporal.Epoch
open Autonomy
variable {X I R M : Type}

structure Recorder (R M : Type) where
  memory : M
  log : List R

variable (D : Detector R M)

def write (s : Recorder R M) (a : R) : Recorder R M :=
  let fresh := D.next s.memory a
  ⟨fresh,if D.pulse fresh then [a] else s.log ++ [a]⟩

def feed (f : Nat → R) (s : Recorder R M) : Nat → Recorder R M
  | 0 => s
  | n+1 => write D (feed f s n) (f n)

theorem memory (f : Nat → R) (s : Recorder R M) (n : Nat) :
    (feed D f s n).memory = D.read f s.memory n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg (fun m => D.next m (f n)) ih

variable (O : Opening I X R) (event : X → Bool) (x : X)

/-- start and stop index the physical trace for the proof.
Neither is available to write. The right endpoint is exclusive. -/
def logAt (i : I) (start : Nat) (s : Recorder R M) (stop : Nat) :=
  (feed D (O.trace (run O.step start x) i) s (stop-start)).log

def Quiet (y : X) (n : Nat) := ∀ j < n, event (run O.step (j+1) y) = false

variable {b : Nat} (ok : D.Settles O event b)
include ok

private theorem atNext (i : I) (start : Nat) (s : Recorder R M)
    (k : Nat) (late : start + b ≤ k) :
    logAt D O x i start s (k+1) =
      if event (run O.step k x) then [O.trace x i k]
      else logAt D O x i start s k ++ [O.trace x i k] := by
  have after : k+1-start = k-start+1 := by omega
  have join : start+(k-start) = k := by omega
  rw [logAt,after,feed,write]
  simp only [memory]
  rw [← Detector.read,ok _ _ _ (k-start) (by omega)]
  unfold logAt Opening.trace
  rw [← append,join]

theorem aligned (i : I) (start : Nat) (s : Recorder R M)
    (t n : Nat) (late : start + b ≤ t) (pulse : event (run O.step t x) = true)
    (gap : Quiet O event (run O.step t x) n) :
    logAt D O x i start s (t+n+1) =
      (O.sample (run O.step t x) (n+1)).2.map (fun v => v i) := by
  induction n with
  | zero =>
    rw [Nat.add_zero,atNext D O event x ok i start s t late,ite_eq_left pulse]
    rfl
  | succ n ih =>
    let y := run O.step t x
    have next : O.sample y (n+1+1) = O.collect (O.sample y (n+1)) := append _ _ 1 _
    have no : event (run O.step (t+(n+1)) x) = false := by
      rw [append]
      exact gap _ (Nat.lt_succ_self _)
    rw [atNext D O event x ok i start s _ (by omega),ite_eq_right (by simp [no]),
        ← Nat.add_assoc,ih (fun j h => gap j (Nat.lt_succ_of_lt h))]
    change _ = (O.sample y (n+1+1)).2.map _
    rw [next,Opening.collect]
    simp only [List.map_append,List.map_cons,List.map_nil,(O.records y (n+1)).1,
      Opening.trace,append]
    rfl

variable (start : I → Nat)

omit ok in
/-- An arbitrarily late pulse after the last joining observer.
The sum of delays is only a convenient proof bound. -/
theorem nextPulse (lines : List I) (all : ∀ i, i ∈ lines)
    (live : ∀ k, ∃ t ≥ k, event (run O.step t x) = true) (wait delay : Nat) :
    ∃ t ≥ wait, (∀ i, start i + delay ≤ t) ∧ event (run O.step t x) = true := by
  have boundStart (xs : List I) : ∀ i ∈ xs, start i ≤ (xs.map start).sum := by
    induction xs with
    | nil => simp
    | cons a xs ih =>
      intro i here
      simp only [List.map_cons,List.sum_cons]
      rcases List.mem_cons.mp here with rfl|later
      · exact Nat.le_add_right ..
      exact Nat.le_trans (ih i later) (Nat.le_add_left ..)
  obtain ⟨t,late,pulse⟩ := live (wait+(lines.map start).sum+delay)
  exact ⟨t,by omega,fun i => by have := boundStart lines i (all i); omega,pulse⟩

/-- From some point onward *every* readout, including after further
resets, is a projection of one genuine common tape. -/
theorem coherent (lines : List I) (all : ∀ i, i ∈ lines)
    (live : ∀ k, ∃ t ≥ k, event (run O.step t x) = true) :
    ∃ first, ∀ k ≥ first, ∃ t n, k = t+n+1 ∧ event (run O.step t x) = true ∧
      Quiet O event (run O.step t x) n ∧
      ∀ i s, logAt D O x i (start i) s k =
        (O.sample (run O.step t x) (n+1)).2.map (fun v => v i) := by
  obtain ⟨p,_,late,pulse⟩ := nextPulse O event x start lines all live 0 b
  refine ⟨p+1,fun k hk => ?_⟩
  have latest : ∃ t n, p ≤ t ∧ k = t+n+1 ∧ event (run O.step t x) = true ∧
      Quiet O event (run O.step t x) n := by
    induction hk with
    | refl => exact ⟨p,0,Nat.le_refl _,rfl,pulse,fun _ e => False.elim (Nat.not_lt_zero _ e)⟩
    | step h ih =>
      rename_i k
      cases e : event (run O.step k x) with
      | true => exact ⟨k,0,Nat.le_trans (Nat.le_succ p) h,rfl,e,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
      | false =>
        obtain ⟨t,n,after,rfl,yes,gap⟩ := ih
        refine ⟨t,n+1,after,rfl,yes,fun j lt => ?_⟩
        rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with l|rfl
        · exact gap _ l
        rw [← append]
        exact e
  obtain ⟨t,n,after,rfl,yes,gap⟩ := latest
  exact ⟨t,n,rfl,yes,gap,fun i s =>
    aligned D O event x ok _ _ _ _ _ (Nat.le_trans (late i) after) yes gap⟩

variable [DecidableEq R]

omit ok in
def profile (old : I → Recorder R M) (k : Nat) (i : I) :=
  let r := logAt D O x i (start i) (old i) k
  code (fun j => r[j]?) r.length

theorem recovered (old : I → Recorder R M) (t n : Nat) (late : ∀ i, start i + b ≤ t)
    (pulse : event (run O.step t x) = true) (gap : Quiet O event (run O.step t x) n) :
    profile D O x start old (t+n+1) = Opening.key (O.sample (run O.step t x) (n+1)).2 := by
  funext i
  simp only [profile,aligned D O event x ok i _ _ t n (late i) pulse gap,List.length_map,
    List.getElem?_map]
  rfl

/-- For a single recurrent origin and a clear prefix fitting between
pulses, the same physical order is republished after every disturbance.
No timing or origin information enters the local transition. -/
theorem republish [DecidableEq I] (lines : List I) (all : ∀ i, i ∈ lines)
    (live : ∀ k, ∃ t ≥ k, event (run O.step t x) = true)
    (y : X) (single : ∀ z, event z = true → z = y) (n : Nat) (gap : Quiet O event y n)
    (clear : Distinct (Opening.key (O.sample y (n+1)).2)) (wait : Nat) :
    ∃ t ≥ wait, ∀ old, publish lines (profile D O x start old (t+n+1)) =
      some (sorted lines (Opening.key (O.sample y (n+1)).2)) := by
  obtain ⟨t,late,readyAt,pulse⟩ := nextPulse O event x start lines all live wait b
  have eq := single _ pulse
  refine ⟨t,late,fun old => ?_⟩
  rw [recovered D O event x ok start old t n readyAt pulse (by rw [eq]; exact gap),eq,
    publish,ite_eq_left ((readyIff lines all _).mpr clear)]

#print axioms nextPulse
#print axioms aligned
#print axioms coherent
#print axioms recovered
#print axioms republish
end OperationalNetwork.Actica.Temporal.Epoch

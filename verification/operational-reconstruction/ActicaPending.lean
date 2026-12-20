import ActicaReadiness
set_option autoImplicit false

/-! Before service, a request is an input pulse. There are no further
observations from the partner in this protocol. The gate only declares
readiness. We derive the internal distinction from the two obligations
on behaviour, without assuming the presence of a register. -/
namespace UHM.Pending
open Readiness ContactTest
variable {X : Type} (M : Gate X)

def Asked (u : Stream) (n : Nat) := ∃ i < n, u i = true
def Reached (x : X) := ∃ u n, M.memory u n = x

/-- A test on the present state. All further inputs are false. -/
def quiet (x : X) (k : Nat) := M.offer (run (fun y => M.next y false) x k) false
def Due (x : X) := ∃ k, quiet M x k = true
def stop (u : Stream) (n : Nat) : Stream := fun i => if i < n then u i else false

theorem same {u v : Stream} (n : Nat) (eq : ∀ i, i < n → u i = v i) :
    M.memory u n = M.memory v n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Gate.memory,Gate.memory,ih (fun i h => eq i (Nat.lt_succ_of_lt h)),eq _ (Nat.lt_succ_self _)]

theorem experiment (u : Stream) (n k : Nat) :
    M.out (stop u n) (n+k) = quiet M (M.memory u n) k := by
  have off (j : Nat) : stop u n (n+j) = false :=
    ite_eq_right (Nat.not_lt.mpr (Nat.le_add_right _ _))
  have state (j : Nat) : M.memory (stop u n) (n+j) =
      run (fun y => M.next y false) (M.memory u n) j := by
    induction j with
    | zero => exact same M n (fun _ h => ite_eq_left h)
    | succ j ih =>
      rw [← Nat.add_assoc,Gate.memory,off,ih]
      rfl
  unfold Gate.out
  rw [state,off]
  rfl

variable (sound : M.Sound) (live : M.Reliable)

include sound in
theorem authentic {u : Stream} {n : Nat} (h : Due M (M.memory u n)) : Asked u n := by
  obtain ⟨k,hit⟩ := h
  obtain ⟨i,_,on⟩ := sound _ _ ((experiment M u n k).trans hit)
  by_cases inside : i < n
  · exact ⟨i,inside,(ite_eq_left inside : stop u n i = u i).symm.trans on⟩
  exact False.elim (Bool.false_ne_true ((ite_eq_right inside : stop u n i = false).symm.trans on))

include live in
/-- A pulse cannot be discharged merely by having advertised once.
The partner can be absent until arbitrarily late. -/
theorem postponed {u : Stream} {n : Nat} (h : Asked u n) :
    Often (quiet M (M.memory u n)) := by
  rintro k
  obtain ⟨i,lt,on⟩ := h
  let b : Stream := fun j => decide (n+k ≤ j)
  have returns : Often b := fun j => ⟨j+(n+k),Nat.le_add_right _ _,
    decide_eq_true (Nat.le_add_left _ _)⟩
  obtain ⟨j,offer,late⟩ := live (stop u n) ⟨i,(ite_eq_left lt).trans on⟩ _ returns
  have bound : n+k ≤ j := of_decide_eq_true late
  refine ⟨j-n,by omega,?_⟩
  rwa [← experiment,show n+(j-n) = j by omega]

include sound live in
theorem recovers (u : Stream) (n : Nat) : Due M (M.memory u n) ↔ Asked u n := by
  refine ⟨authentic M sound,fun h => ?_⟩
  obtain ⟨k,_,on⟩ := postponed M live h 0
  exact ⟨k,on⟩

/-- What the memory *enables*: with no new requests, every
cofinally returning partner can still be met from the present state.
The partner need not have been available earlier. -/
def Available (x : X) := ∀ b, Often b → meetsAt (quiet M x) b

include sound live in
theorem option (u : Stream) (n : Nat) :
    Available M (M.memory u n) ↔ Asked u n := by
  constructor
  · intro can
    obtain ⟨k,on,_⟩ := can (fun _ => true) (fun j => ⟨j,Nat.le_refl _,rfl⟩)
    exact authentic M sound ⟨k,on⟩
  rintro ⟨i,lt,on⟩ b often
  let after : Stream := fun j => decide (n ≤ j) && b (j-n)
  have again : Often after := by
    intro m
    obtain ⟨k,le,atK⟩ := often m
    refine ⟨n+k,by omega,?_⟩
    exact Bool.and_eq_true_iff.mpr ⟨decide_eq_true (by omega),by rwa [Nat.add_sub_cancel_left]⟩
  obtain ⟨j,offer,hit⟩ := live (stop u n) ⟨i,(ite_eq_left lt).trans on⟩ after again
  obtain ⟨late,ready⟩ := Bool.and_eq_true_iff.mp hit
  have bound : n ≤ j := of_decide_eq_true late
  refine ⟨j-n,?_,ready⟩
  rwa [← experiment,Nat.add_sub_of_le bound]

include sound live in
theorem fromState {x : X} (hx : Reached M x) : Available M x ↔ Due M x := by
  obtain ⟨u,n,rfl⟩ := hx
  exact (option M sound live u n).trans (recovers M sound live u n).symm

theorem initial (sound0 : M.Sound) : ¬ Due M M.start := by
  intro h
  obtain ⟨i,lt,_⟩ := authentic M sound0 (u := fun _ => false) (n := 0) h
  exact Nat.not_lt_zero _ lt

include sound live in
/-- The two-state update law is forced on all reachable states. -/
theorem factor {x : X} (hx : Reached M x) (b : Bool) :
    Due M (M.next x b) ↔ Due M x ∨ b = true := by
  obtain ⟨u,n,rfl⟩ := hx
  let v : Stream := fun i => if i < n then u i else b
  have prev : M.memory v n = M.memory u n := same M n (fun _ h => ite_eq_left h)
  have now : v n = b := ite_eq_right (Nat.lt_irrefl _)
  have step : M.memory v (n+1) = M.next (M.memory u n) b := by rw [Gate.memory,prev,now]
  rw [← step,← prev,recovers M sound live,recovers M sound live,← now]
  constructor
  · rintro ⟨i,lt,on⟩
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with earlier|rfl
    · exact .inl ⟨i,earlier,on⟩
    exact .inr on
  rintro (⟨i,lt,on⟩|on)
  · exact ⟨i,Nat.lt_succ_of_lt lt,on⟩
  exact ⟨n,Nat.lt_succ_self _,on⟩

include sound live in
theorem unique (P : X → Prop) (blank : ¬ P M.start)
    (law : ∀ x, Reached M x → ∀ b, P (M.next x b) ↔ P x ∨ b = true)
    {x : X} (hx : Reached M x) : P x ↔ Due M x := by
  obtain ⟨u,n,rfl⟩ := hx
  induction n with
  | zero => exact iff_of_false blank (initial M sound)
  | succ n ih =>
    have h : Reached M (M.memory u n) := ⟨u,n,rfl⟩
    rw [Gate.memory,law _ h,factor M sound live h,ih]

/-- A finite decoder examines at most one inventory length of the
silent continuation. This is a simulation from the present state. -/
def scan (xs : List X) (x : X) := (List.range xs.length).any (quiet M x)

theorem scan_iff (xs : List X) (cover : ∀ x, x ∈ xs) (x : X) :
    scan M xs x = true ↔ Due M x := by
  rw [scan,List.any_eq_true]
  refine ⟨fun ⟨k,_,h⟩ => ⟨k,h⟩,?_⟩
  rintro ⟨k,h⟩
  obtain ⟨s,p,pos,lim,per⟩ := recurrence (fun y => M.next y false) x xs (fun _ => cover _)
  rcases Nat.lt_or_ge k s with early|later
  · exact ⟨k,List.mem_range.mpr (by omega),h⟩
  have eq := (per s (Nat.le_refl _)).reduce (k-s)
  rw [show s+(k-s) = k by omega] at eq
  have small := Nat.mod_lt (k-s) pos
  exact ⟨s + (k-s)%p,List.mem_range.mpr (by omega),
    (congrArg (fun z => M.offer z false) eq).trans h⟩

end UHM.Pending

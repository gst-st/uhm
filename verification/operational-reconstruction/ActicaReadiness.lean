import ActicaIssuedContact
set_option autoImplicit false

/-! Opportunities are indexed by completed calls. The two streams
describe locally calibrated behaviour up to the first contact. No law
is imposed on the coupled state following that contact. -/
namespace UHM.Readiness
open ContactTest IssuedContact Rendezvous
abbrev Stream := Nat → Bool

def meetsAt (a b : Stream) := ∃ i, a i = true ∧ b i = true
def Often (b : Stream) := ∀ i, ∃ j ≥ i, b j = true
def Stable (a : Stream) := ∃ i, ∀ j ≥ i, a j = true

/-- A nonempty finite window at each start. The window lengths may vary. -/
def Covers (window : Nat → List Nat) (b : Stream) :=
  ∀ i, ∃ j ∈ window i, b j = true

def Ready (window : Nat → List Nat) (a : Stream) (i : Nat) :=
  ∀ j ∈ window i, a j = true

variable (a : Stream)

theorem sustained (hold : Stable a) (b : Stream) (again : Often b) : meetsAt a b := by
  obtain ⟨i,h⟩ := hold
  obtain ⟨j,le,w⟩ := again i
  exact ⟨j,h j le,w⟩

/-- The opponent can take every unguarded slot. In a fully guarded
window it takes the start. This gives a witness constructively, even
for nonperiodic streams with infinitely many unequal windows. -/
theorem windows (window : Nat → List Nat) (start : ∀ i, i ∈ window i) :
    (∀ b, Covers window b → meetsAt a b) ↔ ∃ i, Ready window a i := by
  constructor
  · intro all
    let b : Stream := fun i => !a i || (window i).all a
    have cover : Covers window b := by
      intro i
      rcases Decidable.em (∃ j ∈ window i, a j = false) with miss|none
      · obtain ⟨j,inW,no⟩ := miss
        exact ⟨j,inW,by simp [b,no]⟩
      have allOn : (window i).all a = true := List.all_eq_true.mpr fun j inside => by
        cases e : a j with
        | true => rfl
        | false => exact False.elim (none ⟨j,inside,e⟩)
      exact ⟨i,start i,by simp [b,allOn]⟩
    obtain ⟨j,on,hit⟩ := all b cover
    have full : (window j).all a = true := by simpa [b,on] using hit
    exact ⟨j,List.all_eq_true.mp full⟩
  rintro ⟨i,ready⟩ b cover
  obtain ⟨j,inside,on⟩ := cover i
  exact ⟨j,ready j inside,on⟩

/-- An arbitrary returning partner can use only the gaps of a periodic
tail. A finite-state promise is needed only in this necessity proof. -/
theorem recurring {s p : Nat} (pos : 0 < p) (tail : Period (fun n => a (s+n)) p) :
    (∀ b, Often b → meetsAt a b) ↔ Stable a := by
  refine ⟨fun all => ⟨s,?_⟩,sustained a⟩
  intro j le
  cases e : a j with
  | true => rfl
  | false =>
    have gaps : Often (fun i => !a i) := by
      intro n
      have later := tail.multiple n (j-s)
      change a (s+(j-s+p*n)) = a (s+(j-s)) at later
      rw [← Nat.add_assoc,show s+(j-s)=j by omega,e] at later
      exact ⟨j+p*n,Nat.le_trans (Nat.le_mul_of_pos_left n pos) (Nat.le_add_left _ _),
        by simp [later]⟩
    obtain ⟨k,h,hit⟩ := all _ gaps
    simp [h] at hit

theorem finite {X : Type} (f : X → X) (x : X) (gate : X → Bool)
    (xs : List X) (cover : ∀ i, run f x i ∈ xs) :
    (∀ b, Often b → meetsAt (fun n => gate (run f x n)) b) ↔
    Stable (fun n => gate (run f x n)) := by
  obtain ⟨s,p,pos,_,tail⟩ := recurrence f x xs cover
  exact recurring _ (s := s) pos (fun n => congrArg gate (tail s (Nat.le_refl _) n))

/-- In a finite reversible source, an initially absent offer always
returns to absence. Waiting for an independently timed partner cannot
be guaranteed unless the contact port is ready on the entire orbit. -/
theorem reversible {X : Type} (f : X → X) (x : X) (gate : X → Bool)
    (xs : List X) (cover : ∀ i, run f x i ∈ xs) (inj : Function.Injective f) :
    (∀ b, Often b → meetsAt (fun n => gate (run f x n)) b) ↔
    ∀ n, gate (run f x n) = true := by
  refine ⟨fun all n => ?_,fun on => sustained _ ⟨0,fun k _ => on k⟩⟩
  obtain ⟨s,h⟩ := (finite f x gate xs cover).mp all
  obtain ⟨k,_,returns⟩ := OperationalNetwork.Bell.Recovery.bounded Eq
    ⟨fun _ => rfl,Eq.symm,Eq.trans⟩ xs (run f x) (fun i => ⟨_,cover i,rfl⟩)
    (fun _ _ eq => inj eq)
  have per : Period (run f x) (k+1) := by
    intro t
    simpa using return_law f x 0 (k+1) (by rwa [Nat.zero_add]) t
  have delayed := h (n + (k+1)*s)
    (Nat.le_trans (Nat.le_mul_of_pos_left _ (Nat.zero_lt_succ _)) (Nat.le_add_left _ _))
  exact (congrArg gate (per.multiple s n)).symm.trans delayed

/-- Transfer any stream criterion to resource-gated actual productions.
The contact test is calibrated on the open run, before an observed
difference is known. Infinite issue is an explicit premise. -/
theorem transfer {X O : Type} [DecidableEq X] (D : Stream → X → X) (B : X → X)
    (tag : X → O) (z : X) (r : Nat → Nat) (funds : ∀ n, ∃ t, n < paid r t)
    (rows : ∀ b i, differs (D b) B z i ↔ a i = true ∧ b i = true)
    (b : Stream) :
    (∃ t, trace (D b) tag z r t ≠ trace B tag z r t) ↔ meetsAt a b := by
  rw [recorded]
  constructor
  · exact fun ⟨n,h,_⟩ => ⟨n,(rows b n).mp h.1⟩
  rintro ⟨n,h⟩
  letI : DecidablePred (differs (D b) B z) := fun _ => by unfold differs; infer_instance
  obtain ⟨k,_,hit⟩ := least ((rows b n).mpr h)
  exact ⟨k,hit,funds k⟩

/-- A causal source of readiness. offer reads the current input
and the memory available *before* that input. -/
structure Gate (X : Type) where
  start : X
  next : X → Bool → X
  offer : X → Bool → Bool

namespace Gate
variable {X : Type} (M : Gate X)

def memory (u : Stream) : Nat → X
  | 0 => M.start
  | n+1 => M.next (memory u n) (u n)

def out (u : Stream) : Stream := fun n => M.offer (M.memory u n) (u n)
def Sound := ∀ u n, M.out u n = true → ∃ k ≤ n, u k = true
def Reliable := ∀ u : Stream, (∃ n, u n = true) → ∀ b, Often b → meetsAt (M.out u) b

/-- Universal reliability needs distinguishable memory states already
after the first input. This lower bound works for infinite state too. -/
theorem separation (sound : Sound M) (live : Reliable M) :
    M.next M.start true ≠ M.next M.start false := by
  intro collapse
  let pulse : Stream := fun n => decide (n = 0)
  let off : Stream := fun _ => false
  have equal (n : Nat) : M.memory pulse (n+1) = M.memory off (n+1) := by
    induction n with
    | zero => exact collapse
    | succ n ih =>
      exact congrArg (fun z => M.next z false) ih
  have returns : Often (fun n => decide (0 < n)) :=
    fun n => ⟨n+1,Nat.le_succ _,decide_eq_true (Nat.zero_lt_succ _)⟩
  obtain ⟨k,on,late⟩ := live pulse ⟨0,rfl⟩ _ returns
  cases k with
  | zero => contradiction
  | succ n =>
    unfold out at on
    rw [equal n] at on
    obtain ⟨_,_,no⟩ := sound off (n+1) on
    contradiction

def hold : Gate Bool where
  start := false
  next := (· || ·)
  offer := (· || ·)

theorem history (u : Stream) (n : Nat) :
    hold.out u n = true ↔ ∃ i ≤ n, u i = true := by
  have split (k : Nat) :
      hold.out u (k+1) = (hold.out u k || u (k+1)) := rfl
  induction n with
  | zero =>
    change (false || u 0) = true ↔ _
    exact ⟨fun h => ⟨0,Nat.le_refl _,h⟩,fun ⟨i,le,on⟩ => (Nat.eq_zero_of_le_zero le) ▸ on⟩
  | succ n ih =>
    rw [split,Bool.or_eq_true_iff]
    constructor
    · rintro (prev|now)
      · obtain ⟨i,le,on⟩ := ih.mp prev
        exact ⟨i,Nat.le_succ_of_le le,on⟩
      exact ⟨_,Nat.le_refl _,now⟩
    rintro ⟨i,le,on⟩
    rcases Nat.lt_or_eq_of_le le with lt|rfl
    · exact .inl (ih.mpr ⟨i,Nat.le_of_lt_succ lt,on⟩)
    exact .inr on

theorem bit : Sound hold ∧ Reliable hold := by
  refine ⟨fun u n => (history u n).mp,?_⟩
  rintro u ⟨n,on⟩
  exact sustained _ ⟨n,fun i le => (history u i).mpr ⟨n,le,on⟩⟩

end Gate
end UHM.Readiness

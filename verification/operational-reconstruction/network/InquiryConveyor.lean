import InquiryAssembly
set_option autoImplicit false

/-! A fixed three-section circuit for one switch. The routing and the
three contact locations are specified in advance. The state contains just
three seven-site frames. Every tick applies the same map to all of them.
Counting triples of ticks describes an observation boundary only. -/
namespace OperationalNetwork.Inquiry.Conveyor
open Assembly

abbrev Line := Frame × Frame × Frame

def tick (s : Line) : Line := (outer s.2.2,outer s.1,inner s.2.1)

def ticks (n : Nat) (s : Line) := Nat.repeat tick n s

def back (s : Line) : Line := (outer s.2.1,inner s.2.2,outer s.1)

def total (s : Line) := marks s.1 + marks s.2.1 + marks s.2.2

theorem reversible (s : Line) : back (tick s) = s ∧ tick (back s) = s := by
  simp [tick,back,(outer_law _).1,(inner_law _).1]

theorem conserves (s : Line) : total (tick s) = total s := by
  simp only [total,tick,(outer_law _).2,(inner_law _).2]
  omega

theorem conserved (n : Nat) (s : Line) : total (ticks n s) = total s := by
  induction n with
  | zero => rfl
  | succ n ih => exact (conserves (ticks n s)).trans ih

theorem ticks_add (m n : Nat) (s : Line) : ticks (m+n) s = ticks n (ticks m s) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg tick ih

/-- Follow all three frames, without constraining either companion.
The two consecutive outer contacts cancel on each companion's path. -/
theorem three (i j k : Frame) :
    ticks 3 (i,j,k) = (operate i,inner j,inner k) := by
  change (operate i,outer (outer (inner j)),inner (outer (outer k))) = _
  rw [(outer_law _).1,(outer_law _).1]

theorem groups (n : Nat) (i j k : Frame) :
    ticks (3*n) (i,j,k) =
      (Nat.repeat operate n i,Nat.repeat inner n j,Nat.repeat inner n k) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.mul_succ,ticks_add,ih,three]
    rfl

private theorem parity {A : Type} {f : A → A} (undo : ∀ x, f (f x) = x) (n : Nat) (x : A) :
    Nat.repeat f n x = if n % 2 = 0 then x else f x := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.repeat.eq_2,ih]
    by_cases even : n % 2 = 0
    · rw [ite_eq_left even,ite_eq_right (by omega)]
    rw [ite_eq_right even,ite_eq_left (by omega),undo]

theorem passes (n : Nat) (i j k : Frame) :
    ticks (3*n) (i,j,k) = if n % 2 = 0 then (i,j,k) else (operate i,inner j,inner k) := by
  rw [groups,parity (fun v => (Assembly.reversible v).1),parity (fun v => (inner_law v).1),
    parity (fun v => (inner_law v).1)]
  split <;> rfl

theorem six (s : Line) : ticks 6 s = s := by
  exact passes 2 s.1 s.2.1 s.2.2

/-- Even the inverse of any number of ticks can be realized by running
the very same map forward. No assumption on any of the 21 sites. -/
theorem reverse_ticks (n : Nat) (s : Line) :
    ticks (5*n) (ticks n s) = s ∧ ticks n (ticks (5*n) s) = s := by
  have cycle : ticks (3*(2*n)) s = s := by
    rw [passes,ite_eq_left (by omega)]
  rw [← ticks_add,← ticks_add,show n + 5*n = 3*(2*n) by omega,
    show 5*n + n = 3*(2*n) by omega,cycle]
  exact ⟨rfl,rfl⟩

/-- The two end bits of the inner contact agree, and at least one of
its two other bits agrees with them. Data, link and second are free. -/
def Ready (j : Frame) :=
  j.first = j.third ∧ (j.left = j.first ∨ j.right = j.first)

theorem ready_iff (j : Frame) : inner j = j ↔ Ready j := by
  rcases j with ⟨x,p,u,w,a,b,c⟩
  cases u <;> cases w <;> cases a <;> cases c <;>
    simp [Ready,inner,Product.step,Product.weight,Product.flip]

/-- Exact boundary condition. Arbitrary companions return after every
second pass. On odd passes both must be fixed by the inner contact. -/
theorem return_iff (n : Nat) (i j k : Frame) :
    (ticks (3*n) (i,j,k)).2 = (j,k) ↔ n % 2 = 0 ∨ (Ready j ∧ Ready k) := by
  rw [passes]
  by_cases even : n % 2 = 0 <;> simp [even,ready_iff]

theorem return_ready (n : Nat) (i j k : Frame) (hj : Ready j) (hk : Ready k) :
    ticks (3*n) (i,j,k) = (Nat.repeat operate n i,j,k) := by
  have aux := (return_iff n i j k).mpr (.inr ⟨hj,hk⟩)
  have main : (ticks (3*n) (i,j,k)).1 = Nat.repeat operate n i := by rw [groups]
  exact Prod.ext main aux

def blank : Frame := ⟨false,false,false,false,false,false,false⟩

theorem blank_ready : Ready blank := ⟨rfl,.inl rfl⟩

def through (i : Frame) := (ticks 3 (i,blank,blank)).1

theorem through_eq (i : Frame) : through i = operate i := by rw [through,three]

theorem independent (i j k : Frame) : (ticks 3 (i,j,k)).1 = through i := by
  rw [through_eq,three]

theorem boundary (n : Nat) (i : Frame) :
    ticks (3*n) (i,blank,blank) = (Nat.repeat operate n i,blank,blank) :=
  return_ready n i blank blank blank_ready blank_ready

/-- A single occupied first site moves to the third site, so arbitrary
companions really can fail to return after a single pass. -/
theorem not_ready (i : Frame) :
    ticks 3 (i,{blank with first := true},blank) =
      (operate i,{blank with third := true},blank) := by
  rw [three]
  rfl

/-- At a single boundary the full state includes both restored companion
sections and all three original scratch bits. The target may start dirty. -/
theorem rig_boundary (x p y r : Bool) :
    ticks 3 (rig x p y r,blank,blank) =
      (rig x p (y ^^ ((x ^^ r) && (p ^^ r))) r,blank,blank) := by
  rw [three,calculate]
  rfl

/-- Even with arbitrary traffic in both companion sections, at every
pass boundary both controls and all three scratch bits have returned.
Only the complementary target pair can change. -/
theorem rig_passes (n : Nat) (x p y r : Bool) (j k : Frame) :
    (ticks (3*n) (rig x p y r,j,k)).1 =
      rig x p (if n % 2 = 0 then y else y ^^ ((x ^^ r) && (p ^^ r))) r := by
  rw [passes]
  split
  · rfl
  exact calculate x p y r

theorem response (r p x y : Bool) :
    ((through (rig (x ^^ r) (p ^^ r) (y ^^ r) r)).left ^^ r) = (y ^^ (x && p)) := by
  rw [through_eq]
  exact Assembly.response r p x y

#print axioms reversible
#print axioms conserved
#print axioms groups
#print axioms passes
#print axioms reverse_ticks
#print axioms return_iff
#print axioms through_eq
#print axioms boundary
#print axioms rig_boundary
#print axioms rig_passes
#print axioms response
end OperationalNetwork.Inquiry.Conveyor

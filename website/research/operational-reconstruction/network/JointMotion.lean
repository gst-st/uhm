import RefusalDynamics
set_option autoImplicit false

/-! A change is an orbit of ordered pairs under actual simultaneous
exchanges. Neither binary subtraction nor a missing eighth state enters
the definition. -/
namespace OperationalNetwork.Refusal

variable {X : Type} {F G T : Exchange X} {x y u v z t : X}

inductive SameChange (F G T : Exchange X) : X → X → X → X → Prop
  | stay (x y : X) : SameChange F G T x y x y
  | step {x y u v : X} (q : Key) (hx : x ≠ (q.exchange F G T).stop)
      (hy : y ≠ (q.exchange F G T).stop)
      (tail : SameChange F G T ((q.exchange F G T).go x) ((q.exchange F G T).go y) u v) :
      SameChange F G T x y u v

theorem SameChange.trans (a : SameChange F G T x y u v) (b : SameChange F G T u v z t) :
    SameChange F G T x y z t := by
  induction a with
  | stay => exact b
  | step q hx hy _ ih => exact .step q hx hy (ih b)

theorem SameChange.symm (a : SameChange F G T x y u v) : SameChange F G T u v x y := by
  induction a with
  | stay => exact .stay _ _
  | step q hx hy _ ih =>
    refine ih.trans (.step q ((q.exchange F G T).avoids hx) ((q.exchange F G T).avoids hy) ?_)
    rw [Exchange.undo, Exchange.undo]
    exact .stay _ _

-- Find a common start for each orbit. The first slot is unavailable
-- only if the desired difference would send it to the missing record.
private def base (d : BitVec 3) : Fin 7 := if d = 1 then 1 else 0

private def findStart (i j : Fin 7) : Nat → Bool
  | 0 => decide (i = base (code i ^^^ code j))
  | n+1 => decide (i = base (code i ^^^ code j)) ||
    [Key.f,.g,.t].any (fun q => decide (i ≠ q.index) && decide (j ≠ q.index) &&
      findStart (q.next i) (q.next j) n)

set_option maxHeartbeats 2000000 in
private theorem reached : ∀ i j : Fin 7, findStart i j 4 = true := by decide +kernel

variable [DecidableEq X]

theorem Triad.conserved (h : Triad F G T) (count : Count X 7)
    (path : SameChange F G T x y u v) :
    read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v := by
  induction path with
  | stay => rfl
  | step q hx hy _ ih =>
    rw [← ih, h.action count q hx, h.action count q hy]
    have swap (a b d : BitVec 3) : a ^^^ b = a ^^^ d ^^^ (b ^^^ d) := by
      calc
        _ = a ^^^ b ^^^ (d ^^^ d) := by rw [BitVec.xor_self,BitVec.xor_zero]
        _ = _ := by ac_rfl
    exact swap _ _ _

private theorem route (h : Triad F G T) (count : Count X 7)
    (i j : Fin 7) (n : Nat) (ok : findStart i j n = true) :
    ∃ z, SameChange F G T (slot F G T i) (slot F G T j)
      (slot F G T (base (code i ^^^ code j))) z := by
  induction n generalizing i j with
  | zero =>
    simp only [findStart,decide_eq_true_eq] at ok
    rw [← ok]
    exact ⟨_,.stay _ _⟩
  | succ n ih =>
    simp only [findStart, Bool.or_eq_true, List.any_eq_true, Bool.and_eq_true,
      decide_eq_true_eq] at ok
    rcases ok with eq | ⟨q,_,⟨hi,hj⟩,next⟩
    · rw [← eq]
      exact ⟨_,.stay _ _⟩
    have admissible {k} (ne : k ≠ q.index) :
        slot F G T k ≠ (q.exchange F G T).stop := by
      rw [stopAt]
      exact fun eq => ne (h.inj.mp eq)
    have step : SameChange F G T (slot F G T i) (slot F G T j)
        (slot F G T (q.next i)) (slot F G T (q.next j)) :=
      .step q (admissible hi) (admissible hj) (by rw [h.step,h.step];exact .stay _ _)
    have eq := h.conserved count step
    simp only [h.readout] at eq
    rw [eq]
    obtain ⟨z,path⟩ := ih _ _ next
    exact ⟨z,step.trans path⟩

private theorem toBase (h : Triad F G T) (count : Count X 7) (x y : X) :
    ∃ z, SameChange F G T x y
      (slot F G T (base (read F G T x ^^^ read F G T y))) z := by
  obtain ⟨i,rfl⟩ := h.exhaust count x
  obtain ⟨j,rfl⟩ := h.exhaust count y
  rw [h.readout,h.readout]
  exact route h count i j 4 (reached i j)

/-- Completeness of the invariant for synchronous legal movements.
The eight values are therefore the orbits themselves. -/
theorem Triad.orbits (h : Triad F G T) (count : Count X 7) :
    SameChange F G T x y u v ↔
      read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v := by
  refine ⟨h.conserved count,fun eq => ?_⟩
  obtain ⟨s,p⟩ := toBase h count x y
  obtain ⟨t,q⟩ := toBase h count u v
  rw [eq] at p
  have e := ((h.conserved count p).symm.trans eq).trans (h.conserved count q)
  have same := (h.exact.mpr count) s t ((BitVec.xor_right_inj _).mp e)
  rw [same] at p
  exact p.trans q.symm

/-- Composition can always be carried out by choosing representatives
with a shared endpoint, even though some starts are forbidden. -/
theorem Triad.chain (h : Triad F G T) (d e : BitVec 3) :
    ∃ x y z, read F G T x ^^^ read F G T y = d ∧ read F G T y ^^^ read F G T z = e ∧
      read F G T x ^^^ read F G T z = d ^^^ e := by
  have paths : ∀ d e : BitVec 3, ∃ i j k, code i ^^^ code j = d ∧ code j ^^^ code k = e := by
    decide +kernel
  obtain ⟨i,j,k,a,b⟩ := paths d e
  refine ⟨slot F G T i,slot F G T j,slot F G T k,?_,?_,?_⟩
  · rw [h.readout,h.readout,a]
  · rw [h.readout,h.readout,b]
  · rw [h.readout,h.readout, ← a, ← b, BitVec.xor_assoc (code i),
      ← BitVec.xor_assoc (code j), BitVec.xor_self,BitVec.zero_xor]

theorem Triad.product (h : Triad F G T) (count : Count X 7)
    (p : SameChange F G T x y u v) (q : SameChange F G T y z v t) :
    SameChange F G T x z u t := by
  have add (a b c : BitVec 3) : a ^^^ b ^^^ (b ^^^ c) = a ^^^ c := by
    rw [BitVec.xor_assoc a, ← BitVec.xor_assoc b, BitVec.xor_self,BitVec.zero_xor]
  apply (h.orbits count).mpr
  rw [← add (read F G T x) (read F G T y), h.conserved count p, h.conserved count q,add]

theorem Triad.orbitCriterion (h : Triad F G T) :
    (∀ x y u v, SameChange F G T x y u v ↔
      read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v) ↔ Flips F G T := by
  rw [h.criterion]
  refine ⟨fun all => ?_, fun count _ _ _ _ => h.orbits count⟩
  have trapped {a b c d : X} (p : SameChange F G T a b c d) (o : Outside F G T a) :
      Outside F G T c := by
    induction p with
    | stay => exact o
    | step q _ _ _ ih => exact ih (h.invisible o q).2
  refine ⟨block F G T.stop,h.fg.distinct h.fresh,rfl,fun z => ?_⟩
  by_cases m : z ∈ block F G T.stop
  · exact m
  have out : Outside F G T z := fun i e => m (e.symm ▸ List.get_mem (block F G T.stop) i)
  have path := (all z z (slot F G T 0) (slot F G T 0)).mpr (by rw [BitVec.xor_self,BitVec.xor_self])
  exact False.elim (trapped path out 0 rfl)

#print axioms Triad.orbitCriterion
#print axioms Triad.chain
#print axioms Triad.product
end OperationalNetwork.Refusal

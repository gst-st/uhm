import ActicaNecessityReturn
import ActicaSurvivor
import ActicaAccessMinimum
import ActicaAccessWitness
set_option autoImplicit false

/-! A closed pair of stocks. The first is the signal, the second
supplies or receives the amount transferred. A request specifies a
target, never an external supply. The autonomous request is the
current signal itself. -/
namespace UHM.DivisionCycle
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open MathFoundations.Autogeny.Autopoiema
open StockScale Necessity NecessityReturn FreeLaw
open AccessMinimum (fits)

abbrev Pair := Nat × Nat

def shift (x : Pair) (t : Nat) : Pair :=
  if t ≤ x.1 then (t,x.2 + (x.1-t)) else
    let d := min x.2 (t-x.1)
    (x.1+d,x.2-d)

theorem conserved (x : Pair) (t : Nat) : (shift x t).1 + (shift x t).2 = x.1 + x.2 := by
  unfold shift
  split <;> dsimp <;> omega

variable (a c : Nat)

def pair (z : Nat) : Pair := (z,a+a-z)
def phase (z : Nat) := decide (a < z)
def base (b : Bool) := if b then a else c
def lane (b : Bool) := Band (base a c b) (base a c b)
def clamp (r z : Nat) := min (r+r) (max (r+1) z)

/-- Only the requested amount on the sender's first site enters.
Clip it to the opposite band and transfer locally. -/
def act (s x : Pair) := shift x (clamp (base a c (!phase a x.1)) s.1)
def source : ExistenceLaw.Source Pair 2 :=
  ⟨act a c,fun x i => if i = 0 then x.1 else x.2⟩
def lab : System Pair Unit Unit Bool :=
  ⟨fun _ x => act a c x x,fun _ x => phase a x.1⟩

def start := pair a (a+1)
def low := pair a (c+c)
def code (p : List Unit) := base a c (phase a (run (lab a c) p (start a)).1)

/-- A request can select any amount available within the same budget.
The receiver sees only z. Its complement is fixed by the total. -/
def device : Device Nat Unit Unit Bool where
  read _ z b := phase a z = b
  next _ z t := z ≤ a+a ∧ ∃ r, r ≤ a+a ∧ act a c (pair a r) (pair a z) = pair a t

private theorem reach (x : Pair) (t : Nat) (sum : x.1+x.2 = a+a) (fit : t ≤ a+a) :
    shift x t = pair a t := by
  unfold shift pair
  split <;> apply Prod.ext <;> dsimp <;> omega

private theorem interval (r z : Nat) : Band r r z ↔ r < z ∧ z ≤ r+r := by
  rw [Band,fits,fits,Nat.not_le]

variable (pos : 0 < c) (gap : c+c ≤ a)
include pos gap

private theorem bounds (b : Bool) : 0 < base a c b ∧ base a c b ≤ a := by
  cases b <;> simp only [base,Bool.false_eq_true,ite_false,ite_true] <;> constructor <;> omega

private theorem location {b : Bool} {z : Nat} (h : lane a c b z) :
    phase a z = b ∧ z ≤ a+a := by
  obtain ⟨l,u⟩ := (interval _ _).mp h
  have cap := (bounds a c pos gap b).2
  refine ⟨?_,by omega⟩
  cases b with
  | false =>
    change z ≤ c+c at u
    exact decide_eq_false (by omega)
  | true => exact decide_eq_true l

private theorem clipped (b : Bool) (r : Nat) :
    lane a c b (clamp (base a c b) r) := by
  have h := (bounds a c pos gap b).1
  rw [lane,interval]
  unfold clamp
  constructor <;> omega

theorem active (s x : Pair) (sum : x.1+x.2 = a+a) :
    phase a (act a c s x).1 = !phase a x.1 := by
  obtain ⟨b,cap⟩ := location a c pos gap (clipped a c pos gap (!phase a x.1) s.1)
  rw [act,reach a x _ sum cap]
  exact b

theorem organization : Joint (lift (act a c)) ∧
    (∀ x n, Nat.repeat (fun y => (lift (act a c)).act y y) n (embed x) =
      embed (ExistenceLaw.state (source a c) x n)) ∧
    Nonempty (SelfReproCert (Survivor.source (source a c) (fun x => x.1+x.2 = a+a))) := by
  have h := ExistenceLaw.actual (source a c)
  refine ⟨h.1,h.2,(Survivor.correspondence _ _).mpr ?_⟩
  intro x total
  refine ⟨?_,(conserved x _).trans total⟩
  intro e
  have same : x.1 = (act a c x x).1 := congrFun e 0
  have bad := (congrArg (phase a) same).trans (active a c pos gap x x total)
  cases t : phase a x.1 <;> rw [t] at bad <;> contradiction

theorem cycle :
    act a c (start a) (start a) = low a c ∧ act a c (low a c) (low a c) = start a := by
  have hi : phase a (a+1) = true := decide_eq_true (Nat.lt_succ_self _)
  have lo : phase a (c+c) = false := decide_eq_false (Nat.not_lt_of_ge gap)
  constructor
  · change shift (start a) (clamp (base a c (!phase a (a+1))) (a+1)) = _
    rw [hi]
    have k : clamp (base a c (!true)) (a+1) = c+c := by
      change min (c+c) (max (c+1) (a+1)) = _
      omega
    rw [k]
    exact reach a _ _ (by unfold start pair; dsimp; omega) (by omega)
  change shift (low a c) (clamp (base a c (!phase a (c+c))) (c+c)) = _
  rw [lo]
  have k : clamp (base a c (!false)) (c+c) = a+1 := by
    change min (a+a) (max (a+1) (c+c)) = _
    omega
  rw [k]
  exact reach a _ _ (by unfold low pair; dsimp; omega) (by omega)

theorem repeats (n : Nat) :
    ExistenceLaw.state (source a c) (start a) (2*n) = start a ∧
    ExistenceLaw.state (source a c) (start a) (2*n+1) = low a c := by
  obtain ⟨down,up⟩ := cycle a c pos gap
  have tick (k : Nat) : ExistenceLaw.state (source a c) (start a) (k+1) =
      act a c (ExistenceLaw.state (source a c) (start a) k)
        (ExistenceLaw.state (source a c) (start a) k) := rfl
  induction n with
  | zero => exact ⟨rfl,down⟩
  | succ n ih =>
    rw [Nat.mul_succ,show 2*n+2 = 2*n+1+1 from rfl,tick (2*n+1+1),tick (2*n+1),ih.2,up,down]
    exact ⟨rfl,rfl⟩

theorem orbit (p : List Unit) :
    run (lab a c) p (start a) = start a ∨ run (lab a c) p (start a) = low a c := by
  obtain ⟨down,up⟩ := cycle a c pos gap
  have stay (x : Pair) (h : x = start a ∨ x = low a c) :
      run (lab a c) p x = start a ∨ run (lab a c) p x = low a c := by
    induction p generalizing x with
    | nil => exact h
    | cons u p ih =>
      apply ih
      rcases h with rfl|rfl
      · exact .inr down
      exact .inl up
  exact stay _ (.inl rfl)

theorem two :
    atWord (lab a c) (start a) [] ≠ atWord (lab a c) (start a) [()] ∧
    AccessProfile.Covers (lab a c) (start a)
      [atWord (lab a c) (start a) [],atWord (lab a c) (start a) [()]] := by
  have changeState : run (lab a c) [()] (start a) = low a c := (cycle a c pos gap).1
  constructor
  · intro e
    rw [AccessProfile.same,changeState] at e
    have k : phase a (a+1) = phase a (c+c) := e _ (.seed ())
    exact (Ne.symm Bool.false_ne_true) ((decide_eq_true (Nat.lt_succ_self a)).symm.trans
      (k.trans (decide_eq_false (Nat.not_lt_of_ge gap))))
  intro p
  rw [List.mem_cons,List.mem_singleton,AccessProfile.same,AccessProfile.same,changeState]
  rcases orbit a c pos gap p with h|h <;> rw [h]
  · exact .inl (equivalent_refl _ _)
  exact .inr (equivalent_refl _ _)

theorem nextIff (z t : Nat) : (device a c).next () z t ↔
    z ≤ a+a ∧ lane a c (!phase a z) t := by
  constructor
  · rintro ⟨h,r,_,move⟩
    have k := clipped a c pos gap (!phase a z) r
    have cap := (location a c pos gap k).2
    have sum : (pair a z).1 + (pair a z).2 = a+a := Nat.add_sub_of_le h
    change shift (pair a z) (clamp (base a c (!phase a z)) r) = pair a t at move
    rw [reach a _ _ sum cap] at move
    have e : clamp (base a c (!phase a z)) r = t := congrArg Prod.fst move
    exact ⟨h,e ▸ k⟩
  rintro ⟨h,k⟩
  have cap := (location a c pos gap k).2
  obtain ⟨l,u⟩ := (interval _ _).mp k
  refine ⟨h,t,cap,?_⟩
  change shift (pair a z) (clamp (base a c (!phase a z)) t) = _
  rw [clamp,Nat.max_eq_right l,Nat.min_eq_right u]
  exact reach a _ _ (Nat.add_sub_of_le h) cap

omit pos gap in
/-- Self-application itself is a permitted path. No independent sender
is needed to realize this closed route. -/
theorem projection (x : Pair) (sum : x.1+x.2 = a+a) (w : List Unit) :
    route (device a c) x.1 w (run (lab a c) w x).1 ∧
    (run (lab a c) w x).1 + (run (lab a c) w x).2 = a+a := by
  have form (y : Pair) (h : y.1+y.2 = a+a) : pair a y.1 = y :=
    Prod.ext rfl (show a+a-y.1 = y.2 from by omega)
  induction w generalizing x with
  | nil => exact ⟨rfl,sum⟩
  | cons u w ih =>
    have next : (act a c x x).1 + (act a c x x).2 = a+a := (conserved x _).trans sum
    obtain ⟨path,cap⟩ := ih _ next
    have le : x.1 ≤ a+a := by omega
    refine ⟨⟨_,⟨le,x.1,le,?_⟩,path⟩,cap⟩
    rw [form x sum,form _ next]

private theorem total (p : List Unit) : (run (lab a c) p (start a)).1 +
    (run (lab a c) p (start a)).2 = a+a :=
  (projection a c (start a) (Nat.add_sub_of_le (show a+1 ≤ a+a by omega)) p).2

theorem changes (p : List Unit) :
    atWord (lab a c) (start a) p ≠ atWord (lab a c) (start a) (p++[()]) := by
  intro e
  rw [AccessProfile.same,append] at e
  let x := run (lab a c) p (start a)
  have same : phase a x.1 = phase a (act a c x x).1 := e _ (.seed ())
  rw [active a c pos gap _ _ (total a c pos gap p)] at same
  cases t : phase a x.1 <;> rw [t] at same <;> contradiction

theorem reliable :
    Reliable (lab a c) (start a) (signal (code a c)) (device a c) := by
  have present (p : List Unit) : ∃ z, signal (code a c) p z :=
    ⟨_,clipped a c pos gap (phase a (run (lab a c) p (start a)).1) 0⟩
  refine ⟨present,?_,?_⟩
  · intro p z hz _
    have e := (location a c pos gap (b:=phase a (run (lab a c) p (start a)).1) hz).1
    exact ⟨⟨phase a z,rfl⟩,fun _ h => e.symm.trans h⟩
  intro p z hz u
  obtain ⟨e,cap⟩ := location a c pos gap (b:=phase a (run (lab a c) p (start a)).1) hz
  obtain ⟨t,k⟩ := present (p++[u])
  have rule (y : Nat) : (device a c).next u z y ↔ signal (code a c) (p++[u]) y := by
    rw [nextIff a c pos gap,and_iff_right cap,e]
    unfold signal code
    rw [append]
    change _ ↔ lane a c (phase a (act a c _ _).1) y
    rw [active a c pos gap _ _ (total a c pos gap p)]
  exact ⟨⟨t,(rule t).mpr k⟩,fun y => (rule y).mp⟩

omit pos gap in
private theorem loops {z t : Nat} (d : (device a c).next () z t)
    (u : (device a c).next () t z) (n : Nat) :
    route (device a c) z (List.replicate (2*n) ()) z := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.mul_succ,List.replicate_succ,List.replicate_succ]
    exact ⟨t,d,z,u,ih⟩

/-- Every choice of endpoints of the two full bands is feasible in
both directions. Exactly the same positive amount is deposited and
drawn. Returning to z restores both places, since their sum is fixed. -/
theorem circulation (z t : Nat) (hi : Band a a z) (lo : Band c c t) :
    (∃ d, 0 < d ∧ z = t+d ∧ (pair a t).2 = (pair a z).2 + d) ∧
    (device a c).next () z t ∧ (device a c).next () t z ∧
    ∀ n, route (device a c) z (List.replicate (2*n) ()) z ∧
         route (device a c) t (List.replicate (2*n) ()) t := by
  obtain ⟨h,cap⟩ := location a c pos gap (b:=true) hi
  obtain ⟨l,room⟩ := location a c pos gap (b:=false) lo
  have d : (device a c).next () z t := by
    rw [nextIff a c pos gap,h]
    exact ⟨cap,lo⟩
  have u : (device a c).next () t z := by
    rw [nextIff a c pos gap,l]
    exact ⟨room,hi⟩
  refine ⟨?_,d,u,fun n => ⟨loops a c d u n,loops a c u d n⟩⟩
  rw [interval] at hi lo
  exact ⟨z-t,by omega,by omega,by unfold pair; dsimp; omega⟩

theorem coding : code a c [] = a ∧ code a c [()] = c ∧
    ∀ p, Fits (code a c p + code a c p) (a+a) := by
  have hi : phase a (a+1) = true := decide_eq_true (Nat.lt_succ_self _)
  have lo : phase a (c+c) = false := decide_eq_false (Nat.not_lt_of_ge gap)
  refine ⟨?_,?_,?_⟩
  · change base a c (phase a (a+1)) = _
    rw [hi]; rfl
  · change base a c (phase a (act a c (start a) (start a)).1) = _
    rw [(cycle a c pos gap).1]
    change base a c (phase a (c+c)) = _
    rw [lo]; rfl
  intro p
  rw [fits]
  exact Nat.add_le_add (bounds a c pos gap _).2 (bounds a c pos gap _).2

/-- The obstruction is to this encoding, for every path length and
even if the decoder changes. The initial code is the upper band. -/
theorem gain {p : List Unit} (down : code a c p = c) (D : Device Nat Unit Unit Bool)
    {z t : Nat} {w : List Unit} (lo : signal (code a c) p z)
    (_path : route D z w t) (hi : signal (code a c) [] t) : ¬ Fits t z := by
  unfold signal at lo hi
  rw [down,interval] at lo
  rw [(coding a c pos gap).1,interval] at hi
  rw [fits]
  omega

theorem fixedFailure :
    ¬ ∃ D : Device Nat Unit Unit Bool, Reliable (lab a c) (start a) (signal (code a c)) D ∧
      ∀ p, ∃ w z t, signal (code a c) p z ∧ route D z w t ∧
        signal (code a c) [] t ∧ Fits t z := by
  rintro ⟨D,_,back⟩
  obtain ⟨w,z,t,h,path,k,le⟩ := back [()]
  exact gain a c pos gap (coding a c pos gap).2.1 D h path k le

/-- Recalibration to the lower endpoint does allow the existential
return criterion for the very same closed source and total. -/
theorem reanchor : Restores (lab a c) (start a) c (a+a) := by
  have room : Fits (tier c 2) (a+a) := (fits _ _).mpr (Nat.add_le_add gap gap)
  apply sufficient AccessWitness.natural (Nat.ne_of_gt pos) room
    [()] (fun _ => List.mem_cons_self) [()] (fun _ => List.mem_cons_self)
    ⟨_,rfl,(two a c pos gap).2⟩
  intro p
  rcases orbit a c pos gap p with h|h
  · refine ⟨[],?_⟩
    rw [List.append_nil,AccessProfile.same,h]
    exact equivalent_refl _ _
  refine ⟨[()],?_⟩
  rw [AccessProfile.same,append,h]
  change Equivalent _ (act a c (low a c) (low a c)) (start a)
  rw [(cycle a c pos gap).2]
  exact equivalent_refl _ _

end UHM.DivisionCycle

import ActionLocality
import EffectRetention
set_option autoImplicit false

/-! The two runs receive the same autonomous update at every step.
Writes test its support and prepare the initial contrast. None is
inserted during the run. Every edge costs one application, including
an edge from a port to itself. -/
namespace UHM.EndogenousPath
open OperationalNetwork.Bell OperationalNetwork.ActionLocality
open OperationalNetwork.InferredLocality
open OperationalNetwork.Actica.Tail (repeatVisit)

variable {X I V : Type} {p : Writes X I V} {D : X → X}
  {r : X → I → V} {d : (I → V) → X} {i j : I} {v : V} {x y : X} {n k : Nat}

/-- A one-step dependency witnessed entirely by interventions on X. -/
def Edge (p : Writes X I V) (D : X → X) := Touches p (fun _ : Unit => D)

structure Route (E : I → I → Prop) (n : Nat) (i j : I) (w : Nat → I) : Prop where
  start : w 0 = i
  stop : w n = j
  step : ∀ t, t < n → E (w t) (w (t+1))

def Path (E : I → I → Prop) (n : Nat) (i j : I) := ∃ w, Route E n i j w

theorem Route.segment {E : I → I → Prop} {w : Nat → I} (h : Route E n i j w)
    {a b : Nat} (ab : a ≤ b) (bn : b ≤ n) : Path E (b-a) (w a) (w b) := by
  refine ⟨fun t => w (a+t),rfl,congrArg w (by omega),?_⟩
  exact fun t lt => h.step (a+t) (by omega)

section Measurements
variable [DecidableEq I] [DecidableEq V]
  (c : Chart p r d) (ports : List I) (full : ∀ i, i ∈ ports)
include c full

/-- The differing input belongs to the two real trajectories. A separate
single-write contrast may be needed to witness its one-step edge. -/
private theorem previous (diff : r (D x) j ≠ r (D y) j) :
    ∃ i, r x i ≠ r y i ∧ Edge p D i j := by
  let f := transport r d (fun _ : Unit => D)
  have seen : f () (r x) j ≠ f () (r y) j := by
    simpa only [f,transport,c.restore] using diff
  obtain ⟨i,changed,hit⟩ := isolate ports (fun k absent => False.elim (absent (full k))) seen
  exact ⟨i,changed,(c.touches_iff _ i j).mpr ⟨(),hit⟩⟩

private theorem track (diff : r (orbit D n x) j ≠ r (orbit D n y) j) :
    ∃ w, Route (Edge p D) n (w 0) j w ∧
      ∀ t, t ≤ n → r (orbit D t x) (w t) ≠ r (orbit D t y) (w t) := by
  induction n generalizing j with
  | zero =>
    refine ⟨fun _ => j,⟨rfl,rfl,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩,?_⟩
    intro t le
    exact Nat.eq_zero_of_le_zero le ▸ diff
  | succ n ih =>
    obtain ⟨i,changed,edge⟩ := previous c ports full (D := D) (x := orbit D n x)
      (y := orbit D n y) diff
    obtain ⟨w,route,marked⟩ := ih changed
    let u := fun t => if t ≤ n then w t else j
    have same (t) (le : t ≤ n) : u t = w t := ite_eq_left le
    have last : u (n+1) = j := ite_eq_right (by omega)
    refine ⟨u,⟨rfl,last,?_⟩,?_⟩
    · intro t lt
      rw [same t (by omega)]
      by_cases before : t < n
      · rw [same (t+1) before]
        exact route.step t before
      · obtain rfl : t = n := by omega
        rwa [last,route.stop]
    · intro t le
      by_cases before : t ≤ n
      · rw [same t before]
        exact marked t before
      · obtain rfl : t = n+1 := by omega
        rwa [last]

/-- The same route witnesses a difference on every time slice. -/
theorem trace (diff : r (orbit D n x) j ≠ r (orbit D n (p i v x)) j) :
    ∃ w, Route (Edge p D) n i j w ∧
      ∀ t, t ≤ n → r (orbit D t x) (w t) ≠ r (orbit D t (p i v x)) (w t) := by
  obtain ⟨w,route,marked⟩ := track c ports full diff
  have first : w 0 = i := by
    by_cases e : w 0 = i
    · exact e
    apply False.elim
    apply marked 0 (Nat.zero_le _)
    rw [orbit,orbit,c.action]
    exact only_write (r x) i v _ e
  exact ⟨w,⟨first,route.stop,route.step⟩,marked⟩

/-- Any space-time cut meeting every n-step route carries the contrast.
The cut may count different ports at different times. -/
theorem cut (S : Nat → I → Prop)
    (blocks : ∀ w, Route (Edge p D) n i j w → ∃ t ≤ n, S t (w t))
    (diff : r (orbit D n x) j ≠ r (orbit D n (p i v x)) j) :
    ∃ t ≤ n, ∃ a, S t a ∧ r (orbit D t x) a ≠ r (orbit D t (p i v x)) a := by
  obtain ⟨w,route,marked⟩ := trace c ports full diff
  obtain ⟨t,le,atCut⟩ := blocks w route
  exact ⟨t,le,w t,atCut,marked t le⟩

/-- If the whole visible region agrees at time k, a later return to
the original port requires a distinct carrier outside this region. -/
theorem hiddenReturn (visible : I → Prop) (inside : visible i) (le : k ≤ n)
    (quiet : ∀ a, visible a → r (orbit D k x) a = r (orbit D k (p i v x)) a)
    (diff : r (orbit D n x) i ≠ r (orbit D n (p i v x)) i) :
    ∃ a, ¬ visible a ∧ a ≠ i ∧ r (orbit D k x) a ≠ r (orbit D k (p i v x)) a ∧
      Path (Edge p D) k i a ∧ Path (Edge p D) (n-k) a i := by
  obtain ⟨w,route,marked⟩ := trace c ports full diff
  have out : ¬ visible (w k) := fun seen => marked k le (quiet _ seen)
  refine ⟨w k,out,fun e => out (e.symm ▸ inside),marked k le,?_,?_⟩
  · simpa only [route.start,Nat.sub_zero] using route.segment (Nat.zero_le k) le
  · simpa only [route.stop] using route.segment le (Nat.le_refl _)

/-- After as many updates as there are ports, even an arbitrary initial
contrast needs a circuit upstream of the observed port. Its repeated
port actually differs in the two runs at both visits. -/
theorem circuit (late : ports.length ≤ n)
    (diff : r (orbit D n x) j ≠ r (orbit D n y) j) :
    ∃ a s t, s < t ∧ t ≤ ports.length ∧
      r (orbit D s x) a ≠ r (orbit D s y) a ∧
      r (orbit D t x) a ≠ r (orbit D t y) a ∧
      Path (Edge p D) (t-s) a a ∧ Path (Edge p D) (n-t) a j := by
  obtain ⟨w,route,marked⟩ := track c ports full diff
  obtain ⟨s,t,lt,le,eq⟩ := repeatVisit ports full w
  have tn := Nat.le_trans le late
  refine ⟨w t,s,t,lt,le,?_,marked t tn,?_,?_⟩
  · rw [← eq]
    exact marked s (Nat.le_trans (Nat.le_of_lt lt) tn)
  · simpa only [eq] using route.segment (Nat.le_of_lt lt) tn
  · simpa only [route.stop] using route.segment tn (Nat.le_refl _)

theorem forget (acyclic : ∀ a m, 0 < m → ¬ Path (Edge p D) m a a)
    (late : ports.length ≤ n) (x y : X) : orbit D n x = orbit D n y := by
  apply c.injective
  funext j
  by_cases eq : r (orbit D n x) j = r (orbit D n y) j
  · exact eq
  obtain ⟨a,s,t,lt,_,_,_,loop,_⟩ := circuit c ports full late eq
  exact False.elim (acyclic a (t-s) (by omega) loop)

/-- In a finite injective system every effective write has a common
positive return of the two preparations. Thus its own port is on a
closed dependency route, even if the other ports are never read. -/
theorem reversible (states : List X) (covers : ∀ z, z ∈ states)
    (inj : Function.Injective D) (change : r x i ≠ v) :
    ∃ m, 0 < m ∧ orbit D m x = x ∧ orbit D m (p i v x) = p i v x ∧
      Path (Edge p D) m i i := by
  let pairs := states.flatMap fun a => states.map fun b => (a,b)
  have both : ∀ z : X × X, z ∈ pairs := by
    intro z
    exact List.mem_flatMap.mpr ⟨z.1,covers _,List.mem_map.mpr ⟨z.2,covers _,rfl⟩⟩
  obtain ⟨s,t,lt,_,eq⟩ := repeatVisit pairs both
    (fun k => (orbit D k x,orbit D k (p i v x)))
  have cancel (k : Nat) : Function.Injective (orbit D k) := by
    induction k with
    | zero => exact fun _ _ e => e
    | succ k ih => exact fun _ _ e => ih (inj e)
  have back (z : X) (same : orbit D s z = orbit D t z) : orbit D (t-s) z = z := by
    apply cancel s
    rw [EffectRetention.plus,show t-s+s = t by omega,same]
  have first := back x (congrArg Prod.fst eq)
  have second := back (p i v x) (congrArg Prod.snd eq)
  have diff : r (orbit D (t-s) x) i ≠ r (orbit D (t-s) (p i v x)) i := by
    rw [first,second,c.action,write,ite_eq_left rfl]
    exact change
  obtain ⟨w,route,_⟩ := trace c ports full diff
  exact ⟨t-s,by omega,first,second,w,route⟩

end Measurements

namespace Chain

/-! The count in forget is attained for every positive number of ports.
The high end receives a fixed zero on each update. -/
variable {m : Nat}
abbrev Port (m : Nat) := Fin (m+1)
abbrev State (m : Nat) := Port m → Bool

def put : Writes (State m) (Port m) Bool := fun i v x => write x i v
def step (x : State m) (j : Port m) :=
  if h : j.val < m then x ⟨j.val+1,by omega⟩ else false

theorem chart : Chart (put (m := m)) id id := ⟨fun _ => rfl,fun _ => rfl,fun _ _ _ => rfl⟩

private theorem down {i j : Port m} (e : Edge put step i j) : i.val = j.val+1 := by
  obtain ⟨_,x,y,only,diff⟩ := (chart.touches_iff _ _ _).mp e
  change step x j ≠ step y j at diff
  by_cases h : j.val < m
  · rw [step,step,dite_eq_left h,dite_eq_left h] at diff
    by_cases eq : (⟨j.val+1,by omega⟩ : Port m) = i
    · exact congrArg Fin.val eq.symm
    exact False.elim (diff (only _ eq))
  · simp only [step,dite_eq_right h,ne_eq,not_true_eq_false] at diff

theorem acyclic (i : Port m) (k : Nat) (pos : 0 < k) : ¬ Path (Edge put step) k i i := by
  rintro ⟨w,route⟩
  have rank (t : Nat) (le : t ≤ k) : (w t).val + t = i.val := by
    induction t with
    | zero => rw [route.start,Nat.add_zero]
    | succ t ih =>
      have prev := ih (Nat.le_of_succ_le le)
      have next := down (route.step t le)
      omega
  have endRank := rank k (Nat.le_refl _)
  rw [route.stop] at endRank
  omega

private theorem shift (x : State m) (k : Nat) (j : Port m) (le : j.val + k ≤ m) :
    orbit step k x j = x ⟨j.val+k,by omega⟩ := by
  induction k generalizing j with
  | zero => rfl
  | succ k ih =>
    rw [orbit,step,dite_eq_left (show j.val < m by omega),ih _ (by simp; omega)]
    exact congrArg x (Fin.ext (by simp; omega))

/-- On m+1 ports a single write still matters at depth m. All
preparations give the same full state one step later. -/
theorem sharp (m : Nat) :
    (∀ (i : Port m) k, 0 < k → ¬ Path (Edge put step) k i i) ∧
    (∃ x : State m, orbit step m x 0 ≠ orbit step m (put (Fin.last m) true x) 0) ∧
    ∀ x y : State m, orbit step (m+1) x = orbit step (m+1) y := by
  refine ⟨acyclic,⟨fun _ => false,?_⟩,?_⟩
  · have last (x : State m) : orbit step m x 0 = x (Fin.last m) := by
      rw [shift x m 0 (by simp)]
      exact congrArg x (Fin.ext (by simp))
    rw [last,last,put,write,ite_eq_left rfl]
    exact Bool.false_ne_true
  · exact forget chart (List.finRange (m+1)) List.mem_finRange acyclic (by simp)

end Chain

namespace Xor

abbrev State := Bool → Bool
def put : Writes State Bool Bool := fun i v x => write x i v
def step (x : State) : State := fun _ => x false ^^ x true

theorem chart : Chart put id id := ⟨fun _ => rfl,fun _ => rfl,fun _ _ _ => rfl⟩

theorem complete (i j : Bool) : Edge put step i j := by
  let zero : State := fun _ => false
  refine (chart.touches_iff _ _ _).mpr ⟨(),zero,write zero i true,only_write _ _ _,?_⟩
  cases i <;> cases j <;> decide

/-- Both ports affect both outputs. The two copies agree after one
application, so the second application erases every difference. -/
theorem obstruction :
    (∀ i, Path (Edge put step) 2 i i) ∧
    (∀ x t, orbit step (t+2) x = fun _ => false) := by
  constructor
  · intro i
    exact ⟨fun t => if t = 1 then !i else i,rfl,rfl,fun _ _ => complete _ _⟩
  · intro x t
    funext i
    exact Bool.xor_self _

end Xor

#print axioms trace
#print axioms cut
#print axioms hiddenReturn
#print axioms circuit
#print axioms forget
#print axioms reversible
#print axioms Chain.sharp
#print axioms Xor.complete
#print axioms Xor.obstruction

end UHM.EndogenousPath

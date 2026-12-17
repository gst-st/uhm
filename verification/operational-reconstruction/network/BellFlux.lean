import Std
set_option autoImplicit false

/-! A register has finitely many reports. Each departure uses one of
the outgoing ports, with equal traffic through the ports of that report.
This local rule permits arbitrary multiplicities and one-way edges.
Stationarity is a separate assumption about the traffic. -/
namespace OperationalNetwork.Bell.Flux

structure Register (X : Type) where
  reports : List X
  first : X
  once : reports.Nodup
  covers : ∀ x, x ∈ reports
  edge : X → X → Nat
  exits : ∀ x, 0 < (reports.map (edge x)).sum

variable {X : Type} (r : Register X)

def degree (x : X) := (r.reports.map (r.edge x)).sum
def incoming (y : X) := (r.reports.map (fun x => r.edge x y)).sum
def Balanced := ∀ y, incoming r y = degree r y
def Regular := ∀ x y, degree r x = degree r y

inductive Path : X → X → Prop where
  | stop (x) : Path x x
  | step {x y z} : 0 < r.edge x y → Path y z → Path x z

def Communicates := ∀ x y, Path r x y

/-- f x counts uses of each outgoing port of x. The equation equates
all arrivals at y with all departures from y. -/
def Stationary (f : X → Nat) :=
  ∀ y, (r.reports.map (fun x => f x * r.edge x y)).sum = f y * degree r y

/-- A positive scale clears the common denominator of per-port flows.
The report mass counts visits, summing over all its outgoing ports. -/
def Visits (m : X → Nat) :=
  ∃ k : Nat, 0 < k ∧ ∃ f, Stationary r f ∧ ∀ x, k * m x = f x * degree r x

private theorem factor (l : List X) (f : X → Nat) (k : Nat) :
    (l.map (fun x => k * f x)).sum = k * (l.map f).sum := by
  induction l with
  | nil => simp
  | cons _ _ ih => rw [List.map_cons,List.map_cons,List.sum_cons,List.sum_cons,ih,Nat.mul_add]

theorem uniformIff {k : Nat} (pos : 0 < k) :
    Stationary r (fun _ => k) ↔ Balanced r := by
  unfold Stationary Balanced incoming
  simp only [factor]
  exact ⟨fun h y => Nat.eq_of_mul_eq_mul_left pos (h y),
    fun h y => congrArg (k * ·) (h y)⟩

variable {r} {f g : X → Nat}

private theorem scale (h : Stationary r f) (k : Nat) :
    Stationary r (fun x => k * f x) := by
  intro y
  simp only [Nat.mul_assoc,factor,h y]

private theorem rigid (l : List X) (le : ∀ x, f x ≤ g x) :
    (l.map f).sum ≤ (l.map g).sum ∧
    ((l.map f).sum = (l.map g).sum → ∀ x ∈ l, f x = g x) := by
  induction l with
  | nil => simp
  | cons x l ih =>
    simp only [List.map_cons,List.sum_cons]
    refine ⟨Nat.add_le_add (le x) ih.1,fun e y hy => ?_⟩
    have := le x
    have := ih.1
    rcases List.mem_cons.mp hy with rfl | mem
    · omega
    exact ih.2 (by omega) y mem

/-- When two ordered flows coincide at one report, every arrival
contribution there must coincide. Follow a path backwards. -/
private theorem propagate (hf : Stationary r f) (hg : Stationary r g)
    (le : ∀ x, f x ≤ g x) {x z : X} (path : Path r x z) (eq : f z = g z) :
    f x = g x := by
  induction path with
  | stop => exact eq
  | @step x y z edge _ ih =>
    have e : (r.reports.map (fun w => f w * r.edge w y)).sum =
        (r.reports.map (fun w => g w * r.edge w y)).sum := by
      rw [hf y,hg y,ih eq]
    exact Nat.eq_of_mul_eq_mul_right edge
      ((rigid r.reports (f := fun w => f w * r.edge w y) (g := fun w => g w * r.edge w y)
        (fun w => Nat.mul_le_mul_right _ (le w))).2 e x (r.covers x))

/-- One active report suffices for strict positivity on a communicating register. -/
theorem positive (paths : Communicates r) (hf : Stationary r f)
    {x : X} (live : 0 < f x) (y : X) : 0 < f y := by
  have zero : Stationary r (fun _ => 0) := by simpa using scale hf 0
  apply Nat.pos_of_ne_zero
  intro hy
  have shut := propagate zero hf (fun _ => Nat.zero_le _) (paths x y) hy.symm
  exact Nat.ne_of_gt live shut.symm

private theorem maximum (pos : ∀ x, 0 < g x) (f : X → Nat) (seed : X) (l : List X) :
    ∃ m, ∀ x ∈ l, g m * f x ≤ f m * g x := by
  induction l with
  | nil => exact ⟨seed,fun x h => False.elim (List.not_mem_nil h)⟩
  | cons y l ih =>
    obtain ⟨m,top⟩ := ih
    rcases Nat.le_total (g m * f y) (f m * g y) with le | le
    · refine ⟨m,fun x h => ?_⟩
      rcases List.mem_cons.mp h with rfl | mem
      · exact le
      exact top x mem
    refine ⟨y,fun x h => ?_⟩
    rcases List.mem_cons.mp h with rfl | mem
    · exact Nat.le_of_eq (Nat.mul_comm _ _)
    apply Nat.le_of_mul_le_mul_right _ (pos m)
    calc
      g y * f x * g m = g m * f x * g y := by ac_rfl
      _ ≤ f m * g x * g y := Nat.mul_le_mul_right _ (top x mem)
      _ = f m * g y * g x := by ac_rfl
      _ ≤ g m * f y * g x := Nat.mul_le_mul_right _ le
      _ = f y * g x * g m := by ac_rfl

/-- A positive stationary flow fixes all stationary ratios, even on an
unbalanced register. At a maximum of f/g the scaled flows coincide. -/
theorem proportional (paths : Communicates r) (hf : Stationary r f)
    (hg : Stationary r g) (pos : ∀ x, 0 < g x) (x y : X) :
    f x * g y = f y * g x := by
  obtain ⟨m,top⟩ := maximum pos f r.first r.reports
  have eq (z) : g m * f z = f m * g z :=
    propagate (scale hf (g m)) (scale hg (f m)) (fun w => top w (r.covers w))
      (paths z m) (Nat.mul_comm _ _)
  apply Nat.eq_of_mul_eq_mul_left (pos m)
  rw [← Nat.mul_assoc,← Nat.mul_assoc,eq x,eq y]
  ac_rfl

theorem unique (paths : Communicates r) (bal : Balanced r)
    (hf : Stationary r f) (x y : X) : f x = f y := by
  have one := (uniformIff r (Nat.zero_lt_succ 0)).mpr bal
  simpa using proportional paths hf one (fun _ => Nat.zero_lt_succ 0) x y

/-- Under balance, the stationary mass of a report is proportional
to its number of exits. This also constructs the flow for every scale. -/
theorem visitLaw (paths : Communicates r) (bal : Balanced r) (m : X → Nat) :
    Visits r m ↔ ∀ x y, m x * degree r y = m y * degree r x := by
  constructor
  · rintro ⟨k,pos,f,h,e⟩ x y
    apply Nat.eq_of_mul_eq_mul_left pos
    rw [← Nat.mul_assoc,← Nat.mul_assoc,e x,e y,unique paths bal h x y]
    ac_rfl
  intro ratio
  refine ⟨degree r r.first,r.exits _,fun _ => m r.first,?_,fun x => ?_⟩
  · intro y
    rw [factor]
    exact congrArg (m r.first * ·) (bal y)
  rw [Nat.mul_comm,ratio]

theorem uniformVisitsIff (paths : Communicates r) (bal : Balanced r) :
    Visits r (fun _ => 1) ↔ Regular r := by
  rw [visitLaw paths bal]
  simp only [Nat.one_mul,Regular]
  exact ⟨fun h x y => h y x,fun h x y => h y x⟩

/-- Equal numbers of exits let the same integer weights describe
visits and per-port traffic up to a common factor. -/
theorem regularVisits (reg : Regular r) (m : X → Nat) :
    Visits r m ↔ Stationary r m := by
  constructor
  · rintro ⟨k,pos,f,h,e⟩
    have scaled : Stationary r (fun x => k * m x) := by
      have same : (fun x => k * m x) = (fun x => degree r r.first * f x) := by
        funext x
        rw [e x,reg x r.first,Nat.mul_comm]
      rw [same]
      exact scale h _
    intro y
    apply Nat.eq_of_mul_eq_mul_left pos
    simpa only [Nat.mul_assoc,factor] using scaled y
  exact fun h => ⟨degree r r.first,r.exits _,m,h,fun x => by rw [reg r.first x,Nat.mul_comm]⟩

theorem regularUniformIff (reg : Regular r) :
    Visits r (fun _ => 1) ↔ Balanced r :=
  (regularVisits reg _).trans (uniformIff r (Nat.zero_lt_succ 0))

/-- Both reports offer the same three exits, one to false and two to true. -/
def biased : Register Bool where
  reports := [false,true]
  first := false
  once := by decide
  covers := by decide
  edge := fun _ y => if y then 2 else 1
  exits := by decide

theorem biasControl : Communicates biased ∧ Regular biased ∧ ¬ Balanced biased ∧
    Visits biased (fun y => if y then 2 else 1) ∧ ¬ Visits biased (fun _ => 1) := by
  have reg : Regular biased := by unfold Regular; decide
  have fail : ¬ Balanced biased := by unfold Balanced; decide
  refine ⟨fun x y => .step ?_ (.stop y),reg,fail,(regularVisits reg _).mpr ?_,
    fun h => fail ((regularUniformIff reg).mp h)⟩
  · revert x y
    decide
  unfold Stationary
  decide

/-- The undirected three-report line represented by two directed
edges per link. The centre is the only report with two exits. -/
def line : Register (Option Bool) where
  reports := [some false,none,some true]
  first := some false
  once := by decide
  covers := by simp only [Option.forall]; decide
  edge := fun x y => if x.isSome != y.isSome then 1 else 0
  exits := by simp only [Option.forall]; decide

theorem lineControl : (∀ x, line.edge x x = 0) ∧ Communicates line ∧ Balanced line ∧
    Visits line (fun x => if x.isSome then 1 else 2) ∧ ¬ Visits line (fun _ => 1) := by
  have paths : Communicates line := by
    have routes : ∀ x y, x = y ∨ 0 < line.edge x y ∨
        (0 < line.edge x none ∧ 0 < line.edge none y) := by
      simp only [Option.forall]
      decide
    intro x y
    rcases routes x y with rfl | e | ⟨a,b⟩
    · exact .stop x
    · exact .step e (.stop y)
    exact .step a (.step b (.stop y))
  have bal : Balanced line := by simp only [Balanced,Option.forall]; decide
  refine ⟨?_,paths,bal,(visitLaw paths bal _).mpr ?_,fun h => ?_⟩
  · simp only [Option.forall]
    decide
  · simp only [Option.forall]
    decide
  have impossible := (uniformVisitsIff paths bal).mp h (some false) none
  revert impossible
  decide

#print axioms uniformIff
#print axioms positive
#print axioms proportional
#print axioms unique
#print axioms visitLaw
#print axioms uniformVisitsIff
#print axioms regularVisits
#print axioms regularUniformIff
#print axioms biasControl
#print axioms lineControl
end OperationalNetwork.Bell.Flux

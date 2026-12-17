import ActicaWaiting
set_option autoImplicit false

/-! A local grade converts eventual response to a sharp deadline even
with arbitrary branching. All recurrences are constructed from finite
paths. No dependent choice or fairness assumption is used. -/
namespace UHM.Waiting
open MathFoundations.Metatheory
open OperationalNetwork.Inquiry.Waiting
open OperationalNetwork.Inquiry.Occurrence (Complete)

def Eventually {X O : Type} (G : X → X → Prop) (o : X → O) (x : X) :=
  ∀ f, Complete G x f → ∃ i, o (f i) ≠ o x

section History
variable {X O : Type} {G : X → X → Prop} {o : X → O} {x y : X}

theorem remaining (p : Path (Silent G o) x y) (hit : Eventually G o x) :
    Eventually G o y := by
  induction p with
  | nil => exact hit
  | @cons u v w e _ ih =>
    apply ih
    intro f h
    let g : Nat → X := fun i => Nat.casesOn i u f
    have run : Complete G u g := by
      refine ⟨rfl,?_⟩
      rintro (_|i)
      · change Padded G u (f 0)
        rw [h.1]; exact e.1
      exact h.2 i
    obtain ⟨i,diff⟩ := hit g run
    cases i with
    | zero => exact False.elim (diff rfl)
    | succ i => exact ⟨i,fun eq => diff (eq.trans e.2.symm)⟩

theorem segment (p : Path G x y) :
    ∃ (n : Nat) (f : Nat → X), f 0 = x ∧ f n = y ∧ ∀ i, i < n → G (f i) (f (i+1)) := by
  induction p with
  | nil => exact ⟨0,fun _ => _,rfl,rfl,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | @cons u v w e _ ih =>
    obtain ⟨n,f,start,finish,step⟩ := ih
    refine ⟨n+1,fun i => Nat.casesOn i u f,rfl,finish,?_⟩
    rintro (_|i) lt
    · change G u (f 0)
      rwa [start]
    exact step i (Nat.lt_of_succ_lt_succ lt)

theorem recur (e : G x y) (p : Path G y x) :
    ∃ f : Nat → X, f 0 = x ∧ ∀ i, G (f i) (f (i+1)) := by
  obtain ⟨n,f,start,finish,step⟩ := segment p
  let g : Nat → X := fun i => Nat.casesOn i x f
  have edge (i : Nat) (lt : i < n+1) : G (g i) (g (i+1)) := by
    cases i with
    | zero => change G x (f 0); rwa [start]
    | succ i => exact step i (Nat.lt_of_succ_lt_succ lt)
  refine ⟨fun i => g (i % (n+1)),by dsimp only; rw [Nat.zero_mod]; rfl,fun i => ?_⟩
  have lt := Nat.mod_lt i (Nat.succ_pos n)
  have pair := edge _ lt
  dsimp only
  rw [← Nat.mod_add_mod i (n+1) 1]
  rcases Nat.lt_or_eq_of_le (show i % (n+1) + 1 ≤ n+1 from lt) with shorter | eq
  · rwa [Nat.mod_eq_of_lt shorter]
  rw [eq,Nat.mod_self]
  rw [eq] at pair
  change G _ (f n) at pair
  rw [finish] at pair
  exact pair

theorem never (e : Silent G o x y) (p : Path (Silent G o) y x) :
    ¬ Eventually G o x := by
  obtain ⟨f,start,edges⟩ := recur e p
  have same (i : Nat) : o (f i) = o x := by
    induction i with
    | zero => rw [start]
    | succ i ih => exact (edges i).2.symm.trans ih
  intro event
  obtain ⟨n,diff⟩ := event f ⟨start,fun i => (edges i).1⟩
  exact diff (same n)
end History

variable {E : ActEnv.{0}} {G : E.State → E.State → Prop} {n : Nat}

theorem necessary (p : Presents E G) (tails : Tails G) (conv : Convex E)
    (hit : Eventually G E.observe E.initState) : Exit E ∧ NoReturn E ∧ NoIdle E G := by
  have always (u) (z : Zone E u) : Eventually G E.observe u :=
    remaining (lift_silent p conv z.1 z.2) hit
  refine ⟨?_,?_,?_⟩
  · intro u zone
    obtain ⟨f,h⟩ := tails u
    obtain ⟨i,diff⟩ := always u zone f h
    exact ⟨_,(p _ _).mp (reaches h i),Ne.symm diff⟩
  · intro u zone v uv vu eq
    cases lift_silent p conv uv eq with
    | nil => rfl
    | cons e t => exact False.elim (never e (t.cat (lift_silent p conv vu eq.symm)) (always u zone))
  · intro u zone idle
    exact never (x := u) (y := u) ⟨.inl idle,rfl⟩ .nil (always u zone)

/-- Only necessity needs convex observation fibers. Without convexity
a silent pair of endpoints may hide a visible intermediate state. -/
theorem sharp [DecidableEq E.pres.Obs] (p : Presents E G) (tails : Tails G) (conv : Convex E) :
    Deadline G E.observe E.initState (n+1) ↔
    ActCostGrade n E ∧ Exit E ∧ NoReturn E ∧ NoIdle E G := by
  refine ⟨fun bound => ?_,fun h => sufficient p tails h.2.1 h.2.2.1 h.2.2.2 h.1⟩
  have stop := (deadline_iff tails).mp bound
  have hit : Eventually G E.observe E.initState := by
    intro f run
    obtain ⟨i,_,diff⟩ := bound f run
    exact ⟨i,diff⟩
  exact ⟨fun chain => stop (expand_chain p conv chain),necessary p tails conv hit⟩

theorem eventually_iff [DecidableEq E.pres.Obs] (p : Presents E G)
    (tails : Tails G) (conv : Convex E) (cost : ActCostGrade n E) :
    Eventually G E.observe E.initState ↔ Exit E ∧ NoReturn E ∧ NoIdle E G := by
  refine ⟨necessary p tails conv,fun h f run => ?_⟩
  obtain ⟨i,_,diff⟩ := sufficient p tails h.1 h.2.1 h.2.2 cost f run
  exact ⟨i,diff⟩

theorem horizon [DecidableEq E.pres.Obs] (p : Presents E G)
    (tails : Tails G) (conv : Convex E) (cost : ActCostGrade n E) :
    Eventually G E.observe E.initState ↔ Deadline G E.observe E.initState (n+1) := by
  rw [eventually_iff p tails conv cost,sharp p tails conv]
  exact ⟨fun h => ⟨cost,h⟩,And.right⟩

/-- A complete record with a silent prefix, no access to hidden states. -/
def Quiet {X O : Type} (G : X → X → Prop) (o : X → O) (s : X) (k : Nat) :=
  ∃ f, Complete G s f ∧ ∀ i, i ≤ k → o (f i) = o s

def Forever {X O : Type} (G : X → X → Prop) (o : X → O) (s : X) :=
  ∃ f, Complete G s f ∧ ∀ i, o (f i) = o s

theorem passive [DecidableEq E.pres.Obs] (p : Presents E G)
    (tails : Tails G) (conv : Convex E) (cost : ActCostGrade n E) :
    Eventually G E.observe E.initState ↔ ¬ Quiet G E.observe E.initState (n+1) := by
  rw [horizon p tails conv cost]
  constructor
  · rintro d ⟨f,h,quiet⟩
    obtain ⟨i,le,ne⟩ := d f h
    exact ne (quiet i le)
  exact fun absent => (deadline_iff tails).mpr (fun w => absent (extend tails w))

/-- In a long silent recording at least one edge can be closed back
to its input. Return to that earlier point and repeat the circuit.
This constructs another legal history, not a forecast of this one. -/
theorem pump [DecidableRel E.Step] (p : Presents E G) (conv : Convex E)
    (cost : ActCostGrade n E) :
    Quiet G E.observe E.initState (n+1) ↔ Forever G E.observe E.initState := by
  refine ⟨?_,fun ⟨f,h,eq⟩ => ⟨f,h,fun i _ => eq i⟩⟩
  rintro ⟨f,h,eq⟩
  have aux (k : Nat) (u : E.State) (g : Nat → E.State) (run : Complete G u g)
      (quiet : ∀ i, i ≤ k → E.observe (g i) = E.observe u)
      (stop : ¬ HasSilentChain E k u) : Forever G E.observe u := by
    induction k generalizing u g with
    | zero => exact False.elim (stop trivial)
    | succ k ih =>
      have e : Padded G u (g 1) := by
        have first := run.2 0
        rwa [run.1] at first
      have same := (quiet 1 (Nat.succ_le_succ (Nat.zero_le k))).symm
      by_cases returnable : E.Step (g 1) u
      · obtain ⟨s,start,edges⟩ := recur (G := Silent G E.observe) (x := u) (y := g 1)
          ⟨e,same⟩ (lift_silent p conv returnable same.symm)
        refine ⟨s,⟨start,fun j => (edges j).1⟩,?_⟩
        intro j
        induction j with
        | zero => rw [start]
        | succ j prev => exact (edges j).2.symm.trans prev
      have strict : SilentStrictStep E u (g 1) := ⟨(p _ _).mp e.path,returnable,same⟩
      obtain ⟨t,tail,constant⟩ := ih (g 1) (fun i => g (i+1)) ⟨rfl,fun j => run.2 (j+1)⟩
        (fun i le => (quiet _ (Nat.succ_le_succ le)).trans same)
        (fun rest => stop ⟨_,strict,rest⟩)
      let r : Nat → E.State := fun j => Nat.casesOn j u t
      refine ⟨r,⟨rfl,?_⟩,?_⟩
      · rintro (_|j)
        · change Padded G u (t 0)
          rwa [tail.1]
        exact tail.2 j
      rintro (_|j)
      · rfl
      exact (constant j).trans same.symm
  exact aux _ _ f h eq cost

end UHM.Waiting

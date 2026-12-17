import ActionTime
import ActionCharge
set_option autoImplicit false

/-! Run one gate at any adjacent pair of a finite word. The list retains
silent outcomes and repeated successors in left-to-right order. The clock
counts visible changes of the whole word. -/
namespace OperationalNetwork.CarrierGeometry

open ActionCharge ActionTime

variable {X : Type} {g : Gate X} {u w : List X} {n : Nat}

def source (g : Gate X) : Source (List X)
  | [] | [_] => []
  | a :: b :: r =>
    let p := g.run (a,b)
    (p.1 :: p.2 :: r) :: (source g (b :: r)).map (a :: ·)

theorem sourceLength (g : Gate X) (w : List X) :
    (source g w).length = w.length - 1 := by
  induction w with
  | nil => rfl
  | cons a w ih =>
    cases w with
    | nil => rfl
    | cons b r => simp only [source, List.length_cons, List.length_map] at *; omega

theorem keepHead (a : X) (h : w ∈ source g u) : a :: w ∈ source g (a :: u) := by
  cases u with
  | nil => simp [source] at h
  | cons b r =>
    rw [source, List.mem_cons]
    exact Or.inr (List.mem_map.mpr ⟨_, h, rfl⟩)

theorem recorded {a b c d : X} (h : g.table (a,b) (c,d)) (l r : List X) :
    l ++ c :: d :: r ∈ source g (l ++ a :: b :: r) := by
  induction l with
  | nil =>
    change g.run (a,b) = (c,d) at h
    simp [source, h]
  | cons a l ih => exact keepHead a ih

theorem sourceIff : w ∈ source g u ↔
    ∃ l r a b c d, u = l ++ a :: b :: r ∧ w = l ++ c :: d :: r ∧ g.table (a,b) (c,d) := by
  constructor
  · intro h
    induction u generalizing w with
    | nil => simp [source] at h
    | cons a u ih =>
      cases u with
      | nil => simp [source] at h
      | cons b r =>
        rw [source, List.mem_cons, List.mem_map] at h
        rcases h with rfl | ⟨z, hz, rfl⟩
        · exact ⟨[], r, a, b, _, _, rfl, rfl, rfl⟩
        · obtain ⟨l, t, i, j, c, d, s, rfl, e⟩ := ih hz
          exact ⟨a :: l, t, i, j, c, d, congrArg (a :: ·) s, rfl, e⟩
  · rintro ⟨l, r, a, b, c, d, rfl, rfl, e⟩
    exact recorded e l r

theorem history (h : Walk (source g) u w n) : History g.table u w := by
  induction h with
  | idle => exact .stay _
  | more move _ ih =>
    obtain ⟨l, r, _, _, _, _, rfl, rfl, e⟩ := sourceIff.mp move.1
    exact .trans (.step e l r) ih

theorem leadsIff [DecidableEq X] : Leads (source g) u w ↔ History g.table u w := by
  constructor
  · rintro ⟨_, h⟩
    exact history h
  · intro h
    induction h with
    | stay => exact ⟨_, .idle _⟩
    | @step a b c d e l r =>
      by_cases eq : l ++ a :: b :: r = l ++ c :: d :: r
      · rw [eq]
        exact ⟨_, .idle _⟩
      exact ⟨_, one _ ⟨recorded e l r, eq⟩⟩
    | trans _ _ h k =>
      obtain ⟨_, p⟩ := h
      obtain ⟨_, q⟩ := k
      exact ⟨_, join p q⟩

theorem walkConservation [DecidableEq X] {M : Type} [Lean.Grind.AddCommGroup M] {q : X → M} :
    (∀ {u w n}, Walk (source g) u w n → total q u = total q w) ↔ Continuity g.table q := by
  rw [← conservationIff]
  constructor
  · intro h u w p
    obtain ⟨_, walk⟩ := leadsIff.mpr p
    exact h walk
  · intro law u w n p
    exact law (history p)

theorem sourceTransport [DecidableEq X] {v x : X} :
    Transportable g.table v x ↔
      Leads (source g) [x,v] [v,x] ∧ generator g.table v x ≠ 0 := by
  rw [leadsIff, transportIff]

/-- An attained least number of visible changes. Longer walks are allowed. -/
def First {Y : Type} (s : Source Y) (x y : Y) (n : Nat) :=
  Walk s x y n ∧ ∀ {k}, Walk s x y k → n ≤ k

variable {Y : Type} {s : Source Y} {x y : Y}

theorem First.threshold [DecidableEq Y] (h : First s x y n) (k : Nat) :
    within s x y k = true ↔ n ≤ k := by
  rw [withinIff]
  exact ⟨fun ⟨_, le, p⟩ => Nat.le_trans (h.2 p) le, fun le => ⟨_, le, h.1⟩⟩

theorem First.read [DecidableEq Y] (h : First s x y n) {b : Nat} (limit : n ≤ b) :
    level s x b y = n := by
  have upper := first s b h.1
  by_cases lt : level s x b y < b
  · obtain ⟨_, le, p⟩ := below s b lt
    exact Nat.le_antisymm upper (Nat.le_trans (h.2 p) le)
  omega

theorem firstByRate (p : Walk s x y n) {f : Y → Nat} (localBound : Local s f)
    (growth : f y = f x + n) : First s x y n := by
  refine ⟨p, fun q => ?_⟩
  have := rate s f localBound q
  omega

theorem keepHeadWalk (a : X) (p : Walk (source g) u w n) :
    Walk (source g) (a :: u) (a :: w) n := by
  induction p with
  | idle => exact .idle _
  | more m _ ih =>
    exact .more ⟨keepHead a m.1, fun e => m.2 (List.cons.inj e).2⟩ ih

open ActionCharge.Controls

def left (n : Nat) := true :: List.replicate n false
def right (n : Nat) := List.replicate n false ++ [true]

variable {gate : Gate Bool}

theorem forwardWalk (go : gate.run (true,false) = (false,true)) (n : Nat) :
    Walk (source gate) (left n) (right n) n := by
  induction n with
  | zero => exact .idle _
  | succ n ih =>
    rw [left, right, List.replicate_succ]
    refine .more ⟨?_, ?_⟩ (keepHeadWalk false ih)
    · exact recorded (g := gate) go [] (List.replicate n false)
    · simp

theorem backwardWalk {k : Nat}
    (back : ∀ r, Walk (source gate) (false :: true :: r) (true :: false :: r) k) (n : Nat) :
    Walk (source gate) (right n) (left n) (k * n) := by
  induction n with
  | zero => rw [Nat.mul_zero]; exact .idle _
  | succ n ih =>
    rw [Nat.mul_succ, left, right, List.replicate_succ]
    exact join (keepHeadWalk false ih) (back _)

/-- Sites from the first occupied position through the right edge,
including that position. Zero denotes an empty word or pure vacuum. -/
def span : List Bool → Nat
  | [] => 0
  | false :: r => span r
  | true :: r => r.length + 1

theorem spanBound (w : List Bool) : span w ≤ w.length := by
  induction w with
  | nil => exact Nat.le_refl _
  | cons a w ih =>
    cases a
    · exact Nat.le_succ_of_le ih
    · exact Nat.le_refl _

theorem spanAppend (l r : List Bool) :
    span (l ++ r) = if true ∈ l then span l + r.length else span r := by
  induction l with
  | nil => simp
  | cons a l ih =>
    cases a
    · simp [span, ih]
    · simp [span]; omega

def rightmost (w : List Bool) := span w.reverse

theorem rightContext (l r : List Bool) (a b : Bool) :
    rightmost (l ++ a :: b :: r) =
      if true ∈ r then rightmost r + (l.length + 2) else span (b :: a :: l.reverse) := by
  simp only [rightmost, List.reverse_append, List.reverse_cons, List.append_assoc,
    List.cons_append, List.nil_append]
  rw [spanAppend]
  simp

/-- A gate fixing 00 can advance the rightmost occupied position by
at most one, even if it can create or destroy individual marks. -/
theorem rightLocal (vac : gate.run (false,false) = (false,false)) :
    Local (source gate) rightmost := by
  intro u w m
  obtain ⟨l, r, a, b, c, d, rfl, rfl, e⟩ := sourceIff.mp m.1
  rw [rightContext, rightContext]
  by_cases far : true ∈ r
  · simp [far]
  rw [ite_eq_right far, ite_eq_right far]
  have upper := spanBound (d :: c :: l.reverse)
  simp only [List.length_cons] at upper
  cases b with
  | true => simp only [span, List.length_cons]; omega
  | false =>
    cases a with
    | true => simp only [span]; omega
    | false =>
      have eq : (false,false) = (c,d) := vac.symm.trans e
      cases eq
      exact Nat.le_succ _

theorem exchangeLocal : Local (source exchange) span := by
  intro u w m
  obtain ⟨l, r, a, b, c, d, rfl, rfl, e⟩ := sourceIff.mp m.1
  change (b,a) = (c,d) at e
  cases e
  rw [spanAppend, spanAppend]
  split
  · simp
  cases a <;> cases b <;> simp [span] <;> omega

/-- A left advance requires 01 → 11. This increases population by one.
A loss 11 → 10 cannot advance the left edge. Subtracting population
therefore limits the increase of the reading to one per move. -/
def reverseScore (w : List Bool) := 2 * span w - w.count true

theorem cycleLocal : Local (source cycle) reverseScore := by
  intro u w m
  obtain ⟨l, r, a, b, c, d, rfl, rfl, e⟩ := sourceIff.mp m.1
  change cycle.run (a,b) = (c,d) at e
  cases a <;> cases b <;> cases e <;>
    simp only [reverseScore, spanAppend] <;>
    split <;> simp [span] <;> omega

theorem east (vac : gate.run (false,false) = (false,false))
    (go : gate.run (true,false) = (false,true)) (n : Nat) :
    First (source gate) (left n) (right n) n := by
  apply firstByRate (forwardWalk go n) (rightLocal vac)
  simp [rightmost, left, right, spanAppend, List.mem_replicate, span]
  omega

theorem westExchange (n : Nat) :
    First (source exchange) (right n) (left n) n := by
  have step (r : List Bool) :
      Walk (source exchange) (false :: true :: r) (true :: false :: r) 1 :=
    one _ ⟨recorded (g := exchange) (a := false) (b := true) rfl [] r, by simp⟩
  apply firstByRate (by simpa using backwardWalk step n) exchangeLocal
  simp [left, right, spanAppend, List.mem_replicate, span]
  omega

theorem westCycle (n : Nat) :
    First (source cycle) (right n) (left n) (2*n) := by
  have step (r : List Bool) :
      Walk (source cycle) (false :: true :: r) (true :: false :: r) 2 := by
    refine .more (y := true :: true :: r) ?_ (.more ?_ (.idle _))
    · exact ⟨recorded (g := cycle) (a := false) (b := true) rfl [] r, by simp⟩
    · exact ⟨recorded (g := cycle) (a := true) (b := true) rfl [] r, by simp⟩
  apply firstByRate (backwardWalk step n) cycleLocal
  simp [reverseScore, left, right, spanAppend, List.mem_replicate, span, List.count_replicate]
  omega

theorem sameReach (i j k l : Nat) :
    Leads (source exchange) (isolated false true i j) (isolated false true k l) ↔
    Leads (source cycle) (isolated false true i j) (isolated false true k l) := by
  rw [leadsIff, leadsIff, sameIsolated]

/-- Both gates agree on isolated reachability. Only the cycle takes
twice as many changes in the reverse direction for positive distance. -/
theorem geometry (n : Nat) :
    First (source exchange) (left n) (right n) n ∧
    First (source cycle) (left n) (right n) n ∧
    First (source exchange) (right n) (left n) n ∧
    First (source cycle) (right n) (left n) (2*n) :=
  ⟨east rfl rfl n, east rfl rfl n, westExchange n, westCycle n⟩

#print axioms leadsIff
#print axioms walkConservation
#print axioms sourceTransport
#print axioms sameReach
#print axioms geometry

end OperationalNetwork.CarrierGeometry

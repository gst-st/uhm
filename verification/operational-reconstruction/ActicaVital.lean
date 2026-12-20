import InquiryWaiting
import BellRecovery
set_option autoImplicit false

/-! The last opportunity is supplied at an unknown completed step.
Thereafter only private edges remain. An edge of the private graph
must describe a genuine admissible production, never padded waiting.
Availability is computed from this graph without a stored request. -/
namespace UHM.Vital
open OperationalNetwork.Inquiry.Waiting (Path Walk loop)
open OperationalNetwork.Bell.Recovery (collision)
variable {X : Type} {x y : X} (xs : List X) (full : ∀ v, v ∈ xs) {G H : X → X → Prop} {n : Nat}

def Lives (G : X → X → Prop) (x : X) :=
  ∃ u : Nat → X, u 0 = x ∧ ∀ k, G (u k) (u (k+1))

def CycleAhead (G : X → X → Prop) (x : X) :=
  ∃ a b, Path G x a ∧ G a b ∧ Path G b a

private theorem steps (h : Walk G n x) :
    ∃ u : Nat → X, u 0 = x ∧ ∀ i < n, G (u i) (u (i+1)) := by
  induction n generalizing x with
  | zero => exact ⟨fun _ => x,rfl,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | succ n ih =>
    obtain ⟨v,e,w⟩ := h
    obtain ⟨u,rfl,p⟩ := ih w
    refine ⟨fun k => match k with | 0 => x | j+1 => u j,rfl,?_⟩
    intro j lt
    cases j with
    | zero => exact e
    | succ j => exact p j (Nat.lt_of_succ_lt_succ lt)


include full in
theorem loopTest : Walk G xs.length x ↔ CycleAhead G x := by
  constructor
  · intro w
    obtain ⟨u,start,p⟩ := steps w
    obtain ⟨i,j,lt,le,same⟩ := collision Eq ⟨fun _ => rfl,Eq.symm,Eq.trans⟩ xs u
      (fun k => ⟨_,full _,rfl⟩)
    have segment {k m : Nat} (km : k ≤ m) (last : m ≤ xs.length) : Path G (u k) (u m) := by
      induction m with
      | zero => rw [Nat.eq_zero_of_le_zero km]; exact .nil
      | succ m ih =>
        rcases Nat.lt_or_eq_of_le km with less|rfl
        · exact (ih (by omega) (by omega)).cat (.single (p m last))
        exact .nil
    exact ⟨u i,u (i+1),start ▸ segment (k := 0) (m := i) (Nat.zero_le _) (by omega),
      p i (by omega),same.symm ▸ segment lt le⟩
  rintro ⟨a,b,there,e,back⟩
  exact there.before (loop e back _)

theorem prefixRun (life : Lives G x) (k : Nat) : Walk G k x := by
  obtain ⟨u,rfl,p⟩ := life
  have tail (m i : Nat) : Walk G m (u i) := by
    induction m generalizing i with
    | zero => trivial
    | succ m ih => exact ⟨_,p _,ih (i+1)⟩
  exact tail k 0

variable (G H) [DecidableRel G]

def probe : Nat → X → Bool
  | 0, _ => true
  | k+1, u => xs.any (fun v => decide (G u v) && probe k v)

include full in
theorem check (k : Nat) (u : X) : probe xs G k u = true ↔ Walk G k u := by
  induction k generalizing u with
  | zero => exact iff_of_true rfl trivial
  | succ k ih =>
    simp only [probe,List.any_eq_true,Bool.and_eq_true,decide_eq_true_eq,ih,Walk]
    exact ⟨fun ⟨v,_,w⟩ => ⟨v,w⟩,fun ⟨v,w⟩ => ⟨v,full _,w⟩⟩

def policy (u : X) :=
  (xs.find? (fun v => decide (G u v) && probe xs G xs.length v)).getD u

include full in
theorem sustains (h : Walk G xs.length x) :
    G x (policy xs G x) ∧ Walk G xs.length (policy xs G x) := by
  obtain ⟨a,b,p,e,back⟩ := (loopTest xs full).mp h
  have more : Walk G (xs.length+1) x := p.before (loop e back _)
  have yes := (check xs full G _ _).mpr more
  rw [probe] at yes
  let f := fun v => decide (G x v) && probe xs G xs.length v
  change xs.any f = true at yes
  have hit : f (policy xs G x) = true := by
    unfold policy
    change f ((xs.find? f).getD x) = true
    cases hfind : xs.find? f with
    | none =>
      obtain ⟨v,mem,found⟩ := List.any_eq_true.mp yes
      exact False.elim ((List.find?_eq_none.mp hfind v mem) found)
    | some v => exact List.find?_some hfind
  obtain ⟨step,tail⟩ := Bool.and_eq_true_iff.mp hit
  exact ⟨of_decide_eq_true step,(check xs full G _ _).mp tail⟩

include full in
theorem alive : Lives G x ↔ CycleAhead G x := by
  refine ⟨fun h => (loopTest xs full).mp (prefixRun h _),?_⟩
  intro looped
  let u (k : Nat) := Nat.repeat (policy xs G) k x
  have good (k : Nat) : Walk G xs.length (u k) := by
    induction k with
    | zero => exact (loopTest xs full).mpr looped
    | succ k ih => exact (sustains xs full G ih).2
  exact ⟨u,rfl,fun k => (sustains xs full G (good k)).1⟩

/-- A single offer is followed by private production only. -/
def Survives (x : X) :=
  ∃ u : Nat → X, u 0 = x ∧ (G x (u 1) ∨ H x (u 1)) ∧
    ∀ k, G (u (k+1)) (u (k+2))

def Rescue (x : X) := ∃ y, H x y ∧ Lives G y

omit [DecidableRel G] in
theorem alternatives : Survives G H x ↔ Lives G x ∨ Rescue G H x := by
  constructor
  · rintro ⟨u,rfl,step,tail⟩
    rcases step with go|take
    · left
      refine ⟨u,rfl,?_⟩
      intro k
      cases k with
      | zero => exact go
      | succ k => exact tail k
    exact .inr ⟨_,take,fun k => u (k+1),rfl,tail⟩
  rintro (⟨u,rfl,step⟩|⟨y,take,u,rfl,step⟩)
  · exact ⟨u,rfl,.inl (step 0),fun k => step (k+1)⟩
  exact ⟨fun k => match k with | 0 => x | j+1 => u j,rfl,.inr take,step⟩

variable [DecidableRel H]
def usable (x : X) :=
  probe xs G xs.length x ||
    xs.any (fun y => decide (H x y) && probe xs G xs.length y)

include full in
theorem diagnose (x : X) : usable xs G H x = true ↔ Survives G H x := by
  have test (y) : probe xs G xs.length y = true ↔ Lives G y :=
    (check xs full G _ _).trans ((loopTest xs full).trans (alive xs full G).symm)
  simp only [usable,Bool.or_eq_true_iff,test,List.any_eq_true,Bool.and_eq_true_iff,
    decide_eq_true_eq,alternatives,Rescue]
  exact or_congr Iff.rfl ⟨fun ⟨v,_,w⟩ => ⟨v,w⟩,fun ⟨v,w⟩ => ⟨v,full _,w⟩⟩

def Robust (F : X → X) (x : X) (n : Nat) :=
  ∀ k, 0 < k → k ≤ n → Survives G H (Nat.repeat F k x)

omit [DecidableRel G] [DecidableRel H] in
theorem forced (F : X → X) (exposed : ∀ k, 0 < k → k ≤ n → ¬ Lives G (Nat.repeat F k x)) :
    Robust G H F x n ↔ ∀ k, 0 < k → k ≤ n → Rescue G H (Nat.repeat F k x) := by
  constructor
  · intro h k pos le
    exact ((alternatives G H).mp (h k pos le)).resolve_left (exposed k pos le)
  exact fun h k pos le => (alternatives G H).mpr (.inr (h k pos le))

end UHM.Vital

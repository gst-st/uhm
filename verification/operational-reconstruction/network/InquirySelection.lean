import InquiryRanks
set_option autoImplicit false

/-! Compete against all controllers with arbitrary memory. A controller
receives only the public mode, its own prior memory and the next observed
mode. A missing action or reply loses; deadlocks cannot win vacuously. -/
namespace OperationalNetwork.Inquiry
variable {X A : Type}

structure Controller (X A : Type) where
  Memory : Type
  initial : Memory
  issue : Memory → X → A
  update : Memory → X → A → X → Memory

namespace Arena
variable (g : Arena X A) (p : Controller X A) (start : X)

structure Play where
  mode : Nat → X
  mem : Nat → p.Memory
  entry : mode 0 = start
  initial : mem 0 = p.initial
  follow : ∀ i,
    let a := p.issue (mem i) (mode i)
    mode (i+1) ∈ g.replies (mode i) a ∨
      (g.replies (mode i) a = [] ∧ mode (i+1) = mode i)
  step : ∀ i, mem (i+1) =
    p.update (mem i) (mode i) (p.issue (mem i) (mode i)) (mode (i+1))

variable {g p start}
namespace Play
def action (t : Play g p start) (i : Nat) := p.issue (t.mem i) (t.mode i)
def legal (t : Play g p start) (i : Nat) :=
  t.action i ∈ g.menu (t.mode i) ∧ g.replies (t.mode i) (t.action i) ≠ []
def kept (t : Play g p start) (i : Nat) := g.keeps (t.mode i) (t.action i) (t.mode (i+1))
def fresh (t : Play g p start) (i : Nat) := g.splits (t.mode i) (t.action i) (t.mode (i+1))

def Intact (t : Play g p start) := ∀ i, t.legal i ∧ t.kept i = true
def Open (t : Play g p start) := ∀ i, ∃ j ≥ i, t.fresh j = true
def Prompt (t : Play g p start) := ∀ i, ∃ j ≥ i, j < i+g.size ∧ t.fresh j = true

theorem now (t : Play g p start) (e : t.Prompt) : t.Open := by
  intro i
  obtain ⟨j,u,_,h⟩ := e i
  exact ⟨j,u,h⟩

def Safe (t : Play g p start) (n : Nat) :=
  ∀ i < n, t.legal i ∧ t.kept i = true

def hits (t : Play g p start) : Nat → Nat
  | 0 => 0
  | i+1 => hits t i + (t.fresh i).toNat

theorem later (t : Play g p start) {i j} (le : i ≤ j) : t.hits i ≤ t.hits j := by
  induction le with
  | refl => exact Nat.le_refl _
  | step j ih => rw [hits]; exact Nat.le_trans ih (Nat.le_add_right _ _)

theorem many (t : Play g p start) (more : t.Open) (k : Nat) : ∃ j, k ≤ t.hits j := by
  induction k with
  | zero => exact ⟨0,Nat.le_refl _⟩
  | succ k ih =>
    obtain ⟨i,b⟩ := ih
    obtain ⟨j,l,h⟩ := more i
    exact ⟨j+1,by rw [hits,h]; exact Nat.succ_le_succ (Nat.le_trans b (t.later l))⟩

theorem rate (t : Play g p start) (fast : t.Prompt) (k : Nat) : k ≤ t.hits (k*g.size) := by
  induction k with
  | zero => exact Nat.zero_le _
  | succ k ih =>
    obtain ⟨j,l,b,h⟩ := fast (k*g.size)
    rw [Nat.succ_mul]
    apply Nat.le_trans _ (t.later (show j+1 ≤ k*g.size+g.size from b))
    rw [hits,h]
    exact Nat.succ_le_succ (Nat.le_trans ih (t.later l))
end Play

variable (g p start)
def Works := ∀ t : Play g p start, t.Intact ∧ t.Open

variable [DecidableEq X]

/-- The default is needed only for modes outside the selected region.
On every actual run the computed command exists. -/
def direct (fallback : A) : Controller X A where
  Memory := Unit
  initial := ()
  issue _ x := (g.ask x).getD fallback
  update _ _ _ _ := ()

variable {g p start}
theorem followPolicy {a : A} (win : g.selected start = true)
    (t : Play g (g.direct a) start) :
    ∀ i, g.selected (t.mode i) = true ∧ t.legal i ∧ t.kept i = true ∧
      (t.fresh i = false → g.wait (t.mode (i+1)) < g.wait (t.mode i)) := by
  have tick (i : Nat) (h : g.selected (t.mode i) = true) :
      g.selected (t.mode (i+1)) = true ∧ t.legal i ∧ t.kept i = true ∧
        (t.fresh i = false → g.wait (t.mode (i+1)) < g.wait (t.mode i)) := by
    obtain ⟨b,eq⟩ := g.chosen h
    have k : t.action i = b := by simp only [Play.action,direct,eq,Option.getD_some]
    rw [← k] at eq
    obtain ⟨allowed,live,safe⟩ := g.policy h eq
    have mem : t.mode (i+1) ∈ g.replies (t.mode i) (t.action i) :=
      (t.follow i).resolve_right fun bad => live bad.1
    obtain ⟨keep,next,rank⟩ := safe _ mem
    exact ⟨next,⟨allowed,live⟩,keep,rank⟩
  intro i
  have ok : g.selected (t.mode i) = true := by
    induction i with
    | zero => rw [t.entry]; exact win
    | succ i ih => exact (tick i ih).1
  exact ⟨ok,(tick i ok).2⟩

theorem guaranteed {a : A} (win : g.selected start = true)
    (t : Play g (g.direct a) start) : t.Intact ∧ t.Prompt := by
  have v := followPolicy win t
  refine ⟨fun i => ⟨(v i).2.1,(v i).2.2.1⟩,?_⟩
  have split (k i : Nat) (le : g.wait (t.mode i) ≤ k) :
      ∃ j ≥ i, j < i+k ∧ t.fresh j = true := by
    induction k generalizing i with
    | zero =>
      have pos := (g.waiting (v i).1).1
      exact False.elim (by omega)
    | succ k ih =>
      cases e : t.fresh i with
      | true => exact ⟨i,Nat.le_refl _,by omega,e⟩
      | false =>
        have dec := (v i).2.2.2 e
        obtain ⟨j,u,b,h⟩ := ih (i+1) (by omega)
        exact ⟨j,by omega,by omega,h⟩
  exact fun i => split _ i (g.waiting (v i).1).2.1

variable (g p start)
def adverse : Nat → X × p.Memory
  | 0 => (start,p.initial)
  | n+1 =>
    let t := adverse n
    let a := p.issue t.2 t.1
    let u := g.answer t.1 a
    (u,p.update t.2 t.1 a u)

def challenge : Play g p start where
  mode i := (g.adverse p start i).1
  mem i := (g.adverse p start i).2
  entry := rfl
  initial := rfl
  follow _ := g.answers _ _
  step _ := rfl

variable {g p start}
/-- The bound holds even if the controller promises nothing after its
last success. Only the finite prefix under consideration must be safe. -/
theorem limited (no : g.selected start = false) (p : Controller X A) (n : Nat)
    (ok : (g.challenge p start).Safe n) :
    let t := g.challenge p start
    g.selected (t.mode n) = false ∧ g.reserve (t.mode n) + t.hits n ≤ g.reserve start := by
  intro t
  induction n with
  | zero => exact ⟨no,Nat.le_refl _⟩
  | succ i ih =>
    obtain ⟨bad,b⟩ := ih (fun j l => ok j (Nat.lt_succ_of_lt l))
    obtain ⟨⟨allowed,live⟩,safe⟩ := ok i (Nat.lt_succ_self _)
    have step : g.selected (t.mode (i+1)) = false ∧
        g.reserve (t.mode (i+1)) ≤ g.reserve (t.mode i) ∧
        (t.fresh i = true → g.reserve (t.mode (i+1)) < g.reserve (t.mode i)) :=
      g.counter bad allowed live safe
    refine ⟨step.1,?_⟩
    rw [Play.hits]
    cases h : t.fresh i with
    | false => exact Nat.le_trans (Nat.add_le_add_right step.2.1 _) b
    | true =>
      have u := Nat.add_le_add_right (step.2.2 h) (t.hits i)
      rw [Nat.succ_add] at u
      exact Nat.le_trans u b

/-- Some finite stopping time on each branch, with no time limit. -/
def Test (g : Arena X A) (x : X) (k : Nat) :=
  ∃ p : Controller X A, ∀ t : Play g p x, ∃ j, t.Safe j ∧ k ≤ t.hits j

theorem cutoff (g : Arena X A) (x : X) :
    g.selected x = true ↔ g.Test x g.size := by
  constructor
  · intro w
    obtain ⟨a,_⟩ := g.chosen w
    refine ⟨g.direct a,fun t => ?_⟩
    obtain ⟨ok,live⟩ := guaranteed w t
    exact ⟨_,fun i _ => ok i,t.rate live _⟩
  rintro ⟨p,yes⟩
  cases h : g.selected x with
  | true => rfl
  | false =>
    obtain ⟨n,safe,full⟩ := yes (g.challenge p x)
    obtain ⟨bad,b⟩ := limited h p n safe
    have low := (g.rejected bad).1
    have high := (g.rejected h).2.1
    exact False.elim (by omega)

theorem finiteTest (g : Arena X A) (x : X) :
    g.selected x = true ↔ ∃ p : Controller X A, ∀ t : Play g p x,
      t.Safe (g.size*g.size) ∧ g.size ≤ t.hits (g.size*g.size) := by
  constructor
  · intro w
    obtain ⟨a,_⟩ := g.chosen w
    refine ⟨g.direct a,fun t => ?_⟩
    obtain ⟨ok,live⟩ := guaranteed w t
    exact ⟨fun i _ => ok i,t.rate live _⟩
  rintro ⟨p,yes⟩
  exact (g.cutoff x).mpr ⟨p,fun t => ⟨_,yes t⟩⟩

theorem excludes (no : g.selected start = false) (p : Controller X A) :
    ¬g.Works p start := by
  intro yes
  refine Bool.false_ne_true (no.symm.trans ((g.cutoff start).mpr ⟨p,fun t => ?_⟩))
  obtain ⟨ok,live⟩ := yes t
  obtain ⟨j,h⟩ := t.many live g.size
  exact ⟨j,fun i _ => ok i,h⟩

#print axioms cutoff
#print axioms finiteTest
theorem selection (g : Arena X A) (x : X) :
    g.selected x = true ↔ ∃ p : Controller X A, g.Works p x := by
  constructor
  · intro win
    obtain ⟨a,_⟩ := g.chosen win
    refine ⟨g.direct a,fun t => ?_⟩
    obtain ⟨keep,live⟩ := guaranteed win t
    exact ⟨keep,t.now live⟩
  rintro ⟨p,h⟩
  cases z : g.selected x with
  | true => rfl
  | false => exact False.elim (excludes z p h)

#print axioms guaranteed
#print axioms excludes
#print axioms selection
end Arena
end OperationalNetwork.Inquiry

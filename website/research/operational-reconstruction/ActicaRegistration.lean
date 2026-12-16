import ActicaFlow
import BellFork
set_option autoImplicit false

/-! At the registration command, test individual readings in separate
runs. No simultaneous access to the full state, common return time, or
injectivity of the command is supplied. -/
namespace UHM.ActicaBell.Registration
open OperationalNetwork Bell Clock
open MathFoundations.Autogeny.ActionObservation
variable {X A O P : Type} {s : System X A O P}
variable (s : System X A O P) (a : A)

/-- Measure f after i repetitions in its own run from x. -/
def stream (f : X → P) (x : X) (i : Nat) := f (orbit (s.step a) i x)

def Again (x : X) (n : Nat) :=
  ∀ f, Closure s f → ∃ i, block (stream s a f x) (i+1) n = block (stream s a f x) 0 n

variable {s a}
theorem after {x y : X} (same : Equivalent s x y) (a : A) (i : Nat) :
    Equivalent s (orbit (s.step a) i x) (orbit (s.step a) i y) := by
  induction i with
  | zero => exact same
  | succ _ ih => exact equivalent_step s ih a

theorem equal {f : X → P} (obs : Closure s f) {x y : X} (e : Equivalent s x y) (a : A) :
    stream s a f x = stream s a f y := funext fun i => after e a i f obs

private theorem compose (s : System X A O P) (a : A) (x : X) (i j : Nat) :
    orbit (s.step a) (i+j) x = orbit (s.step a) j (orbit (s.step a) i x) := by
  induction j with
  | zero => rfl
  | succ j ih => rw [← Nat.add_assoc,orbit,ih]; rfl

theorem shift (s : System X A O P) (a : A) (f : X → P) (x : X) (i j : Nat) :
    stream s a f x (i+j) = stream s a f (orbit (s.step a) i x) j := by
  unfold stream
  rw [compose]

theorem window (s : System X A O P) (a : A) (f : X → P) (x : X) (i n : Nat) :
    block (stream s a f x) i n = block (stream s a f (orbit (s.step a) i x)) 0 n := by
  have move (j k : Nat) :
      block (stream s a f x) (i+j) k = block (stream s a f (orbit (s.step a) i x)) j k := by
    induction k generalizing j with
    | zero => rfl
    | succ k ih => rw [block,block,shift,Nat.add_assoc,ih]
  exact move 0 n

theorem again {x : X} {i : Nat} (back : Equivalent s (orbit (s.step a) (i+1) x) x)
    (n : Nat) : Again s a x n := by
  intro f obs
  exact ⟨i,by rw [window, equal obs back]⟩

def All (_ : Nat) : Prop := True

/-- k different initial answers collapse to one future class. Replay
of each answer's n-prefix forces a large dictionary on that one tail. -/
theorem fork {f : X → P} (obs : Closure s f) {z : X} {h : List P} {n : Nat}
    (past : ∀ v ∈ h, ∃ x, f x = v ∧ Equivalent s (s.step a x) z ∧ Again s a x n) :
    Fork.Echo All (stream s a f z) h n := by
  cases n with
  | zero => exact fun _ _ _ k => False.elim (Nat.not_lt_zero _ k)
  | succ n =>
    apply Fork.ofFull
    intro v hv
    obtain ⟨x,rfl,step,back⟩ := past v hv
    obtain ⟨i,hx⟩ := back f obs
    have same (j k : Nat) :
        block (stream s a f x) (j+1) k = block (stream s a f z) j k := by
      rw [Nat.add_comm,window,window s a f z]
      have t := after step a j
      have g : orbit (s.step a) (1+j) x = orbit (s.step a) j (s.step a x) :=
        compose s a x 1 j
      rw [g,equal obs t]
    refine ⟨i,trivial,?_⟩
    rw [← same, hx, block, same 0]
    rfl

variable [DecidableEq P]
theorem force {x y : X} {n : Nat} (rx : Again s a x n) (ry : Again s a y n)
    (meet : Equivalent s (s.step a x) (s.step a y))
    (small : ∀ f, Closure s f → ∃ c, c.length ≤ n ∧
      Fork.Covers All (stream s a f (s.step a x)) n c) : Equivalent s x y := by
  intro f obs
  by_cases b : f x = f y
  · exact b
  have p : Fork.Echo All (stream s a f (s.step a x)) [f x,f y] n := by
    apply fork obs
    intro v hv
    rcases List.mem_cons.mp hv with rfl|h
    · exact ⟨x,rfl,equivalent_refl _ _,rx⟩
    exact ⟨y,(List.mem_singleton.mp h).symm,equivalent_symm s meet,ry⟩
  obtain ⟨c,le,all⟩ := small f obs
  have growth := Fork.budget (D := All) trivial (fun _ _ => trivial)
    (by simp [b]) (by simp) p all
  change 1 + n*1 ≤ c.length at growth
  rw [Nat.mul_one] at growth
  omega

variable {m n : Nat} {l : Bank s m} {r : Bank s n}
open Gate
theorem criterion (lr : Sends a l r) (rl : Sends a r l) :
    Lossless a l r ↔ ∀ x, Visible l r x → Again s a x (m+n) := by
  constructor
  · intro safe x hx
    obtain ⟨_,_,e⟩ := Gate.delay lr rl safe hx
    exact again e _
  intro replays x y hx hy meet
  apply force (replays _ hx) (replays _ hy) meet
  intro f obs
  let catalog := l.entries ++ r.entries
  refine ⟨catalog.map (fun z => block (stream s a f z) 0 (m+n)),?_,?_⟩
  · simp [catalog,l.covers,r.covers]
  have step {w} (h : Visible l r w) : Visible l r (s.step a w) := by
    obtain ⟨u,mem,e⟩ := h
    have b := equivalent_step s e a
    rcases List.mem_append.mp mem with t|t
    · obtain ⟨z,c,d⟩ := lr _ t
      exact ⟨z,List.mem_append_right _ c,equivalent_trans s b d⟩
    obtain ⟨z,c,d⟩ := rl _ t
    exact ⟨z,List.mem_append_left _ c,equivalent_trans s b d⟩
  intro i _
  have closed : Visible l r (orbit (s.step a) i (s.step a x)) := by
    induction i with
    | zero => exact step hx
    | succ _ ih => exact step (ih trivial)
  obtain ⟨z,c,e⟩ := closed
  exact List.mem_map.mpr ⟨z,c,by rw [window s a f (s.step a x),equal obs e]⟩

#print axioms fork
#print axioms force
#print axioms criterion
end UHM.ActicaBell.Registration

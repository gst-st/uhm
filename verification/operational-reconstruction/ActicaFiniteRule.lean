import ActicaFreeLaw
import ActicaTail
set_option autoImplicit false

/-! The finite-sector boundary. For f x = x x the first meeting of
the iterates at times k and 2k, k positive, selects a canonical point.
The point can lie on a nontrivial cycle. No equality decision is needed
for the existence, uniqueness or transport theorems. -/
namespace UHM.FiniteRule
open FreeLaw

variable {X Y : Type} {m : X → X → X} {r : Y → Y → Y} {x u v : X} {y w : Y}

def step (m : X → X → X) (x : X) := m x x
def travel (m : X → X → X) (x : X) (k : Nat) := Nat.repeat (step m) k x

theorem shifted (m : X → X → X) (x : X) (i j : Nat) :
    travel m x (i+j) = travel m (travel m x i) j := by
  induction j with
  | zero => rfl
  | succ j ih => exact congrArg (step m) ih

def Point (m : X → X → X) (x u : X) :=
  ∃ k, 0 < k ∧ travel m x k = u ∧ travel m u k = u

private theorem multiple {k : Nat} (a : travel m x k = u) (b : travel m u k = u)
    (n : Nat) (pos : 0 < n) : travel m x (k*n) = u := by
  induction n with
  | zero => contradiction
  | succ n ih =>
    cases n with
    | zero => rwa [Nat.mul_one]
    | succ n => rw [Nat.mul_succ,shifted,ih (Nat.zero_lt_succ _),b]

theorem unique (a : Point m x u) (b : Point m x v) : u = v := by
  obtain ⟨i,hi,p,q⟩ := a
  obtain ⟨j,hj,s,t⟩ := b
  have eq := multiple p q j hj
  rw [Nat.mul_comm, multiple s t i hi] at eq
  exact eq.symm

private theorem nearby (i p : Nat) (pos : 0 < p) :
    ∃ q, 0 < q ∧ i ≤ p*q ∧ p*q ≤ i+p := by
  induction i with
  | zero => exact ⟨1,Nat.zero_lt_one,Nat.zero_le _,by simp⟩
  | succ i ih =>
    obtain ⟨q,h,lo,hi⟩ := ih
    by_cases lt : i < p*q
    · exact ⟨q,h,lt,by omega⟩
    exact ⟨q+1,Nat.zero_lt_succ _,by rw [Nat.mul_succ]; omega,by rw [Nat.mul_succ]; omega⟩

/-- The cycle starts by i. A positive multiple of its period in [i,j]
is already a meeting time, where i < j are any two equal visits. -/
theorem meeting (m : X → X → X) (xs : List X) (all : ∀ a, a ∈ xs) (x : X) :
    ∃ k, 0 < k ∧ k ≤ xs.length ∧ travel m x (k+k) = travel m x k := by
  obtain ⟨i,j,lt,le,same⟩ := OperationalNetwork.Actica.Tail.repeatVisit xs all (travel m x)
  let p := j-i
  have pos : 0 < p := by omega
  have cycle (n : Nat) (late : i ≤ n) : travel m x (n+p) = travel m x n := by
    have h := congrArg (fun z => travel m z (n-i)) same.symm
    change travel m (travel m x j) (n-i) = travel m (travel m x i) (n-i) at h
    rwa [← shifted,← shifted,show j+(n-i) = n+p by omega,show i+(n-i) = n by omega] at h
  obtain ⟨q,hq,lo,hi⟩ := nearby i p pos
  have repeatPeriod (k : Nat) : travel m x (p*q+p*k) = travel m x (p*q) := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [Nat.mul_succ,← Nat.add_assoc,cycle _ (Nat.le_trans lo (Nat.le_add_right _ _)),ih]
  exact ⟨p*q,Nat.mul_pos pos hq,by omega,repeatPeriod q⟩

theorem existsPoint (m : X → X → X) (xs : List X) (all : ∀ a, a ∈ xs) (x : X) :
    ∃ u, Point m x u := by
  obtain ⟨k,h,_,e⟩ := meeting m xs all x
  exact ⟨_,k,h,rfl,(shifted m x k k).symm.trans e⟩

theorem idempotent (h : Point m x u) : Point m u u := by
  obtain ⟨k,hk,_,e⟩ := h
  exact ⟨k,hk,e,e⟩

/-- Floyd's two speeds. A certified upper bound on the number of
states suffices. The list of states is never consulted by the search. -/
def search [DecidableEq X] (m : X → X → X) : Nat → X → X → Option X
  | 0, _, _ => none
  | fuel+1, a, b =>
    let slow := step m a
    let fast := step m (step m b)
    if slow = fast then some slow else search m fuel slow fast

private theorem detects [DecidableEq X] {k : Nat}
    (hit : travel m x (k+k) = travel m x k) (fuel n : Nat) (early : n < k) (enough : k ≤ n+fuel) :
    ∃ a, search m fuel (travel m x n) (travel m x (n+n)) = some a ∧ Point m x a := by
  induction fuel generalizing n with
  | zero => exact False.elim ((Nat.not_le_of_lt early) enough)
  | succ fuel ih =>
    have fast : step m (step m (travel m x (n+n))) = travel m x (n+1+(n+1)) := by
      rw [show n+1+(n+1) = n+n+1+1 by omega]; rfl
    have slow : step m (travel m x n) = travel m x (n+1) := rfl
    rw [search]
    simp only [fast,slow]
    split
    · rename_i e
      exact ⟨_,rfl,_,Nat.zero_lt_succ _,rfl,(shifted m x (n+1) (n+1)).symm.trans e.symm⟩
    · rename_i ne
      have bad : k ≠ n+1 := by
        rintro rfl
        exact ne hit.symm
      exact ih (n+1) (by omega) (by omega)

theorem selection [DecidableEq X] (xs : List X) (all : ∀ a, a ∈ xs) :
    search m xs.length x x = some u ↔ Point m x u := by
  obtain ⟨k,pos,le,hit⟩ := meeting m xs all x
  obtain ⟨a,found,ok⟩ := detects hit xs.length 0 pos (by omega)
  change search m xs.length x x = some a at found
  rw [found,Option.some.injEq]
  exact ⟨fun e => e ▸ ok,unique ok⟩

theorem transported (g : X → Y) (h : ∀ a b, g (m a b) = r (g a) (g b)) (x : X) (k : Nat) :
    g (travel m x k) = travel r (g x) k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change g (m (travel m x k) (travel m x k)) =
      r (travel r (g x) k) (travel r (g x) k)
    rw [h,ih]

theorem natural (g : X → Y) (h : ∀ a b, g (m a b) = r (g a) (g b))
    (a : Point m x u) : Point r (g x) (g u) := by
  obtain ⟨k,hk,p,q⟩ := a
  exact ⟨k,hk,by rw [← transported g h,p],by rw [← transported g h,q]⟩

def parallel (m : X → X → X) (r : Y → Y → Y) (a b : X × Y) :=
  (m a.1 b.1,r a.2 b.2)

theorem product : Point (parallel m r) (x,y) (u,w) ↔ Point m x u ∧ Point r y w := by
  constructor
  · exact fun a => ⟨natural Prod.fst (fun _ _ => rfl) a,natural Prod.snd (fun _ _ => rfl) a⟩
  rintro ⟨⟨i,hi,p,q⟩,⟨j,hj,s,t⟩⟩
  refine ⟨i*j,Nat.mul_pos hi hj,?_,?_⟩
  · apply Prod.ext
    · exact (transported Prod.fst (m := parallel m r) (r := m) (fun _ _ => rfl) _ _).trans
        (multiple p q j hj)
    · rw [Nat.mul_comm]
      exact (transported Prod.snd (m := parallel m r) (r := r) (fun _ _ => rfl) _ _).trans
        (multiple s t i hi)
  · apply Prod.ext
    · exact (transported Prod.fst (m := parallel m r) (r := m) (fun _ _ => rfl) _ _).trans
        (multiple q q j hj)
    · rw [Nat.mul_comm]
      exact (transported Prod.snd (m := parallel m r) (r := r) (fun _ _ => rfl) _ _).trans
        (multiple t t i hi)

def program : Nat → Tree Unit
  | 0 => .var ()
  | k+1 => .app (program k) (program k)

theorem executes (m : X → X → X) (x : X) (k : Nat) :
    eval m (fun _ => x) (program k) = travel m x k := by
  induction k with
  | zero => rfl
  | succ k ih => rw [program,eval,ih]; rfl

theorem generated (a : Point m x u) : ∃ t : Tree Unit, eval m (fun _ => x) t = u := by
  obtain ⟨k,_,p,_⟩ := a
  exact ⟨_,(executes m x k).trans p⟩

theorem common (a : Point m x u) (b : Point r y w) :
    ∃ t : Tree Unit, eval m (fun _ => x) t = u ∧ eval r (fun _ => y) t = w := by
  obtain ⟨i,hi,p,q⟩ := a
  obtain ⟨j,hj,s,t⟩ := b
  refine ⟨program (i*j),(executes m x _).trans (multiple p q j hj),?_⟩
  rw [Nat.mul_comm,executes,multiple s t i hi]

/-- Saturating chains measure the left depth of a term. -/
def chain (n : Nat) (a _ : Fin (n+1)) : Fin (n+1) :=
  ⟨min (a.val+1) n, Nat.lt_succ_of_le (Nat.min_le_right _ _)⟩

def depth : Tree Unit → Nat
  | .var _ => 0
  | .app a _ => depth a + 1

theorem measured (n : Nat) (t : Tree Unit) :
    (eval (chain n) (fun _ => 0) t).val = min (depth t) n := by
  induction t with
  | var => simp [eval,depth]
  | app a b ih _ => simp only [eval,chain,ih,depth]; omega

theorem endpoint (n : Nat) : Point (chain n) 0 (Fin.last n) := by
  have e (x : Fin (n+1)) (k : Nat) :
      (travel (chain n) x k).val = min (x.val+k) n := by
    induction k with
    | zero => exact (Nat.min_eq_left (Nat.le_of_lt_succ x.isLt)).symm
    | succ k ih =>
      change min ((travel (chain n) x k).val+1) n = _
      rw [ih]; omega
  refine ⟨n+1,Nat.zero_lt_succ _,?_,?_⟩ <;>
    apply Fin.ext <;> rw [e,Fin.val_last] <;> omega

theorem noTerm :
    ¬ ∃ t : Tree Unit, ∀ (A : Type) (op : A → A → A) (xs : List A),
      (∀ a, a ∈ xs) → ∀ a, Point op a (eval op (fun _ => a) t) := by
  rintro ⟨t,h⟩
  let n := depth t + 1
  have eq := congrArg Fin.val (unique (h _ (chain n) (List.finRange _) List.mem_finRange 0)
    (endpoint n))
  rw [measured,Fin.val_last] at eq
  omega

open Lean Elab Command in
run_cmd
  for decl in [``shifted,``unique,``meeting,``existsPoint,``idempotent,``selection,
      ``transported,``natural,``product,``executes,``generated,``common,``measured,
      ``endpoint,``noTerm] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.FiniteRule

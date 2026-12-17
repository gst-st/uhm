import ActicaPhase
set_option autoImplicit false

/-! Local recovery of the phase of an autonomous source. A line sees one
reading per transition, in order. Its detector has no access to a step
number, a line name, another line or the state of the source. -/
namespace OperationalNetwork.Actica.Temporal.Epoch
open Autonomy
variable {X I R M : Type}

structure Detector (R M : Type) where
  next : M → R → M
  pulse : M → Bool

namespace Detector
variable (D : Detector R M)

def read (f : Nat → R) (m : M) : Nat → M
  | 0 => m
  | n+1 => D.next (read f m n) (f n)

/-- Even one initialization with output depending only on the equality
table suffices for the obstruction. It is never required at startup. -/
def Blind := ∃ m : M, ∀ (f g : Nat → R) n, Prefix f g n →
    D.pulse (D.read f m n) = D.pulse (D.read g m n)

/-- A deadline measures recovery in the proof. It is no input to next.
The displayed decision concerns the state giving the newest reading. -/
def Settles (O : Opening I X R) (event : X → Bool) (b : Nat) :=
  ∀ x i m n, b ≤ n →
    D.pulse (D.read (O.trace x i) m (n+1)) = event (run O.step n x)

end Detector

/-- Local comparisons at a fixed age. The collision can involve
different lines, initial phases and sensor alphabets up to recoding. -/
def Separated (O : Opening I X R) (event : X → Bool) (b : Nat) :=
  ∀ x y i j, Prefix (O.trace x i) (O.trace y j) (b+1) →
    event (run O.step b x) = event (run O.step b y)

/-- The shift register is physically truncated after each insertion.
It may initially contain an arbitrary finite list. -/
def push (w : Nat) (s : List R) (a : R) := (a::s).take w

variable [DecidableEq R]

def window (w : Nat) (test : Nat → Bool) : Detector R (List R) where
  next := push w
  pulse s := test (code (fun j => s[w-1-j]?) w)

private theorem slot (w : Nat) (test : Nat → Bool) (f : Nat → R) (s : List R)
    (n k : Nat) (lt : k < w) :
    ((window w test).read f s n)[k]? =
      if k < n then some (f (n-1-k)) else s[k-n]? := by
  induction n generalizing k with
  | zero => simp [Detector.read]
  | succ n ih =>
    rw [Detector.read]
    change (push w _ _)[k]? = _
    rw [push,List.getElem?_take_of_lt lt]
    cases k with
    | zero => simp
    | succ k =>
      rw [List.getElem?_cons_succ,ih k (by omega),Nat.succ_sub_succ k n]
      simp only [Nat.succ_lt_succ_iff]
      have e : n+1-1-(k+1) = n-1-k := by omega
      rw [e]

theorem anonymous (w : Nat) (test : Nat → Bool) : (window (R := R) w test).Blind := by
  refine ⟨[],fun f g n p => congrArg test ((codeEq ..).mpr ?_)⟩
  intro i j a b
  dsimp only
  rw [slot w test f [] n _ (by omega),slot w test f [] n _ (by omega),
      slot w test g [] n _ (by omega),slot w test g [] n _ (by omega)]
  split <;> split <;> simp only [List.getElem?_nil,Option.some.injEq,reduceCtorEq]
  exact p _ _ (by omega) (by omega)

theorem flushed (b : Nat) (test : Nat → Bool) (f : Nat → R) (s : List R) (k : Nat) :
    let D := window (b+1) test
    D.pulse (D.read f s (k+b+1)) = test (code (fun i => f (k+i)) (b+1)) := by
  refine congrArg test ((codeEq ..).mpr ?_)
  intro i j a c
  dsimp only
  rw [slot (b+1) test f s _ _ (by omega),slot (b+1) test f s _ _ (by omega),
      ite_eq_left (by omega),ite_eq_left (by omega),Option.some.injEq]
  have addr (l : Nat) (h : l < b+1) : k+b+1-1-(b+1-1-l) = k+l := by omega
  rw [addr i a,addr j c]

variable (O : Opening I X R) (event : X → Bool)

def tag (b : Nat) (x : X) (i : I) := code (O.trace x i) (b+1)

/-- Only the test compiled from the source model is installed at a
line. A lookup uses the observed code, including no source label. -/
def lookup (states : List X) (lines : List I) (b : Nat) (c : Nat) :=
  states.any fun x => event (run O.step b x) &&
    lines.any fun i => decide (tag O b x i = c)

theorem implement (b : Nat) (test : Nat → Bool)
    (correct : ∀ x i, test (tag O b x i) = event (run O.step b x)) :
    (window (b+1) test).Settles O event b := by
  intro x i m n lt
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le lt
  rw [Nat.add_comm b k,flushed]
  simp only [Opening.trace,append]
  exact correct (run O.step k x) i

theorem lookupCorrect (states : List X) (full : ∀ x, x ∈ states)
    (lines : List I) (all : ∀ i, i ∈ lines) (b : Nat) (h : Separated O event b) :
    ∀ x i, lookup O event states lines b (tag O b x i) = event (run O.step b x) := by
  intro x i
  apply Bool.eq_iff_iff.mpr
  simp only [lookup,List.any_eq_true,Bool.and_eq_true,decide_eq_true_iff]
  constructor
  · rintro ⟨y,_,yes,j,_,eq⟩
    exact (h x y i j ((codeEq ..).mp eq.symm)).trans yes
  intro yes
  exact ⟨x,full x,yes,i,all i,rfl⟩

theorem compile (states : List X) (full : ∀ x, x ∈ states)
    (lines : List I) (all : ∀ i, i ∈ lines) (b : Nat) (h : Separated O event b) :
    (window (b+1) (lookup O event states lines b)).Settles O event b :=
  implement O event b _ (lookupCorrect O event states full lines all b h)

omit [DecidableEq R] in
theorem necessary (D : Detector R M) (blind : D.Blind) (b : Nat) (ok : D.Settles O event b)
    (n : Nat) (lt : b ≤ n) : Separated O event n := by
  obtain ⟨m,law⟩ := blind
  intro x y i j same
  exact (ok x i m n lt).symm.trans ((law _ _ _ same).trans (ok y j m n lt))

def pairs {A B : Type} (xs : List A) (ys : List B) := xs.flatMap fun a => ys.map (a,·)

theorem complete {A B : Type} {xs : List A} {ys : List B}
    (a : ∀ x, x ∈ xs) (b : ∀ y, y ∈ ys) (p : A × B) : p ∈ pairs xs ys :=
  List.mem_flatMap.mpr ⟨p.1,a _,List.mem_map.mpr ⟨p.2,b _,rfl⟩⟩

def bound (states : List X) := (pairs states states).length

theorem square (states : List X) : bound states = states.length * states.length := by
  have size (xs : List X) : (pairs xs states).length = xs.length * states.length := by
    induction xs with
    | nil => simp [pairs]
    | cons x xs ih =>
      change (states.map (x,·) ++ pairs xs states).length = _
      rw [List.length_append,List.length_map,ih,List.length_cons,Nat.succ_mul,Nat.add_comm]
  exact size _

private theorem repeatLate (T : X → X) (x : X) (n a : Nat) (lt : a < n)
    (back : run T a x = run T n x) (b : Nat) : ∃ k ≥ b, run T k x = run T n x := by
  have loop : run T (n-a) (run T n x) = run T n x := by
    calc
      _ = run T (n-a) (run T a x) := congrArg _ back.symm
      _ = _ := by rw [← append,Nat.add_sub_of_le (Nat.le_of_lt lt)]
  induction b with
  | zero => exact ⟨n,Nat.zero_le _,rfl⟩
  | succ b ih =>
    obtain ⟨k,late,eq⟩ := ih
    exact ⟨k+(n-a),by omega,by rw [append,eq,loop]⟩

/-- After the product census, a collision persists for the entire
future of these two runs. The endpoint pair itself recurs arbitrarily
late. This bounds the required window independently of detector size. -/
theorem obstruction [DecidableEq X] (states : List X) (full : ∀ x, x ∈ states)
    (D : Detector R M) (blind : D.Blind) (b : Nat) (ok : D.Settles O event b) :
    Separated O event (bound states) := by
  intro x y i j tie
  let T := fun z : X × X => (O.step z.1,O.step z.2)
  have both (a c : X) (n : Nat) :
      run T n (a,c) = (run O.step n a,run O.step n c) := by
    induction n generalizing a c with
    | zero => rfl
    | succ n ih => exact ih (O.step a) (O.step c)
  have same : Same (O.trace x i) (O.trace y j) := by
    have law := horizon (pairs states states) (complete full full) T (x,y)
      (fun z => O.view z.1 i) (fun z => O.view z.2 j)
    simp only [Same,Prefix,see,both,codeEq] at law
    exact law.mp fun _ _ a c => tie _ _ (Nat.lt_succ_of_lt a) (Nat.lt_succ_of_lt c)
  obtain ⟨a,lt,e⟩ := revisit (pairs states states) (complete full full) T (x,y) (bound states)
  obtain ⟨k,late,eq⟩ := repeatLate T (x,y) (bound states) a lt e b
  rw [both,both,Prod.mk.injEq] at eq
  rw [← eq.1,← eq.2]
  exact necessary O event D blind b ok k late x y i j (fun _ _ _ _ => same _ _)

theorem realizableIff [DecidableEq X] (states : List X) (full : ∀ x, x ∈ states)
    (lines : List I) (all : ∀ i, i ∈ lines) :
    (∃ (S : Type) (D : Detector R S), D.Blind ∧ ∃ b, D.Settles O event b) ↔
      Separated O event (bound states) := by
  constructor
  · rintro ⟨S,D,h,b,ok⟩
    exact obstruction O event states full D h b ok
  intro sep
  exact ⟨List R,_,anonymous _ _,_,compile O event states full lines all _ sep⟩

#print axioms anonymous
#print axioms flushed
#print axioms implement
#print axioms obstruction
#print axioms realizableIff
end OperationalNetwork.Actica.Temporal.Epoch

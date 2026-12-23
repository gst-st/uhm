import ActicaTourCover
set_option autoImplicit false

/-! The same schedule from one marker, with no cycle length or
counter supplied. This implementation requires an extra moving probe
and a read of q for it at every turn, including ordinary moves. -/
namespace UHM.Organization.JointTour
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} (L : X → X → X) (lamp : X → Bool) (d r q : X × X)

def relay (s : (X × X) × X) :=
  let z := effect L q s.2
  (move L d r q s.1 (lamp z),z)

def observe (t x y : X) (k : Nat) :=
  Nat.repeat (relay L lamp d r q) k ((x,y),t)

variable {L lamp d r q} {t : X} {n : Nat}

theorem signal (bench : Bench L lamp t) (cq : Period L q n) {j : Nat} (small : j < n) :
    lamp (effect L q (run L q t j)) = decide (j+1 = n) := by
  rw [Bool.eq_iff_iff,decide_eq_true_iff]
  change lamp (run L q t (j+1)) = true ↔ _
  constructor
  · intro on
    have eq := bench.single _ _ on bench.on
    by_cases last : j+1 = n
    · exact last
    have lt := cq.distinct t (j+1) 0 (by omega) cq.pos eq
    omega
  intro last
  rw [last,cq.back,bench.on]

theorem synchronized (bench : Bench L lamp t) (cq : Period L q n)
    (d r : X × X) (x y : X) (k : Nat) :
    let s := atStep L d r q n x y k
    s.2 < n ∧ observe L lamp d r q t x y k = (s.1,run L q t s.2) := by
  induction k with
  | zero => exact ⟨cq.pos,rfl⟩
  | succ k ih =>
    let s := atStep L d r q n x y k
    obtain ⟨lt,eq⟩ := ih
    change s.2 < n at lt
    change observe L lamp d r q t x y k = (s.1,run L q t s.2) at eq
    change (step L d r q n s).2 < n ∧
      relay L lamp d r q (observe L lamp d r q t x y k) =
        ((step L d r q n s).1,run L q t (step L d r q n s).2)
    rw [eq]
    simp only [relay,signal bench cq lt,step]
    by_cases last : s.2+1 = n
    · have reset : effect L q (run L q t s.2) = t := by
        change run L q t (s.2+1) = t
        rw [last,cq.back]
      simp only [decide_eq_true last,ite_true,reset]
      exact ⟨cq.pos,rfl⟩
    simp only [decide_eq_false last,Bool.false_eq_true,ite_false]
    exact ⟨by omega,rfl⟩

theorem emitted (bench : Bench L lamp t) (cq : Period L q n)
    (d r : X × X) (x y : X) (k : Nat) :
    (observe L lamp d r q t x y k).1 = (atStep L d r q n x y k).1 :=
  congrArg Prod.fst (synchronized bench cq d r x y k).2

variable {F : X → X} {m : Nat} {ps : Path X}

theorem repeats (bench : Bench L lamp t) (h : Flat L)
    (cd : Period L d m) (cq : Period L q n) (wrap : ∀ z, run L q z m = z)
    (hs : Sends F (effect L d) (effect L r)) (x : X) (k : Nat) :
    observe L lamp d r q t x (F x) (m*n+k) = observe L lamp d r q t x (F x) k := by
  induction k with
  | zero =>
    have endState := (synchronized bench cq d r x (F x) (m*n)).2
    rw [finish h cd cq wrap hs] at endState
    exact endState
  | succ k ih => exact congrArg (relay L lamp d r q) ih

/-- From any phase a full window suffices, including the turn on
which the observation starts. The repertoire is held fixed here. -/
theorem revisit (bench : Bench L lamp t) (h : Flat L) (all : ∀ x, Visits L d x)
    (cd : Period L d m) (cq : Period L q n) (wrap : ∀ z, run L q z m = z)
    (hs : Sends F (effect L d) (effect L r))
    (pack : Simulates L ps [q]) (expand : Simulates L [q] ps)
    (x u v : X) (ok : Joint L d r ps x (F x) u v) (delay : Nat) :
    ∃ k, delay ≤ k ∧ k < delay + m*n ∧ (observe L lamp d r q t x (F x) k).1 = (u,v) := by
  induction delay with
  | zero =>
    obtain ⟨i,lt,hit⟩ := (cover h all cd cq hs pack expand x u v).mp ok
    exact ⟨i,Nat.zero_le _,by omega,(emitted bench cq d r x (F x) i).trans hit⟩
  | succ delay ih =>
    obtain ⟨i,lo,hi,hit⟩ := ih
    by_cases eq : i = delay
    · exact ⟨m*n+i,by omega,by omega,by rw [repeats bench h cd cq wrap hs,hit]⟩
    exact ⟨i,by omega,by omega,hit⟩

end UHM.Organization.JointTour

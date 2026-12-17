import ActicaAutonomy
set_option autoImplicit false

/-! One homogeneous update. The instruction pointer is a residual
tree or a remaining word. No signal for reset, start or elapsed time
enters the update. A bank under test never doubles as the public bank. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Engine
open OperationalNetwork.Actica.Autonomy
variable {A B : Type}
abbrev Program (A B : Type) := Plan A B (List B)

inductive Phase (A B : Type) where
  | clean (rest : Word A)
  | ask (rest : Program A B)
  | inspect (rest : Program A B)

structure Cell (A B : Type) where
  phase : Phase A B
  subject : A
  work : A
  bank : A

inductive Op (A B : Type) where
  | hold
  | plant (a : Option A)
  | scratch (a : Option A)
  | publish (s : List B)

structure Circuit (A B : Type) where
  G : Arena A
  read : A → B
  wipe : Word A
  plan : Program A B

variable (D : Circuit A B)
def root (x m b : A) : Cell A B := ⟨.clean D.wipe,x,m,b⟩

/-- One sensor is multiplexed. No read of either bank during erasure. -/
def sense (s : Cell A B) : B :=
  match s.phase with
  | .inspect _ => D.read s.work
  | _ => D.read s.subject

variable [DecidableEq B]
def issue : Phase A B → B → Phase A B × Op A B
  | .clean [],_ => (.ask D.plan,.hold)
  | .clean (a::as),_ => (.clean as,.scratch a)
  | .ask (.query c k),b => (.ask (k b),.plant (c b))
  | .ask (.done f),b =>
    (.inspect D.plan,.scratch (some (labelFor D.G D.read D.plan (f b))))
  | .inspect (.query c k),b => (.inspect (k b),.scratch (c b))
  | .inspect (.done f),b => (.clean D.wipe,.publish (f b))

def applyOp (G : Arena A) (i : Phase A B × Op A B) (s : Cell A B) : Cell A B :=
  match i.2 with
  | .hold => {s with phase := i.1}
  | .plant a => {s with phase := i.1, subject := step G a s.subject}
  | .scratch a => {s with phase := i.1, work := step G a s.work}
  | .publish _ => ⟨i.1,s.subject,s.bank,s.work⟩

def tick (s : Cell A B) := applyOp D.G (issue D s.phase (sense D s)) s

def output (s : Cell A B) : Option (List B) :=
  match (issue D s.phase (sense D s)).2 with
  | .publish s => some s
  | _ => none

/-- Just the number of queries along the actual branch. -/
def depth : Program A B → A → Nat
  | .done _,_ => 0
  | .query c k,x => depth (k (D.read x)) (step D.G (c (D.read x)) x) + 1

omit [DecidableEq B] in
theorem depthBound {q : Program A B} {n : Nat} (d : Within n q) (x : A) :
    depth D q x ≤ n := by
  induction q generalizing n x with
  | done => exact Nat.zero_le _
  | query c k ih =>
    cases n with
    | zero => contradiction
    | succ n => exact Nat.succ_le_succ (ih _ (d _) _)

/-- A silent interval conserves the published bank throughout,
including the endpoint. -/
structure Quiet (s : Cell A B) (n : Nat) (t : Cell A B) : Prop where
  endEq : run (tick D) n s = t
  still : ∀ j, j ≤ n → (run (tick D) j s).bank = s.bank
  mute : ∀ j, j < n → output D (run (tick D) j s) = none

theorem quiet (s : Cell A B) : Quiet D s 0 s :=
  ⟨rfl,fun j h => by cases Nat.eq_zero_of_le_zero h; rfl,
   fun _ h => False.elim (Nat.not_lt_zero _ h)⟩

theorem next {s t : Cell A B} {n : Nat} (off : output D s = none)
    (same : (tick D s).bank = s.bank) (q : Quiet D (tick D s) n t) :
    Quiet D s (n+1) t := by
  refine ⟨q.endEq,?_,?_⟩
  · rintro (_|j) h
    · rfl
    exact (q.still j (Nat.le_of_succ_le_succ h)).trans same
  rintro (_|j) h
  · exact off
  exact q.mute j (Nat.lt_of_succ_lt_succ h)

theorem join {s t u : Cell A B} {n k : Nat} (p : Quiet D s n t) (q : Quiet D t k u) :
    Quiet D s (n+k) u := by
  refine ⟨by rw [append,p.endEq,q.endEq],?_,?_⟩
  · intro j h
    rcases Nat.lt_or_ge j n with l|l
    · exact p.still _ (Nat.le_of_lt l)
    rw [← Nat.add_sub_of_le l,append,p.endEq,q.still _ (by omega),← p.endEq]
    exact p.still _ (Nat.le_refl _)
  intro j h
  rcases Nat.lt_or_ge j n with l|l
  · exact p.mute _ l
  rw [← Nat.add_sub_of_le l,append,p.endEq]
  exact q.mute _ (by omega)

theorem erase (w : Word A) (x m b : A) :
    Quiet D ⟨.clean w,x,m,b⟩ (w.length+1) ⟨.ask D.plan,x,last D.G w m,b⟩ := by
  induction w generalizing m with
  | nil => exact next D rfl rfl (quiet _ _)
  | cons a w ih => exact next D rfl rfl (ih _)

theorem interrogate (q : Program A B) (x m b : A) :
    Quiet D ⟨.ask q,x,m,b⟩ (depth D q x+1)
      ⟨.inspect D.plan,endState D.G D.read q x,
        inscribe D.G D.read D.plan (answer D.G D.read q x) m,b⟩ := by
  induction q generalizing x with
  | done f => exact next D rfl rfl (quiet _ _)
  | query c k ih =>
    rw [move,endState,depth]
    exact next D rfl rfl (ih _ _)

theorem inspect (q : Program A B) (x m b : A) :
    ∃ t, Quiet D ⟨.inspect q,x,m,b⟩ (depth D q m) t ∧
      output D t = some (answer D.G D.read q m) ∧
      tick D t = root D x b (endState D.G D.read q m) := by
  induction q generalizing m with
  | done f => exact ⟨_,quiet _ _,rfl,rfl⟩
  | query c k ih =>
    rw [depth,move,endState]
    obtain ⟨t,h,out,back⟩ := ih (D.read m) (step D.G (c (D.read m)) m)
    exact ⟨t,next D rfl rfl h,out,back⟩

#print axioms erase
#print axioms interrogate
#print axioms inspect
end OperationalNetwork.Actica.SingleRun.Inquiry.Engine

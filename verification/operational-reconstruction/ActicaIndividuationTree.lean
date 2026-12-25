import ActicaFreeLaw
set_option autoImplicit false

/-! One binary action on copies of one seed. Leaf count measures the
input used by an expression without sharing intermediate results.
All branches surrounding a tested reassociation use that same seed. -/
namespace UHM.IndividuationTree
open FreeLaw

def size : Tree Unit → Nat
  | .var _ => 1
  | .app a b => size a + size b

theorem positive (t : Tree Unit) : 0 < size t := by
  induction t with
  | var => exact Nat.zero_lt_one
  | app _ _ l _ => exact Nat.lt_of_lt_of_le l (Nat.le_add_right _ _)

inductive Context
  | hole
  | left (c : Context) (b : Tree Unit)
  | right (a : Tree Unit) (c : Context)

def plug : Context → Tree Unit → Tree Unit
  | .hole, t => t
  | .left c b, t => .app (plug c t) b
  | .right a c, t => .app a (plug c t)

def extra : Context → Nat
  | .hole => 0
  | .left c b => extra c + size b
  | .right a c => size a + extra c

theorem mass (c : Context) (t : Tree Unit) : size (plug c t) = extra c + size t := by
  induction c with
  | hole => exact (Nat.zero_add _).symm
  | left c b ih => rw [plug,size,extra,ih,Nat.add_right_comm]
  | right a c ih => rw [plug,size,extra,ih,Nat.add_assoc]

def before (c : Context) (a b d : Tree Unit) := plug c (.app (.app a b) d)
def after (c : Context) (a b d : Tree Unit) := plug c (.app a (.app b d))

theorem sameSize (c : Context) (a b d : Tree Unit) :
    size (before c a b d) = size (after c a b d) := by
  simp only [before,after,mass,size,Nat.add_assoc]

/-- A directed sequence of single reassociations. A common right
comb connects any two expressions of one mass without changing order. -/
inductive Path : Tree Unit → Tree Unit → Prop
  | refl (t) : Path t t
  | turn (c a b d) : Path (before c a b d) (after c a b d)
  | trans {p q r} : Path p q → Path q r → Path p r

variable {p q : Tree Unit}

theorem Path.preserve (h : Path p q) : size p = size q := by
  induction h with
  | refl => rfl
  | turn => exact sameSize _ _ _ _
  | trans _ _ l r => exact l.trans r

private theorem Path.left (h : Path p q) (t : Tree Unit) : Path (.app p t) (.app q t) := by
  induction h with
  | refl => exact .refl _
  | turn c a b d => exact .turn (.left c t) a b d
  | trans _ _ l r => exact l.trans r

private theorem Path.right (h : Path p q) (t : Tree Unit) : Path (.app t p) (.app t q) := by
  induction h with
  | refl => exact .refl _
  | turn c a b d => exact .turn (.right t c) a b d
  | trans _ _ l r => exact l.trans r

/-- The index counts applications. A single leaf has index zero. -/
def comb : Nat → Tree Unit
  | 0 => .var ()
  | n+1 => .app (.var ()) (comb n)

private theorem merge (i j : Nat) : Path (.app (comb i) (comb j)) (comb (i+j+1)) := by
  induction i with
  | zero =>
    rw [Nat.zero_add]
    exact .refl _
  | succ i ih =>
    rw [Nat.succ_add]
    exact (Path.turn .hole (.var ()) (comb i) (comb j)).trans (ih.right (.var ()))

theorem normalize (t : Tree Unit) : Path t (comb (size t - 1)) := by
  induction t with
  | var => exact .refl _
  | app a b l r =>
    have i := positive a
    have j := positive b
    rw [size,show size a + size b - 1 = (size a - 1) + (size b - 1) + 1 by omega]
    exact (l.left b).trans ((r.right _).trans (merge _ _))

variable {X Y : Type} (act : X → X → X) (x : X)

def val (t : Tree Unit) := FreeLaw.eval act (fun _ => x) t
def Reach (y : X) := ∃ t, val act x t = y

/-- Reach is exactly the least subset containing the seed and
closed under the action. No outside constants occur in a context. -/
theorem generated : Reach act x x ∧
    (∀ a b, Reach act x a → Reach act x b → Reach act x (act a b)) ∧
    ∀ P : X → Prop, P x → (∀ a b, P a → P b → P (act a b)) →
      ∀ z, Reach act x z → P z := by
  refine ⟨⟨.var (),rfl⟩,?_,?_⟩
  · rintro _ _ ⟨a,rfl⟩ ⟨b,rfl⟩
    exact ⟨.app a b,rfl⟩
  rintro P seed join _ ⟨t,rfl⟩
  induction t with
  | var => exact seed
  | app a b l r => exact join _ _ l r

def Associative := ∀ a b d, Reach act x a → Reach act x b → Reach act x d →
  act (act a b) d = act a (act b d)

private theorem substitute (c : Context) (h : val act x p = val act x q) :
    val act x (plug c p) = val act x (plug c q) := by
  induction c with
  | hole => exact h
  | left _ b ih => exact congrArg (fun y => act y (val act x b)) ih
  | right a _ ih => exact congrArg (act (val act x a)) ih

variable (read : X → Y)

/-- Agreement at one budget can be tested on single turns in all
contexts at that same budget. Equality of outputs need not be decidable. -/
theorem agreement (n : Nat) :
    (∀ p q, size p = n → size q = n → read (val act x p) = read (val act x q)) ↔
    ∀ c a b d, size (before c a b d) = n →
      read (val act x (before c a b d)) = read (val act x (after c a b d)) := by
  refine ⟨fun h c a b d m => h _ _ m ((sameSize _ _ _ _).symm.trans m),?_⟩
  intro localEq p q hp hq
  have along {u v} (h : Path u v) (m : size u = n) :
      read (val act x u) = read (val act x v) := by
    induction h with
    | refl => rfl
    | turn c a b d => exact localEq c a b d m
    | trans l _ ih jh => exact (ih m).trans (jh (l.preserve.symm.trans m))
  have left := along (normalize p) hp
  have right := along (normalize q) hq
  rw [hp] at left
  rw [hq] at right
  exact left.trans right.symm

theorem criterion :
    (∀ p q, size p = size q → val act x p = val act x q) ↔ Associative act x := by
  constructor
  · rintro eq _ _ _ ⟨a,rfl⟩ ⟨b,rfl⟩ ⟨d,rfl⟩
    exact eq _ _ (sameSize .hole a b d)
  intro assoc p q equal
  apply (agreement act x id (size q)).mpr _ p q equal rfl
  intro c a b d _
  exact substitute act x c (p:=.app (.app a b) d) (q:=.app a (.app b d))
    (assoc _ _ _ ⟨a,rfl⟩ ⟨b,rfl⟩ ⟨d,rfl⟩)

def Variety (n : Nat) := ∃ p q, size p = n ∧ size q = n ∧
  read (val act x p) ≠ read (val act x q)

def Change (n : Nat) := ∃ c a b d, size (before c a b d) = n ∧
  read (val act x (before c a b d)) ≠ read (val act x (after c a b d))

/-- To locate a particular changed output along a path we only
need to separate an intermediate reading from one unequal endpoint. -/
theorem localize (split : ∀ a b c : Y, a ≠ c → a ≠ b ∨ b ≠ c) (n : Nat) :
    Variety act x read n ↔ Change act x read n := by
  let f := fun t => read (val act x t)
  have along {u v} (h : Path u v) (m : size u = n) (dif : f u ≠ f v) :
      Change act x read n := by
    induction h with
    | refl => exact False.elim (dif rfl)
    | turn c a b d => exact ⟨c,a,b,d,m,dif⟩
    | @trans u v w l _ ih jh =>
      rcases split _ (f v) _ dif with left|right
      · exact ih m left
      exact jh (l.preserve.symm.trans m) right
  constructor
  · rintro ⟨u,v,h,k,dif⟩
    rcases split _ (f (comb (n-1))) _ dif with left|right
    · exact along (normalize u) h (by rw [h]; exact left)
    exact along (normalize v) k (by rw [k]; exact Ne.symm right)
  rintro ⟨c,a,b,d,m,h⟩
  exact ⟨_,_,m,(sameSize _ _ _ _).symm.trans m,h⟩

theorem observed [DecidableEq Y] (n : Nat) : Variety act x read n ↔ Change act x read n :=
  localize act x read (fun a b _ h => (Decidable.em (a=b)).elim
    (fun e => .inr (fun g => h (e.trans g))) Or.inl) n

theorem minimal [DecidableEq Y] (n : Nat) :
    (Variety act x read n ∧ ∀ k, k < n → ¬ Variety act x read k) ↔
    (Change act x read n ∧ ∀ k, k < n → ¬ Change act x read k) := by
  simp only [observed]

theorem lower {n : Nat} (h : Variety act x read n) : 3 ≤ n := by
  obtain ⟨p,q,hp,hq,dif⟩ := h
  apply Nat.le_of_not_gt
  intro lt
  apply dif
  apply (agreement act x read n).mpr _ p q hp hq
  intro c a b d e
  rw [before,mass,size,size] at e
  have pa := positive a
  have pb := positive b
  have pd := positive d
  exfalso
  omega

/-- At the first possible mass there is no room for an enclosing
operation or for a nontrivial argument of the reassociation. -/
theorem three : Variety act x read 3 ↔ read (act (act x x) x) ≠ read (act x (act x x)) := by
  constructor
  · rintro ⟨p,q,hp,hq,dif⟩ eq
    apply dif
    apply (agreement act x read 3).mpr _ p q hp hq
    intro c a b d e
    rw [before,mass,size,size] at e
    have pa := positive a
    have pb := positive b
    have pd := positive d
    have empty : extra c = 0 := by omega
    have leaf (t : Tree Unit) (one : size t = 1) : t = .var () := by
      cases t with
      | var => rfl
      | app u v =>
        rw [size] at one
        have pu := positive u
        have pv := positive v
        exfalso
        omega
    rw [leaf a (by omega),leaf b (by omega),leaf d (by omega)]
    cases c with
    | hole => exact eq
    | left _ t =>
      rw [extra] at empty
      have pos := positive t
      exfalso
      omega
    | right t _ =>
      rw [extra] at empty
      have pos := positive t
      exfalso
      omega
  intro dif
  let t := Tree.var ()
  exact ⟨before .hole t t t,after .hole t t t,rfl,rfl,dif⟩

def sensor (z : Nat × Option X) := z.2.map read

/-- The very same words, evaluated on the realized action, give
the observed distinctions at exactly the same masses. -/
theorem embedded : Joint (lift act) ∧
    (∀ t, val (lift act).act (embed x) t = embed (val act x t)) ∧
    ∀ n, Variety (lift act).act (embed x) (sensor read) n ↔ Variety act x read n := by
  have e (t : Tree Unit) : val (lift act).act (embed x) t = embed (val act x t) :=
    liftEval act (fun _ => x) t
  have obs (t : Tree Unit) : sensor read (val (lift act).act (embed x) t) =
      some (read (val act x t)) := by rw [e]; rfl
  refine ⟨liftJoint _,e,fun n => ?_⟩
  simp only [Variety,obs,ne_eq,Option.some.injEq]

end UHM.IndividuationTree

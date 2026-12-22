import SignRigidity
import SignObstruction

/-! What a reproducing apparatus must preserve if it is to recover
an instruction from two carriers whose order was lost. -/
set_option autoImplicit false
namespace UHM.ActionPolarity

variable {X : Type} {k : Nat}

/-- The order is local to a port. No sign, number of levels or privileged
orientation is specified. Only strict betweenness is transported. -/
def Middle (q : X → BitVec k) (r : X → Nat) (a b c : X) : Prop :=
  q a = q b ∧ q c = q b ∧
  ((r a < r b ∧ r b < r c) ∨ (r c < r b ∧ r b < r a))

def Mobile (q : X → BitVec k) (r : X → Nat) : Prop :=
  ∀ x y, ∃ g : X → X, g x = y ∧
    ∀ a b c, Middle q r a b c → Middle q r (g a) (g b) (g c)

/-- A middle level could be moved down to its lower neighbour.
Repeating gives an impossible descent, even on an infinite state space. -/
theorem noMiddle {q : X → BitVec k} {r : X → Nat} (h : Mobile q r)
    (a b c : X) : ¬ Middle q r a b c := by
  suffices ∀ n, ∀ u v w, r v = n → ¬ Middle q r u v w from this _ a b c rfl
  intro n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    intro u v w e mid
    obtain ⟨z,hz⟩ : ∃ z, r z < n := by
      rcases mid.2.2 with ab | cb
      · exact ⟨u,e ▸ ab.1⟩
      · exact ⟨w,e ▸ cb.1⟩
    obtain ⟨g,hit,keep⟩ := h v z
    exact ih _ hz _ _ _ (congrArg r hit) (keep u v w mid)

structure Apparatus (X : Type) (k : Nat) where
  port : X → BitVec k
  level : X → Nat
  separates : ∀ a b, port a = port b → level a = level b → a = b
  mobile : Mobile port level
  start : Bool → X
  initial : ∀ b, port (start b) = 0
  contrast : start false ≠ start true
  step : BitVec k → X → X
  idle : ∀ x, step 0 x = x
  visible : ∀ i x, port (step i x) = (i ^^^ port x)
  faithful : ∀ i, Function.Injective (step i)

namespace Apparatus
variable (A : Apparatus X k)

def lift (x : BitVec k) (b : Bool) : X := A.step x (A.start b)

theorem projects (x : BitVec k) (b : Bool) : A.port (A.lift x b) = x := by
  rw [lift, A.visible, A.initial]
  exact BitVec.xor_zero

theorem distinct (x : BitVec k) : A.lift x false ≠ A.lift x true :=
  fun e => A.contrast (A.faithful x e)

theorem same (x : BitVec k) (a b : Bool) :
    A.lift x a = A.lift x b ↔ a = b := by
  cases a <;> cases b <;> simp [A.distinct x, (A.distinct x).symm]

theorem exhaustive {x : BitVec k} (z : X) (hz : A.port z = x) :
    z = A.lift x false ∨ z = A.lift x true := by
  let a := A.lift x false
  let b := A.lift x true
  have ha : A.port a = x := A.projects _ _
  have hb : A.port b = x := A.projects _ _
  have ne : A.level a ≠ A.level b :=
    fun eq => A.distinct x (A.separates _ _ (ha.trans hb.symm) eq)
  by_cases l : A.level z = A.level a
  · exact .inl (A.separates _ _ (hz.trans ha.symm) l)
  by_cases r : A.level z = A.level b
  · exact .inr (A.separates _ _ (hz.trans hb.symm) r)
  have p : ¬ ((A.level a < A.level z ∧ A.level z < A.level b) ∨
      (A.level b < A.level z ∧ A.level z < A.level a)) :=
    fun h => noMiddle A.mobile a z b ⟨ha.trans hz.symm,hb.trans hz.symm,h⟩
  have u : ¬ ((A.level z < A.level a ∧ A.level a < A.level b) ∨
      (A.level b < A.level a ∧ A.level a < A.level z)) :=
    fun h => noMiddle A.mobile z a b ⟨hz.trans ha.symm,hb.trans ha.symm,h⟩
  exfalso
  have v (h : (A.level z < A.level b ∧ A.level b < A.level a) ∨
      (A.level a < A.level b ∧ A.level b < A.level z)) :=
    noMiddle A.mobile z b a ⟨hz.trans hb.symm,ha.trans hb.symm,h⟩
  rcases Nat.lt_or_gt_of_ne l with za|az <;> rcases Nat.lt_or_gt_of_ne r with zb|bz
  · rcases Nat.lt_or_gt_of_ne ne with ab|ba
    · exact u (.inl ⟨za,ab⟩)
    · exact v (.inl ⟨zb,ba⟩)
  · exact p (.inr ⟨bz,za⟩)
  · exact p (.inl ⟨az,zb⟩)
  · rcases Nat.lt_or_gt_of_ne ne with ab|ba
    · exact v (.inr ⟨ab,bz⟩)
    · exact u (.inr ⟨ba,az⟩)

variable [DecidableEq X]

def phase (i x : BitVec k) : Bool :=
  decide (A.step i (A.lift x false) ≠ A.lift (i ^^^ x) false)

/-- The signed action is recovered by measuring one trajectory per port.
The other trajectory is then a prediction. -/
theorem transport (i x : BitVec k) (b : Bool) :
    A.step i (A.lift x b) = A.lift (i ^^^ x) (A.phase i x ^^ b) := by
  have h (t : Bool) := A.exhaustive (A.step i (A.lift x t))
    (show A.port (A.step i (A.lift x t)) = i ^^^ x by rw [A.visible,A.projects])
  have ne : A.step i (A.lift x false) ≠ A.step i (A.lift x true) :=
    fun e => A.distinct _ (A.faithful i e)
  rcases h false with f | f <;> rcases h true with t | t
  · exact False.elim (ne (f.trans t.symm))
  · cases b <;> simp [phase,f,t]
  · cases b <;> simp [phase,f,t,(A.distinct (i ^^^ x)).symm]
  · exact False.elim (ne (f.trans t.symm))

theorem axes (i : BitVec k) : A.phase 0 i = false ∧ A.phase i 0 = false := by
  have l : (0 : BitVec k) ^^^ i = i := BitVec.zero_xor
  have r : i ^^^ (0 : BitVec k) = i := BitVec.xor_zero
  simp only [phase, l, r, lift, A.idle, ne_eq, not_true_eq_false, decide_false, and_self]

/-- Recovery by the recipient is tested separately for each known input
pair. Its two output carriers are unordered. No independent tag survives. -/
def Recover : Prop :=
  ∀ i j a b, (A.step i a = A.step j a ∧ A.step i b = A.step j b) ∨
    (A.step i a = A.step j b ∧ A.step i b = A.step j a) → i = j

private theorem back (x i : BitVec k) : (x ^^^ i) ^^^ i = x := by
  rw [BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]

private theorem first (x i : BitVec k) : i ^^^ (x ^^^ i) = x := by
  rw [BitVec.xor_comm i,back]

private theorem second (x i j : BitVec k) :
    i ^^^ (x ^^^ j) = j ^^^ (x ^^^ i) := by
  rw [BitVec.xor_comm i,BitVec.xor_assoc,BitVec.xor_comm j i,
      ← BitVec.xor_assoc,BitVec.xor_comm _ j]

private theorem parity : ∀ a b c d : Bool,
    (∃ p q : Bool, (a ^^ p) = (d ^^ q) ∧ (c ^^ q) = (b ^^ p)) ↔
      (a ^^ b) = (c ^^ d) := by decide

theorem collision (i j x : BitVec k) :
    (∃ p q, A.step i (A.lift (x ^^^ i) p) = A.step j (A.lift (x ^^^ j) q) ∧
      A.step i (A.lift (x ^^^ j) q) = A.step j (A.lift (x ^^^ i) p)) ↔
    (A.phase i (x ^^^ i) ^^ A.phase j (x ^^^ i)) =
      (A.phase i (x ^^^ j) ^^ A.phase j (x ^^^ j)) := by
  simp only [A.transport, first, second x i j, A.same]
  exact parity _ _ _ _

/-- Recovering the instruction ties the four sign readings together.
No linear combinations or nonzero product test are premises. -/
theorem criterion : A.Recover ↔ ∀ i j x, i ≠ j →
    (A.phase i (x ^^^ i) ^^ A.phase j (x ^^^ i)) ≠
    (A.phase i (x ^^^ j) ^^ A.phase j (x ^^^ j)) := by
  constructor
  · intro h i j x ne eq
    obtain ⟨p,q,hits⟩ := (A.collision i j x).mpr eq
    exact ne (h i j _ _ (.inr hits))
  intro rule i j a b obs
  rcases obs with ord | rev
  · have key := congrArg A.port ord.1
    rw [A.visible,A.visible] at key
    exact (BitVec.xor_left_inj _).mp key
  · let x := A.port (A.step i a)
    have ha : A.port a = x ^^^ i := by
      dsimp [x]
      rw [A.visible, BitVec.xor_comm i, back]
    have hb : A.port b = x ^^^ j := by
      dsimp [x]
      rw [rev.1,A.visible, BitVec.xor_comm j, back]
    have choose (v : X) (w : BitVec k) (h : A.port v = w) : ∃ p, v = A.lift w p := by
      rcases A.exhaustive v h with t|t
      · exact ⟨false,t⟩
      · exact ⟨true,t⟩
    obtain ⟨p,hp⟩ := choose a _ ha
    obtain ⟨q,hq⟩ := choose b _ hb
    rw [hp,hq] at rev
    by_cases e : i = j
    · exact e
    · exact False.elim (rule i j x e ((A.collision i j x).mp ⟨p,q,rev⟩))

theorem three (B : Apparatus X 3) : B.Recover ↔ SignRigidity.Valid B.phase :=
  ⟨fun h => ⟨fun i => (B.axes i).1,fun i => (B.axes i).2,B.criterion.mp h⟩,
   fun h => B.criterion.mpr h.2.2⟩

theorem four (B : Apparatus X 4) : ¬ B.Recover :=
  fun h => SignObstruction.impossible B.phase (B.criterion.mp h)

omit [DecidableEq X] in
/-- If reproducing the required continuation is a function of the received
pair alone (for each preparation), its observable effect must separate
instructions for this implication to hold. -/
theorem fromContinuation {Y : Type} (effect : BitVec k → Y)
    (separates : Function.Injective effect) (produce : X → X → X → X → Y)
    (unlabelled : ∀ a b c d, produce a b c d = produce a b d c)
    (repeats : ∀ i a b, produce a b (A.step i a) (A.step i b) = effect i) :
    A.Recover := by
  intro i j a b obs
  apply separates
  rw [← repeats i a b, ← repeats j a b]
  rcases obs with h | h
  · rw [h.1,h.2]
  · rw [h.1,h.2,unlabelled]

/-- Actica permits a prepared carrier to act. Identify the reference
activation with step. The other activation reaches the same visible port.
If its polarity is recoverable on each input, its output is forced. -/
theorem multiplication (act : X → X → X)
    (reference : ∀ i z, act (A.lift i false) z = A.step i z)
    (coarse : ∀ i z, A.port (act (A.lift i true) z) = i ^^^ A.port z)
    (discern : ∀ i z, act (A.lift i true) z ≠ act (A.lift i false) z)
    (i x : BitVec k) (a b : Bool) :
    act (A.lift i a) (A.lift x b) = A.lift (i ^^^ x) (a ^^ A.phase i x ^^ b) := by
  cases a
  · rw [reference, A.transport, Bool.false_xor]
  · have q := discern i (A.lift x b)
    rw [reference, A.transport] at q
    have h := A.exhaustive (act (A.lift i true) (A.lift x b))
      (show A.port _ = i ^^^ x by rw [coarse,A.projects])
    cases f : A.phase i x <;> cases b <;> rw [f] at q <;>
      rcases h with r | r <;> first | exact r | exact False.elim (q r)

/-- Test the command inferred by pairing the first input with the first
output. This command is determined by the two visible ports. -/
def guess (a u : X) := A.port u ^^^ A.port a

def fits (a b u v : X) : Prop :=
  A.step (A.guess a u) a = u ∧ A.step (A.guess a u) b = v

instance fitsDec (a b u v : X) : Decidable (A.fits a b u v) := by
  unfold fits
  infer_instance

/-- Invalid inputs carry no promise. Assigning them the neutral command
makes the extension symmetric on the entire input type. -/
def restore (a b u v : X) : BitVec k :=
  if A.fits a b u v then A.guess a u
  else if A.fits a b v u then A.guess a v else 0

theorem symmetric (h : A.Recover) (a b u v : X) :
    A.restore a b u v = A.restore a b v u := by
  by_cases l : A.fits a b u v <;> by_cases r : A.fits a b v u <;> simp [restore,l,r]
  exact h _ _ a b (.inr ⟨l.1.trans r.2.symm,l.2.trans r.1.symm⟩)

theorem restored (i : BitVec k) (a b : X) :
    A.restore a b (A.step i a) (A.step i b) = i := by
  have e : A.guess a (A.step i a) = i := by rw [guess,A.visible,back]
  have valid : A.fits a b (A.step i a) (A.step i b) := by
    rw [fits,e]
    exact ⟨rfl,rfl⟩
  rw [restore, ite_eq_left valid, e]

end Apparatus

open SignRigidity

/-- Changing a basis sign cannot repair this associator. The primitive
product is evaluation, not a closed associative law of instructions. -/
theorem pathMismatch {f : Table} (h : Valid f) :
    (f 1 2 ^^ f 3 4) ≠ (f 2 4 ^^ f 1 6) := by
  obtain ⟨p,_,hp⟩ := (classification f).mp h
  have bits : ∀ a b c d e g : Bool,
      ((false ^^ (a ^^ b ^^ c)) ^^ (false ^^ (c ^^ d ^^ e))) ≠
      ((false ^^ (b ^^ d ^^ g)) ^^ (true ^^ (a ^^ g ^^ e))) := by decide
  rw [hp,hp,hp,hp]
  exact bits (p 1) (p 2) (p 3) (p 4) (p 7) (p 6)

end UHM.ActionPolarity

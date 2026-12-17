import ActicaLoom
import InquiryRoutes
set_option autoImplicit false

/-! An address and a payload are drawn from the same carrier. At each
closed step the current payload supplies both arguments of the actual
evaluation. Relabelling just the addresses preserves the repertoire and
can change every such step. -/
namespace UHM.InquirySource.Start
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open UHM.ActicaCountermodels
open OperationalNetwork.Inquiry.Branching
open OperationalNetwork.Inquiry.Routes

variable {X : Type}

/-- No command sequence enters the closed evolution. -/
def step (law : X → X → X) (x : X) := Loom.eval law x x

theorem actual (law : X → X → X) (x : X) :
    (source (Loom.table law)).act (Loom.loc x) (Loom.loc x) = Loom.loc (step law x) :=
  rfl

def SameRepertoire (u v : X → X → X) :=
  ∀ f : X → X, (∃ a, Loom.eval u a = f) ↔ ∃ b, Loom.eval v b = f

/-- Involutivity is for one address held fixed. The next closed step
can use a different address. -/
structure Certified (law : X → X → X) : Prop where
  axioms : SatAll13Act (source (Loom.table law))
  addresses : SatA5_inj (source (Loom.table law))
  homogeneous : SatTEpsHom (source (Loom.table law))
  available : ∀ a, (source (Loom.table law)).IsA (Loom.loc a)
  undo : ∀ a x, Loom.eval law a (Loom.eval law a x) = x

theorem Certified.reversible {law : X → X → X} (h : Certified law) (a : X) :
    let s := source (Loom.table law)
    ∃ σ : Strict2Aut s.C, σ.toFun = s.eval (s.ρ (Loom.loc a)) ∧ σ.invFun = σ.toFun := by
  have back (z : Option X) :
      (Loom.table law).apply (some a) ((Loom.table law).apply (some a) z) = z := by
    cases z with
    | none => rfl
    | some x => exact congrArg some (h.undo a x)
  exact ⟨UHM.ActicaCountermodels.reversible _ back,rfl,rfl⟩

variable [DecidableEq X] {F : X → X} {x : X}

def direct (F : X → X) (a : X) : X → X := swap a (F a)
def shifted (F : X → X) (a : X) : X → X := direct F (F a)

private theorem certify (law : X → X → X) (undo : ∀ a x, law a (law a x) = x) :
    Certified law :=
  ⟨(Loom.complete _).1,(Loom.complete _).2.1,homogeneous _,
    fun a => ((Loom.complete law).2.2 a a).1,undo⟩

theorem direct_certified (F : X → X) : Certified (direct F) :=
  certify _ fun a x => swap_twice a (F a) x

theorem shifted_certified (F : X → X) : Certified (shifted F) :=
  certify _ fun a x => swap_twice (F a) (F (F a)) x

theorem same_repertoire (onto : Function.Surjective F) :
    SameRepertoire (direct F) (shifted F) := by
  intro f
  constructor
  · rintro ⟨a,h⟩
    obtain ⟨b,rfl⟩ := onto a
    exact ⟨b,h⟩
  rintro ⟨b,h⟩
  exact ⟨F b,h⟩

/-- Every prescribed word is replayed by relabelling each command
independently of the initial state. -/
theorem relabel (F : X → X) (w : List X) (x : X) :
    w.foldl (fun y a => Loom.eval (shifted F) a y) x =
      (w.map F).foldl (fun y a => Loom.eval (direct F) a y) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih _

theorem direct_step (F : X → X) (x : X) : step (direct F) x = F x :=
  swap_left _ _

theorem shifted_step (long : F (F x) ≠ x) : step (shifted F) x = x := by
  have moves : F x ≠ x := fun h => long ((congrArg F h).trans h)
  exact swap_away moves.symm long.symm

/-- The only moving diagonal of the shifted law is a genuine two-cycle. -/
theorem shifted_moves_iff (F : X → X) (x : X) :
    step (shifted F) x ≠ x ↔ F x ≠ x ∧ F (F x) = x := by
  by_cases cycle : F (F x) = x
  · have eq : step (shifted F) x = F x := by
      change swap (F x) (F (F x)) x = _
      rw [cycle,swap_right]
    rw [eq,and_iff_left cycle]
  simp [shifted_step cycle,cycle]

theorem direct_run (F : X → X) (x : X) (n : Nat) :
    Nat.repeat (step (direct F)) n x = Nat.repeat F n x := by
  rw [funext (direct_step F)]

theorem shifted_run (long : F (F x) ≠ x) (n : Nat) :
    Nat.repeat (step (shifted F)) n x = x := by
  induction n with
  | zero => rfl
  | succ n ih => exact (congrArg (step (shifted F)) ih).trans (shifted_step long)

/-- Two different labels could name the same nontrivial exchange only
if they were the opposite ends of a two-cycle. -/
theorem direct_injective (long : ∀ a, F (F a) ≠ a) :
    Function.Injective (Loom.eval (direct F)) := by
  intro a b eq
  by_cases ab : a = b
  · exact ab
  have h : F a = swap b (F b) a := (direct_step F a).symm.trans (congrFun eq a)
  by_cases endpt : a = F b
  · rw [endpt,swap_right] at h
    exact False.elim (long b h)
  rw [swap_away ab endpt] at h
  exact False.elim (long a ((congrArg F h).trans h))

theorem shifted_injective (inj : Function.Injective F) (long : ∀ a, F (F a) ≠ a) :
    Function.Injective (Loom.eval (shifted F)) :=
  fun {_ _} eq => inj (direct_injective long eq)

theorem preserve {C : Type} (cost : X → C) (inv : ∀ x, cost (F x) = cost x) (a x : X) :
    cost (Loom.eval (direct F) a x) = cost x ∧ cost (Loom.eval (shifted F) a x) = cost x := by
  have same (b : X) : cost (swap b (F b) x) = cost x := by
    by_cases h : x = b
    · rw [h,swap_left,inv]
    by_cases k : x = F b
    · rw [k,swap_right,inv]
    rw [swap_away h k]
  exact ⟨same a,same (F a)⟩

structure Pair (F : X → X) : Prop where
  left : Certified (direct F)
  right : Certified (shifted F)
  same : SameRepertoire (direct F) (shifted F)
  direct_injective : Function.Injective (Loom.eval (direct F))
  shifted_injective : Function.Injective (Loom.eval (shifted F))
  preserve : ∀ {C : Type} (cost : X → C), (∀ x, cost (F x) = cost x) → ∀ a x,
    cost (Loom.eval (direct F) a x) = cost x ∧ cost (Loom.eval (shifted F) a x) = cost x
  run : ∀ x n, Nat.repeat (step (direct F)) n x = Nat.repeat F n x ∧
    Nat.repeat (step (shifted F)) n x = x

theorem paired (perm : Permutes F) (long : ∀ x, F (F x) ≠ x) : Pair F :=
  ⟨direct_certified F,shifted_certified F,same_repertoire perm.2,
    direct_injective long,shifted_injective (fun {_ _} => perm.1 _ _) long,
    preserve,fun x n => ⟨direct_run F x n,shifted_run (long x) n⟩⟩

/-! A target is used only to test the orbit. The evolution is still
the diagonal evaluation of the original law. A closed set avoiding
the target blocks the run even if some other command would escape. -/

def BlindTrap (law : X → X → X) (P T : X → Prop) :=
  ∀ y, T y → ¬ P y ∧ T (step law y)

def Starts (law : X → X → X) (P : X → Prop) (x : X) :=
  ∃ n, P (Nat.repeat (step law) n x)

omit [DecidableEq X] in
theorem BlindTrap.blocks {law : X → X → X} {P T : X → Prop} (trap : BlindTrap law P T)
    (inside : T x) : ¬ Starts law P x := by
  rintro ⟨n,hit⟩
  have kept : T (Nat.repeat (step law) n x) := by
    clear hit
    induction n with
    | zero => exact inside
    | succ n ih => exact (trap _ ih).2
  exact (trap _ kept).1 hit

omit [DecidableEq X] in
private theorem advance (f : X → X) (x : X) (n : Nat) :
    Nat.repeat f (n+1) x = Nat.repeat f n (f x) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

/-- The complement of the remaining list consists of visited states.
Their successors are already visited or equal to the current state.
A revisit closes the trap. First visits remove all duplicate entries. -/
private theorem explore (law : X → X → X) (P : X → Prop) [DecidablePred P]
    (rest : List X) (x : X)
    (seen : ∀ y, y ∉ rest → ¬ P y ∧ (step law y ∉ rest ∨ step law y = x)) :
    (∃ n, n < rest.length ∧ P (Nat.repeat (step law) n x)) ∨
      ∃ T, T x ∧ (∀ y, y ∉ rest → T y) ∧ BlindTrap law P T := by
  by_cases fresh : x ∈ rest
  · by_cases found : P x
    · exact .inl ⟨0,List.length_pos_of_mem fresh,found⟩
    let next := rest.filter fun y => decide (y ≠ x)
    have miss : x ∉ next := fun h => of_decide_eq_true (List.mem_filter.mp h).2 rfl
    have removed (y : X) (old : y ∉ rest) : y ∉ next :=
      fun h => old (List.mem_filter.mp h).1
    have less : next.length < rest.length := by
      have sub : next.Sublist rest := List.filter_sublist
      exact Nat.lt_of_le_of_ne sub.length_le fun h => miss ((sub.eq_of_length h).symm ▸ fresh)
    have moved (y : X) (gone : y ∉ next) :
        ¬ P y ∧ (step law y ∉ next ∨ step law y = step law x) := by
      by_cases eq : y = x
      · subst y
        exact ⟨found,.inr rfl⟩
      obtain ⟨no,earlier⟩ := seen y fun mem =>
        gone (List.mem_filter.mpr ⟨mem,decide_eq_true eq⟩)
      exact ⟨no,.inl (earlier.elim (removed _) fun h => h.symm ▸ miss)⟩
    rcases explore law P next (step law x) moved with ⟨n,lt,hit⟩|⟨T,_,kept,trap⟩
    · exact .inl ⟨n+1,by omega,by rw [advance]; exact hit⟩
    exact .inr ⟨T,kept _ miss,fun y old => kept y (removed y old),trap⟩
  refine .inr ⟨fun y => y ∉ rest,fresh,fun _ h => h,fun y h => ?_⟩
  obtain ⟨no,earlier⟩ := seen y h
  exact ⟨no,earlier.elim id fun eq => eq.symm ▸ fresh⟩
termination_by rest.length
decreasing_by exact less

theorem start_bound (law : X → X → X) (P : X → Prop) [DecidablePred P]
    (points : List X) (full : ∀ y, y ∈ points) (x : X) :
    (∃ n, n < points.length ∧ P (Nat.repeat (step law) n x)) ↔
      ¬ ∃ T, T x ∧ BlindTrap law P T := by
  constructor
  · rintro ⟨n,_,hit⟩ ⟨T,inside,trap⟩
    exact trap.blocks inside ⟨n,hit⟩
  intro safe
  rcases explore law P points x (fun y h => False.elim (h (full y))) with hit|⟨T,inside,_,trap⟩
  · exact hit
  exact False.elim (safe ⟨T,inside,trap⟩)

theorem start_iff (law : X → X → X) (P : X → Prop) [DecidablePred P]
    (points : List X) (full : ∀ y, y ∈ points) (x : X) :
    Starts law P x ↔ ¬ ∃ T, T x ∧ BlindTrap law P T := by
  constructor
  · rintro hit ⟨T,inside,trap⟩
    exact trap.blocks inside hit
  intro safe
  obtain ⟨n,_,hit⟩ := (start_bound law P points full x).mpr safe
  exact ⟨n,hit⟩

/-- The initial state is included. Stop on the first hit. -/
def check (law : X → X → X) (P : X → Prop) [DecidablePred P] : Nat → X → Bool
  | 0,_ => false
  | n+1,x => decide (P x) || check law P n (step law x)

omit [DecidableEq X] in
private theorem check_bound (law : X → X → X) (P : X → Prop) [DecidablePred P]
    (k : Nat) (x : X) :
    check law P k x = true ↔ ∃ n, n < k ∧ P (Nat.repeat (step law) n x) := by
  induction k generalizing x with
  | zero => simp [check]
  | succ k ih =>
    rw [check,Bool.or_eq_true,decide_eq_true_iff,ih]
    constructor
    · rintro (now|⟨n,lt,hit⟩)
      · exact ⟨0,Nat.zero_lt_succ _,now⟩
      exact ⟨n+1,Nat.succ_lt_succ lt,by rw [advance]; exact hit⟩
    rintro ⟨(_|n),lt,hit⟩
    · exact .inl hit
    rw [advance] at hit
    exact .inr ⟨n,Nat.lt_of_succ_lt_succ lt,hit⟩

theorem check_iff (law : X → X → X) (P : X → Prop) [DecidablePred P]
    (points : List X) (full : ∀ y, y ∈ points) (x : X) :
    check law P points.length x = true ↔ Starts law P x := by
  rw [check_bound,start_bound law P points full,start_iff law P points full]

theorem contrast (P : X → Prop) (long : F (F x) ≠ x) :
    (Starts (direct F) P x ∧ ¬ Starts (shifted F) P x) ↔
      (∃ n, P (Nat.repeat F n x)) ∧ ¬ P x := by
  have stopped : Starts (shifted F) P x ↔ P x := by
    refine ⟨?_,fun here => ⟨0,here⟩⟩
    rintro ⟨n,h⟩
    rwa [shifted_run long] at h
  rw [stopped]
  simp only [Starts,direct_run]

#print axioms actual
#print axioms Certified.reversible
#print axioms direct_certified
#print axioms shifted_certified
#print axioms same_repertoire
#print axioms relabel
#print axioms direct_step
#print axioms shifted_step
#print axioms shifted_moves_iff
#print axioms direct_run
#print axioms shifted_run
#print axioms direct_injective
#print axioms shifted_injective
#print axioms preserve
#print axioms paired
#print axioms BlindTrap.blocks
#print axioms start_bound
#print axioms start_iff
#print axioms check_iff
#print axioms contrast

end UHM.InquirySource.Start

import ActicaBinaryContact
import ActicaArrowAssembly
set_option autoImplicit false

/-! Follow the input on which each current sign actually depends.
The archive of named encounters is fixed. Alignment of signs must not
silently repair an impossible archive. -/
namespace UHM.SignLineage
open BinaryContact ArrowAssembly

variable {V X : Type}
abbrev Field (V : Type) := V → Bool

structure Layer (V : Type) where
  first : V → V
  second : V → V
  rule : V → Rule
  neutral : ∀ i, Neutral (rule i)

def applyLayer (x : Field V) (l : Layer V) : Field V :=
  fun i => l.rule i (x (l.first i)) (x (l.second i))

structure Route (V : Type) where
  parent : V → V
  mask : Field V

def act (x : Field V) (a : Route V) : Field V :=
  fun i => x (a.parent i) ^^ a.mask i

def compile (l : Layer V) : Route V :=
  ⟨fun i => if right (l.rule i) then l.second i else l.first i,
   fun i => l.rule i false false⟩

theorem compiled (l : Layer V) (x : Field V) : applyLayer x l = act x (compile l) := by
  funext i
  unfold applyLayer
  rw [(form _).mp (l.neutral i)]
  simp only [act,compile]
  cases right (l.rule i) <;> rfl

def chain (a b : Route V) : Route V :=
  ⟨fun i => a.parent (b.parent i),fun i => a.mask (b.parent i) ^^ b.mask i⟩

theorem join (a b : Route V) (x : Field V) :
    act (act x a) b = act x (chain a b) := by
  funext i; exact Bool.xor_assoc _ _ _

def paths : List (Route V) → Route V
  | [] => ⟨id,fun _ => false⟩
  | a::w => chain a (paths w)

theorem history (w : List (Route V)) (x : Field V) :
    w.foldl act x = act x (paths w) := by
  induction w generalizing x with
  | nil => funext i; simp [paths,act]
  | cons a w ih => rw [List.foldl_cons,ih,join,paths]

theorem execution (w : List (Layer V)) (x : Field V) :
    w.foldl applyLayer x = act x (paths (w.map compile)) := by
  induction w generalizing x with
  | nil => exact history [] x
  | cons a w ih => rw [List.foldl_cons,compiled,ih,join,List.map_cons,paths]

theorem suffix (w t : List (Route V)) (i : V) :
    (paths (w ++ t)).parent i = (paths w).parent ((paths t).parent i) := by
  induction w with
  | nil => rfl
  | cons a w ih => exact congrArg a.parent ih

theorem reverse (a : Route V) (x : Field V) :
    act (ArrowAssembly.flip x) a = ArrowAssembly.flip (act x a) := by
  funext i
  simp only [act,ArrowAssembly.flip]
  cases x (a.parent i) <;> cases a.mask i <;> rfl

/-- Translate the input by d. Only the parents are needed to
track the change in the output, even with arbitrary inversions. -/
theorem translate (a : Route V) (x d : Field V) (i : V) :
    act (fun j => x j ^^ d j) a i = (x (a.parent i) ^^ act d a i) := Bool.xor_assoc _ _ _

def Consistent (a : Route V) (y : Field V) :=
  ∀ i j, a.parent i = a.parent j → (y i ^^ a.mask i) = (y j ^^ a.mask j)

theorem required (a : Route V) (d : Field V) : Consistent a (act d a) := by
  intro i j e
  simp only [act,e,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

/-- A representative parent lookup, with no choice of an inverse
for absent initial sites. -/
def lookup [DecidableEq V] (a : Route V) (y : Field V) (j : V) : List V → Bool
  | [] => false
  | i::t => if a.parent i = j then y i ^^ a.mask i else lookup a y j t

theorem attainable [DecidableEq V] (vs : List V) (all : ∀ i, i ∈ vs)
    (a : Route V) (y : Field V) : (∃ x, act x a = y) ↔ Consistent a y := by
  constructor
  · rintro ⟨x,rfl⟩; exact required a x
  intro h
  have hit (i : V) (l : List V) (hi : i ∈ l) :
      lookup a y (a.parent i) l = (y i ^^ a.mask i) := by
    induction l with
    | nil => contradiction
    | cons j l ih =>
      rw [lookup]
      split
      · exact h j i ‹_›
      · exact ih ((List.mem_cons.mp hi).resolve_left (fun e => by subst j; contradiction))
  refine ⟨fun j => lookup a y j vs,?_⟩
  funext i
  simp only [act,hit i vs (all i),Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

variable {R : V → X → X → Prop} {p : Field V} {root : V}

def Stable (R : V → X → X → Prop) (a : Route V) :=
  ∀ x, Valid R x → act x a = x

/-- With a valid orientation for comparison, compute each disagreement
from the microscopic input edge, rather than testing for success. -/
theorem stable_iff (reach : Reached R root) (hp : Valid R p) (a : Route V) :
    Stable R a ↔ ∀ i, a.mask i = (p (a.parent i) ^^ p i) := by
  constructor
  · intro h i
    have eq := congrFun (h p hp) i
    change (p (a.parent i) ^^ a.mask i) = p i at eq
    rw [← eq,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  intro h x hx
  have keep : act p a = p := by
    funext i
    simp only [act,h,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  rcases (two R reach hp).mp hx with e|e
  · rw [e,keep]
  rw [e,reverse,keep]

/-- A local operation cannot reverse the entire network if it leaves
at least one site alone. Thus setwise persistence already fixes the sign. -/
theorem spectator (reach : Reached R root) {a : Route V} {j : V}
    (idle : a.parent j = j) (plain : a.mask j = false)
    (survive : ∀ x, Valid R x → Valid R (act x a)) : Stable R a := by
  intro x hx
  have pathsJ : Reached R j := by
    intro i
    obtain ⟨s,w⟩ := reach j
    obtain ⟨t,v⟩ := reach i
    exact ⟨s ^^ t,.append (.reverse w) v⟩
  exact pinned R pathsJ (survive x hx) hx (by simp [act,idle,plain])

theorem stableHistory (w : List (Route V)) (ok : ∀ a ∈ w, Stable R a) :
    Stable R (paths w) := by
  intro x hx
  rw [← history]
  induction w with
  | nil => rfl
  | cons a w ih =>
    rw [List.foldl_cons,ok a List.mem_cons_self x hx]
    exact ih fun b hb => ok b (List.mem_cons_of_mem _ hb)

/-- For a single aligned port a local overlap is sufficient. The
step reads only its sender and the comparison, not a global p. -/
theorem localRule (reach : Reached R root) (hp : Valid R p) (a : Route V)
    (cert : ∀ i, ArrowTransport.Walk (overlap R) (a.parent i) i (a.mask i)) :
    Stable R a :=
  (stable_iff reach hp a).mpr (fun i => ((relative R hp).walk (cert i)).symm)

theorem single [DecidableEq V] (reach : Reached R root) (hp : Valid R p) (a : Route V)
    (stable : Stable R a) : (∀ x, Valid R (act x a)) ↔
      (∀ i, a.parent i = a.parent root) := by
  have diff (x : Field V) (i : V) : act x a i =
      ((x (a.parent i) ^^ p (a.parent i)) ^^ p i) := by
    simp only [act,(stable_iff reach hp a).mp stable,Bool.xor_assoc]
  constructor
  · intro h i
    by_cases eq : a.parent i = a.parent root
    · exact eq
    let x : Field V := fun j => if j = a.parent root then p j else !p j
    have atRoot : act x a root = p root := by
      rw [diff]; simp [x]
    have eqAll := pinned R reach (h x) hp atRoot
    have atI := congrFun eqAll i
    rw [diff] at atI
    simp only [x,ite_eq_right eq] at atI
    have no (u v : Bool) : (!u ^^ u ^^ v) ≠ v := by cases u <;> cases v <;> decide
    exact False.elim (no _ _ atI)
  intro h x
  have member (i : V) := (diff x i).trans
    (congrArg (fun j => (x j ^^ p j) ^^ p i) (h i))
  apply (two R reach hp).mpr
  cases e : x (a.parent root) ^^ p (a.parent root) with
  | false => left; funext i; rw [member i,e,Bool.false_xor]
  | true => right; funext i; rw [member i,e,Bool.true_xor]; rfl

end UHM.SignLineage

import ActicaRealization
import EndogenousExamples
import SourceGuards
set_option autoImplicit false

/-! An operational sector of an actual Actica evaluation. Autogeny
closes probes under substitution in BOTH argument slots. This makes
the product of two observed classes well-defined, including the class
of the acting object. Neither slot is an externally supplied inverse. -/
namespace UHM.ActicaSelection
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Refusal
open UHM.EndogenousActions

variable {S : Actica13Sig} {O X : Type}

def contexts (S : Actica13Sig) (r : O → S.C.Obj → Bool) :
    System S.C.Obj (S.C.Obj ⊕ S.C.Obj) O Bool where
  step
    | .inl a => S.act a
    | .inr x => fun a => S.act a x
  read := r

variable {r : O → S.C.Obj → Bool}

/-- Responses to all later substitutions give a congruence for action. -/
theorem congruent {a b x y : S.C.Obj} (ab : Equivalent (contexts S r) a b)
    (xy : Equivalent (contexts S r) x y) :
    Equivalent (contexts S r) (S.act a x) (S.act b y) :=
  equivalent_trans _ (equivalent_step _ ab (.inr x)) (equivalent_step _ xy (.inl b))

/-- A presentation by representatives of distinct observable classes.
The last field checks closure against raw evaluation in the source. -/
structure Sector (S : Actica13Sig) (r : O → S.C.Obj → Bool) (X : Type) where
  rep : X → S.C.Obj
  op : X → X → X
  distinct : ∀ x y, Equivalent (contexts S r) (rep x) (rep y) → x = y
  records : ∀ p x, Equivalent (contexts S r) (S.act (rep p) (rep x)) (rep (op p x))

variable (B : Sector S r X)

theorem representative {a x : S.C.Obj} {p i : X}
    (aa : Equivalent (contexts S r) a (B.rep p)) (xx : Equivalent (contexts S r) x (B.rep i)) :
    Equivalent (contexts S r) (S.act a x) (B.rep (B.op p i)) :=
  equivalent_trans _ (congruent aa xx) (B.records _ _)

theorem identityTest (p x : X) :
    B.op p x = x ↔ Equivalent (contexts S r) (S.act (B.rep p) (B.rep x)) (B.rep x) := by
  constructor
  · intro eq
    have record := B.records p x
    rw [eq] at record
    exact record
  · intro eq
    exact B.distinct _ _ (equivalent_trans _ (equivalent_symm _ (B.records p x)) eq)

/-- The bridge to A-9 is an explicit, testable richness requirement.
Only two adjacent real moves with different endpoints need a configuration.
The replacement can depend on the start. There is no global word compiler. -/
def Requests : Prop :=
  ∀ {p q x y z}, Edge B.op p x y → Edge B.op q y z → x ≠ z →
    ∃ c, S.Adm c ∧ ∀ a, S.Sat a c →
      (∃ k, Equivalent (contexts S r) a (B.rep k)) ∧
      Equivalent (contexts S r) ((S.eval (S.ρ a)).obj (B.rep x)) (B.rep z)

def Accessible : Prop := ∀ x y, ∃ w, Walk B.op x w y

theorem fuse (h : SatAll13Act S) (request : Requests B)
    {p q x y z} (u : Edge B.op p x y) (v : Edge B.op q y z) (ne : x ≠ z) :
    ∃ k, B.op k x = z := by
  obtain ⟨_,_,_,_,evalEq,_,_,_,_,rich,_⟩ := h
  obtain ⟨c,adm,task⟩ := request u v ne
  obtain ⟨a,sat⟩ := rich c adm
  obtain ⟨⟨k,rep⟩,result⟩ := task a sat
  rw [← evalEq a (B.rep x)] at result
  exact ⟨k,B.distinct _ _ (equivalent_trans _
    (equivalent_symm _ (representative B rep (equivalent_refl _ (B.rep x)))) result)⟩

variable [DecidableEq X]

theorem direct (h : SatAll13Act S) (conn : Accessible B) (request : Requests B) :
    Direct B.op := by
  intro x z ne
  obtain ⟨w,path⟩ := conn x z
  induction path with
  | done => exact False.elim (ne rfl)
  | @more p x y z w first _ ih =>
    by_cases same : y = z
    · exact ⟨p,first.to.trans same⟩
    obtain ⟨q,eq⟩ := ih same
    exact fuse B h request first ⟨eq,same⟩ ne

/-- Detect order dependence using any future experiment, before any
labelling by stops or binary words. -/
def Disagree (i j x : X) :=
  ¬ Equivalent (contexts S r) (S.act (B.rep i) (S.act (B.rep j) (B.rep x)))
    (S.act (B.rep j) (S.act (B.rep i) (B.rep x)))

omit [DecidableEq X] in
theorem orderTest (i j x : X) : Disagree B i j x ↔ conflict B.op i j x := by
  have align (a b) := representative B (equivalent_refl _ (B.rep a)) (B.records b x)
  constructor
  · intro no eq
    have end1 := align i j
    rw [eq] at end1
    exact no (equivalent_trans _ end1 (equivalent_symm _ (align j i)))
  · intro ne same
    exact ne (B.distinct _ _ (equivalent_trans _ (equivalent_symm _ (align i j))
      (equivalent_trans _ same (align j i))))

def Overlap : Prop :=
  ∃ i j, i ≠ j ∧ (∃ x, ¬ Disagree B i j x) ∧
    ∀ k l, k ≠ l → ∃ x, Disagree B i j x ∧ Disagree B k l x

omit [DecidableEq X] in
theorem overlapTest : Overlap B ↔ Focus B.op := by simp only [Overlap,Focus,orderTest]

theorem branch (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (request : Requests B) (short : Checks B.op) : Overlap B ↔ Count X 7 :=
  (overlapTest B).trans (seven c (direct B h conn request) short)

/-- Recover the positions as operational refusals of actual commands.
The equality here is equality of all contextual observations. -/
theorem unique (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (request : Requests B) (short : Checks B.op) (live : Active B.op) (p : X) :
    ∃ x, ∀ y, Equivalent (contexts S r) (S.act (B.rep p) (B.rep y)) (B.rep y) ↔ y = x := by
  have d := direct B h conn request
  exact ⟨(exchange c d short live p).stop,fun y =>
    (identityTest B p y).symm.trans ((exchange c d short live p).fixed y)⟩

theorem returnObserved (h : SatAll13Act S) (conn : Accessible B)
    (request : Requests B) (short : Checks B.op) (p x : X) :
    Equivalent (contexts S r)
      (S.act (B.rep p) (S.act (B.rep p) (B.rep x))) (B.rep x) := by
  have r := representative B (equivalent_refl _ (B.rep p)) (B.records p x)
  rw [undo (direct B h conn request) short] at r
  exact r

theorem group (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (request : Requests B) (short : Checks B.op) (live : Active B.op) :
    ∃ C : X → Exchange X, (∀ i, (C i).go = B.op i) ∧
      (∀ i j, i ≠ j → Pair (C i) (C j)) ∧ (∀ x, ∃ i, (C i).stop = x) ∧
      CompletedCycles.BooleanGroup (CompletedCycles.Product C) := by
  have d := direct B h conn request
  exact ⟨exchange c d short live,fun _ => rfl, pairs c d short live, cover c d short live,
    CompletedCycles.groupLaw (pairs c d short live) (cover c d short live)⟩

/-- No chosen triple, finite dimension or independent generators
among the premises. Three actual classes are extracted as controls. -/
theorem reconstruct (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (request : Requests B) (short : ShortTest B.op) (contact : Overlap B) :
    Count X 7 ∧ GlobalTest B.op ∧
    ∃ (i j k : X) (F G T : Exchange X),
      F.go = B.op i ∧ G.go = B.op j ∧ T.go = B.op k ∧ Triad F G T ∧
      (∀ x y u v, SameChange F G T x y u v ↔
        read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v) ∧
      (∀ a b : BitVec 3, ∃ x y z, read F G T x ^^^ read F G T y = a ∧
        read F G T y ^^^ read F G T z = b ∧ read F G T x ^^^ read F G T z = a ^^^ b) := by
  have d := direct B h conn request
  have test := localChecks short
  have focus := (overlapTest B).mp contact
  have live := activeOfFocus focus
  obtain ⟨i,j,k,t,count⟩ := DefectSelection.fromCentral (pairs c d test live)
    (cover c d test live) focus
  exact ⟨count,(localToGlobal c d live).mp short,i,j,k,_,_,_,rfl,rfl,rfl,
    t,fun _ _ _ _ => t.orbits count,t.chain⟩

section Models
open UHM.ActicaCountermodels (source full)
open UHM.ActicaRealization (table localRead realized)
variable (m : X → X → X) (sep : ∀ x y, x ≠ y → ∃ a, ¬ (m a x = x ↔ m a y = y))

/-- Inspect even non-local commands in both argument slots.
At a representative the refusal of a horizontal command is observable. -/
def probe (p : X) := (full (table m)).read (0,some p)

include sep in
def embed : Sector (source (table m)) (probe m) X where
  rep x := (0,some x)
  op := m
  distinct x y e := by
    by_cases eq : x = y
    · exact eq
    obtain ⟨a,ne⟩ := sep x y eq
    have hit : probe m a (0,some x) = probe m a (0,some y) := e _ (.seed a)
    unfold probe at hit
    rw [localRead,localRead] at hit
    have b := Bool.eq_iff_iff.mp hit
    change decide (m a x = x) = true ↔ decide (m a y = y) = true at b
    rw [decide_eq_true_iff,decide_eq_true_iff] at b
    exact False.elim (ne b)
  records _ _ := equivalent_refl _ _

theorem admitted (d : Direct m) : Requests (embed m sep) := by
  intro p q x y z _ _ ne
  obtain ⟨a,hit⟩ := d x z ne
  refine ⟨(some a,0,0),Nat.le_refl _,?_⟩
  rintro ⟨n,b⟩ ⟨e,_,hi⟩
  change b = some a at e
  change n ≤ 0 at hi
  have zero := Nat.eq_zero_of_le_zero hi
  subst n
  subst b
  refine ⟨⟨a,equivalent_refl _ _⟩,?_⟩
  rw [← hit]
  exact equivalent_refl _ _

theorem accessibleOfDirect (d : Direct m) : Accessible (embed m sep) := by
  intro x y
  by_cases e : x = y
  · subst y; exact ⟨[],.done _⟩
  obtain ⟨p,hit⟩ := d x y e
  exact ⟨[p],.more ⟨hit,e⟩ (.done _)⟩

open UHM.EndogenousExamples (Point step)

/-- The same construction meets A-4, A-9 and all thirteen conditions
at every width. Hence even the local circuit law leaves a real selection problem. -/
theorem family (k : Nat) :
    let M := @step k
    let Q := embed M EndogenousExamples.separated
    SatAll13Act (source (table M)) ∧ Accessible Q ∧ Requests Q ∧ Checks Q.op ∧
      (Overlap Q ↔ k = 3) ∧ (∀ n, Count (Point k) n ↔ 2^k - 1 = n) := by
  have d := EndogenousExamples.direct k
  exact ⟨(realized _).1,accessibleOfDirect _ _ d,admitted _ _ d,EndogenousExamples.checks k,
    (overlapTest _).trans (EndogenousExamples.focused k), EndogenousExamples.size k⟩
end Models

section Controls
open UHM.SourceGuards
open UHM.ActicaCountermodels (source)
open UHM.ActicaRealization (table realized)

/-- The failure of the two-step configuration interface is witnessed
inside an actual thirteen-condition source. -/
theorem incomplete :
    let Q := embed star starObserved
    SatAll13Act (source (table star)) ∧ Accessible Q ∧ Checks Q.op ∧ Overlap Q ∧
    ¬ Requests Q ∧ ¬ Count (Fin 5) 7 := by
  let Q := embed star starObserved
  have conn : Accessible Q := by
    intro x y
    by_cases e : x = y
    · subst y; exact ⟨[],.done _⟩
    rcases starConnected x y e with ⟨p,a⟩ | ⟨p,q,z,a,b⟩
    · exact ⟨[p],.more a (.done _)⟩
    exact ⟨[p,q],.more a (.more b (.done _))⟩
  exact ⟨(realized star).1,conn,starChecks,(overlapTest Q).mpr starFocus,
    fun req => starNotDirect (direct Q (realized star).1 conn req),withoutDirect.2.2.2.2.2.1⟩

theorem twoRequired :
    let Q := embed drift driftObserved
    SatAll13Act (source (table drift)) ∧ Accessible Q ∧ Requests Q ∧ Overlap Q ∧
    (∀ {p q s x y z w}, Edge Q.op p x y → Edge Q.op q y z →
      Edge Q.op p z w → Edge Q.op s w x → q = s) ∧
    (∃ p x, Q.op p (Q.op p x) ≠ x) ∧ ¬ Count (Fin 3) 7 :=
  ⟨(realized _).1,accessibleOfDirect _ _ driftDirect,admitted _ _ driftDirect,
    (overlapTest _).mpr driftFocus,fun a b c d => driftFour a b c d,
    withoutTwo.2.2.2.2,withoutTwo.2.2.2.1⟩

theorem fourRequired :
    let Q := embed double doubleObserved
    SatAll13Act (source (table double)) ∧ Accessible Q ∧ Requests Q ∧ Overlap Q ∧
    (∀ p x, Q.op p (Q.op p x) = x) ∧ ¬ Checks Q.op ∧ ¬ Count (Fin 9) 7 :=
  ⟨(realized _).1,accessibleOfDirect _ _ doubleDirect,admitted _ _ doubleDirect,
    (overlapTest _).mpr doubleFocus,doubleUndo,withoutFour.2.2.2.2⟩
end Controls

open Lean Elab Command in
run_cmd
  for decl in [``congruent, ``representative, ``identityTest, ``fuse, ``direct, ``orderTest,
      ``overlapTest, ``branch, ``unique, ``returnObserved, ``group, ``reconstruct,
      ``embed, ``admitted, ``accessibleOfDirect, ``family, ``incomplete, ``twoRequired, ``fourRequired] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms branch
#print axioms reconstruct
#print axioms family
end UHM.ActicaSelection

import OrderOrganization
import VariationLimits
set_option autoImplicit false

/-! A fixed question updating locally and a family of questions sharing
their observations are different organizations of the SAME action source.
No position label is supplied as the input to the decoder. -/
namespace UHM.ComparisonAccess
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer UHM.DualNovelty
open UHM.InternalSignal UHM.InvariantLayer UHM.ActionGate UHM.SuccessfulMemory
open UHM.OrderOrganization
open OperationalNetwork.Refusal

variable {X : Type} [DecidableEq X] {m : X → X → X} {p q z : X}

def Local (m : X → X → X) :=
  ∀ a b, a ≠ b → Predicts m (agree m a b)

def board (m : X → X → X) (x : X) := fun a b => agree m a b x

def row (c : Census X) (panel : X → X → Bool) (a : X) :=
  c.states.all fun b => decide (a = b) || !(panel a b)

def decode (c : Census X) (panel : X → X → Bool) :=
  match c.states.filter (row c panel) with
  | [x] => some x
  | _ => none

def stepBoard (c : Census X) (m : X → X → X) (u : X) (panel : X → X → Bool) :=
  (decode c panel).map fun x => board m (m u x)

variable (c : Census X) (law : Laws m) (diff : p ≠ q) (same : agree m p q z = true)

include c law in
/-- A conflict on every distinct pair leaves the preparation entirely
undetermined. In particular, census order must not be used to break ties. -/
theorem ambiguous (x : X) (noneAgree : ∀ i j, i ≠ j → agree m i j x = false) :
    decode c (board m x) = none := by
  have all : ∀ i, row c (board m x) i = true := by
    intro i
    rw [row,List.all_eq_true]
    intro j _
    by_cases same : i = j
    · simp [same]
    simp [board,noneAgree i j same]
  have whole : c.states.filter (row c (board m x)) = c.states :=
    List.filter_eq_self.mpr (fun i _ => all i)
  obtain ⟨i,j,ne⟩ := law.many
  have hi := c.all i
  have hj := c.all j
  rw [decode,whole]
  cases e : c.states with
  | nil => rfl
  | cons a t =>
    cases t with
    | cons => rfl
    | nil =>
      rw [e,List.mem_singleton] at hi hj
      exact False.elim (ne (hi.trans hj.symm))

include c law diff same
theorem everyPair (a b : X) (ne : a ≠ b) : ∃ x, agree m a b x = true := by
  obtain ⟨d,h,live⟩ := derive c law
  have all : Count X c.states.length := ⟨_,c.once,rfl,c.all⟩
  have signal {i j : X} (ne : i ≠ j) := VariationLimits.variation c d h live all ne
  have bad : conflict m p q p := by
    intro eq
    have old := (outsideIff c law diff p).mp (decide_eq_true eq)
    exact old ((generated c d h live [p,q]).2.1 (by simp))
  have hi := (signal diff).mp ⟨⟨p,bad⟩,z,
    fun no => no (of_decide_eq_true same)⟩
  obtain ⟨x,hx⟩ := ((signal ne).mpr hi).2
  exact ⟨x,decide_eq_true (Decidable.byContradiction hx)⟩

theorem localIff : Local m ↔ Count X 7 := by
  refine ⟨fun all => (sectorSize c law diff same).2.mp (all p q diff),?_⟩
  intro ct a b ne
  obtain ⟨x,hx⟩ := everyPair c law diff same a b ne
  exact (sectorSize c law ne hx).2.mpr ct

/-- A row with conflicts against every other label identifies the
preparation uniquely. The tested order pair need not include it by name. -/
theorem address (x a : X) : row c (board m x) a = true ↔ a = x := by
  rw [row,List.all_eq_true]
  constructor
  · intro all
    by_cases ax : a = x
    · exact ax
    obtain ⟨b,ok⟩ := everyPair c law diff same a x ax
    have outside := (outsideIff c law ax b).mp ok
    rw [line c law ax] at outside
    have ab : a ≠ b := fun eq => outside (by simp [eq])
    have xb : x ≠ b := fun eq => outside (by simp [eq])
    have no : m a b ≠ x := by
      intro eq
      apply outside
      rw [← eq,reflect c law]
      simp
    have hit := (outsideIff c law ab x).mpr (by
      rw [line c law ab]
      simp [Ne.symm ax,xb,Ne.symm no])
    have contradiction := all b (c.all b)
    simp [board,ab,hit] at contradiction
  rintro rfl b _
  by_cases eq : a = b
  · simp [eq]
  have no : agree m a b a ≠ true := by
    intro hit
    exact (outsideIff c law eq a).mp hit (by rw [line c law eq]; simp)
  simp [board,Bool.eq_false_iff.mpr no]

theorem recovers (x : X) : decode c (board m x) = some x := by
  let r := row c (board m x)
  have hit : x ∈ c.states.filter r :=
    List.mem_filter.mpr ⟨c.all x,(address c law diff same x x).mpr rfl⟩
  have one (a) (ha : a ∈ c.states.filter r) : a = x :=
    (address c law diff same x a).mp (List.mem_filter.mp ha).2
  have once := c.once.filter r
  unfold decode
  cases e : c.states.filter r with
  | nil =>
    rw [e] at hit
    contradiction
  | cons a t =>
    rw [e] at one once
    have head := one a List.mem_cons_self
    cases t with
    | nil => exact congrArg some head
    | cons b w =>
      have eq := head.trans (one b (by simp)).symm
      exact False.elim ((List.nodup_cons.mp once).1 (by simp [eq]))

theorem shared (u x : X) :
    stepBoard c m u (board m x) = some (board m (m u x)) := by
  rw [stepBoard,recovers c law diff same]
  rfl

omit c law diff same in
/-- The profile transforms by relabelling the two inputs. -/
theorem relabel {g : X → X} (ren : SymmetryAction.Renaming m g) (x a b : X) :
    board m (g x) (g a) (g b) = board m x a b := by
  rw [Bool.eq_iff_iff]
  simp only [board,agree,← ren.law,decide_eq_true_iff]
  exact ⟨ren.injective _ _,congrArg g⟩

open Lean Elab Command in
run_cmd
  for decl in [``ambiguous, ``everyPair, ``localIff, ``address, ``recovers, ``shared, ``relabel] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms ambiguous
#print axioms everyPair
#print axioms localIff
#print axioms address
#print axioms recovers
#print axioms shared
#print axioms relabel
end UHM.ComparisonAccess

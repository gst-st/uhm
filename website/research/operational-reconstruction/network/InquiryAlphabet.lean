import InquirySurvey
set_option autoImplicit false

/-! A convention for an unlabelled action table. Use all fixed-point-free
commands as probes and keep the others as executors. This is one testable
choice of alphabet. The reconstruction uses only the table and a base
state. The coordinate chart below is a hypothesis for proving its scope. -/
namespace OperationalNetwork.Inquiry.Alphabet
open Cuts
variable {X A V : Type}

structure Table (X A : Type) where
  step : A → X → X
  points : List X
  allPoints : ∀ x, x ∈ points
  commands : List A
  allCommands : ∀ a, a ∈ commands

namespace Table
variable [DecidableEq X] (t : Table X A)

def isProbe (a : A) := !(t.points.any fun x => decide (t.step a x = x))

theorem fixed_iff (a : A) : t.isProbe a = false ↔ ∃ x, t.step a x = x := by
  simp only [isProbe,Bool.not_eq_false',List.any_eq_true,decide_eq_true_iff]
  exact ⟨fun ⟨x,_,h⟩ => ⟨x,h⟩,fun ⟨x,h⟩ => ⟨x,t.allPoints x,h⟩⟩

theorem probe_iff (a : A) : t.isProbe a = true ↔ ∀ x, t.step a x ≠ x := by
  constructor
  · intro h x fixed
    exact Bool.false_ne_true (((t.fixed_iff a).mpr ⟨x,fixed⟩).symm.trans h)
  intro all
  cases h : t.isProbe a with
  | true => rfl
  | false =>
    obtain ⟨x,hx⟩ := (t.fixed_iff a).mp h
    exact False.elim (all x hx)

def executors := t.commands.filter fun a => !t.isProbe a

theorem executor_iff (a : A) : a ∈ t.executors ↔ ∃ x, t.step a x = x := by
  rw [executors,List.mem_filter,← t.fixed_iff]
  simp only [t.allCommands a,true_and,Bool.not_eq_true']

/-- The decision is invariant under relabelling states and commands
and does not use the enumeration order of either table. -/
theorem invariant {Y B : Type} [DecidableEq Y] (s : Table Y B) (e : X → Y)
    (inj : Function.Injective e) (onto : ∀ y, ∃ x, e x = y) (a : A) (b : B)
    (same : ∀ x, e (t.step a x) = s.step b (e x)) : t.isProbe a = s.isProbe b := by
  rw [Bool.eq_iff_iff,t.probe_iff,s.probe_iff]
  constructor
  · intro h y
    obtain ⟨x,rfl⟩ := onto y
    exact fun fix => h x (inj ((same x).trans fix))
  exact fun h x fix => h (e x) ((same x).symm.trans (congrArg e fix))

abbrev Probe := {a : A // t.isProbe a = true}

def probes : List t.Probe :=
  (t.commands.filter t.isProbe).attachWith _ fun _ h => (List.mem_filter.mp h).2

theorem allProbes (a : t.Probe) : a ∈ t.probes :=
  (List.mem_attachWith _ a).mpr (List.mem_filter.mpr ⟨t.allCommands a.val,a.property⟩)

def move (a : t.Probe) := t.step a.val

theorem moved (a : t.Probe) (x : X) : t.move a x ≠ x :=
  (t.probe_iff a.val).mp a.property x

def connected? := Survey.connected? t.move t.points t.probes

def survey (base : X) (ok : t.connected? = true) : Survey X t.Probe :=
  Survey.checked t.move t.points t.allPoints t.probes t.allProbes base ok

end Table

/-- Only this coordinate changes, with no requirement that an action
address the same coordinate in different states. -/
def Flip (u v : V → Bool) (i : V) := ∀ j, u j ≠ v j ↔ j = i

theorem Flip.same {u v : V → Bool} {i j : V} (h : Flip u v i) (ne : j ≠ i) :
    u j = v j := Decidable.byContradiction fun diff => ne ((h j).mp diff)

def hamming (l : List V) (u v : V → Bool) :=
  (l.filter fun i => u i ^^ v i).length

private theorem xor_ne (a b : Bool) : (a ^^ b) = true ↔ a ≠ b := by
  cases a <;> cases b <;> decide

theorem hamming_pos (l : List V) (u v : V → Bool) :
    0 < hamming l u v ↔ ∃ i ∈ l, u i ≠ v i := by
  constructor
  · intro pos
    obtain ⟨i,r,eq⟩ := List.exists_cons_of_ne_nil (List.length_pos_iff.mp pos)
    obtain ⟨hi,diff⟩ := List.mem_filter.mp (show i ∈ l.filter (fun j => u j ^^ v j) by
      rw [eq]; exact List.mem_cons_self)
    exact ⟨i,hi,(xor_ne _ _).mp diff⟩
  rintro ⟨i,hi,ne⟩
  exact List.length_pos_of_mem (List.mem_filter.mpr ⟨hi,(xor_ne _ _).mpr ne⟩)

private theorem cons (l : List V) (i : V) (u v : V → Bool) :
    hamming (i::l) u v = hamming l u v + (u i ^^ v i).toNat := by
  unfold hamming
  rw [List.filter_cons]
  cases u i ^^ v i <;> rfl

/-- The unique changed bit accounts for the entire distance increment. -/
theorem hamming_step {l : List V} (once : l.Nodup) {i : V} (hit : i ∈ l)
    {u w : V → Bool} (flip : Flip u w i) (v : V → Bool) :
    (u i = v i → hamming l w v = hamming l u v + 1) ∧
    (u i ≠ v i → hamming l u v = hamming l w v + 1) := by
  induction l with
  | nil => cases hit
  | cons j l ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp once
    rw [cons,cons]
    rcases List.mem_cons.mp hit with rfl|h
    · have eq : hamming l u v = hamming l w v := by
        apply congrArg List.length
        apply List.filter_congr
        intro k hk
        rw [flip.same (show k ≠ i from fun e => miss (e ▸ hk))]
      rw [eq]
      have diff := (flip i).mpr rfl
      revert diff
      cases u i <;> cases w i <;> cases v i <;> intro ne <;>
        first | exact False.elim (ne rfl) | constructor <;> intro h <;> first | rfl | contradiction
    have ne : j ≠ i := fun e => miss (e.symm ▸ h)
    rw [flip.same ne]
    obtain ⟨up,down⟩ := ih tail h
    constructor
    · intro same
      rw [up same]
      omega
    intro diff
    rw [down diff]
    omega

variable [DecidableEq X] {t : Table X A}

/-- A comparison model used only in the proof. Neither its coordinates
nor the list of their names is an input to Table.survey. -/
structure Chart (t : Table X A) (V : Type) where
  code : X → V → Bool
  inj : Function.Injective code
  onto : ∀ v, ∃ x, code x = v
  vars : List V
  once : vars.Nodup
  full : ∀ i, i ∈ vars
  single : ∀ x (a : t.Probe), ∃ i, Flip (code x) (code (t.move a x)) i
  available : ∀ x i, ∃ a : t.Probe, Flip (code x) (code (t.move a x)) i

namespace Chart
variable (c : Chart t V)

private theorem zero (x y : X) : hamming c.vars (c.code x) (c.code y) = 0 ↔ x = y := by
  constructor
  · intro h
    apply c.inj
    funext i
    apply Decidable.byContradiction
    intro diff
    have pos := (hamming_pos c.vars (c.code x) (c.code y)).mpr ⟨i,c.full i,diff⟩
    omega
  rintro rfl
  apply Nat.eq_zero_of_not_pos
  intro pos
  obtain ⟨_,_,diff⟩ := (hamming_pos _ _ _).mp pos
  exact diff rfl

private def reference (base : X) : Survey X t.Probe where
  step := t.move
  points := t.points
  allPoints := t.allPoints
  commands := t.probes
  allCommands := t.allProbes
  base := base
  d x y := hamming c.vars (c.code x) (c.code y)
  zero := c.zero
  bound := by
    intro x y a
    obtain ⟨i,flip⟩ := c.single x a
    obtain ⟨up,down⟩ := hamming_step c.once (c.full i) flip (c.code y)
    by_cases h : c.code x i = c.code y i
    · rw [up h]; omega
    exact Nat.le_of_eq (down h)
  descent := by
    intro x y ne
    have pos := Nat.pos_of_ne_zero (fun h => ne ((c.zero x y).mp h))
    obtain ⟨i,hit,diff⟩ := (hamming_pos _ _ _).mp pos
    obtain ⟨a,flip⟩ := c.available x i
    refine ⟨a,?_⟩
    rw [(hamming_step c.once hit flip (c.code y)).2 diff]
    exact Nat.lt_succ_self _

include c in
theorem connected : t.connected? = true := by
  apply (Survey.connected_iff t.move t.points t.allPoints t.probes t.allProbes).mpr
  intro x y
  obtain ⟨w,hit,_⟩ := (c.reference x).shortest x y
  exact ⟨w,hit⟩

theorem distance (base : X) (ok : t.connected? = true) (x y : X) :
    (t.survey base ok).d x y = hamming c.vars (c.code x) (c.code y) :=
  (t.survey base ok).unique (c.reference base) rfl x y

variable (base : X) (ok : t.connected? = true)

theorem closer_eq (x : X) (a : t.Probe) (i : V)
    (flip : Flip (c.code x) (c.code (t.move a x)) i) (y : X) :
    (t.survey base ok).closer x a y = (c.code x i ^^ c.code y i) := by
  rw [Survey.closer,c.distance,c.distance]
  change decide (hamming c.vars (c.code (t.move a x)) (c.code y) <
    hamming c.vars (c.code x) (c.code y)) = _
  obtain ⟨up,down⟩ := hamming_step c.once (c.full i) flip (c.code y)
  by_cases same : c.code x i = c.code y i
  · rw [up same,same,Bool.xor_self]
    exact decide_eq_false (by omega)
  rw [down same,(xor_ne _ _).mpr same]
  exact decide_eq_true (Nat.lt_succ_self _)

/-- The start of the probe cancels out. Only the base sets the polarity. -/
theorem cut_eq (x : X) (a : t.Probe) (i : V)
    (flip : Flip (c.code x) (c.code (t.move a x)) i) (y : X) :
    (t.survey base ok).cut x a y = (c.code y i ^^ c.code base i) := by
  rw [Survey.cut,c.closer_eq base ok x a i flip,c.closer_eq base ok x a i flip]
  change ((c.code x i ^^ c.code y i) ^^ (c.code x i ^^ c.code base i)) = _
  cases c.code x i <;> cases c.code y i <;> cases c.code base i <;> rfl

def coordinate (i : V) (y : X) := c.code y i ^^ c.code base i

theorem tests_iff (f : X → Bool) :
    f ∈ (t.survey base ok).tests ↔ ∃ i, f = c.coordinate base i := by
  constructor
  · intro h
    obtain ⟨x,_,hx⟩ := List.mem_flatMap.mp h
    obtain ⟨a,_,rfl⟩ := List.mem_map.mp hx
    obtain ⟨i,flip⟩ := c.single x a
    exact ⟨i,funext (c.cut_eq base ok x a i flip)⟩
  rintro ⟨i,rfl⟩
  obtain ⟨a,flip⟩ := c.available base i
  have eq : (t.survey base ok).cut base a = c.coordinate base i :=
    funext (c.cut_eq base ok base a i flip)
  rw [← eq]
  exact (t.survey base ok).occurs base a (t.moved a base)

private theorem changes (i : V) (x y : X) :
    c.coordinate base i x ≠ c.coordinate base i y ↔ c.code x i ≠ c.code y i :=
  not_congr Bool.xor_left_inj

theorem coordinate_injective : Function.Injective (c.coordinate base) := by
  intro i j eq
  obtain ⟨a,flip⟩ := c.available base j
  have diff := (c.changes base j base (t.move a base)).mpr ((flip j).mpr rfl)
  rw [← eq] at diff
  exact (flip i).mp ((c.changes base i _ _).mp diff)

/-- This correspondence describes the ports already produced by the
algorithm. Multiple occurrences of a test have the same subtype value. -/
def port (i : V) : (t.survey base ok).Port :=
  ⟨c.coordinate base i,(c.tests_iff base ok _).mpr ⟨i,rfl⟩⟩

theorem recovered : Function.Injective (c.port base ok) ∧
    ∀ p : (t.survey base ok).Port, ∃ i, c.port base ok i = p := by
  refine ⟨fun _ _ eq => c.coordinate_injective base (congrArg Subtype.val eq),?_⟩
  intro p
  obtain ⟨i,h⟩ := (c.tests_iff base ok _).mp p.property
  exact ⟨i,Subtype.ext h.symm⟩

include c in
theorem thin : (t.survey base ok).Thin := by
  intro x a _
  obtain ⟨i,flip⟩ := c.single x a
  refine ⟨c.port base ok i,(c.changes base i x (t.move a x)).mpr ((flip i).mpr rfl),?_⟩
  intro p ne
  obtain ⟨j,rfl⟩ := (c.recovered base ok).2 p
  have diff : j ≠ i := fun eq => ne (congrArg (c.port base ok) eq)
  exact congrArg (fun b => b ^^ c.code base j) (flip.same diff)

include c in
theorem full_code : (t.survey base ok).Full := by
  intro v
  obtain ⟨x,hx⟩ := c.onto (fun i => v (c.port base ok i) ^^ c.code base i)
  refine ⟨x,funext fun p => ?_⟩
  obtain ⟨i,rfl⟩ := (c.recovered base ok).2 p
  change (c.code x i ^^ c.code base i) = v (c.port base ok i)
  rw [hx,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

#print axioms Table.invariant
#print axioms hamming_step
#print axioms connected
#print axioms distance
#print axioms cut_eq
#print axioms tests_iff
#print axioms recovered
#print axioms thin
#print axioms full_code
end Chart
end OperationalNetwork.Inquiry.Alphabet

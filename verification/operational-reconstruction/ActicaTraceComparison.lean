import ActicaOutcomeConflict
import ActicaControlOrder
set_option autoImplicit false

/-! A common history witnesses a set of requested changes. All six
unordered pairs of four successive observations are available. There
is no incompatibility relation in the data of an experiment. -/
namespace UHM.TraceComparison
open MathFoundations.Metatheory.DualActica13
open OutcomeConflict BondTree ControlBit ContactField SingleContact ControlOrder

inductive Pair where
  | ab | ac | ad | bc | bd | cd
  deriving DecidableEq

open Pair
abbrev Record := Bool → Bool → Bool → Prop
abbrev Request := Field Pair

/-- The initial observation agrees with itself, so its change bit is zero. -/
def changes (b c d : Bool) : Request
  | ab => b
  | ac => c
  | ad => d
  | bc => b != c
  | bd => b != d
  | cd => c != d

def Joint (T : Record) (x : Request) :=
  ∃ b c d, T b c d ∧ Below x (changes b c d)

def Waiting (T : Record) :=
  T true true true ∧ T false true true ∧ T false false true

/-- A judgment, with no assumption that arbitrary equalities of source
objects can be decided. The same test is used in all three positions. -/
def records {X A : Type} (step : A → X → X) (same : X → Prop) (x : X) : Record :=
  fun b c d => ∃ i j k,
    let y := step i x
    let z := step j y
    (b = false ↔ same y) ∧ (c = false ↔ same z) ∧ (d = false ↔ same (step k z))

theorem one_change {X A : Type} {step : A → X → X} {same : X → Prop}
    {x : X} {i a : A} (rest : ∀ y, step i y = y) (start : same x) (move : ¬ same (step a x)) :
    Waiting (records step same x) := by
  refine ⟨⟨a,i,i,?_⟩,⟨i,a,i,?_⟩,⟨i,i,a,?_⟩⟩ <;> simp [rest,start,move]

abbrev replace : Edge Pair := (ad,bc)
def base : Request := fun i => decide (i = ac ∨ i = ad)

/-- Four interventions on one and the same history specification. -/
def Split (P : Request → Prop) :=
  (∀ i, P (atom i)) ∧ P base ∧ P (exchange replace base) ∧
    P (toggle base ab) ∧ ¬ P (exchange replace (toggle base ab))

theorem conflict {T : Record} (w : Waiting T) : Split (Joint T) := by
  have atomOf (i : Pair) {b c d : Bool} (h : T b c d) (on : changes b c d i = true) :
      Joint T (atom i) := by
    refine ⟨_,_,_,h,fun j hj => ?_⟩
    have eq : j = i := of_decide_eq_true hj
    exact eq.symm ▸ on
  refine ⟨?_,⟨_,_,_,w.1,?_⟩,⟨_,_,_,w.2.1,?_⟩,⟨_,_,_,w.1,?_⟩,?_⟩
  · intro i
    cases i
    · exact atomOf _ w.1 rfl
    · exact atomOf _ w.1 rfl
    · exact atomOf _ w.1 rfl
    · exact atomOf _ w.2.1 rfl
    · exact atomOf _ w.2.1 rfl
    · exact atomOf _ w.2.2 rfl
  · intro i; cases i <;> decide
  · intro i; cases i <;> decide
  · intro i; cases i <;> decide
  · rintro ⟨b,c,d,_,p⟩
    have u : b = true := p ab rfl
    have v : c = true := p ac rfl
    have q : (b != c) = true := p bc rfl
    simp [u,v] at q

/-- Even an implementation allowed to decline feasible moves must have
a one-bit change of response. It needs to move only the isolated ad. -/
theorem forced {P : Request → Prop} (h : Split P) (F : Request → Request)
    (loc : Local replace F) (safe : ∀ x, P x → P (F x))
    (start : F (atom ad) = exchange replace (atom ad)) :
    ∃ x k, Outside replace k ∧ x k = false ∧ x ad ≠ x bc ∧ P x ∧ P (toggle x k) ∧
      F x = exchange replace x ∧ F (toggle x k) = toggle x k := by
  have top : F (toggle base ab) = toggle base ab := by
    rcases loc (toggle base ab) with wait|go
    · exact wait
    exact False.elim (h.2.2.2.2 (go ▸ safe _ h.2.2.2.1 : P (exchange replace (toggle base ab))))
  rcases loc base with wait|go
  · have add : toggle (atom ad) ac = base := by funext i; cases i <;> rfl
    exact ⟨atom ad,ac,by unfold Outside replace; decide,rfl,by decide,h.1 _,add.symm ▸ h.2.1,
      start,by rw [add,wait]⟩
  exact ⟨base,ab,by unfold Outside replace; decide,rfl,by decide,h.2.1,h.2.2.2.1,go,top⟩

theorem fork {P : Request → Prop} (h : Split P) (K : Request → Bool)
    (reads : ∀ x, K x = true ↔ P x) : Fork K replace base ab := by
  refine ⟨by unfold Outside replace; decide,rfl,(reads _).mpr h.2.1,(reads _).mpr h.2.2.1,
    (reads _).mpr h.2.2.2.1,?_⟩
  cases eq : K (exchange replace (toggle base ab)) with
  | false => rfl
  | true => exact False.elim (h.2.2.2.2 ((reads _).mp eq))

variable {S : Actica13Sig}

theorem evaluation (sat : SatAll13Act S) :
    ∃ x, Split (Joint (records (fun a => (S.eval a).obj) (hit S x) x)) := by
  obtain ⟨a,x,_,rest,ne⟩ := separates sat
  exact ⟨x,conflict (one_change (i := S.idEnd) (a := a) rest rfl ne)⟩

theorem commands (sat : SatAll13Act S) (idle : ∃ i, S.ρ i = S.idEnd)
    (active : ∀ A, S.IsA A → ∃ a, S.ρ a = A) :
    ∃ x, Split (Joint (records S.act (hit S x) x)) := by
  obtain ⟨i,a,x,_,rest,ne⟩ := internal sat idle active
  exact ⟨x,conflict (one_change (i := i) (a := a) rest rfl ne)⟩

end UHM.TraceComparison

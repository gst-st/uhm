import ActicaCountermodels
import ActicaSelfTrace
import OrderFeedback
set_option autoImplicit false

/-! A reading selects the whole word before its first pulse. The two
singletons and the reproductive program use one strict evaluation.
Only reproduction advances the depth. The tariff counts pulses. -/
namespace UHM.ActicaOrderLoop
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ActicaCountermodels (Table source allThirteen injective homogeneous)
open OperationalNetwork.Bell
open OrderFeedback SelfTrace

variable {X O V Y : Type} (A B : X → X)

def pulse (b : Bool) (x : X) := if b then B x else A x

/-- The empty word is idle. Programs and payloads have disjoint addresses. -/
def table : Table (List Bool ⊕ X) where
  idle := .inl []
  apply a s := match a, s with
    | .inl w, .inr x => .inr (ScaleTail.run (pulse A B) w x)
    | _, z => z
  rest s := by cases s <;> rfl

inductive Program where
  | single (b : Bool)
  | pair (b : Bool)

def Program.word : Program → List Bool
  | .single b => [b]
  | .pair b => [b,!b]

def address (p : Program) : Nat × (List Bool ⊕ X) :=
  (match p with | .single _ => 0 | .pair _ => 1, .inl p.word)

def embed (s : Nat × X) : Nat × (List Bool ⊕ X) := (s.1,.inr s.2)

local notation "D" => (source (table A B))

theorem separate :
    (∀ p, (D).IsA ((D).ρ (address p))) ∧
    Function.Injective (fun p => (D).ρ (address p)) := by
  constructor
  · intro p h
    cases p <;> exact nomatch h
  · intro p q h
    have eq : p.word = q.word := Sum.inl.inj (congrArg Prod.snd h)
    cases p <;> cases q <;> simp [Program.word] at eq ⊢ <;> exact eq

/-- The plant uses exactly the payload sector. An address outside it
cannot decode as a successful data reply. -/
def evaluate (p : Program) (s : Nat × X) : Option (Nat × X) :=
  match (D).act (address p) (embed s) with
  | (n,.inr y) => some (n,y)
  | (_,.inl _) => none

variable (read : X → O) (choose : O → Bool) (σ : X → V)
local notation "F" => (loop (order A B) read choose)

abbrev plant : AutRealObj where
  S := Nat × X
  P := Program
  R := Nat
  O := V
  ev := evaluate A B
  prod s p r := if p.word.length ≤ r then evaluate A B p s else none
  desc s := .pair (choose (read s.2))
  sem s := σ s.2
  Valid _ := True
  Goal _ := True
  Admissible _ p r := p.word.length ≤ r
  kappa _ p _ := p.word.length
  tau _ p _ := p.word.length
  Obs := O
  obs s := read s.2
  baseTier := .linAct
  grade n := 2 ≤ n
  grade_mono le h := Nat.le_trans h le

local notation "M" => (plant A B read choose σ)

/-- The minimum price is enforced on production, including when a
specific pulse has no effect on the payload. -/
structure Paid (s : Nat × X) (p : Program) (price : Nat) (t : Nat × X) : Prop where
  admissible : (M).Admissible s p price
  prod : (M).prod s p price = some t
  kappa : (M).kappa s p price = price
  tau : (M).tau s p price = price
  short : ∀ r, r < price → (M).prod s p r = none
  ev : (M).ev p s = some t
  strict : ((D).eval ((D).ρ (address p))).obj (embed s) = embed t

local notation "Pays" => (Paid A B read choose σ)

private theorem paid {s t : Nat × X} {p : Program}
    (act : (D).act (address p) (embed s) = embed t) :
    Pays s p p.word.length t := by
  have ev : evaluate A B p s = some t := by
    unfold evaluate
    rw [act]
    rfl
  exact ⟨Nat.le_refl _, (ite_eq_left (Nat.le_refl _)).trans ev, rfl, rfl,
    fun _ h => ite_eq_right (Nat.not_le.mpr h), ev, act⟩

theorem single (n : Nat) (x : X) (b : Bool) :
    Pays (n,x) (.single b) 1 (n,pulse A B b x) := paid A B read choose σ rfl

theorem pair (n : Nat) (x : X) (b : Bool) :
    Pays (n,x) (.pair b) 2 (n+1,order A B b x) := by
  cases b <;> exact paid A B read choose σ rfl

/-- Both probes run at the old depth. The second uses the complement
of the original choice even if the intermediate reading changes. -/
theorem decomposition (n : Nat) (x : X) :
    let b := choose ((M).obs (n,x))
    let y := pulse A B b x
    Pays (n,x) (.single b) 1 (n,y) ∧
    Pays (n,y) (.single (!b)) 1 (n,F x) ∧
    Pays (n,x) ((M).desc (n,x)) 2 (n+1,F x) := by
  intro b y
  refine ⟨single ..,?_,pair ..⟩
  have e : F x = pulse A B (!b) y := by
    change order A B b x = pulse A B (!b) (pulse A B b x)
    cases b <;> rfl
  rw [e]
  exact single ..

def cert (keeps : ∀ x, σ (F x) = σ x) : SelfReproCert M where
  witnessRes _ := 2
  admissible _ _ := Nat.le_refl _
  defined_next s _ :=
    ⟨(s.1+1,F s.2),(decomposition A B read choose σ s.1 s.2).2.2.prod,trivial,keeps _⟩

theorem joint [DecidableEq X] (keeps : ∀ x, σ (F x) = σ x) :
    SatAll13Act D ∧ SatA5_inj D ∧ SatTEpsHom D ∧ Nonempty (SelfReproCert M) :=
  ⟨allThirteen _,injective _,homogeneous _,⟨cert A B read choose σ keeps⟩⟩

variable (C : SelfReproCert (plant A B read choose σ))

/-- Even a certificate supplying excess resources has the same successor. -/
theorem advance (s : State M) :
    (update C s).val = (s.val.1+1,F s.val.2) := by
  obtain ⟨adm,exec,_⟩ := executes C s
  apply Option.some.inj
  rw [← exec]
  unfold call
  change (if ((M).desc s.val).word.length ≤ C.witnessRes s.val then
    evaluate A B ((M).desc s.val) s.val else none) = _
  rw [ite_eq_left adm]
  exact (decomposition A B read choose σ s.val.1 s.val.2).2.2.ev

/-- Preservation is needed only at round boundaries. -/
theorem cert_iff : Nonempty (SelfReproCert M) ↔ ∀ x, σ (F x) = σ x := by
  refine ⟨?_,fun h => ⟨cert A B read choose σ h⟩⟩
  rintro ⟨c⟩ x
  let s : State M := ⟨(0,x),trivial⟩
  have h := (executes c s).2.2
  rw [advance] at h
  exact h

theorem rounds (n : Nat) (s : State M) :
    (orbit (update C) n s).val = (s.val.1+n,orbit F n s.val.2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [orbit,advance,ih,orbit]
    rfl

/-- Exact merging on a layer lifts to equality of full certified states.
Different initial depths remain distinct at every common time. -/
theorem exact_iff (q : X → Y) (n : Nat) :
    Exact (update C) (fun s : State M => (s.val.1,q s.val.2)) n ↔ Exact F q n := by
  constructor
  · intro h x y
    have e := h ⟨(0,x),trivial⟩ ⟨(0,y),trivial⟩
    simpa only [Subtype.ext_iff,rounds,Prod.mk.injEq,true_and] using e
  · intro h s t
    rw [Subtype.ext_iff,rounds,rounds,Prod.mk.injEq,Prod.mk.injEq,Nat.add_right_cancel_iff,h]

#print axioms separate
#print axioms decomposition
#print axioms joint
#print axioms cert_iff
#print axioms rounds
#print axioms exact_iff
end UHM.ActicaOrderLoop

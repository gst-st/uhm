import ActicaLoom
import ActicaSelfTrace
import ContactLimits
import OpenContact
set_option autoImplicit false

/-! A single material operation for Actica and Autogeny. One unit is
offered per successful contact. The constructor is not passed an
evolution table, a target action, a period, or a stopping time. -/
namespace UHM.ActicaContactFormation
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open InquirySource SelfTrace ContactTransport

variable {X : Type} (L : X → X → X)
abbrev source := ActicaCountermodels.source (Loom.table L)

def applyPair (a : X) (p : X × X) : X × X := (a,Loom.eval L a p.1)

abbrev plant : AutRealObj where
  S := X × X
  P := X
  R := Nat
  O := X → X
  ev a p := some (applyPair L a p)
  prod p a n := if n = 0 then none else some (applyPair L a p)
  desc p := p.2
  sem := effect L
  Valid _ := True
  Goal p := effect L (renew L p) = effect L p
  Admissible _ _ n := 0 < n
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := X → X
  obs p := L p.2
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

theorem base : SatAll13Act (source L) ∧ SatA5_inj (source L) ∧
    ∀ x y, (source L).act (Loom.loc x) (Loom.loc y) = Loom.loc (L x y) ∧
      (plant L).prod (y,x) x 0 = none ∧ (plant L).prod (y,x) x 1 = some (x,L x y) :=
  ⟨(Loom.complete L).1,(Loom.complete L).2.1,fun _ _ => ⟨rfl,rfl,rfl⟩⟩

def certify (ok : Braid L) : SelfReproCert (plant L) where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next p _ := ⟨renew L p,rfl,trivial,(organization L).mpr ok p⟩

theorem forced (c : SelfReproCert (plant L)) (p : State (plant L)) :
    (update c p).val = renew L p.val := by
  obtain ⟨h,e,_⟩ := executes c p
  have pos : 0 < (c.witnessRes p.val : Nat) := h
  change (if c.witnessRes p.val = (0 : Nat) then none else some (renew L p.val)) =
    some (update c p).val at e
  rw [ite_eq_right (Nat.ne_of_gt pos)] at e
  exact (Option.some.inj e).symm

/-- A constraint on the whole pair, including all external probes.
No injectivity or finiteness is required for this equivalence. -/
theorem criterion : Nonempty (SelfReproCert (plant L)) ↔ Braid L := by
  refine ⟨?_,fun ok => ⟨certify L ok⟩⟩
  rintro ⟨c⟩
  apply (organization L).mp
  intro p
  rw [← forced L c ⟨p,trivial⟩]
  exact (executes c ⟨p,trivial⟩).2.2

def outcome (c : SelfReproCert (plant L)) (a b : X) (n : Nat) : X → X :=
  (plant L).obs (Nat.repeat (update c) n ⟨(a,b),trivial⟩).val

theorem trajectory (c : SelfReproCert (plant L)) (a b : X) (n : Nat) :
    (Nat.repeat (update c) n ⟨(a,b),trivial⟩).val = line L a b n := by
  induction n with
  | zero => rfl
  | succ n ih => exact (forced L c _).trans (congrArg (renew L) ih)

theorem read (c : SelfReproCert (plant L)) (a b : X) (n : Nat) :
    outcome L c a b n = L (line L a b n).2 := congrArg (plant L).obs (trajectory L c a b n)

variable {L}
theorem certified (c : SelfReproCert (plant L)) (rev : ∀ x, OpenContact.Permutes (L x)) :
    Law L := ⟨fun a => (rev a).2,fun a => (rev a).1,(criterion L).mp ⟨c⟩⟩

/-- The two production runs may use different resource witnesses. -/
theorem selection (c d : SelfReproCert (plant L)) (rev : ∀ x, OpenContact.Permutes (L x))
    (a b : X) (u : ∀ x, L a (L a x) = x) (v : ∀ x, L b (L b x) = x)
    (W : X → X) :
    Neutral L a b W ↔ ∃ n, outcome L c a b n = W ∧ outcome L d b a n = W := by
  have e : Encounter L a b := ⟨certified c rev,u,v⟩
  simp only [read,e.exhaustive W]

theorem oddTest (c d : SelfReproCert (plant L)) (rev : ∀ x, OpenContact.Permutes (L x))
    (a b : X) (u : ∀ x, L a (L a x) = x) (v : ∀ x, L b (L b x) = x) (n : Nat) :
    outcome L c a b n = outcome L d b a n ↔
      ∀ x, Nat.repeat (L b ∘ L a) (2*n+1) x = x := by
  have e : Encounter L a b := ⟨certified c rev,u,v⟩
  rw [read,read]
  exact e.meet n

/-- Two complete rows can be identified without any diagonal calls.
The rest of the system need not be the same in the two realizations. -/
theorem predicted [DecidableEq X] {M : X → X → X}
    (c : SelfReproCert (plant L)) (d : SelfReproCert (plant M))
    (rev : ∀ x, OpenContact.Permutes (L x)) (rev' : ∀ x, OpenContact.Permutes (M x))
    (a b : X) (u : ∀ x, L a (L a x) = x) (v : ∀ x, L b (L b x) = x)
    (fa : ∀ y, y ≠ a → L a y = M a y) (fb : ∀ y, y ≠ b → L b y = M b y) (n : Nat) :
    outcome L c a b n = outcome M d a b n := by
  have agree (i : X) (same : ∀ y, y ≠ i → L i y = M i y) : L i = M i := by
    funext y
    by_cases h : y = i
    · subst y
      have m := (rev' i).omission i
      exact (m.unique _).mp (by
        rintro ⟨z,hz⟩
        exact z.property ((rev i).1 ((same z.val z.property).trans hz)))
    · exact same y h
  have A := agree a fa
  have B := agree b fb
  have e : Encounter L a b := ⟨certified c rev,u,v⟩
  have f : Encounter M a b := ⟨certified d rev',by rw [← A]; exact u,by rw [← B]; exact v⟩
  rw [read,read,builds,builds]
  exact e.portable f A B (adjacent n).2

open Limits

/-- Joint countermodels. The action signature, self-transition, and
reproduction requirement agree. Cross-interactions distinguish them. -/
def System (F : Three → Three → Three) :=
  SatAll13Act (source F) ∧ SatA5_inj (source F) ∧ Nonempty (SelfReproCert (plant F)) ∧
    (∀ x, (source F).act (Loom.loc x) (Loom.loc x) = Loom.loc x) ∧
    ∀ a x, F a (F a x) = x

theorem alternative :
    System reflect ∧ System (uniform id) ∧ Clash reflect .red .blue ∧
      ¬Clash (uniform (id : Three → Three)) .red .blue := by
  obtain ⟨p,q,eq,u,v⟩ := sameDiagonal
  refine ⟨⟨(base _).1,(base _).2.1,⟨certify _ p.consistency⟩,?_,twice⟩,
    ⟨(base _).1,(base _).2.1,⟨certify _ q.consistency⟩,fun _ => rfl,fun _ _ => rfl⟩,u,v⟩
  intro x
  exact congrArg Loom.loc (congrFun eq x)

end UHM.ActicaContactFormation

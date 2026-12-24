import ActicaStockBasis
import ActicaStockFraction
import ActicaSurvivor
set_option autoImplicit false

/-! The self-application orbit and the reproduction certificate use
the same action as the trial. A one-bit phase is the organizational
observation. No material unit, port or meter enters that observation. -/
namespace UHM.StockWitness
open StockScale StockPool StockReturn StockBasis FreeLaw ExistenceLaw
open MathFoundations.Autogeny.Autopoiema

variable {X Q : Type} {d : Nat}

def signal (P : Trial X Q d) (phase : X → Bool) : Source X 1 :=
  ⟨P.act,fun x _ => (phase x).toNat⟩

def Active (P : Trial X Q d) (phase : X → Bool) : Prop :=
  Joint (lift P.act) ∧
  (∀ x n, Nat.repeat (fun a => (lift P.act).act a a) n (embed x) =
    embed (state (signal P phase) x n)) ∧
  (∀ x, phase x ≠ phase (P.act x x)) ∧
  Nonempty (SelfReproCert (Survivor.source (signal P phase) (fun _ => True)))

private theorem active (P : Trial X Q d) (phase : X → Bool)
    (flip : ∀ x, phase (P.act x x) = !(phase x)) : Active P phase := by
  obtain ⟨j,run⟩ := actual (signal P phase)
  refine ⟨j,run,?_,(Survivor.correspondence _ _).mpr ?_⟩
  · intro x
    rw [flip]
    cases phase x <;> decide
  intro x _
  refine ⟨?_,trivial⟩
  intro h
  have e : (phase x).toNat = (phase (P.act x x)).toNat := congrFun h 0
  rw [flip] at e
  revert e
  cases phase x <;> decide

def idle : Trial Bool Nat 1 :=
  ⟨fun _ x => !x,fun _ _ _ _ => 0,fun _ _ _ => 0⟩

def gauge (x : Bool) (_ : Fin 1) : Nat := x.toNat + 1

/-- Even every finite prefix is payable here. The meter changes
from one to two without an incoming transfer. -/
theorem falseGauge : Active idle id ∧ Solvent idle false (gauge false) ∧
    ¬ Local idle gauge := by
  refine ⟨active _ _ (fun _ => rfl),?_,?_⟩
  · intro w a i
    have none (x : Bool) : spent idle w x i = 0 := by
      induction w generalizing x with
      | nil => rfl
      | cons a w ih =>
        change 0 + spent idle w (!x) i = 0
        rw [ih]
    rw [none]
    exact ⟨_,(Nat.zero_add _).symm⟩
  intro h
  have e : 0 + 2 = 1 + 0 := (h false false 0).2
  contradiction

def oneWay : Trial Bool Nat 2 where
  act _ x := !x
  send _ _ i j := if i = 0 ∧ j = 1 then 1 else 0
  loss _ _ _ := 0

/-- A repeated one-way transfer contradicts even the balance
equalities alone, independently of the initial stock. -/
theorem noLedger : Active oneWay id ∧
    (¬ ∃ V : Bool → Fin 2 → Nat, ∀ x i,
      debit oneWay x x i + V (oneWay.act x x) i = V x i + credit oneWay x x i) ∧
    ¬ ∃ V, Local oneWay V := by
  have bad : ¬ ∃ V : Bool → Fin 2 → Nat, ∀ x i,
      debit oneWay x x i + V (oneWay.act x x) i = V x i + credit oneWay x x i := by
    rintro ⟨V,h⟩
    have a : 1 + V true 0 = V false 0 + 0 := h false 0
    have b : 1 + V false 0 = V true 0 + 0 := h true 0
    omega
  exact ⟨active _ _ (fun _ => rfl),bad,fun ⟨V,h⟩ => bad ⟨V,fun x i => (h x x i).2⟩⟩

section Shuttle
variable [Zero Q]

def position (q : Q) (x : Bool) (i : Fin 2) : Q :=
  if i.val = x.toNat then q else 0

def shuttle (q : Q) : Trial Bool Q 2 where
  act _ x := !x
  send _ x i j := if j.val = (!x).toNat then position q x i else 0
  loss _ _ _ := 0

variable [Add Q]

private theorem sums (s : Scale Q) (q : Q) (a x : Bool) :
    debit (shuttle q) a x = position q x ∧
    credit (shuttle q) a x = position q (!x) := by
  have two (f : Fin 2 → Q) : total f = f 0 + f 1 := by
    change f 0 + (f 1 + 0) = _
    rw [s.rightEmpty]
  constructor <;> funext i <;> revert i <;>
    simp only [Fin.forall_fin_succ,Fin.forall_fin_zero] <;> cases x <;>
    simp [debit,credit,two,shuttle,position,s.rightEmpty,s.empty]

/-- Every port pays its whole stock before any receipt. The phase and
the route can both be recovered from the two stock readings. -/
def Exchange (q : Q) : Prop :=
  Active (shuttle q) id ∧
  position q false 0 = q ∧ position q false 1 = 0 ∧
  (∀ a x i, (shuttle q).loss a x i = 0) ∧
  Local (shuttle q) (position q) ∧
  Solvent (shuttle q) false (position q false) ∧
  Returnable (shuttle q) false ∧
  (∀ x, position q x ≠ position q (!x)) ∧
  ∀ a b x y, position q x = position q y → (shuttle q).send a x = (shuttle q).send b y

theorem exchange (s : Scale Q) {q : Q} (p : q ≠ 0) : Exchange q := by
  have diff (x : Bool) : position q x ≠ position q (!x) := by
    intro e
    cases x
    · exact p (congrFun e 0)
    exact p (congrFun e 1)
  have paid : Local (shuttle q) (position q) := by
    intro a x i
    obtain ⟨out,inc⟩ := sums s q a x
    rw [out,inc]
    exact ⟨s.refl _,rfl⟩
  refine ⟨active _ _ (fun _ => rfl),rfl,rfl,fun _ _ _ => rfl,paid,?_,?_,diff,?_⟩
  · intro w a i
    rw [← accumulated _ s paid false w i]
    exact s.add (s.refl _) (paid a _ i).1
  · intro x
    cases x
    · exact ⟨[],rfl⟩
    exact ⟨[true],rfl⟩
  intro a b x y eq
  cases x <;> cases y
  · rfl
  · exact False.elim (diff false eq)
  · exact False.elim (diff true eq)
  · rfl

theorem fractional : ArbitrarilyFine Fraction ∧ ¬ Discrete Fraction ∧
    ∀ q : Fraction, q ≠ 0 → Exchange q :=
  ⟨fractionFine,fractionScale.fine_excludes_discrete fractionFine,
    fun _ => exchange fractionScale⟩

end Shuttle

/-- The first pair alternates. The second pair exchanges one unit in
each direction if the hidden bit is set. -/
def circulation : Trial (Bool × Bool) Nat 4 where
  act _ x := (!x.1,x.2)
  send _ x i j :=
    if i.val = x.1.toNat ∧ j.val = (!x.1).toNat then 1
    else if x.2 ∧ ((i = 2 ∧ j = 3) ∨ (i = 3 ∧ j = 2)) then 1
    else 0
  loss _ _ _ := 0

def inventory (x : Bool × Bool) (i : Fin 4) : Nat :=
  if i.val = x.1.toNat ∨ 2 ≤ i.val then 1 else 0

def material : Source (Bool × Bool) 4 := ⟨circulation.act,inventory⟩

private theorem circulationPaid : Local circulation inventory := by
  have check : ∀ p b (i : Fin 4),
      debit circulation (p,b) (p,b) i ≤ inventory (p,b) i ∧
      debit circulation (p,b) (p,b) i + inventory (!p,b) i =
        inventory (p,b) i + credit circulation (p,b) (p,b) i := by decide
  rintro _ ⟨p,b⟩ i
  exact ⟨Nat.exists_eq_add_of_le (check p b i).1,(check p b i).2⟩

/-- Even all future stock readings miss the extra circulation. The
port flow itself is observable by a separate transfer detector. -/
theorem hiddenRoute : Active circulation Prod.fst ∧ Local circulation inventory ∧
    (∀ x, inventory x ≠ inventory (circulation.act x x)) ∧
    ∃ x y, inventory x = inventory y ∧
      (∀ n, stock material x n = stock material y n) ∧
      circulation.send x x ≠ circulation.send y y := by
  have same (p b c : Bool) (n : Nat) :
      stock material (p,b) n = stock material (p,c) n := by
    induction n generalizing p with
    | zero => rfl
    | succ n ih =>
      unfold stock
      rw [Nat.add_comm n 1,shift,shift]
      exact ih (!p)
  refine ⟨active _ _ (fun _ => rfl),circulationPaid,?_,
    (false,false),(false,true),rfl,same _ _ _,?_⟩
  · rintro ⟨p,b⟩ eq
    have e := congrFun eq 0
    cases p <;> contradiction
  intro h
  have e : (0 : Nat) = 1 := congrFun (congrFun h 2) 3
  contradiction

/-- A single apparatus with the portion supplied by the initial preparation.
The portion is carried through every step and never read from the acting input. -/
abbrev Preparation := Bool × {q : Fraction // q ≠ 0}

def variableShuttle : Trial Preparation Fraction 2 where
  act _ x := (!x.1,x.2)
  send _ x := (shuttle x.2.val).send x.1 x.1
  loss _ _ _ := 0

def contents (x : Preparation) := position x.2.val x.1

/-- Two preparations are mutually reachable exactly when they
carry the same amount. No word changes the sector. -/
theorem reachable_iff (x y : Preparation) :
    (∃ w, MathFoundations.Autogeny.ActionObservation.run (lab variableShuttle) w x = y)
      ↔ x.2 = y.2 := by
  constructor
  · rintro ⟨w,rfl⟩
    induction w generalizing x with
    | nil => rfl
    | cons a w ih => exact ih (variableShuttle.act a x)
  rcases x with ⟨p,q⟩
  rcases y with ⟨r,t⟩
  intro eq
  change q = t at eq
  subst t
  cases p <;> cases r
  · exact ⟨[],rfl⟩
  · exact ⟨[(false,q)],rfl⟩
  · exact ⟨[(true,q)],rfl⟩
  · exact ⟨[],rfl⟩

theorem fullScale : Active variableShuttle Prod.fst ∧
    Local variableShuttle contents ∧
    (∀ x, Solvent variableShuttle x (contents x)) ∧
    (∀ x, contents x ≠ contents (variableShuttle.act x x)) ∧
    (∀ a b x y, contents x = contents y →
      variableShuttle.send a x = variableShuttle.send b y) ∧
    ∀ q : Fraction, q ≠ 0 → ∃ x,
      contents x 0 = q ∧ contents x 1 = 0 ∧ variableShuttle.send x x 0 1 = q := by
  have paid : Local variableShuttle contents := by
    rintro _ ⟨p,q⟩ i
    obtain ⟨e,h⟩ := sums fractionScale q.val p p
    change Fits (debit (shuttle q.val) p p i) (position q.val p i) ∧
      debit (shuttle q.val) p p i + position q.val (!p) i =
        position q.val p i + credit (shuttle q.val) p p i
    rw [e,h]
    exact ⟨fractionScale.refl _,rfl⟩
  refine ⟨active _ _ (fun _ => rfl),paid,?_,?_,?_,?_⟩
  · intro x w a i
    rw [← accumulated _ fractionScale paid x w i]
    exact fractionScale.add (fractionScale.refl _) (paid a _ i).1
  · rintro ⟨p,q⟩ eq
    cases p
    · exact q.property (congrFun eq 0)
    exact q.property (congrFun eq 1)
  · rintro _ _ ⟨p,q⟩ ⟨r,t⟩ eq
    cases p <;> cases r
    · have e : q.val = t.val := congrFun eq 0
      cases Subtype.ext e
      rfl
    · exact False.elim (q.property (congrFun eq 0))
    · exact False.elim (q.property (congrFun eq 1))
    · have e : q.val = t.val := congrFun eq 1
      cases Subtype.ext e
      rfl
  intro q p
  exact ⟨(false,⟨q,p⟩),rfl,rfl,rfl⟩

end UHM.StockWitness

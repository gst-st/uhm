import ActicaReport
import ActicaNeutral
set_option autoImplicit false

namespace UHM.Occasion

/-- A detector G need not resolve the individual alternatives. Every
decidable completion above H must trigger it iff no consistent partial
record above H can block its whole support at once. -/
theorem detector {E : Type} {S : Site E} [DecidableRel S.before] [DecidableRel S.clash]
    (xs : List E) (full : ∀ x, x ∈ xs) (H G : E → Prop) :
    (∀ K, Maximal S K → Included H K → Nonempty (DecidablePred K) → ∃ e, G e ∧ K e) ↔
    (∀ A, Configuration S A → Included H A → Nonempty (DecidablePred A) →
      ∃ e, G e ∧ polar S A e) := by
  constructor
  · rintro must A cfg sub ⟨d⟩
    obtain ⟨K,m,inc,dec⟩ := extend xs full cfg
    obtain ⟨x,g,k⟩ := must K m (fun y h => inc _ (sub y h)) dec
    exact ⟨x,g,compatible m.1 k k,fun _ _ a => compatible m.1 k (inc _ a)⟩
  intro pending K m sub dec
  have hit := pending K m.1 sub dec
  rwa [fixed_iff.mpr m] at hit

end UHM.Occasion

namespace UHM.Neutral
open PairWord Letter Cell Occasion
open OperationalNetwork.ActionCharge
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

/-- Two possible orientations of one contact. No order between them. -/
abbrev turns : Site Bool where
  before := Eq
  clash := Ne
  refl _ := rfl
  trans := Eq.trans
  antisymm := fun h _ => h
  symm := Ne.symm

def turn (i : Bool) : Letter × Letter := if i then (a,b) else (b,a)

theorem alternatives (u : Mask Bool) :
    Maximal turns (read u) ↔ u false ≠ u true := by
  let xs := [false,true]
  have full : ∀ x, x ∈ xs := by intro x; cases x <;> simp [xs]
  rw [← realized turns xs full]
  have bit (x : Bool) : probe turns xs u x = !(u (!x)) := by
    cases x <;> simp [probe,ban,xs]
  constructor
  · intro eq same
    have q := (congrFun eq false).symm.trans (bit false)
    change u false = (!u true) at q
    rw [same] at q
    exact (show ∀ b : Bool, b ≠ !b by decide) (u true) q
  intro diff
  funext x
  rw [bit]
  have neg : ∀ i j : Bool, i ≠ j → (!j) = i := by decide
  cases x with
  | false => exact neg _ _ diff
  | true => exact neg _ _ (Ne.symm diff)

/-- Each maximal orientation report gives the very same unordered
output under a separately calibrated response. Neither wire has a
compulsory mark. The empty report still satisfies consistency. -/
theorem split {F : Cell → Cell} (sym : Sym F) (inj : Function.Injective F)
    (hit : F ab = vv) :
    Configuration turns (fun _ => False) ∧
    (∀ u : Mask Bool, Maximal turns (read u) →
      ∃ x, read u x ∧ readout (turn x).1 (turn x).2 = F vv) ∧
    (∀ x, ∃ u : Mask Bool, Maximal turns (read u) ∧ ¬ read u x) := by
  refine ⟨empty _,?_,?_⟩
  · intro u m
    have d := (alternatives u).mp m
    rw [predict sym inj hit]
    cases h : u false with
    | true => exact ⟨false,h,rfl⟩
    | false =>
      have yes : u true = true := (show ∀ b : Bool, false ≠ b → b = true by decide) _ (h ▸ d)
      exact ⟨true,yes,rfl⟩
  intro x
  refine ⟨fun y => y != x,(alternatives _).mpr ?_,?_⟩
  · cases x <;> decide
  · unfold Occasion.read
    cases x <;> decide

theorem signed : Keeps pair 1 (-1) := by intro x; cases x <;> rfl

/-- Use the same table and organization in the two foundational
interfaces. The resource witness belongs to the certificate. -/
theorem contact :
    let R := Rooted.rooted pair vv
    let M := Rooted.realization pair (meter 1 (-1))
    let c := Rooted.certificate pair (meter 1 (-1)) signed
    SatAll13Act R ∧ SatA5_inj R ∧
    R.act (Loom.loc vv) (Loom.loc vv) = Loom.loc ab ∧
    M.prod vv (M.desc vv) 0 = none ∧ c.witnessRes vv = 1 ∧
    M.prod vv (M.desc vv) (c.witnessRes vv) = some ab ∧
    (update c (⟨vv,trivial⟩ : State M)).val = ab ∧
    M.sem vv = M.sem ab ∧ M.sem va ≠ M.sem vb := by
  exact ⟨(Rooted.axioms pair vv).1,(Rooted.axioms pair vv).2.1,
    Rooted.closed pair vv vv,rfl,rfl,congrArg some (Start.direct_step pair vv),
    (Rooted.same pair vv (meter 1 (-1)) signed 1).1,rfl,by decide⟩

/-- The ordered record may exchange the two wires or realize any
ordering of the calibrated unordered output. -/
def edges (F : Cell → Cell) : Table Letter :=
  fun x y => x.swap = y ∨ F (readout x.1 x.2) = readout y.1 y.2

private theorem local_sum (x y : Letter) :
    bal [x,y] = meter 1 (-1) (readout x y) := by
  cases x <;> cases y <;> rfl

theorem lift_words {F : Cell → Cell} (sym : Sym F) (inj : Function.Injective F)
    (hit : F ab = vv) (one : F va = va) (two : F aa = aa) (u w : Word) :
    History (edges F) u w ↔ u.length = w.length ∧ bal u = bal w := by
  have eq := (calibrate sym inj).mpr ⟨hit,one,two⟩
  subst F
  rw [← reachIff]
  constructor
  · intro p
    apply p.transfer
    intro x y z t recd
    rcases recd with h|h
    · cases h
      exact .pair (.swap _ _)
    apply (reachIff _ _).mpr
    refine ⟨rfl,?_⟩
    rw [local_sum,local_sum]
    exact (signed _).symm.trans (congrArg (meter 1 (-1)) h)
  intro p
  apply p.transfer
  intro x y z t recd
  cases recd with
  | swap => exact .pair (.inl rfl)
  | birth | erase => exact .pair (.inr rfl)

end UHM.Neutral

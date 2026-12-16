import ActicaFibre
import ActicaTranslation
import ActicaCore
import ActicaContrast
import ObservableMetric
set_option autoImplicit false

/-! Observable premises on a sector of Actica. Also realize every such
regular command table using a single self-evaluation probe. This is
separate from the arbitrary command/state experiment with resets. -/
namespace UHM.ActicaPolarity
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork OperationalNetwork.Actica OperationalNetwork.WordResponse
open UHM.ActicaSelection UHM.EndogenousActions UHM.InformationLaws

variable {A I O X : Type} {S : Actica13Sig} {r : O → S.C.Obj → Bool}

def Chains (B : Sector S r A) :=
  ∀ a b x, Equivalent (contexts S r) (S.act (S.act (B.rep a) (B.rep b)) (B.rep x))
    (S.act (B.rep a) (S.act (B.rep b) (B.rep x)))

theorem chainIff (B : Sector S r A) : Chains B ↔
    ∀ a b x, B.op (B.op a b) x = B.op a (B.op b x) := by
  have l (a b x) := representative B (B.records a b) (equivalent_refl _ (B.rep x))
  have t (a b x) := representative B (equivalent_refl _ (B.rep a)) (B.records b x)
  constructor
  · intro h a b x
    exact B.distinct _ _ (equivalent_trans _ (equivalent_symm _ (l a b x))
      (equivalent_trans _ (h a b x) (t a b x)))
  intro h a b x
  have q := l a b x
  rw [h] at q
  exact equivalent_trans _ q (equivalent_symm _ (t a b x))

/-- One preparation-preserving command suffices. A second neutral
law and a return path are consequences, not fields of the source. -/
def arena [DecidableEq A] (B : Sector S r A) (sat : SatAll13Act S)
    (c : Census A) (faith : Reflects B) (chains : Chains B) (e : A)
    (silent : ∀ x, Equivalent (contexts S r) (S.act (B.rep e) (B.rep x)) (B.rep x)) :
    Arena A :=
  let f := (faithfulIff B sat).mp faith
  let l := fun x => (identityTest B e x).mpr (silent x)
  let h := (chainIff B).mp chains
  { names := c.states, full := c.all, e := e, mul := B.op, assoc := h, left := l
    right := fun x => f _ _ e (by rw [h,l])
    access := fun x => EndogenousActions.onto c (fun a => B.op a x)
      (fun a b eq => f a b x eq) e }

variable [DecidableEq A] (G : Arena A)

theorem idempotent (x : A) (eq : G.mul x x = x) : x = G.e :=
  G.sameRight (eq.trans (G.left x).symm)

theorem incompatible (law : FreeLayer.Laws G.mul) : False := by
  obtain ⟨x,y,d⟩ := law.many
  exact d ((idempotent G x (law.self x)).trans (idempotent G y (law.self y)).symm)

open UHM.ActicaRealization (table realized)
open UHM.ActicaCountermodels (source)
abbrev Model := source (table G.mul)

def selfRead (_ : Unit) (x : (Model G).C.Obj) :=
  decide ((Model G).act x x = x)

theorem identityRead (x : A) :
    selfRead G () (0,some x) = true ↔ x = G.e := by
  change decide ((0,some (G.mul x x)) = ((0,some x) : Nat × Option A)) = true ↔ _
  simp only [decide_eq_true_iff,Prod.mk.injEq,Option.some.injEq,true_and]
  exact ⟨idempotent G x,fun h => by rw [h,G.left]⟩

def sector : Sector (Model G) (selfRead G) A where
  rep x := (0,some x)
  op := G.mul
  distinct x y eq := by
    have h := equivalent_step (contexts (Model G) (selfRead G)) eq (.inl (0,some (G.rev x)))
    have t : selfRead G () (0,some (G.mul (G.rev x) x)) =
        selfRead G () (0,some (G.mul (G.rev x) y)) := h _ (.seed ())
    exact G.sameLeft ((G.undo x).trans ((identityRead G _).mp
      (t.symm.trans ((identityRead G _).mpr (G.undo x)))).symm)
  records _ _ := equivalent_refl _ _

theorem realizes :
    SatAll13Act (Model G) ∧ Reflects (sector G) ∧ Chains (sector G) ∧
    (∀ x, Equivalent (contexts (Model G) (selfRead G))
      ((Model G).act ((sector G).rep G.e) ((sector G).rep x)) ((sector G).rep x)) ∧
    (∀ x, (Model G).IsA ((Model G).ρ ((sector G).rep x))) := by
  have sat := (realized G.mul).1
  exact ⟨sat,(faithfulIff _ sat).mpr (fun _ _ _ eq => G.sameRight eq),
    (chainIff _).mpr G.assoc,fun x => (identityTest _ _ _).mp (G.left x),
    (realized G.mul).2.2.1⟩

/-- The refusal table is not multiplied as a command group. A projection
onto its explicitly completed translations is a test on the proposed lift. -/
def completed [DecidableEq X] {m : X → X → X} (c : Census X) (law : FreeLayer.Laws m)
    (p : A → Option X) (onto : ∀ i, ∃ x, p x = i)
    (projects : ∀ a x, p (G.mul a x) = ActicaTranslation.add m (p a) (p x))
    (loss : ∃ a, a ≠ G.e ∧ p a = p G.e) : View G (Option X) where
  atPort := p
  onto := onto
  stable a x y h := by rw [projects,projects,h]
  twice a x := by rw [projects,projects,ActicaTranslation.undo c law]
  hidden := loss
  visible := by
    have e := projects G.e G.e
    rw [G.left,ActicaTranslation.self] at e
    obtain ⟨x,_,_⟩ := law.many
    obtain ⟨a,h⟩ := onto (some x)
    exact ⟨a,by rw [h,e]; exact Option.some_ne_none _⟩

/-- Even with the full closure, a designated command may erase a
distinction that the actual fixed-point probes detect. -/
def erase (_ : Unit) (_ : Bool) := false
theorem irreversible :
    SatAll13Act (ActicaFibre.S erase) ∧
    ¬ Equivalent (ActicaFibre.full erase) (ActicaFibre.point 0 true) (ActicaFibre.point 0 false) ∧
    ∀ u, run (ActicaFibre.full erase) (ActicaFibre.command () :: u) (ActicaFibre.point 0 true) =
      run (ActicaFibre.full erase) (ActicaFibre.command () :: u) (ActicaFibre.point 0 false) :=
  ⟨ActicaFibre.realized _,fun h => Ne.symm Bool.false_ne_true ((ActicaFibre.equivalent _ _ _ _ _).mp h),
    fun _ => rfl⟩

/-- The test uses the same self-probe before and after two real evaluations. -/
def repeatRead (K : Arena A) (a : A) :=
  let S := Model K
  let u := S.eval (S.ρ ((sector K).rep a))
  selfRead K () (u.obj (u.obj ((sector K).rep K.e)))

theorem repeatIff (a : A) : repeatRead G a = true ↔ G.mul a a = G.e := by
  change selfRead G () (0,some (G.mul a (G.mul a G.e))) = true ↔ _
  rw [G.right,identityRead]

open Witness (good bad)
theorem separation (F : Pairing.Frame Witness.V) (D : Pairing.Frame Witness.U) :
    SatAll13Act (Model Witness.G) ∧ SatAll13Act (Model Witness.H) ∧
    (∀ w x, Witness.V.atPort (Witness.execute Witness.G w x) =
      Witness.U.atPort (Witness.execute Witness.H w x)) ∧
    repeatRead Witness.G EchoGroup.ix ≠ true ∧ repeatRead Witness.H EchoGroup.ix = true ∧
    (good.menu F).Local ∧ ¬ (bad.menu D).Local := by
  obtain ⟨_,second,ne⟩ := Witness.different
  refine ⟨(realizes _).1,(realizes _).1,fun w x => Witness.sameFuture w x x rfl,
    ?_,(repeatIff _ _).mpr second,Witness.controls F D⟩
  exact fun h => ne (((repeatIff _ _).mp h).trans second.symm)

open UHM.ObservableMetric.Devices
variable [DecidableEq I] {G : Arena A} {V : View G I}
theorem observers (P : Pairing V) (F : Pairing.Frame V) (lost : Missing G)
    (order : ∃ a b, G.mul a b ≠ G.mul b a)
    {v w : I → Int} {i j : I} (p : 0 < v i) (q : 0 < w j) :
    let l := instrument (P.menu F) v i
    let t := instrument (P.menu F) w j
    AtScale l.read t.read (w j) (v i) ∧
    Growth l.read steps 3 ∧ Growth l.read (ball l.read) 3 ∧
    Growth t.read steps 3 ∧ Growth t.read (ball t.read) 3 ∧
    ∀ x y, Equivalent l.system (run l.system x l.startAt) (run l.system y l.startAt) ↔
      Equivalent t.system (run t.system x t.startAt) (run t.system y t.startAt) := by
  have h := P.twoRecords.mpr lost
  let s := (P.connected F h).source
  exact shared s G.names G.full (((P.menu F).wiring.cubicIff s.bench G.names G.full).mp
    ((P.growthIffOrder F h).mpr order)) p q

#print axioms arena
#print axioms realizes
#print axioms completed
#print axioms irreversible
#print axioms separation
#print axioms observers
end UHM.ActicaPolarity

import ActicaOrbit
import ContactDegree
import ContactBlocks
set_option autoImplicit false

/-! A child receives two named programs. The description omits which
one ran first. Production has no access to the parent or to its choice
of a resource beyond checking availability of a write. -/
namespace UHM.ActicaContactScale
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ContactTransport ContactScale OrbitImage OrbitSupport
variable {X : Type} {L : X → X → X} {a b : X}

abbrev Programs (X : Type) := (X → X) × (X → X)

def result (p : Programs X) (rev : Bool) :=
  if rev then p.2 ∘ p.1 else p.1 ∘ p.2

abbrev archive (ok : Programs X → Prop) : AutRealObj where
  S := Programs X × Bool
  P := Programs X
  R := Nat
  O := X → X
  ev p _ := some (p,false)
  prod _ p n := if n = 0 then none else some (p,false)
  desc := Prod.fst
  sem s := result s.1 s.2
  Valid s := ok s.1
  Goal s := s.2 = false
  Admissible _ _ n := 0 < n
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Programs X
  obs := Prod.fst
  baseTier := .linAct
  grade n := 0 < n
  grade_mono h hm := Nat.le_trans hm h

/-- A different decoder cannot restore information erased from the
description. Only the supplied maps and their fixed slots survive. -/
theorem lossless (ok : Programs X → Prop) :
    (∃ read : Programs X → X → X, ∀ p, ok p → ∀ rev, read p = result p rev) ↔
      ∀ p, ok p → Comm p.1 p.2 := by
  constructor
  · rintro ⟨read,h⟩ p v x
    exact congrFun ((h p v false).symm.trans (h p v true)) x
  · exact fun h => ⟨fun p => p.1 ∘ p.2,fun p v rev => by
      cases rev
      · rfl
      · exact funext (h p v)⟩

/-- For a fixed offending pair even a decoder tailored to that pair
needs distinct records. Conversely two messages always suffice. -/
theorem oneBit (p : Programs X) (bad : ¬ Comm p.1 p.2) :
    (∀ (Y : Type) (code : Bool → Y) (read : Y → X → X),
      (∀ r, read (code r) = result p r) → Function.Injective code) ∧
      ∃ read : Bool → X → X, ∀ r, read r = result p r := by
  refine ⟨?_,result p,fun _ => rfl⟩
  intro Y code read exactRead
  have sep : code false ≠ code true := by
    intro eq
    have agree := (exactRead false).symm.trans ((congrArg read eq).trans (exactRead true))
    exact bad (fun x => congrFun agree x)
  intro u v eq
  cases u <;> cases v
  · rfl
  · exact False.elim (sep eq)
  · exact False.elim (sep eq.symm)
  · rfl

theorem archiveTest (ok : Programs X → Prop) :
    Nonempty (SelfReproCert (archive ok)) ↔ ∀ p, ok p → Comm p.1 p.2 := by
  constructor
  · rintro ⟨c⟩ p v
    let s := (p,true)
    have cost : 0 < c.witnessRes s := c.admissible s v
    obtain ⟨y,e,_,eq⟩ := c.defined_next s v
    change (if (c.witnessRes s : Nat) = 0 then none else some (p,false)) = some y at e
    rw [ite_eq_right (Nat.ne_of_gt cost)] at e
    cases Option.some.inj e
    exact fun x => congrFun eq x
  · intro h
    refine ⟨⟨fun _ => 1,fun _ _ => Nat.zero_lt_one,?_⟩⟩
    rintro ⟨p,r⟩ v
    refine ⟨(p,false),rfl,v,?_⟩
    cases r
    · rfl
    · exact funext (h p v)

def sample (L : X → X → X) (a b : X) : Programs X :=
  (effect L (a,a),effect L (a,b))

def Test (L : X → X → X) (a b : X) :=
  Nonempty (SelfReproCert (archive (fun p => p = sample L a b)))

def Scale (L : X → X → X) (n : Nat) :=
  Nonempty (SelfReproCert (archive (fun p => Block L n p.1 ∧ Block L n p.2)))

theorem localTest : Test L a b ↔ Swap L (a,a) (a,b) := by
  unfold Test
  rw [archiveTest]
  exact ⟨fun h => h _ rfl,by rintro h _ rfl; exact h⟩

theorem globalTest (n : Nat) : Scale L n ↔ Free L n := by
  unfold Scale
  rw [archiveTest]
  exact ⟨fun h f g p q => h (f,g) ⟨p,q⟩,fun h _ w => h w.1 w.2⟩

theorem prediction (law : Law L) (mov : Active L) (order : OrderEffect L)
    (birth : Origin L a b) (pass : Test L a b) (n : Nat) : Scale L n ↔ 2 ∣ n := by
  have h := (allOrders law mov birth).mp (localTest.mp pass)
  exact (globalTest n).trans (parity (fun s => ⟨law.cancel s,law.onto s⟩) order h n)

/-- The certificate at a new temporal resolution can be decided by
the least positive resolution, if such a resolution exists. -/
theorem spectrum (rev : Rows L) {m : Nat} (pos : 0 < m) (first : Scale L m)
    (smaller : ∀ k, 0 < k → k < m → ¬ Scale L k) (n : Nat) :
    Scale L n ↔ m ∣ n :=
  (globalTest n).trans (ContactScale.spectrum rev pos ((globalTest m).mp first)
    (fun k h lt ok => smaller k h lt ((globalTest k).mpr ok)) n)

/-- A single contact cannot leave the second response unchanged when
these two actors produce all responses and some order is detectable. -/
theorem firstChange (law : Law L) (origin : Origin L a b) (order : OrderEffect L) :
    L (L a b) ≠ L b := by
  intro same
  have ab : L b ∘ L a = L a ∘ L b := by
    funext x
    exact (congrFun same (L a x)).symm.trans (law.moves a b x)
  let Q := fun f : X → X => f = L a ∨ f = L b
  have commute (f g : X → X) (u : Q f) (v : Q g) : f ∘ g = g ∘ f := by
    rcases u with rfl|rfl <;> rcases v with rfl|rfl
    · rfl
    · exact ab.symm
    · exact ab
    · rfl
  have all (s : X) : Q (L s) := by
    apply onRows origin Q (.inl rfl) (.inr rfl)
    intro u v p q
    have e := (law.unique u v (L v)).mp (fun x => congrFun (commute _ _ q p) x)
    rwa [← e]
  obtain ⟨s,t,clash⟩ := order
  exact clash (commute _ _ (all t) (all s))

/-- Read the changed participant, without looking at its address.
The carrier itself need not have returned. -/
theorem rowTest (law : Law L) : Test L a b ↔ L (L a (L a b)) = L b := by
  rw [localTest]
  have transported (x : X) :
      L (L a (L a b)) (L a (L a x)) = L a (L a (L b x)) := by
    rw [law.moves,law.moves]
  constructor
  · intro h
    funext x
    obtain ⟨y,rfl⟩ := law.onto a x
    obtain ⟨z,rfl⟩ := law.onto a y
    obtain ⟨t,rfl⟩ := law.onto a z
    exact (transported (L a t)).trans (h t)
  · intro h x
    exact (transported (L a x)).symm.trans (congrFun h (L a (L a (L a x))))

variable [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
include xs full

/-- Keep the earlier Autogeny test on joint readings. The new
right-hand side requires neither a graph nor a generator test. -/
theorem degree (ne : a ≠ b) (mov : Active L) (order : OrderEffect L)
    (record : Nonempty (SelfReproCert (ActicaOrbit.record L))) :
    Ring L a b ↔ Origin L a b ∧ NoClock L ∧ Test L a b := by
  have law := lawOfReturn xs full ((ActicaOrbit.transition xs full mov order).mp record)
  have rev : Rows L := fun s => ⟨law.cancel s,law.onto s⟩
  rw [clockTest xs full rev,localTest,characterize xs full law mov order ne]

/-- The earliest possible nontrivial response return can be measured
on a single participant. No assumption about the archive hardware enters. -/
theorem earliest (ne : a ≠ b) (mov : Active L) (order : OrderEffect L)
    (record : Nonempty (SelfReproCert (ActicaOrbit.record L))) :
    Ring L a b ↔ Origin L a b ∧ Align L ∧ L (L a b) ≠ L b ∧ L (L a (L a b)) = L b := by
  have law := lawOfReturn xs full ((ActicaOrbit.transition xs full mov order).mp record)
  rw [characterize xs full law mov order ne, ← localTest, rowTest law]
  exact ⟨fun ⟨o,m,t⟩ => ⟨o,m,firstChange law o order,t⟩, fun ⟨o,m,_,t⟩ => ⟨o,m,t⟩⟩

/-- Starting with reproducible contacts and reversible individual
actions, even reachability and an order effect can be derived. -/
theorem source (ne : a ≠ b) (rev : Rows L)
    (plant : Nonempty (SelfReproCert (ActicaContactFormation.plant L))) :
    (Origin L a b ∧ NoClock L ∧ Test L a b) ↔
      (ActicaOrbit.Observable L a b ∧ Ring L a b ∧ ∀ n, Scale L n ↔ 2 ∣ n) := by
  have law : Law L := ⟨fun t => (rev t).2,fun t => (rev t).1,
    (ActicaContactFormation.criterion L).mp plant⟩
  constructor
  · rintro ⟨birth,clean,pass⟩
    have sync := (clockTest xs full rev).mp clean
    have gen := derived xs full law birth sync (localTest.mp pass)
    have obs := (ActicaOrbit.entrance xs full ne).mpr gen
    obtain ⟨mov,order,c,conn,thin⟩ := obs
    exact ⟨⟨mov,order,c,conn,thin⟩,twoOfThin law gen.1 ne conn thin,
      prediction law mov order birth pass⟩
  · rintro ⟨obs,_,_⟩
    have gen := (ActicaOrbit.entrance xs full ne).mp obs
    obtain ⟨birth,sync,test⟩ := recover gen.1 gen.2
    exact ⟨birth,constant sync,localTest.mpr test⟩

end UHM.ActicaContactScale

import ActicaEffectSource
import ActicaCarrier
import PairAmbiguity

/-! From renewal of the finite repertoire to sign rigidity.
The organizational invariant is a separate mode bit, independent
of the switch. Identification is not demanded of the update. -/
set_option autoImplicit false
namespace UHM.ActicaEffectPair
open ActicaEffectSource ActicaEffect ActicaCarrier
open OperationalNetwork.Bell
open EffectRetention

variable {k : Nat}

/-- Reproduction may change the switch but preserves an independent
mode. The full set of intervention commands remains available. -/
def device (L : Law k) (F : BitVec k → BitVec k) : Cell (Label k) Bool where
  table := L.horizontal
  move p := (F p.1,p.2)
  org := Prod.snd
  keeps _ := rfl

variable (L : Law k) (F : BitVec k → BitVec k)

theorem physical (i : BitVec k) (x : Label k) :
    (device L F).view ((device L F).fire (0,false,i,false) ((device L F).seed x)) =
      L.apparatus.step i x := rfl

/-- This records the unordered outputs as the relation of possible
presentations, so neither chronological order is available as a tag. -/
def outputs (a b : Label k) (i : BitVec k) : Label k → Label k → Prop :=
  fun u v => PairAmbiguity.Compatible L.apparatus a b u v i

theorem equal (a b : Label k) (i j : BitVec k) :
    outputs L a b i = outputs L a b j ↔
    PairAmbiguity.Compatible L.apparatus a b
      (L.apparatus.step i a) (L.apparatus.step i b) j := by
  constructor
  · intro h
    have self : outputs L a b i (L.apparatus.step i a) (L.apparatus.step i b) :=
      .inl ⟨rfl,rfl⟩
    rw [h] at self
    exact self
  · intro h
    funext u v
    apply propext
    unfold outputs PairAmbiguity.Compatible
    rcases h with direct|rev
    · rw [direct.1,direct.2]
    · rw [rev.1,rev.2]
      exact or_comm.trans (or_congr and_comm and_comm)

/-- The known preparations are held fixed separately for each trial.
The mode is carried explicitly, and cannot resolve two commands tested
in the same mode. -/
def Closed :=
  let V := device L F
  ∀ a b, Complete V.cert V.fire
    (fun s => ((V.view s).2, outputs L a b (V.view s).1))

theorem criterion : Closed L F ↔
    ∀ i j, (∃ a b, PairAmbiguity.Conflict L.apparatus a b i j) → F i = F j := by
  constructor
  · rintro ok i j ⟨a,b,_,h⟩
    let q := fun p : Label k => (p.2,outputs L a b p.1)
    have eq := ((device L F).criterion q).mp (ok a b) (i,false) (j,false)
      (Prod.ext rfl ((equal L a b i j).mpr h))
    exact congrArg Prod.fst eq
  · intro h a b
    apply ((device L F).criterion (fun p => (p.2, outputs L a b p.1))).mpr
    rintro ⟨i,u⟩ ⟨j,v⟩ eq
    have tags : outputs L a b i = outputs L a b j := congrArg Prod.snd eq
    refine Prod.ext ?_ (congrArg Prod.fst eq)
    by_cases ne : i = j
    · exact congrArg F ne
    · exact h i j ⟨a,b,ne,(equal L a b i j).mp tags⟩

/-- On a finite repertoire every switch with arbitrarily long
preparation histories lies past the erasure boundary. -/
theorem noMerge (renew : Function.Surjective F) : Function.Injective F := by
  let ports := (List.finRange (2^k)).map (@BitVec.ofFin k)
  have cover (x : BitVec k) : x ∈ ports :=
    List.mem_map.mpr ⟨x.toFin,List.mem_finRange _,BitVec.ofFin_toFin x⟩
  have h : Transfer F Eq F :=
    ⟨⟨fun _ => rfl,Eq.symm,Eq.trans⟩,fun _ _ e => congrArg F e,fun _ _ e => e⟩
  have past (n : Nat) (x : BitVec k) : ∃ z, orbit F n z = x := by
    induction n generalizing x with
    | zero => exact ⟨x,rfl⟩
    | succ n ih =>
      obtain ⟨p,rfl⟩ := renew x
      obtain ⟨z,hit⟩ := ih p
      exact ⟨z,congrArg F hit⟩
  intro i j same
  obtain ⟨x,rfl⟩ := past ports.length i
  obtain ⟨y,rfl⟩ := past ports.length j
  exact h.finite ports cover (Nat.le_refl _) (Nat.le_refl _) same

theorem renewed (renew : Function.Surjective F) : Closed L F ↔ L.apparatus.Recover := by
  rw [criterion]
  constructor
  · intro h i j a b swap
    by_cases e : i = j
    · exact e
    · exact (noMerge F renew (h j i ⟨a,b,Ne.symm e,swap⟩)).symm
  · rintro h i j ⟨a,b,_,hit⟩
    exact congrArg F (h j i a b hit).symm

theorem possible : (∃ G, Function.Surjective G ∧ Closed L G) ↔ L.apparatus.Recover := by
  constructor
  · rintro ⟨G,onto,ok⟩
    exact (renewed L G onto).mp ok
  · exact fun h => ⟨id,fun x => ⟨x,rfl⟩,(renewed L id (fun x => ⟨x,rfl⟩)).mpr h⟩

theorem three (A : Law 3) :
    (∃ G, Function.Surjective G ∧ Closed A G) ↔ SignRigidity.Valid A.f := by
  rw [possible,A.apparatus.three,A.measured]

theorem four (A : Law 4) (G : BitVec 4 → BitVec 4) (onto : Function.Surjective G) :
    ¬ Closed A G := fun h => A.apparatus.four ((renewed A G onto).mp h)

/-- Keeping a single switch forever is compatible with a strict
source, its paid self-reproduction and a complete transfer. -/
theorem reset (target : BitVec k) : Closed L (fun _ => target) :=
  (criterion ..).mpr (fun _ _ _ => rfl)

/-- For unsigned shifts complete transmission forces collapse
to one command, even if no future identification task was set. -/
theorem unsigned : Closed (plain k) F ↔ ∀ i j, F i = F j := by
  rw [criterion]
  refine ⟨fun h i j => ?_,fun h i j _ => h i j⟩
  by_cases e : i = j
  · exact congrArg F e
  · apply h
    apply (PairAmbiguity.phase_conflict _ i j e).mpr
    rw [Law.measured]
    exact ⟨0,rfl⟩

end UHM.ActicaEffectPair

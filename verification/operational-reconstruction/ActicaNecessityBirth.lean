import ActicaNecessityTwin
import MathFoundations.Autogeny.Autopoiema
set_option autoImplicit false

/-! A strict birth followed by interventions on the newborn itself.
One unit measures one occupied place. This accounting says nothing
about the physical cost of encoding an arbitrary natural number. -/
namespace UHM.NecessityBirth
open MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open FreeLaw NecessityTwin

abbrev Slots := Option Nat × Option Nat

def initial (n : Nat) : Slots := (some n,none)
def filled (n : Nat) : Slots := (some n,some n)

def contents (s : Slots) (c : DecRegion (Fin 2)) :=
  (@ite _ (c.mem 0) (c.dec 0) s.1.toList []) ++
  (@ite _ (c.mem 1) (c.dec 1) s.2.toList [])

def produce : Slots → Option Nat → Nat → Option Slots
  | (some n,none), p, r => if p = some n ∧ r = 2 then some (filled n) else none
  | _, _, _ => none

def device : RegionSlotSystem (Fin 2) where
  State := Slots
  Prog := Option Nat
  Res := Nat
  Org := List Nat
  isBlankOn s c := contents s c = []
  localValid s c := contents s c ≠ []
  localSem := contents
  resContent s c := (contents s c).length
  extRes r := r
  prodStep := produce
  desc s := s.1
  stepCost _ _ _ := 1

/-- No overwrite, production from an empty source, or change of payload. -/
theorem production (s : Slots) (p : Option Nat) (r : Nat) (t : Slots) :
    device.prodStep s p r = some t ↔
      ∃ n, s = initial n ∧ p = some n ∧ r = 2 ∧ t = filled n := by
  change produce s p r = some t ↔ _
  constructor
  · rcases s with ⟨_|n,_|v⟩ <;> simp only [produce] <;> intro e <;> try contradiction
    split at e
    · rename_i h
      exact ⟨n,rfl,h.1,h.2,(Option.some.inj e).symm⟩
    contradiction
  rintro ⟨n,rfl,rfl,rfl,rfl⟩
  exact ite_eq_left ⟨rfl,rfl⟩

theorem balance {s t : Slots} {p : Option Nat} {r : Nat}
    (h : device.prodStep s p r = some t) :
    device.resContent s srcRegion + device.extRes r =
      device.resContent t srcRegion + device.resContent t copyRegion + device.stepCost s p r := by
  obtain ⟨n,rfl,rfl,rfl,rfl⟩ := (production _ _ _ _).mp h
  rfl

theorem birth (n : Nat) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial n) (2 : Nat) := by
  have out : device.prodStep (initial n) (device.desc (initial n)) (2 : Nat) = some (filled n) :=
    (production _ _ _ _).mpr ⟨n,rfl,rfl,rfl,rfl⟩
  have live : [n] ≠ [] := by intro e; contradiction
  have apart : DisjointCarriers srcRegion copyRegion := by
    rintro i ⟨a,b⟩
    exact (show (0 : Fin 2) ≠ 1 by decide) (a.symm.trans b)
  exact ⟨apart,live,rfl,fun _ e h => h e,
    ⟨filled n,out,live,live,live,rfl,rfl⟩,⟨filled n,out,balance out⟩⟩

theorem birthIff (s : Slots) (r : Nat) :
    AutopoiemaBirthCriterion device srcRegion copyRegion s r ↔
      (∃ n, s = initial n) ∧ r = 2 := by
  constructor
  · intro c
    obtain ⟨t,h,_⟩ := c.born
    obtain ⟨n,e,_,a,_⟩ := (production _ _ _ _).mp h
    exact ⟨⟨n,e⟩,a⟩
  rintro ⟨⟨n,rfl⟩,rfl⟩
  exact birth n

/-- Only the second place is addressed. A missing payload gives no
reading, even on the zero port. The transition uses actual evaluation. -/
def child (m : Option Nat) : System Slots Bool (Fin 2) (Option Bool) where
  step a s := (s.1,((instrument m).step a (0,s.2)).2)
  read i s := s.2.map (port i)

theorem blank (m : Option Nat) (n : Nat) (p : List Bool) :
    run (child m) p (initial n) = initial n := by
  induction p with
  | nil => rfl
  | cons _ _ ih => exact ih

theorem follow (m : Option Nat) (n x : Nat) (p : List Bool) :
    run (child m) p (some n,some x) = (some n,some (run (lab m) p x)) := by
  induction p generalizing x with
  | nil => rfl
  | cons a p ih =>
    have h : (child m).step a (some n,some x) = (some n,some (step m a x)) :=
      congrArg (fun z => (some n,z.2)) (senders m a x).2.1
    rw [run,h,ih]
    rfl

theorem reading (m : Option Nat) (n x : Nat) (p : List Bool) (i : Fin 2) :
    (child m).read i (run (child m) p (some n,some x)) =
      some ((instrument m).read i (run (instrument m) p (embed x))) := by
  rw [follow,realize]
  rfl

/-- The sharp bound also holds when observing the produced copy in place. -/
theorem horizon (k : Nat) :
    (∀ n (p : List Bool), p.length ≤ k+1 → ∀ i,
      (child none).read i (run (child none) p (filled n)) =
      (child (some k)).read i (run (child (some k)) p (filled n))) ∧
    ∃ w : List Bool, w.length = k+2 ∧
      (child none).read 1 (run (child none) w (filled (k+4))) ≠
      (child (some k)).read 1 (run (child (some k)) w (filled (k+4))) := by
  unfold filled
  constructor
  · intro n p h i
    rw [reading,reading,agreement k _ _ h i]
  obtain ⟨w,len,ne⟩ := sharp k
  refine ⟨w,len,?_⟩
  rw [reading,reading]
  exact fun e => ne (Option.some.inj e)

theorem compare (m : Option Nat) (n x : Nat) (p q : List Bool) :
    atWord (child m) (some n,some x) p = atWord (child m) (some n,some x) q ↔
    atWord (instrument m) (embed x) p = atWord (instrument m) (embed x) q := by
  rw [AccessProfile.same,classes,equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [follow]
  constructor
  · exact fun h i w => Option.some.inj (h i w)
  exact fun h i w => congrArg some (h i w)

private theorem transport {X Y V W : Type} {S : System X Bool (Fin 2) V}
    {T : System Y Bool (Fin 2) W} {s : X} {t : Y}
    (f : ∀ p q, atWord S s p = atWord S s q → atWord T t p = atWord T t q)
    (h : PredictClosure.Finite S s) : PredictClosure.Finite T t := by
  obtain ⟨xs,cover⟩ := h
  obtain ⟨ps,rfl⟩ := PredictClosure.representatives S s xs
  refine ⟨ps.map (atWord T t),fun p => ?_⟩
  obtain ⟨q,m,e⟩ := List.mem_map.mp (cover p)
  exact List.mem_map.mpr ⟨q,m,f q p e⟩

theorem finiteIff (m : Option Nat) (n x : Nat) :
    PredictClosure.Finite (child m) (some n,some x) ↔
      PredictClosure.Finite (instrument m) (embed x) :=
  ⟨transport (fun p q => (compare m n x p q).mp),transport (fun p q => (compare m n x p q).mpr)⟩

/-- Same birth, same newborn and same paid step. Interventions leave
the source intact. No past makes the unfolded newborn finitely predictable. -/
theorem separation (n k : Nat) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial n) (2 : Nat) ∧
    ∃ t : Slots, device.prodStep (initial n) (device.desc (initial n)) (2 : Nat) = some t ∧
      t = filled n ∧ ∀ p,
        (∀ m, (run (child m) p t).1 = some n) ∧
        PredictClosure.Finite (child (some k)) (run (child (some k)) p t) ∧
        ¬ PredictClosure.Finite (child none) (run (child none) p t) := by
  refine ⟨birth n,filled n,(production _ _ _ _).mpr ⟨n,rfl,rfl,rfl,rfl⟩,rfl,fun p => ?_⟩
  unfold filled
  refine ⟨fun m => congrArg Prod.fst (follow m n n p),?_⟩
  rw [follow,follow,finiteIff,finiteIff,← realize,← realize]
  exact afterHistory k n p
end UHM.NecessityBirth

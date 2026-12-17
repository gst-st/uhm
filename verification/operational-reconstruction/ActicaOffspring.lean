import ActicaInquirySelection
import InquiryStream
set_option autoImplicit false

/-! One contact law, with no command from a selection oracle. A founder
starts a new measurement at each supplied site. Its inherited response
moves a pin. A copy is deposited only if the two strokes cancel. -/
namespace UHM.InquirySource.Offspring
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels
open OperationalNetwork.Inquiry
open Brood InquirySource

/-- Cancel one unit on each side until one side stops. -/
def latch : Nat → Nat → Bool
  | 0, 0 => true
  | _+1, 0 | 0, _+1 => false
  | x+1, y+1 => latch x y

theorem aligned (x y : Nat) : latch x y = true ↔ x = y := by
  induction x generalizing y with
  | zero => cases y with
    | zero => exact ⟨fun _ => rfl,fun _ => rfl⟩
    | succ y => exact ⟨fun h => False.elim (Bool.false_ne_true h),fun h => False.elim (Nat.noConfusion h)⟩
  | succ x ih =>
    cases y with
    | zero => exact ⟨fun h => False.elim (Bool.false_ne_true h),fun h => False.elim (Nat.noConfusion h)⟩
    | succ y => exact ⟨fun h => congrArg Nat.succ ((ih y).mp h),fun h => (ih y).mpr (Nat.succ.inj h)⟩

abbrev Response := Nat → Nat

inductive Part where
  | idle
  | bud (linked : Bool) (program : Response)
  | feed (amount : Nat)
  | sample (program : Response) (sensor : D)
  | socket (stroke : Nat)

open Part

def contact : Part → Part → Part
  | bud b p, feed w => sample p (some b,⟨.resting,0,w⟩)
  | sample _ z, sample p s => sample p (Self.device.apply z s)
  | sample p (some b,s), socket v =>
    if latch (p s.stored) v then bud b p else idle
  | _, z => z

def plate : Table Part where
  idle := idle
  apply := contact
  rest z := by cases z <;> rfl

def act (s u : Part) : Part :=
  (((source plate).eval ((source plate).ρ (0,s))).obj (0,u)).2

def mature (b : Bool) (p : Response) (w : Nat) : Nat → Part
  | 0 => act (bud b p) (feed w)
  | i+1 =>
    let s := mature b p w i
    act s s

theorem run (b : Bool) (p : Response) (w i : Nat) :
    mature b p w i = sample p (Self.evolve b w i).2 := by
  induction i with
  | zero => rfl
  | succ i ih => rw [mature,ih]; rfl

theorem tag (b : Bool) (w i : Nat) : (Self.evolve b w i).2.1 = some b := by
  induction i with
  | zero => rfl
  | succ i ih =>
    change (Self.device.apply (Self.evolve b w i).2 (Self.evolve b w i).2).1 = _
    simp [Self.device,ih]

theorem signature :
    SatAll13Act (source plate) ∧ SatA5_inj (source plate) ∧
      ∀ b p w i, (source plate).IsA (0,bud b p) ∧
        (source plate).IsA (0,mature b p w i) := by
  refine ⟨allThirteen _,injective _,fun b p w i => ?_⟩
  rw [run]
  constructor <;> intro h <;> cases h

/-- The supply and required stroke are independent coordinates. -/
abbrev Site := Nat × Nat
def output (b : Bool) (p : Response) (i : Nat) (z : Site) :=
  act (mature b p z.1 i) (socket z.2)

theorem inherits (b : Bool) (p : Response) (i : Nat) (z : Site) :
    output b p i z =
      if p (Self.read b i z.1) = z.2 then bud b p else idle := by
  rw [output,run]
  have e : (Self.evolve b z.1 i).2 = (some b,(Self.evolve b z.1 i).2.2) :=
    Prod.ext (tag b _ _) rfl
  rw [e]
  change (if latch (p (Self.read b i z.1)) z.2 then bud b p else idle) = _
  simp only [aligned]

def birthsAt (u : Part) : List Unit := match u with
  | bud .. => [()]
  | _ => []

def bed (zs : List Site) : Bed Site Nat Unit where
  sites := zs
  slots z a := if a = z.2 then [()] else []

def report (b : Bool) (i : Nat) (z : Site) := Self.read b i z.1

def births (b : Bool) (p : Response) (i : Nat) (zs : List Site) :=
  zs.flatMap fun z => birthsAt (output b p i z)

theorem deposition (b : Bool) (p : Response) (i : Nat) (zs : List Site) :
    births b p i zs = (bed zs).children (report b i) p := by
  unfold births Bed.children
  change List.flatMap _ zs = List.flatMap (fun z =>
    if p (Self.read b i z.1) = z.2 then [()] else []) zs
  congr 1
  funext z
  rw [inherits]
  split <;> rfl

def positions (b : Bool) (p : Response) (i : Nat) (zs : List Site) :=
  List.range (births b p i zs).length

theorem places (b : Bool) (p : Response) (i : Nat) (zs : List Site) :
    (positions b p i zs).length = (bed zs).count (report b i) p := by
  rw [positions,List.length_range,deposition]
  rfl

#print axioms aligned
#print axioms signature
#print axioms inherits
#print axioms deposition
#print axioms places
open Lineage

/-- A supply and socket may co-vary or vary independently. Match the
same bed and generation length on both sides of a comparison. -/
abbrev Trial := Nat × List Site

def series (b : Bool) (p : Response) (trials : List Trial) :=
  trials.map fun e => positions b p e.1 e.2

theorem distinct (b : Bool) (p : Response) (trials : List Trial) :
    (paths (series b p trials)).Nodup := by
  apply paths_nodup
  intro u m
  obtain ⟨e,_,rfl⟩ := List.mem_map.mp m
  exact Refinement.rangeOnce _

theorem comparison {m n : Nat} (hm : 0 < m) (hn : 0 < n)
    (p q : Response) (trials : List Trial) :
    Vanishes m n (series true p trials) (series false q trials) ↔
      gain (series false q trials) < gain (series true p trials) :=
  vanishes_iff hm hn (by simp only [series,List.length_map])

/-- A staircase with one independently supplied contact at each stroke.
No upper bound on width or on the observation time enters the proof. -/
def row (k : Nat) := (List.range (k+1)).map fun w => (w,w)

theorem rowCount (b : Bool) (i k : Nat) :
    (positions b id i (row k)).length = min k (Self.depth b i) + 1 := by
  unfold positions births row
  rw [List.length_range]
  induction k with
  | zero => simp [List.range_succ,inherits,Self.formula,birthsAt]
  | succ k ih =>
    rw [List.range_succ,List.map_append,List.flatMap_append,List.length_append,ih]
    simp only [List.map_cons,List.map_nil,List.flatMap_cons,List.flatMap_nil,
      List.append_nil,inherits,id_eq,Self.formula]
    split <;> simp only [birthsAt,List.length_nil,List.length_cons] <;> omega

theorem deadline {m n : Nat} (hm : 0 < m) (hn : 0 < n) (k i : Nat) :
    Vanishes m n (series true id [(i,row k)]) (series false id [(i,row k)]) ↔
      2 ≤ k ∧ 4 ≤ i := by
  rw [comparison hm hn]
  simp only [series,gain,List.map_cons,List.map_nil,List.prod_cons,List.prod_nil,
    Nat.mul_one,rowCount,Self.depth,Bool.false_eq_true,↓reduceIte]
  constructor
  · intro h
    constructor <;> omega
  intro h
  omega

/-- Equal total time and the same contacts do not determine the sign.
We also change just one socket, keeping the same inputs and horizon. -/
def regular : List Trial := [(4,row 2),(4,row 2)]
def uneven : List Trial := [(1,row 2),(7,row 2)]
def shifted : List Trial := [(4,[(0,0),(1,1),(2,1)])]

theorem switch {m n : Nat} (hm : 0 < m) (hn : 0 < n) :
    (regular.map Prod.fst).sum = (uneven.map Prod.fst).sum ∧
    (gain (series true id regular),gain (series false id regular)) = (9,4) ∧
    (gain (series true id uneven),gain (series false id uneven)) = (3,4) ∧
    (gain (series true id shifted),gain (series false id shifted)) = (2,3) ∧
    Vanishes m n (series true id regular) (series false id regular) ∧
    Vanishes n m (series false id uneven) (series true id uneven) ∧
    Vanishes n m (series false id shifted) (series true id shifted) := by
  refine ⟨by decide,by decide,by decide,by decide,
    (comparison hm hn _ _ _).mpr (by decide),
    (vanishes_iff hn hm (by decide)).mpr (by decide),
    (vanishes_iff hn hm (by decide)).mpr (by decide)⟩

/-- Fresh beds and deadlines can vary without repeating. No early loss
means that a single measurement step is never used with nonzero width.
Both the evolving supply and the deadline are common to the two types. -/
def harvest (b : Bool) (width wait : Nat → Nat) (n : Nat) :=
  size 1 ((List.range n).map fun j => positions b id (wait j) (row (width j)))

theorem ongoing (width wait : Nat → Nat)
    (ready : ∀ j, wait j = 1 → width j = 0) :
    Prevails (harvest true width wait) (harvest false width wait) ↔
      ∀ i, ∃ j ≥ i, 2 ≤ width j ∧ 4 ≤ wait j := by
  let rate := fun b j => (positions b id (wait j) (row (width j))).length
  have exactCount (b : Bool) : harvest b width wait = Stream.count (rate b) 0 :=
    funext fun n => (Stream.addresses n (fun j => positions b id (wait j) (row (width j)))).symm
  have safe (j : Nat) : 0 < rate false j ∧ rate false j ≤ 2 ∧
      rate false j ≤ rate true j ∧
      (rate false j < rate true j ↔ 2 ≤ width j ∧ 4 ≤ wait j) := by
    simp only [rate,rowCount,Self.depth,Bool.false_eq_true,↓reduceIte]
    by_cases h : wait j = 1
    · rw [ready j h,h]
      decide
    refine ⟨Nat.succ_pos _,by omega,by omega,?_⟩
    constructor
    · intro lt
      exact ⟨by omega,by omega⟩
    · rintro ⟨_,_⟩
      omega
  rw [exactCount,exactCount,Stream.bounded (rate false) (fun j => (safe j).1)
    (fun j => (safe j).2.2.1) 2 (fun j => (safe j).2.1)]
  constructor
  · intro h i
    obtain ⟨j,l,w⟩ := h i
    exact ⟨j,l,(safe j).2.2.2.mp w⟩
  intro h i
  obtain ⟨j,l,w⟩ := h i
  exact ⟨j,l,(safe j).2.2.2.mpr w⟩

#print axioms ongoing
#print axioms distinct
#print axioms comparison
#print axioms rowCount
#print axioms deadline
#print axioms switch
end UHM.InquirySource.Offspring

import ActicaReceiverControl
import ActicaReceiverSmall
set_option autoImplicit false

/-! A carrier can vary in size while its local semantics stays fixed.
One unit pays for production. A carrier of size k has k units of
content. Its material is brought by a witnessed one-way transfer.
The proof of permission in a plan has no role in executing it. -/
namespace UHM.ReceiverCarrier
open MathFoundations.Autogeny.Autopoiema
open StockScale DivisionAccess FreeLaw NecessityBirth
variable (G : Nat → Prop)

abbrev Plan := {w : List (Bool × Nat × Nat) // Allowed G false w}
abbrev Cell := Slots × Nat

def create (s : Cell) (p : Option Nat) (r : Nat × Plan G) : Option Cell :=
  let k := s.2
  if execute r.2.val (false,k+r.1,0) = embed (false,k,k) then
    match s.1 with
    | (some n,none) => if p = some n then some (filled n,k) else none
    | _ => none
  else none

def carrier : RegionSlotSystem (Fin 2) where
  State := Cell
  Prog := Option Nat
  Res := Nat × Plan G
  Org := List Nat
  isBlankOn s t := contents s.1 t = []
  localValid s t := contents s.1 t ≠ [] ∧ s.2 ≠ 0
  localSem s t := contents s.1 t
  resContent s t := (contents s.1 t).length * s.2
  extRes r := r.1 + 1
  desc s := s.1.1
  prodStep := create G
  stepCost _ _ _ := 1

/-- Both the external stock and the actual transfer word are quantified.
Balance forces the amount even if the donor offers a different size. -/
theorem birthAt (n k v : Nat) (w : Plan G) :
    AutopoiemaBirthCriterion (carrier G) srcRegion copyRegion (initial n,k) (v,w) ↔
      k ≠ 0 ∧ v = k ∧ execute w.val (false,k+k,0) = embed (false,k,k) := by
  constructor
  · intro h
    obtain ⟨t,eq,bal⟩ := h.resource_balance
    change create G (initial n,k) (some n) (v,w) = some t at eq
    simp only [create,initial,ite_true] at eq
    split at eq
    · rename_i path
      cases Option.some.inj eq
      change 1*k+(v+1) = 1*k+1*k+1 at bal
      have same : v = k := by omega
      exact ⟨h.src_valid_init.2,same,by rw [same] at path; exact path⟩
    contradiction
  rintro ⟨pk,hv,path⟩
  subst v
  have out : create G (initial n,k) (some n) (k,w) = some (filled n,k) := by
    simp only [create,initial,path,ite_true]
  have live : [n] ≠ [] := by intro e; contradiction
  refine ⟨(birth n).disjoint,⟨live,pk⟩,rfl,fun _ e h => h.1 e,
    ⟨(filled n,k),out,⟨live,pk⟩,⟨live,pk⟩,live,rfl,rfl⟩,⟨(filled n,k),out,?_⟩⟩
  change 1*k+(k+1) = 1*k+1*k+1
  omega

def Born (n k : Nat) := ∃ r,
  AutopoiemaBirthCriterion (carrier G) srcRegion copyRegion (initial n,k) r

theorem scale (n k : Nat) : Born G n k ↔ k ≠ 0 ∧ Generated G k := by
  have path := (embedded G false (k+k)).2 k k
  have reach := oneWay G (k+k) AccessWitness.natural k k
  constructor
  · rintro ⟨⟨v,w⟩,h⟩
    obtain ⟨p,_,run⟩ := (birthAt G n k v w).mp h
    exact ⟨p,(reach.mp (path.mpr ⟨w.val,w.property,run⟩)).2⟩
  rintro ⟨p,gen⟩
  obtain ⟨w,legal,run⟩ := path.mp (reach.mpr ⟨rfl,gen⟩)
  exact ⟨(k,⟨w,legal⟩),(birthAt _ _ _ _ _).mpr ⟨p,rfl,run⟩⟩

theorem interchangeable (n c : Nat) (pc : c ≠ 0) :
    ReceiverSmall.Both DivisionDevice.natural G c ↔
      ∀ k, 0 < k → k ≤ c → Born G n k := by
  rw [ReceiverSmall.allSmall AccessWitness.natural]
  constructor
  · rintro ⟨atC,h⟩ k p le
    have pos := Nat.ne_of_gt p
    apply (scale _ _ _).mpr
    refine ⟨pos,?_⟩
    rcases Nat.eq_or_lt_of_le le with rfl|lt
    · exact atC
    exact h _ pos (by rw [AccessMinimum.fits]; exact Nat.not_le.mpr lt)
  intro all
  refine ⟨((scale _ _ _).mp (all _ (Nat.pos_of_ne_zero pc) (Nat.le_refl _))).2,?_⟩
  intro k p lt
  rw [AccessMinimum.fits] at lt
  exact ((scale _ _ _).mp (all _ (Nat.pos_of_ne_zero p) (by omega))).2

/-- An executable countermodel for every payload. The action lifting
covers the precise transfer program used in the birth predicate. -/
theorem obstruction (n : Nat) :
    Joint (lift (DivisionAccess.act (Q:=Nat))) ∧ Born twoThree n 2 ∧ ¬ Born twoThree n 1 := by
  refine ⟨liftJoint _,(scale _ _ _).mpr ⟨by decide,⟨[2],?_,rfl⟩⟩,?_⟩
  · intro d m
    exact .inl (List.mem_singleton.mp m)
  exact fun h => ReceiverSmall.exampleRange.2.2.1 ((scale _ _ _).mp h).2

end UHM.ReceiverCarrier

import ActicaRigidity
import ActicaInventory
import ActicaFrequency
set_option autoImplicit false

/-! Order sensitivity is indivisible exactly when the diagonal inventory
succeeds. For a *specified* contrast a failed test supplies an executable
incomplete memory that keeps that contrast. -/
namespace OperationalNetwork.Actica
open Cycles
variable {A : Type} [DecidableEq A] {G : Arena A} {a b x y : A}
local infixl:70 " ◇ " => G.mul

/-- A stable record, with no restriction on its number of answers. -/
def Stable {B : Type} (G : Arena A) (r : A → B) :=
  ∀ c u v, r u = r v → r (G.mul c u) = r (G.mul c v)

/-- At any preparation, any stable record detecting even one swap
must distinguish every preparation. -/
def Essential (G : Arena A) :=
  ∀ {B : Type} (r : A → B), Stable G r → ∀ u v z,
    r (G.mul u (G.mul v z)) ≠ r (G.mul v (G.mul u z)) → Function.Injective r

def inCycle (G : Arena A) (t u v : A) :=
  (List.range G.names.length).any fun i => decide (u = G.mul v (rep G t i))

theorem inCycleIff (t u v : A) :
    inCycle G t u v = true ↔ ∃ i, u = v ◇ rep G t i := by
  simp only [inCycle,List.any_eq_true,decide_eq_true_iff,List.mem_range]
  constructor
  · exact fun ⟨i,_,eq⟩ => ⟨i,eq⟩
  rintro ⟨i,rfl⟩
  obtain ⟨m,pos,lim,p⟩ := periodBound G t
  exact ⟨_,Nat.lt_of_lt_of_le (Nat.mod_lt i pos) lim,by rw [reduce p]⟩

theorem memory (t : A) (live : t ≠ G.e) :
    Stable G (inCycle G t) ∧ inCycle G t t = inCycle G t G.e ∧
    ∀ u v, inCycle G t u = inCycle G t v ↔ ∃ i, u = v ◇ rep G t i := by
  have l := cyclicLoss live
  have same (u v : A) : inCycle G t u = inCycle G t v ↔ ∃ i, u = v ◇ rep G t i := by
    constructor
    · intro h
      have eq := (inCycleIff (G := G) t v v).mpr (l.refl _)
      rw [← h] at eq
      exact (inCycleIff _ _ _).mp eq
    intro r
    funext z
    apply Bool.eq_iff_iff.mpr
    rw [inCycleIff,inCycleIff]
    exact ⟨l.trans (l.symm r),l.trans r⟩
  exact ⟨fun c u v h => (same _ _).mpr (l.step c _ _ ((same _ _).mp h)),
    (same _ _).mpr ⟨1,by rw [one,G.left]⟩,same⟩

omit [DecidableEq A] in
theorem lossOfCycle {R : A → A → Prop} (l : Loss G R) (h : R G.e x)
    (v : A) (i : Nat) : R (v ◇ rep G x i) v := by
  induction i with
  | zero => rw [rep,G.right]; exact l.refl _
  | succ i ih =>
    have r := l.step (v ◇ rep G x i) _ _ h
    rw [rep,← G.assoc]
    rw [G.right] at r
    exact l.trans (l.symm r) ih

/-- If any incomplete stable record retains a distinction, just one
cyclic record retains it. The test does not enumerate partitions. -/
def compression (G : Arena A) (u v : A) :=
  G.names.find? fun t => decide (t ≠ G.e) && !inCycle G t u v

theorem retained {t : A} (hit : compression G x y = some t) :
    t ≠ G.e ∧ Stable G (inCycle G t) ∧ inCycle G t t = inCycle G t G.e ∧
      inCycle G t x ≠ inCycle G t y := by
  have pass := List.find?_some hit
  simp only [Bool.and_eq_true,decide_eq_true_iff,Bool.not_eq_true'] at pass
  obtain ⟨s,k,test⟩ := memory t pass.1
  exact ⟨pass.1,s,k,fun eq => Bool.noConfusion (pass.2.symm.trans
    ((inCycleIff _ _ _).mpr ((test _ _).mp eq)))⟩

theorem erasedIff (u v : A) :
    compression G u v = none ↔ ∀ R, Loss G R → R u v := by
  simp only [compression,List.find?_eq_none,Bool.and_eq_true,decide_eq_true_iff,Bool.not_eq_true']
  constructor
  · intro h R l
    obtain ⟨t,d,e⟩ := l.atStart
    have hit : inCycle G t u v = true := by
      cases test : inCycle G t u v with
      | false => exact False.elim (h t (G.full _) ⟨d,test⟩)
      | true => rfl
    obtain ⟨i,eq⟩ := (inCycleIff _ _ _).mp hit
    exact eq.symm ▸ lossOfCycle l e v i
  rintro h t _ ⟨d,no⟩
  exact Bool.noConfusion (no.symm.trans ((inCycleIff _ _ _).mpr (h _ (cyclicLoss d))))

theorem essentialIff : Essential G ↔ Fragile G := by
  constructor
  · intro all R l u v
    apply (erasedIff _ _).mp _ R l
    cases e : compression G (u ◇ v) (v ◇ u) with
    | none => rfl
    | some t =>
      obtain ⟨d,s,k,apart⟩ := retained e
      have seen : inCycle G t (u ◇ (v ◇ G.e)) ≠ inCycle G t (v ◇ (u ◇ G.e)) := by
        rwa [G.right,G.right]
      exact False.elim (d (all _ s u v G.e seen k))
  intro h B r s u v z seen p q eq
  apply Decidable.byContradiction
  intro ne
  let R := fun x y => r (x ◇ z) = r (y ◇ z)
  have l : Loss G R := {
    refl _ := rfl
    symm := Eq.symm
    trans := Eq.trans
    step t x y e := by unfold R; rw [G.assoc,G.assoc]; exact s _ _ _ e
    merges := ⟨p ◇ G.rev z,q ◇ G.rev z,fun h => ne (G.sameRight h),
      by unfold R; rw [G.assoc,G.assoc,G.undo,G.right,G.right,eq]⟩
  }
  apply seen
  rw [← G.assoc,← G.assoc]
  exact h R l u v

/-- No a priori rank, port count, stable bit, transport law or
involution. Both order sensitivity and its loss are essential. -/
theorem resolution (G : Arena A) :
    inventory G = true ↔ (∃ a b, G.mul a b ≠ G.mul b a) ∧ Essential G := by
  rw [inventoryIff,selectedIff,essentialIff]
  constructor
  · rintro ⟨order,_,fine⟩
    refine ⟨order,fun R l u v => fine R l _ _ ?_⟩
    exact (G.pointEq _ _).mpr fun _ q => q.commute u v
  rintro ⟨⟨a,b,d⟩,h⟩
  have law := trackIff.mp (carries h)
  exact ⟨⟨a,b,d⟩,law.signal d,law.fine d _ (complete h d)⟩

#print axioms memory
#print axioms retained
#print axioms erasedIff
#print axioms essentialIff
#print axioms resolution
end OperationalNetwork.Actica

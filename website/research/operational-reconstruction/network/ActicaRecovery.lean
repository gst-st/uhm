import ActicaRestore
import ActicaSignTrap
import ActicaFeedbackCases
set_option autoImplicit false

/-! An intrinsic obstruction to safe probing after all left readings.
It concerns only distinctions hidden from that initial family of tests. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B : Type} {G : Arena A} {r : A → B}
local infixl:70 " ◇ " => G.mul

def NoHiddenReversal (G : Arena A) (r : A → B) :=
  ∀ h, Trial.Future G r G.e h → ∀ x,
    Same G r (G.mul (G.mul h x) h) x → Same G r h G.e

theorem reversalIff : Guard G r ↔ NoHiddenReversal G r := by
  have eqv := Feedback.equivalence (G := G) (R := Trial.Future G r) Trial.eqv
  constructor
  · intro safe h hidden x rev
    have k := Trial.shift x _ _ hidden
    rw [G.right] at k
    have t := Feedback.left Trial.shift x rev
    rw [G.assoc h,← G.assoc x] at t
    have p := safe _ _ (Trial.eqv.symm k) t
    obtain ⟨b,undo⟩ := G.access x
    have s := Feedback.left Trial.shift b p
    rwa [← G.assoc,undo,G.left] at s
  intro law x y tied same
  obtain ⟨b,undo⟩ := G.access x
  have back : x ◇ b = G.e := by
    obtain ⟨c,inv⟩ := G.access b
    have e : x = c := by
      calc
        x = c ◇ b ◇ x := by rw [inv,G.left]
        _ = c := by rw [G.assoc,undo,G.right]
    rwa [e]
  have hidden := Trial.shift b _ _ tied
  rw [undo] at hidden
  have near := Feedback.left Trial.shift b (eqv.symm same)
  rw [← G.assoc,← G.assoc,undo,G.left] at near
  have shift : x ◇ (b ◇ y) = y := by rw [← G.assoc,back,G.left]
  have ret : Same G r ((b ◇ y) ◇ x ◇ (b ◇ y)) x := by
    rw [G.assoc,shift]
    exact near
  have k := Feedback.left Trial.shift x (law _ hidden x ret)
  rw [shift,G.right] at k
  exact eqv.symm k

theorem consistent [DecidableEq A] (self : Autonomous G) : Guard G r := by
  intro x y tied _
  by_cases h : x = y
  · subst y
    exact (Feedback.equivalence Trial.eqv).refl _
  have l : Loss G (Trial.Future G r) := ⟨Trial.eqv,Trial.shift,x,y,h,tied⟩
  exact fun z => (Feedback.selfIff Trial.eqv Trial.shift).mp (self _ l) z _ _ tied

theorem selected [DecidableEq A] (eight : inventory G = true) : Guard G r :=
  consistent ((selfSelection G).mp eight).2.1

/-- A single trajectory may still succeed if only some probes are safe. -/
theorem strict : Repeatable SquareMotion.G Prod.snd ∧ ¬ Guard SquareMotion.G Prod.snd := by
  constructor
  · apply repeatableIff.mpr
    refine ⟨Fin 4 × Fin 4,two (fun j => (false,1-j)),?_⟩
    intro u v p tie
    have e := squarePlan tie
    subst v
    exact requested.mp p ((Feedback.equivalence Trial.eqv).refl _)
  intro safe
  let t : SquareMotion.State := (true,0)
  have eq : Same SquareMotion.G Prod.snd SquareMotion.G.e t :=
    safe _ _ (fun _ => rfl) ((Feedback.equivalence Trial.eqv).refl _)
  have clash := Trial.now (eq (false,1))
  exact (by decide : (1 : Fin 4) ≠ 3) clash

theorem impossible : ¬ Repeatable SignTrap.G SignTrap.read := by
  rintro ⟨p,_,all⟩
  apply SignTrap.oneRun p
  intro u v eq
  exact (SignTrap.fresh u v).mp
    (Trial.noneIff.mpr (Trial.complete.mp ((all u v).mp eq)))

variable [DecidableEq B]

/-- A diagnostic witness for the guarded compiler, not a verdict on
all strategies. The two entries give the hidden change and its context. -/
def obstructionAt (G : Arena A) (r : A → B) :=
  (allPairs G).find? fun p =>
    (G.names.all fun a => decide (r a = r (G.mul a p.1))) &&
    (Trial.separate G r (G.mul (G.mul p.1 p.2) p.1) p.2).isNone &&
    (Trial.separate G r p.1 G.e).isSome

private theorem silent (x y : A) :
    (Trial.separate G r x y).isNone = true ↔ Same G r x y := by
  rw [Same,Trial.complete,← Trial.noneIff]
  cases Trial.separate G r x y <;> simp

private theorem hidden (h : A) :
    (G.names.all fun a => decide (r a = r (a ◇ h))) = true ↔ Trial.Future G r G.e h := by
  simp only [List.all_eq_true,decide_eq_true_iff,Trial.Future,G.right]
  exact ⟨fun f a => f a (G.full _),fun f a _ => f a⟩

theorem witness {h x : A} (hit : obstructionAt G r = some (h,x)) :
    Trial.Future G r G.e h ∧ Same G r (h ◇ x ◇ h) x ∧ ¬ Same G r h G.e := by
  have k := List.find?_some hit
  simp only [Bool.and_eq_true,hidden,silent] at k
  exact ⟨k.1.1,k.1.2,requested.mp (List.mem_filter.mpr ⟨present _ _ _,k.2⟩)⟩

theorem obstructionAtIff : obstructionAt G r = none ↔ Guard G r := by
  rw [reversalIff]
  constructor
  · intro miss h left x reversed
    rw [obstructionAt,List.find?_eq_none] at miss
    have k := miss (h,x) (present _ _ _)
    simp only [Bool.and_eq_true,hidden,silent] at k
    rw [Same,Trial.complete,← Trial.noneIff]
    cases tie : Trial.separate G r h G.e with
    | none => rfl
    | some w => exact False.elim (k ⟨⟨left,reversed⟩,by rw [tie]; rfl⟩)
  intro law
  cases hit : obstructionAt G r with
  | none => rfl
  | some p =>
    obtain ⟨h,x⟩ := p
    obtain ⟨left,reversed,live⟩ := witness hit
    exact False.elim (live (law h left x reversed))

variable [DecidableEq A]

/-- Bounded synthesis followed by one final corrective move.
Failure only rules out the specified identification depth. -/
def synthesize (G : Arena A) (r : A → B) (n : Nat) : Option (Plan A B (List B)) :=
  if h : can G r n (demands G r) = true then
    let p := (build n _ h).val
    some (close (correction G r p) p)
  else none

theorem delivered {p : Plan A B (List B)} {n : Nat} (hit : synthesize G r n = some p) :
    Restores G r p ∧ ∀ u v, answer G r p u = answer G r p v ↔ Same G r u v := by
  unfold synthesize at hit
  split at hit
  next ok =>
    obtain rfl := Option.some.inj hit
    have all := (exactTarget _).mp (build _ _ ok).property.2
    refine ⟨repair _ (fun _ _ => (all _ _).mp),?_⟩
    intro x y
    rw [record,record]
    exact all x y
  contradiction

theorem exhausted {n : Nat} : synthesize G r n = none ↔
    ¬ ∃ (D : Type) (p : Plan A B D), Within n p ∧ Solves G r p (demands G r) := by
  rw [← decision,synthesize]
  split <;> simp_all only [reduceCtorEq,not_true_eq_false,not_false_eq_true]

#print axioms obstructionAtIff
#print axioms delivered
#print axioms exhausted
#print axioms reversalIff
#print axioms selected
#print axioms strict
#print axioms impossible
end OperationalNetwork.Actica.SingleRun.Inquiry

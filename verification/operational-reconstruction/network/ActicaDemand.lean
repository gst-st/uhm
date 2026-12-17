import ActicaWireSurvey
import ActicaPrepare
set_option autoImplicit false

/-! Characterize the gate from the kernel of the transformation that
a link can implement. The definition does not mention support, an
address test, a chosen blank, or equality of unaffected outputs. -/
namespace OperationalNetwork.Actica.Wire
open SingleRun.Inquiry

variable {I P K A B : Type} [DecidableEq K] (G : Arena K) (port : P → I → K)
    (H : Arena A) (w : List P)

def transmit : Word A → (I → A) → (I → A)
  | [], z => z
  | a::l, z => transmit l (through G port H w a z)

theorem atLine (l : Word A) (z : I → A) (j : I) :
    transmit G port H w l z j =
    if pattern G port w j = G.e then z j else last H l (z j) := by
  induction l generalizing z with
  | nil => simp [transmit,last]
  | cons a l ih =>
    rw [transmit,ih]
    unfold through
    split <;> rfl

/-- Two possible pasts coalesce precisely when they agree off the
discarded set. The retained information may have been recoded. -/
def Loss (discard : I → Prop) (F : (I → A) → (I → A)) :=
  ∀ x y, F x = F y ↔ ∀ j, ¬ discard j → x j = y j

def CanLose (discard : I → Prop) := ∃ l, Loss discard (transmit G port H w l)

variable [DecidableEq I] [DecidableEq A] (discard : I → Prop)

private def point (j : I) (a : A) (k : I) := if k = j then a else H.e

/-- The budget of loss is exact for every nonempty request. -/
theorem kernelIff [DecidablePred discard] (nonempty : ∃ i, discard i)
    (rich : ∃ x y : A, x ≠ y) :
    CanLose G port H w discard ↔
      Prepare.Blank H ∧ ∀ j, pattern G port w j ≠ G.e ↔ discard j := by
  obtain ⟨u,v,diff⟩ := rich
  constructor
  · rintro ⟨l,law⟩
    have collapse (i : I) (d : discard i) (a b : A) :
        transmit G port H w l (point H i a) i = transmit G port H w l (point H i b) i := by
      refine congrFun ((law (point H i a) (point H i b)).mpr ?_) i
      intro j outside
      have ne : j ≠ i := fun e => outside (e.symm ▸ d)
      simp only [point,ite_eq_right ne]
    have live (i : I) (d : discard i) : pattern G port w i ≠ G.e := by
      intro e
      have h := collapse i d u v
      simp only [atLine,e,↓reduceIte,point] at h
      exact diff h
    obtain ⟨i,di⟩ := nonempty
    have wipe (x : A) : last H l x = last H l H.e := by
      have t := collapse i di x H.e
      simpa only [atLine,ite_eq_right (live i di),point,↓reduceIte] using t
    constructor
    · refine ⟨l ++ [some (H.rev (last H l H.e))],fun x => ?_⟩
      rw [lastAppend,wipe x]
      exact H.undo _
    intro j
    refine ⟨fun active => ?_,live j⟩
    by_cases yes : discard j
    · exact yes
    have same : transmit G port H w l (point H j u) = transmit G port H w l (point H j v) := by
      funext k
      rw [atLine,atLine]
      by_cases e : k = j
      · subst k
        rw [ite_eq_right active,ite_eq_right active,wipe,wipe (point H j v j)]
      simp only [point,ite_eq_right e]
    have clash := (law ..).mp same j yes
    exact False.elim (diff (by simpa only [point,↓reduceIte] using clash))
  rintro ⟨⟨l,wipe⟩,mask⟩
  refine ⟨l,fun x y => ⟨fun e j outside => ?_,fun e => ?_⟩⟩
  · have quiet : pattern G port w j = G.e := Decidable.byContradiction fun h =>
      outside ((mask j).mp h)
    have t := congrFun e j
    simpa only [atLine,quiet,↓reduceIte] using t
  funext j
  rw [atLine,atLine]
  split
  next idle => exact e j fun q => (mask j).mpr q idle
  exact (wipe _).trans (wipe _).symm

variable [DecidableEq B] (f : A → B)

theorem selection (h : Contrast f) (sites : List I) (full : ∀ i, i ∈ sites) (i : I) (z : I → A) :
    CanLose G port H w (fun j => j = i) ↔
      Prepare.Blank H ∧ accept G port H f sites i w z = true := by
  obtain ⟨a,b,ne⟩ := h
  rw [kernelIff G port H w (fun k => k = i) ⟨i,rfl⟩ ⟨a,b,fun e => ne (congrArg f e)⟩,
    acceptIff G port H f sites full ⟨a,b,ne⟩]
  rfl

/-- A change in what must be remembered can reverse a decision
without changing the physical history. -/
theorem conflict (rich : ∃ x y : A, x ≠ y) (i j : I) (ne : i ≠ j)
    (ok : CanLose G port H w (fun k => k = i)) : ¬ CanLose G port H w (fun k => k = j) := by
  intro other
  have a := ((kernelIff G port H w (fun k => k = i) ⟨i,rfl⟩ rich).mp ok).2
  have b := ((kernelIff G port H w (fun k => k = j) ⟨j,rfl⟩ rich).mp other).2
  exact ne ((b i).mp ((a i).mpr rfl))

#print axioms kernelIff
#print axioms selection
#print axioms conflict
end OperationalNetwork.Actica.Wire

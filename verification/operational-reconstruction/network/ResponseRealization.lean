import ActionMeter
import ReversibleResponse
set_option autoImplicit false

/-! Feed an independently defined reversible system to the word tests.
The base point can have positive response, so a relative reading can
be negative. The geometry is independent of this choice of origin. -/
namespace OperationalNetwork.ResponseRealization
open WordResponse ReversibleResponse
open Lean.Grind (AddCommGroup)
open Lean.Grind.AddCommMonoid (add_assoc add_comm add_zero zero_add)
open Lean.Grind.AddCommGroup (neg_add_cancel)

variable {A M : Type} [AddCommGroup M] {Q : M → Int}

def act (v : A → M) : List A → M
  | [] => 0
  | a :: w => v a + act v w

theorem join (v : A → M) (x y : List A) :
    act v (x ++ y) = act v x + act v y := by
  induction x with
  | nil => simp [act,zero_add]
  | cons a x ih => rw [List.cons_append,act,ih,act,add_assoc]

def channel (Q : M → Int) (o : M) (v : A → M) (w : List A) :=
  Q (o + act v w) - Q o

theorem polar (h : Law Q) (o : M) (v : A → M) (x y : List A) :
    effect (channel Q o v) x y = cross Q (act v x) (act v y) := by
  have := h.third o (act v x) (act v y)
  unfold effect channel cross
  rw [join,← add_assoc]
  omega

theorem pair (h : Law Q) (o : M) (v : A → M) : PairLaw (channel Q o v) := by
  refine ⟨by simp [channel,act,add_zero],fun a b w => ?_⟩
  have e : effect (channel Q o v) (a::w) [b] =
      effect (channel Q o v) [a] [b] + effect (channel Q o v) w [b] := by
    simp only [polar h,act,h.linear,add_zero]
  simp only [effect,List.cons_append] at e ⊢
  omega

theorem valid (h : Law Q) (o : M) (v : A → M) (available : ∀ a, ∃ b, v b = -v a) :
    WordResponse.Experiment (channel Q o v) := by
  refine ⟨pair h o v,⟨-Q o,fun w => ?_⟩,fun a => ?_⟩
  · unfold channel
    have := h.positive (o + act v w)
    omega
  obtain ⟨b,inverse⟩ := available a
  refine ⟨[b], ((pair h o v).check _).mpr ?_⟩
  intro x y
  have zero : act v [a,b] = 0 := by
    rw [act,act,act,add_zero,inverse,add_comm,neg_add_cancel]
  simp only [channel,join,zero,add_zero]

theorem originIndependent (h : Law Q) (o p : M) (v : A → M) (x y : List A) :
    separation (channel Q o v) x y = separation (channel Q p v) x y := by
  simp only [separation,sq,polar h]

namespace Control

def detector := channel offset 2 (fun n : Int => n)

theorem passes : WordResponse.Experiment detector :=
  valid offsetLaw 2 _ (fun a => ⟨-a,rfl⟩)

def first (a : Bool) : List Int := if a then [2] else [1]
def second (a : Bool) : List Int := if a then [2] else [-1]

/-- Two exact instruments agree on each isolated probe yet disagree on
whether two applications of the small probe replace one of the large. -/
theorem singlesInsufficient :
    WordResponse.Experiment detector ∧ detector [-1] = -2 ∧
    (∀ i, sq detector (first i) = sq detector (second i)) ∧
    sq detector (first true ++ first false) = 18 ∧
    sq detector (second true ++ second false) = 2 ∧
    separation detector (first true) (first false ++ first false) = 0 ∧
    separation detector (second true) (second false ++ second false) = 32 :=
  ⟨passes,by decide⟩

end Control
#print axioms originIndependent
#print axioms Control.singlesInsufficient
end OperationalNetwork.ResponseRealization

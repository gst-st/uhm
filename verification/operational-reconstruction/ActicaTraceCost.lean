import ActicaTraceShield
import ActicaTraceWindow
import ActicaRepertoireCost
set_option autoImplicit false

/-! From successful experimental transport to a quantitative constraint
on the last interface. No separation postulate on the final fibre,
no finite bound on unused states, no observation of refusals. -/
namespace UHM.TraceCost
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open LayerRenewal TraceShield TraceBoundary SelfTrace ActicaRepertoire
variable {A : Type} {F : A → A} {t m j b : Nat} {u : A} {W : Source F}

structure Stage (W : Source F) (j : Nat) where
  plant : AutRealObj
  cert : SelfReproCert plant
  lift : Lift cert
  before : W.State j → State plant
  after : W.State (j+1) → State plant
  square : ∀ x, after (W.step j x) = update cert (before x)
  separate : ∀ x y, ¬ Lift.Apart (before x) (before y) → x = y

namespace Stage
variable (S : Stage W j)

include S in
theorem keep : Function.Injective (W.step j) := by
  intro x y eq
  apply S.separate x y
  intro diff
  apply Lift.ne (S.lift.survives diff)
  rw [← S.square,← S.square,eq]

/-- Only the translated tests at the last stage need to cross the cut.
Arbitrary completions of undefined answers must still obey the circuit. -/
structure Screen (u : A) (b : Nat) where
  cut : Fin b → W.Fibre (j+1) u → Bool
  answer : List (Input S.plant) → W.Fibre (j+1) u → S.plant.O
  graphs : ∀ w, Through cut (answer w)
  correct : ∀ w x z, Paid S.plant (S.after x.val) (w.map S.lift.send) z →
    answer w x = org z

variable {S} (B : Screen S u b)
include B in
theorem trace {x y : W.Fibre (j+1) u} {p q : W.State j}
    (a : W.step j p = x.val) (c : W.step j q = y.val)
    (equal : TraceWindow.code B.cut x = TraceWindow.code B.cut y) : x = y := by
  have tests := determines B.graphs x y (TraceWindow.wires _ equal)
  have same : p = q := by
    apply S.separate p q
    rintro ⟨w,r,s,f,g,diff⟩
    have l := S.lift.transport f
    have h := S.lift.transport g
    rw [← S.square,a] at l
    rw [← S.square,c] at h
    have orgEq := ((B.correct w x _ l).symm.trans (tests w)).trans (B.correct w y _ h)
    exact diff (((executes S.cert r).2.2.symm.trans orgEq).trans (executes S.cert s).2.2)
  exact Subtype.ext ((a.symm.trans (congrArg _ same)).trans c)

end Stage

theorem last {seed : W.State t} {z : W.State (t+(m+1))} (r : W.Reach seed (m+1) z) :
    ∃ p, W.step (t+m) p = z := by
  cases r with
  | more _ _ _ => exact ⟨_,rfl⟩

variable (seed : W.State t) (steps : ∀ i, i ≤ m → Stage W (t+i))
/-- Capacity only on the reachable image. Even the cardinality of
the set of states at the final address may be infinite. -/
theorem cost (inputs : List A) (distinct : inputs.Nodup) (same : ∀ i ∈ inputs, F i = u)
    (can : ∀ j ≤ m, ∀ i ∈ inputs, W.Can (t+j) (if j = 0 then W.port t seed else u) i)
    (B : (steps m (Nat.le_refl m)).Screen u b) : inputs.length ^ (m+1) ≤ 2^b := by
  obtain ⟨xs,nd,len,path⟩ := W.growth (n := m+1) seed inputs distinct same
    (fun i lt => (steps i (Nat.le_of_lt_succ lt)).keep)
    (fun i lt => can i (Nat.le_of_lt_succ lt))
  have fresh : (xs.map (TraceWindow.code B.cut)).Nodup := by
    apply List.pairwise_map.mpr
    apply List.Pairwise.imp_of_mem _ nd
    intro x y hx hy ne eq
    obtain ⟨_,a⟩ := last (path x hx)
    obtain ⟨_,c⟩ := last (path y hy)
    exact ne (Stage.trace B a c eq)
  have le := fit fresh (ys := Tape.words 2 b) (fun _ _ => Tape.covers _)
  rw [← len]
  rw [Tape.count] at le
  exact Nat.le_trans (Nat.le_of_eq (Eq.symm (List.length_map (f := TraceWindow.code B.cut)))) le

theorem bits {p q : Nat} (le : 2^p ≤ 2^q) : p ≤ q := by
  rcases Nat.lt_or_ge q p with lt | ge
  · have big := Nat.pow_le_pow_right (by decide : 0 < 2) lt
    rw [Nat.pow_succ] at big
    have pos : 0 < 2^q := Nat.pow_pos (by decide)
    omega
  · exact ge

include seed in
theorem noMerge [DecidableEq A] (can : ∀ j ≤ m, ∀ a i, W.Can (t+j) a i)
    (cuts : ∀ u, ∃ b ≤ m, Nonempty ((steps m (Nat.le_refl m)).Screen u b)) :
    Function.Injective F := by
  intro x y e
  by_cases h : x = y
  · exact h
  obtain ⟨b,le,⟨B⟩⟩ := cuts (F y)
  have bound : m+1 ≤ b := bits (cost seed steps [x,y] (by simp [h]) (by simp [e])
    (fun j hj i _ => can j hj _ i) B)
  omega

section Signed
open ActicaCarrier ActicaEffectPair
variable {k d : Nat} {L : Law k} {G : BitVec k → BitVec k} {V : Source G}
  (start : V.State t) (stages : ∀ i, i ≤ m → Stage V (t+i))

include start in
theorem full (can : ∀ j ≤ m, ∀ a i, V.Can (t+j) a i)
    (cuts : ∀ a, ∃ b ≤ m, Nonempty ((stages m (Nat.le_refl m)).Screen a b)) :
    Function.Surjective G := finite.mpr (noMerge start stages can cuts)

theorem missing (c : Coherent L G) (E : Sector L G d)
    (can : ∀ j ≤ m, ∀ i ∈ nulls L, V.Can (t+j) (if j = 0 then V.port t start else 0) i)
    (B : (stages m (Nat.le_refl m)).Screen 0 b) : (k-d)*(m+1) ≤ b := by
  apply bits
  rw [Nat.pow_mul,← c.missing E]
  exact cost start stages _ (distinct _) (fun i hi => (c.null_iff _).mp hi) can B

end Signed
end UHM.TraceCost

import ResponseOrigin
set_option autoImplicit false

/-!
A comparison uses two independently reachable preparations. For each
probe, repeat the comparison on either side of a balance any number of
times. A common command must keep balances and positive signs. Only
the range of gaps has to be reproduced after the command.

Separately, restoration is tested at the initial preparation alone.
The lower bound propagates a successful test to arbitrary contexts.
-/
namespace OperationalNetwork.SourceExchange
open ResponseOrigin
open IntrinsicPorts (run)
open WordResponse (PairLaw effect Erases)

variable {A X : Type} {p : A → X → X} {r : X → Int} {o : X} {q : List A → Int}

structure Trial (p : A → X → X) (o : X) where
  x : X
  y : X
  left : Reach p o x
  right : Reach p o y

def Trial.after (t : Trial p o) (a : A) : Trial p o :=
  ⟨p a t.x,p a t.y,t.left.next a,t.right.next a⟩

def Trial.reverse (t : Trial p o) : Trial p o := ⟨t.y,t.x,t.right,t.left⟩

def gap (r : X → Int) (b : A) (t : Trial p o) := diff p b r t.x - diff p b r t.y

theorem reverseGap (r : X → Int) (b : A) (t : Trial p o) :
    gap r b t.reverse = -gap r b t := by
  simp only [gap,Trial.reverse]
  omega

structure Exchange (p : A → X → X) (r : X → Int) (o : X) : Prop where
  positive : ∀ a b (t : Trial p o), 0 < gap r b t → 0 < gap r b (t.after a)
  balance : ∀ a b (s t : Trial p o) (m n : Nat),
    (m : Int) * gap r b s = (n : Int) * gap r b t →
    (m : Int) * gap r b (s.after a) = (n : Int) * gap r b (t.after a)
  covers : ∀ a b (t : Trial p o), ∃ s : Trial p o, gap r b (s.after a) = gap r b t

theorem Exchange.zero (h : Exchange p r o) (a b : A) (t : Trial p o)
    (e : gap r b t = 0) : gap r b (t.after a) = 0 := by
  have k := h.balance a b t t 1 0 (by rw [e,Int.mul_zero,Int.mul_zero])
  simpa only [Int.natCast_one,Int.natCast_zero,Int.one_mul,Int.zero_mul] using k

theorem Exchange.reflect (h : Exchange p r o) (a b : A) (t : Trial p o)
    (pos : 0 < gap r b (t.after a)) : 0 < gap r b t := by
  by_cases e : gap r b t = 0
  · rw [h.zero a b t e] at pos
    omega
  by_cases neg : gap r b t < 0
  · have no := h.positive a b t.reverse (by rw [reverseGap]; omega)
    change 0 < gap r b (t.after a).reverse at no
    rw [reverseGap] at no
    omega
  omega

/-- The repetitions are measured integers, so two positive gaps
provide their own exact comparison with no fitted scale. -/
theorem Exchange.cross (h : Exchange p r o) (a b : A) (s t : Trial p o)
    (ps : 0 < gap r b s) (pt : 0 < gap r b t) :
    gap r b t * gap r b (s.after a) = gap r b s * gap r b (t.after a) := by
  have k := h.balance a b s t (gap r b t).toNat (gap r b s).toNat
  rw [Int.toNat_of_nonneg (Int.le_of_lt pt),Int.toNat_of_nonneg (Int.le_of_lt ps)] at k
  exact k (Int.mul_comm _ _)

/-- A shrinking gap gives a smaller one by taking its image. An
expanding gap gives a smaller one by taking any preimage of its value.
Neither case requires an inverse action on states. -/
theorem Exchange.fixPositive (h : Exchange p r o) (a b : A) (t : Trial p o)
    (pos : 0 < gap r b t) : gap r b (t.after a) = gap r b t := by
  suffices all : ∀ n : Nat, ∀ s : Trial p o, 0 < gap r b s → gap r b s ≤ n →
      gap r b (s.after a) = gap r b s from
    all (gap r b t).toNat t pos (by omega)
  intro n
  induction n with
  | zero => intro s ps le; omega
  | succ n ih =>
    intro s ps le
    have next := h.positive a b s ps
    by_cases shrink : gap r b (s.after a) < gap r b s
    · have eq := h.cross a b s (s.after a) ps next
      rw [ih (s.after a) next (by omega)] at eq
      exact Int.eq_of_mul_eq_mul_right (Int.ne_of_gt next) eq
    by_cases grow : gap r b s < gap r b (s.after a)
    · obtain ⟨u,back⟩ := h.covers a b s
      have pu := h.reflect a b u (by rw [back]; exact ps)
      have eq := h.cross a b s u ps pu
      rw [back] at eq
      have smaller : gap r b u < gap r b s := by
        apply Int.lt_of_mul_lt_mul_right _ (Int.le_of_lt next)
        rw [eq]
        exact Int.mul_lt_mul_of_pos_left grow ps
      have fix := ih u pu (by omega)
      omega
    omega

theorem Exchange.preserve (h : Exchange p r o) (a b : A) (t : Trial p o) :
    gap r b (t.after a) = gap r b t := by
  by_cases pos : 0 < gap r b t
  · exact h.fixPositive a b t pos
  by_cases zero : gap r b t = 0
  · exact (h.zero a b t zero).trans zero.symm
  have e := h.fixPositive a b t.reverse (by rw [reverseGap]; omega)
  change gap r b (t.after a).reverse = _ at e
  rw [reverseGap,reverseGap] at e
  omega

theorem exchangeIff : Exchange p r o ↔ PairLaw (channel p r o) := by
  constructor
  · intro h
    apply pairIff.mpr
    intro x hx c a b
    have e := h.preserve a b ⟨p c x,x,hx.next c,hx⟩
    simp only [gap,Trial.after,diff] at e ⊢
    omega
  intro h
  have fixed (a b : A) (t : Trial p o) : gap r b (t.after a) = gap r b t := by
    obtain ⟨x,y,⟨v,rfl⟩,⟨w,rfl⟩⟩ := t
    change diff p b r (run p [a] (run p v o)) - diff p b r (run p [a] (run p w o)) =
      diff p b r (run p v o) - diff p b r (run p w o)
    rw [← follow,← follow,increment,increment,h.next,h.next,increment,increment]
    omega
  exact ⟨fun a b t pos => by rw [fixed]; exact pos,
    fun a b s t _ _ eq => by rw [fixed,fixed]; exact eq,
    fun a b t => ⟨t,fixed a b t⟩⟩

/-- Each command can be followed by a program restoring just the
initial reading and the initially available one-step comparisons. -/
def Home (p : A → X → X) (r : X → Int) (o : X) :=
  ∀ a, ∃ u, r (run p (a::u) o) = r o ∧
    ∀ b, diff p b r (run p (a::u) o) = diff p b r o

def Restored (q : List A → Int) (d : List A) :=
  q d = 0 ∧ ∀ b, q (d ++ [b]) = q [b]

def Lower (q : List A → Int) := ∃ floor, ∀ w, floor ≤ q w

variable {d : List A}

theorem Restored.row (test : Restored q d) (h : PairLaw q) (w : List A) :
    effect q d w = 0 := by
  induction w with
  | nil => simp only [effect,List.append_nil,h.zero,Int.sub_self]
  | cons b w ih =>
    change effect q d ([b] ++ w) = _
    rw [h.right,ih,Int.add_zero,effect,test.2,test.1,Int.sub_zero,Int.sub_self]

/-- Repeating a restored word after x incurs the same correction each
time. A negative correction would spend more than any finite budget. -/
theorem Restored.column (test : Restored q d) (h : PairLaw q) (safe : Lower q)
    (x : List A) : 0 ≤ effect q x d := by
  obtain ⟨floor,bound⟩ := safe
  suffices all : ∀ n : Nat, ∀ w, q w - floor ≤ n → 0 ≤ effect q w d from
    all (q x - floor).toNat x (by omega)
  intro n
  induction n with
  | zero =>
    intro w le
    have := bound (w ++ d)
    rw [effect,test.1]
    omega
  | succ n ih =>
    intro w le
    by_cases pass : 0 ≤ effect q w d
    · exact pass
    have next : q (w ++ d) - floor ≤ n := by
      rw [effect,test.1] at pass
      omega
    have more := ih (w ++ d) next
    rw [h.left,test.row h,Int.add_zero] at more
    exact more

/-- To erase the effect of d after a different letter b, use b's
own successful return. Both contributions are nonnegative and their
sum vanishes. No commutation of words is used. -/
theorem Restored.erases (test : Restored q d) (h : PairLaw q) (safe : Lower q)
    (all : ∀ b, ∃ v, Restored q (b::v)) : Erases q d := by
  refine ⟨test.1,fun b => ?_,test.2⟩
  obtain ⟨v,ok⟩ := all b
  have eq : effect q ([b] ++ v) d = 0 := ok.row h d
  rw [h.left] at eq
  have lo := test.column h safe [b]
  have hi := test.column h safe v
  have zero : effect q [b] d = 0 := by omega
  rw [effect,test.1,List.cons_append,List.nil_append] at zero
  omega

theorem Home.tests (home : Home p r o) : ∀ a, ∃ u, Restored (channel p r o) (a::u) := by
  intro a
  obtain ⟨u,base,probes⟩ := home a
  refine ⟨u,by rw [channel,base,Int.sub_self],fun b => ?_⟩
  have e := probes b
  simp only [channel,follow,run,diff] at e base ⊢
  omega

theorem homeIff (h : PairLaw (channel p r o)) (safe : Lower (channel p r o)) :
    Home p r o ↔ Returns p r o := by
  constructor
  · intro home
    apply (returnsIff h).mpr
    intro a
    obtain ⟨u,test⟩ := home.tests a
    exact ⟨u,test.erases h safe home.tests⟩
  intro ret a
  obtain ⟨u,back⟩ := ret a
  exact ⟨u,back o ⟨[],rfl⟩⟩

theorem experimentIff :
    WordResponse.Experiment (channel p r o) ↔
      Exchange p r o ∧ Home p r o ∧ Lower (channel p r o) := by
  constructor
  · intro h
    exact ⟨exchangeIff.mpr h.toPairLaw,
      (homeIff h.toPairLaw h.bounded).mpr ((returnsIff h.toPairLaw).mpr h.cancel),h.bounded⟩
  rintro ⟨exchange,home,low⟩
  have h := exchangeIff.mp exchange
  exact ⟨h,low,(returnsIff h).mp ((homeIff h low).mp home)⟩

theorem sourceIff :
    (Exchange p r o ∧ Home p r o ∧ Lower (channel p r o)) ↔
      Returns p r o ∧ Ordered p r o ∧ Closed p r o ∧ Storage p r o :=
  experimentIff.symm.trans ResponseOrigin.experimentIff

namespace Shear

inductive Command where
  | up | down | add
open Command

def step : Command → Int × Int → Int × Int
  | up, z => (z.1+1,z.2)
  | down, z => (z.1-1,z.2)
  | add, z => (z.1,z.2+z.1)

def read (z : Int × Int) := z.2
def start : Int × Int := (0,0)
def response := channel step read start

theorem pair : PairLaw response := by
  apply pairIff.mpr
  intro x _ c a b
  cases a <;> cases b <;> simp only [diff,step,read] <;> omega

theorem atHome : Home step read start := by
  intro a
  obtain ⟨u,e⟩ : ∃ u, run step (a::u) start = start := by
    cases a with
    | up => exact ⟨[down],rfl⟩
    | down => exact ⟨[up],rfl⟩
    | add => exact ⟨[],rfl⟩
  exact ⟨u,by rw [e]; exact ⟨rfl,fun _ => rfl⟩⟩

/-- At x = 0 the shear fixes the initial state. Its coefficient after
an up command is one and no offered command decreases that coefficient.
Thus even exact home tests do not replace the lower bound. -/
theorem withoutLower :
    Exchange step read start ∧ Home step read start ∧
    ¬ Returns step read start ∧ ¬ Lower response := by
  have nonneg (w : List Command) : 0 ≤ effect response [up] w := by
    induction w with
    | nil => decide
    | cons b w ih =>
      change 0 ≤ effect response [up] ([b] ++ w)
      rw [pair.right]
      exact Int.add_nonneg (by cases b <;> decide) ih
  have fail : ¬ Returns step read start := by
    intro ret
    obtain ⟨u,test⟩ := (returnsIff pair).mp ret add
    change Erases response (add::u) at test
    have e : effect response [up] (add::u) = 0 := by
      rw [effect,test.1,List.cons_append,List.nil_append,test.2.1,Int.sub_self,Int.sub_zero]
    change effect response [up] ([add] ++ u) = 0 at e
    rw [pair.right,show effect response [up] [add] = 1 from rfl] at e
    have := nonneg u
    omega
  exact ⟨exchangeIff.mpr pair,atHome,fail,fun safe => fail ((homeIff pair safe).mp atHome)⟩

end Shear

#print axioms Shear.withoutLower
#print axioms Exchange.fixPositive
#print axioms Exchange.preserve
#print axioms exchangeIff
#print axioms Restored.erases
#print axioms homeIff
#print axioms experimentIff
#print axioms sourceIff
end OperationalNetwork.SourceExchange

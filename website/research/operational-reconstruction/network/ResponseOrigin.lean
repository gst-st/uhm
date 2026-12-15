import ActionMeter
import IntrinsicPorts
set_option autoImplicit false

/-!
Observable conditions for the ordered word experiment. A command acts
on arbitrary hidden states. Only one integer output and its changes are
observed. All hypotheses concern the orbit of the actual preparation.
No exchange of commands or linear space of states is assumed.
-/
namespace OperationalNetwork.ResponseOrigin
open WordResponse
open IntrinsicPorts (run)

variable {A X : Type} {p : A → X → X} {r : X → Int} {o x y : X}

def Reach (p : A → X → X) (o x : X) := ∃ w, run p w o = x

def channel (p : A → X → X) (r : X → Int) (o : X) (w : List A) :=
  r (run p w o) - r o

def diff (p : A → X → X) (a : A) (r : X → Int) (x : X) := r (p a x) - r x

theorem follow (p : A → X → X) (w v : List A) (x : X) :
    run p (w ++ v) x = run p v (run p w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih _

theorem Reach.more (hx : Reach p o x) (w : List A) : Reach p o (run p w x) := by
  obtain ⟨v,rfl⟩ := hx
  exact ⟨v ++ w, follow _ _ _ _⟩

theorem Reach.next (hx : Reach p o x) (a : A) : Reach p o (p a x) := hx.more [a]

theorem increment (p : A → X → X) (r : X → Int) (o : X) (w : List A) (b : A) :
    diff p b r (run p w o) = channel p r o (w ++ [b]) - channel p r o w := by
  simp only [channel,follow,run,diff]
  omega

/-- The words in the eight readings are subsequences of [c,a,b],
in that order. The three commands may coincide. -/
def Vanishing (p : A → X → X) (r : X → Int) (o : X) :=
  ∀ x, Reach p o x → ∀ c a b, diff p c (diff p a (diff p b r)) x = 0

theorem pairIff : PairLaw (channel p r o) ↔ Vanishing p r o := by
  constructor
  · intro h x hx c a b
    have second (y : X) (hy : Reach p o y) :
        diff p a (diff p b r) y = effect (channel p r o) [a] [b] := by
      obtain ⟨w,rfl⟩ := hy
      change diff p b r (run p [a] (run p w o)) - diff p b r (run p w o) = _
      rw [← follow,increment,increment,h.next]
      omega
    rw [diff,second _ (hx.next c),second _ hx,Int.sub_self]
  intro h
  have constant (a b : A) (x : X) (hx : Reach p o x) (w : List A) :
      diff p a (diff p b r) (run p w x) = diff p a (diff p b r) x := by
    induction w generalizing x with
    | nil => rfl
    | cons c w ih =>
      rw [run,ih _ (hx.next c)]
      exact Int.sub_eq_zero.mp (h x hx c a b)
  have same (a b : A) (x : X) (hx : Reach p o x) :
      diff p a (diff p b r) x = diff p a (diff p b r) o := by
    obtain ⟨w,rfl⟩ := hx
    exact constant _ _ _ ⟨[],rfl⟩ w
  have gap (b : A) (x y : X) (hx : Reach p o x) (hy : Reach p o y) (w : List A) :
      diff p b r (run p w x) - diff p b r (run p w y) = diff p b r x - diff p b r y := by
    induction w generalizing x y with
    | nil => rfl
    | cons c w ih =>
      rw [run,run,ih _ _ (hx.next c) (hy.next c)]
      have e := (same c b x hx).trans (same c b y hy).symm
      unfold diff at e ⊢
      omega
  refine ⟨Int.sub_self _,fun a b w => ?_⟩
  have e := gap b (p a o) o ⟨[a],rfl⟩ ⟨[],rfl⟩ w
  simp only [channel,effect,follow,List.cons_append,List.nil_append,run,diff] at e ⊢
  omega

/-- One undo program per command restores the output and every
one-step probe, uniformly over reachable preparations. -/
def Returns (p : A → X → X) (r : X → Int) (o : X) :=
  ∀ a, ∃ u, ∀ x, Reach p o x → r (run p (a::u) x) = r x ∧
    ∀ b, diff p b r (run p (a::u) x) = diff p b r x

theorem returnsOfUndo (h : ∀ a, ∃ u, ∀ x, Reach p o x → run p (a::u) x = x) :
    Returns p r o := by
  intro a
  obtain ⟨u,e⟩ := h a
  exact ⟨u,fun x hx => by rw [e x hx]; exact ⟨rfl,fun _ => rfl⟩⟩

theorem returnsIff (h : PairLaw (channel p r o)) :
    Returns p r o ↔ ∀ a, ∃ u, Erases (channel p r o) (a::u) := by
  constructor
  · intro ret a
    obtain ⟨u,e⟩ := ret a
    obtain ⟨base,probes⟩ := e o ⟨[],rfl⟩
    refine ⟨u,by rw [channel,base,Int.sub_self],fun b => ?_,fun b => ?_⟩
    · exact congrArg (· - r o) (e (p b o) ⟨[b],rfl⟩).1
    have k := probes b
    simp only [channel,follow,run,diff] at k base ⊢
    omega
  intro erases a
  obtain ⟨u,test⟩ := erases a
  refine ⟨u,fun x hx => ?_⟩
  obtain ⟨w,rfl⟩ := hx
  have all := (h.check _).mp test w
  have base := all []
  simp only [List.append_nil,channel,follow] at base
  constructor
  · omega
  intro b
  have e := all [b]
  simp only [channel,follow,run,diff] at e base ⊢
  omega

/-- A nonnegative stock pays for extraction. One transition cannot
increase it by more than the measured increment. -/
def Storage (p : A → X → X) (r : X → Int) (o : X) :=
  ∃ v : X → Int, ∀ x, Reach p o x → 0 ≤ v x ∧ ∀ a, diff p a v x ≤ diff p a r x

theorem storageIff :
    Storage p r o ↔ ∃ floor, ∀ w, floor ≤ channel p r o w := by
  constructor
  · rintro ⟨v,h⟩
    have budget (w : List A) (x : X) (hx : Reach p o x) :
        v (run p w x) - v x ≤ r (run p w x) - r x := by
      induction w generalizing x with
      | nil => simp only [run]; omega
      | cons a w ih =>
        have one := (h x hx).2 a
        have rest := ih _ (hx.next a)
        unfold diff at one
        rw [run]
        omega
    refine ⟨-v o,fun w => ?_⟩
    have := budget w o ⟨[],rfl⟩
    have := (h _ ⟨w,rfl⟩).1
    unfold channel
    omega
  rintro ⟨floor,h⟩
  refine ⟨fun x => r x - r o - floor,fun x hx => ?_⟩
  obtain ⟨w,rfl⟩ := hx
  have := h w
  unfold channel at this
  constructor
  · dsimp; omega
  intro a
  simp only [diff]
  omega

/-- A common command preserves comparisons, including ties, in the
prospective increment of each probe separately. -/
def Ordered (p : A → X → X) (r : X → Int) (o : X) :=
  ∀ a b x y, Reach p o x → Reach p o y → diff p b r x ≤ diff p b r y →
    diff p b r (p a x) ≤ diff p b r (p a y)

/-- Any observed interval can be laid off from any observed value
of the same probe. The witnessing preparation may depend on b.
No command implementing the translation is specified. -/
def Closed (p : A → X → X) (r : X → Int) (o : X) :=
  ∀ b x y z, Reach p o x → Reach p o y → Reach p o z →
    ∃ t, Reach p o t ∧ diff p b r t = diff p b r x + diff p b r y - diff p b r z

theorem orderedOfPair (h : PairLaw (channel p r o)) : Ordered p r o := by
  intro a b x y hx hy le
  obtain ⟨v,rfl⟩ := hx
  obtain ⟨w,rfl⟩ := hy
  change diff p b r (run p [a] (run p v o)) ≤ diff p b r (run p [a] (run p w o))
  rw [← follow,← follow,increment,increment,h.next,h.next]
  rw [increment,increment] at le
  omega

theorem closedOfExperiment (h : WordResponse.Experiment (channel p r o)) : Closed p r o := by
  intro b x y z hx hy hz
  obtain ⟨u,rfl⟩ := hx
  obtain ⟨v,rfl⟩ := hy
  obtain ⟨w,rfl⟩ := hz
  obtain ⟨t,ht⟩ := h.inverse w
  have undo : Undo (channel p r o) w t := ht
  refine ⟨_,⟨u ++ v ++ t,rfl⟩,?_⟩
  have e := h.left (u ++ v) t [b]
  rw [h.left u v,undo.first h.toPairLaw] at e
  unfold effect at e
  simp only [increment]
  omega

theorem Ordered.word (h : Ordered p r o) (w : List A) (b : A)
    (hx : Reach p o x) (hy : Reach p o y) (le : diff p b r x ≤ diff p b r y) :
    diff p b r (run p w x) ≤ diff p b r (run p w y) := by
  induction w generalizing x y with
  | nil => exact le
  | cons a w ih => exact ih (hx.next a) (hy.next a) (h _ _ _ _ hx hy le)

theorem Ordered.strict (h : Ordered p r o) (ret : Returns p r o) (w : List A) (b : A)
    (hx : Reach p o x) (hy : Reach p o y) (lt : diff p b r x < diff p b r y) :
    diff p b r (run p w x) < diff p b r (run p w y) := by
  induction w generalizing x y with
  | nil => exact lt
  | cons a w ih =>
    apply ih (hx.next a) (hy.next a)
    apply Int.lt_of_not_ge
    intro le
    obtain ⟨u,back⟩ := ret a
    have e := h.word u b (hy.next a) (hx.next a) le
    change diff p b r (run p (a::u) y) ≤ diff p b r (run p (a::u) x) at e
    rw [(back y hy).2,(back x hx).2] at e
    exact Int.not_le_of_gt lt e

/-- If a positive gap shrank, translate its image back to the lower
endpoint. The intermediate preparation gives a strictly smaller
shrinking gap. Integer descent rules this out. -/
theorem Ordered.nonshrinking (h : Ordered p r o) (ret : Returns p r o)
    (closed : Closed p r o) (w : List A) (b : A) (hx : Reach p o x)
    (hy : Reach p o y) (le : diff p b r x ≤ diff p b r y) :
    diff p b r y - diff p b r x ≤ diff p b r (run p w y) - diff p b r (run p w x) := by
  suffices all : ∀ n : Nat, ∀ z, Reach p o z → diff p b r x ≤ diff p b r z →
      diff p b r z - diff p b r x ≤ n →
      diff p b r z - diff p b r x ≤ diff p b r (run p w z) - diff p b r (run p w x) from
    all (diff p b r y - diff p b r x).toNat y hy le (by omega)
  intro n
  induction n with
  | zero =>
    intro z hz ge bound
    have := h.word w b hx hz ge
    omega
  | succ n ih =>
    intro z hz ge bound
    have := h.word w b hx hz ge
    apply Int.le_of_not_gt
    intro shrink
    obtain ⟨t,ht,eq⟩ := closed b _ _ _ hx (hz.more w) (hx.more w)
    have smaller := ih t ht (by omega) (by omega)
    have lt := h.strict ret w b ht hz (by omega)
    omega

theorem Ordered.translate (h : Ordered p r o) (ret : Returns p r o)
    (closed : Closed p r o) (a b : A) (hx : Reach p o x) (hy : Reach p o y) :
    diff p a (diff p b r) x = diff p a (diff p b r) y := by
  obtain ⟨u,back⟩ := ret a
  have preserve (s t : X) (hs : Reach p o s) (ht : Reach p o t)
      (le : diff p b r s ≤ diff p b r t) :
      diff p a (diff p b r) s = diff p a (diff p b r) t := by
    have lo := h.nonshrinking ret closed [a] b hs ht le
    have hi := h.nonshrinking ret closed u b (hs.next a) (ht.next a) (h a b _ _ hs ht le)
    have e := (back s hs).2 b
    have f := (back t ht).2 b
    simp only [run] at lo e f
    rw [e,f] at hi
    rw [diff]
    change _ = diff p b r (p a t) - diff p b r t
    omega
  rcases Int.le_total (diff p b r x) (diff p b r y) with le|le
  · exact preserve x y hx hy le
  exact (preserve y x hy hx le).symm

theorem pairOfOrder (ret : Returns p r o) (order : Ordered p r o) (closed : Closed p r o) :
    PairLaw (channel p r o) := by
  apply pairIff.mpr
  intro x hx c a b
  rw [diff,order.translate ret closed a b (hx.next c) hx,Int.sub_self]

theorem experimentIff :
    WordResponse.Experiment (channel p r o) ↔
      Returns p r o ∧ Ordered p r o ∧ Closed p r o ∧ Storage p r o := by
  constructor
  · intro h
    exact ⟨(returnsIff h.toPairLaw).mpr h.cancel,orderedOfPair h.toPairLaw,
      closedOfExperiment h,storageIff.mpr h.bounded⟩
  rintro ⟨ret,order,closed,stock⟩
  have pair := pairOfOrder ret order closed
  exact ⟨pair,storageIff.mp stock,(returnsIff pair).mp ret⟩

namespace Control

def shift (a : Bool) (x : Int) := if a then x + 1 else x - 1

def square (x : Int) := x * x

def kink (n : Nat) (x : Int) := square x + max 0 (x - n)

theorem reversible (a : Bool) (x : Int) : shift (!a) (shift a x) = x := by
  cases a <;> simp [shift]

theorem undo (f : Int → Int) : Returns shift f 0 :=
  returnsOfUndo (fun a => ⟨[!a],fun x _ => reversible a x⟩)

private theorem stock (f : Int → Int) (h : ∀ x, 0 ≤ f x) : Storage shift f 0 :=
  ⟨f,fun x _ => ⟨h x,fun _ => Int.le_refl _⟩⟩

private theorem nonneg (x : Int) : 0 ≤ square x := by
  simpa [square,Int.pow_succ] using Int.sq_nonneg x

theorem squareIncrement (a : Bool) (x : Int) :
    diff shift a square x = if a then 2*x + 1 else 1 - 2*x := by
  cases a <;> simp only [shift,diff,square,ite_true,ite_false,Bool.false_eq_true,
    Int.add_mul,Int.mul_add,Int.sub_mul,Int.mul_sub,Int.one_mul,Int.mul_one] <;> omega

theorem valid : WordResponse.Experiment (channel shift square 0) := by
  have pair : PairLaw (channel shift square 0) := by
    apply pairIff.mpr
    intro x _ c a b
    rw [diff]
    change _ - (diff shift b square (shift a x) - diff shift b square x) = 0
    rw [diff]
    simp only [squareIncrement]
    cases a <;> cases b <;> simp [shift] <;> omega
  exact ⟨pair,storageIff.mp (stock _ nonneg),(returnsIff pair).mp (undo _)⟩

theorem kinkIncrement (n : Nat) (a : Bool) (x : Int) :
    diff shift a (kink n) x =
      if a then 2*x + 1 + (if (n : Int) ≤ x then 1 else 0)
      else 1 - 2*x - (if (n : Int) < x then 1 else 0) := by
  have e := squareIncrement a x
  cases a <;> simp only [diff,kink,shift,ite_true,ite_false,Bool.false_eq_true] at e ⊢ <;>
    split <;> omega

theorem sameOrder (n : Nat) (b : Bool) (x y : Int) :
    diff shift b (kink n) x ≤ diff shift b (kink n) y ↔
    diff shift b square x ≤ diff shift b square y := by
  cases b <;> simp only [kinkIncrement,squareIncrement,ite_true,ite_false,Bool.false_eq_true] <;>
    (repeat' split) <;> constructor <;> intro le <;> omega

theorem ordered (n : Nat) : Ordered shift (kink n) 0 := by
  intro a b x y hx hy le
  rw [sameOrder] at le ⊢
  exact orderedOfPair valid.toPairLaw a b x y hx hy le

private theorem reached (n : Nat) : Reach shift 0 n := by
  induction n with
  | zero => exact ⟨[],rfl⟩
  | succ n ih => exact ih.next true

theorem obstruction (n : Nat) :
    diff shift false (diff shift true (diff shift true (kink n))) n = 1 := by
  rw [diff]
  change _ - (diff shift true (kink n) (shift true n) - diff shift true (kink n) n) = 1
  rw [diff]
  simp only [kinkIncrement,shift,ite_true,ite_false,Bool.false_eq_true]
  (repeat' split) <;> omega

theorem invalid (n : Nat) : ¬ PairLaw (channel shift (kink n) 0) := by
  intro h
  have := pairIff.mp h _ (reached n) false true true
  rw [obstruction] at this
  contradiction

theorem agree (n : Nat) (w : List Bool) (short : w.length ≤ n) :
    channel shift square 0 w = channel shift (kink n) 0 w := by
  have bound (x : Int) : run shift w x ≤ x + w.length := by
    clear short
    induction w generalizing x with
    | nil => simp only [run,List.length_nil]; omega
    | cons a w ih =>
      have := ih (shift a x)
      rw [run,List.length_cons]
      cases a <;> simp only [shift,ite_true,ite_false,Bool.false_eq_true] at this ⊢ <;> omega
  have := bound 0
  unfold channel kink
  omega

/-- Same commands, same initial state, bounded extraction and the same
comparisons of increments. Even exact agreement up to an arbitrary
word length does not certify closure of the increment ranges. -/
theorem finiteAgreement (n : Nat) :
    WordResponse.Experiment (channel shift square 0) ∧
    (∀ w : List Bool, w.length ≤ n → channel shift square 0 w = channel shift (kink n) 0 w) ∧
    Returns shift (kink n) 0 ∧ Ordered shift (kink n) 0 ∧ Storage shift (kink n) 0 ∧
    ¬ Closed shift (kink n) 0 ∧ ¬ PairLaw (channel shift (kink n) 0) := by
  refine ⟨valid,agree n,undo _,ordered n,stock _ ?_,fun closed =>
    invalid n (pairOfOrder (undo _) (ordered n) closed),invalid n⟩
  intro x
  have := nonneg x
  unfold kink
  omega

/-- A new reversible command that leaves the current output invariant
can still reverse the order of prospective increments. -/
def mirror : Option Bool → Int → Int
  | none, x => -x
  | some b, x => shift b x

private theorem accessible (x : Int) : Reach mirror 0 x := by
  have plus (n : Nat) : Reach mirror 0 n := by
    induction n with
    | zero => exact ⟨[],rfl⟩
    | succ n ih => exact ih.next (some true)
  cases x with
  | ofNat n => exact plus n
  | negSucc n => exact (plus (n+1)).next none

theorem withoutOrder :
    Returns mirror square 0 ∧ Closed mirror square 0 ∧ Storage mirror square 0 ∧
    ¬ Ordered mirror square 0 ∧ ¬ PairLaw (channel mirror square 0) := by
  have bad : ¬ Ordered mirror square 0 := by
    intro h
    have e := h none (some true) 0 1 (accessible 0) (accessible 1) (by decide)
    exact (by decide : ¬ diff mirror (some true) square (mirror none 0) ≤
      diff mirror (some true) square (mirror none 1)) e
  refine ⟨returnsOfUndo ?_,?_,⟨square,fun x _ => ⟨nonneg x,fun _ => Int.le_refl _⟩⟩,
    bad,fun h => bad (orderedOfPair h)⟩
  · intro a
    cases a with
    | none => exact ⟨[none],fun x _ => Int.neg_neg x⟩
    | some b => exact ⟨[some (!b)],fun x _ => reversible b x⟩
  intro b x y z _ _ _
  refine ⟨_,accessible (x+y-z),?_⟩
  cases b with
  | none => simp [diff,mirror,square,Int.neg_mul,Int.mul_neg]
  | some a =>
    change diff shift a square _ = diff shift a square x +
      diff shift a square y - diff shift a square z
    cases a <;> simp only [squareIncrement,ite_true,ite_false,Bool.false_eq_true] <;> omega

end Control

#print axioms pairIff
#print axioms returnsIff
#print axioms storageIff
#print axioms pairOfOrder
#print axioms experimentIff
#print axioms Control.finiteAgreement
#print axioms Control.withoutOrder
end OperationalNetwork.ResponseOrigin

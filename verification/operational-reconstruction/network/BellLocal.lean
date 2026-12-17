import BellRouting
import BellDrift
set_option autoImplicit false

/-! Test single commands at reachable preparations. Only two further
commands may be required to test whether an adjacent swap is visible.
Neither composite erasers nor any equality of route totals is supplied. -/
namespace OperationalNetwork.Bell.Local
open WordResponse
variable {A : Type} {q : List A → Int}

def d (a : A) (f : List A → Int) (p : List A) := f (p ++ [a]) - f p

def Swap (n : Nat) (f : List A → Int) :=
  ∀ (p : List A) a b (r : List A), r.length ≤ n →
    f (p ++ [a] ++ [b] ++ r) = f (p ++ [b] ++ [a] ++ r)

structure Source (q : List A → Int) : Prop extends Inventory q where
  reset : ∀ p, ∃ u, ∀ r : List A, r.length ≤ 2 → q (p ++ u ++ r) = q r
  swap : Swap 2 q
  passive : ∀ a b p, d a (d a q) (p ++ [b]) ≤ d a (d a q) p

theorem Swap.lower {n : Nat} (h : Swap (n+1) q) (a : A) : Swap n (d a q) := by
  intro p b c r len
  unfold d
  rw [h p b c r (by omega),List.append_assoc _ r,List.append_assoc _ r]
  rw [h _ _ _ _ (by simp; omega)]

theorem Swap.exchange {n : Nat} (h : Swap n q) (a b : A) :
    d a (d b q) = d b (d a q) := by
  funext p
  have k := h p a b [] (Nat.zero_le _)
  simp only [List.append_nil] at k
  unfold d
  omega

private theorem extend (f : List A → Int)
    (h : ∀ b p, f p ≤ f (p ++ [b])) (p w : List A) : f p ≤ f (p ++ w) := by
  induction w generalizing p with
  | nil => rw [List.append_nil]; exact Int.le_refl _
  | cons a w ih =>
    have k := Int.le_trans (h a p) (ih (p ++ [a]))
    simpa only [List.append_assoc,List.cons_append,List.nil_append] using k

/-- A bounded below integer function on a forward orbit cannot
keep the same strictly negative increment indefinitely. -/
private theorem forward {X : Type} (step : X → X) (f : X → Int) (low : Int)
    (bounded : ∀ p, low ≤ f p)
    (persistent : ∀ p, f (step (step p)) - f (step p) = f (step p) - f p)
    (p : X) : f p ≤ f (step p) := by
  suffices aux : ∀ n : Nat, ∀ x, f x - low ≤ n → f x ≤ f (step x) from
    aux (f p - low).toNat p (by omega)
  intro n
  induction n with
  | zero => intro x e; have := bounded (step x); omega
  | succ n ih =>
    intro x e
    apply Int.le_of_not_gt
    intro bad
    have := ih (step x) (by omega)
    have := persistent x
    omega

namespace Source
variable (h : Source q)
include h

private theorem level (f : List A → Int) (up : ∀ b p, f p ≤ f (p ++ [b]))
    (short : ∀ p, (∀ r : List A, r.length ≤ 2 → q (p ++ r) = q r) → f p = f [])
    (p : List A) : f p = f [] := by
  obtain ⟨u,e⟩ := h.reset p
  have k := extend f up p u
  rw [short _ e] at k
  exact Int.le_antisymm k (extend f up [] p)

omit h in
private theorem detect (a b : A) (p : List A)
    (same : ∀ r : List A, r.length ≤ 2 → q (p ++ r) = q r) :
    d a (d b q) p = d a (d b q) [] := by
  have empty := same [] (by simp)
  rw [List.append_nil] at empty
  unfold d
  rw [List.append_assoc,same _ (by simp),same _ (by simp),same _ (by simp),empty]
  rfl

theorem flat (a : A) (p : List A) : d a (d a q) p = d a (d a q) [] := by
  have e := h.level (fun t => -d a (d a q) t)
    (fun i t => Int.neg_le_neg (h.passive a i t))
    (fun s z => congrArg Int.neg (detect a a s z)) p
  exact Int.neg_inj.mp e

theorem fixed (a b : A) (p : List A) : d a (d a q) (p ++ [b]) = d a (d a q) p :=
  (h.flat a _).trans (h.flat a _).symm

private theorem stay (a b : A) (p : List A) :
    d a (d b q) (p ++ [a]) = d a (d b q) p := by
  have k : d a (d a (d b q)) p = 0 := by
    rw [h.swap.exchange a b,(h.swap.lower a).exchange a b]
    exact Int.sub_eq_zero.mpr (h.fixed a b p)
  exact Int.sub_eq_zero.mp k

theorem affine (a b c : A) (p : List A) : d c (d c (d a (d b q))) p = 0 := by
  rw [(h.swap.lower b).exchange c a,h.swap.exchange c b,
      ((h.swap.lower c).lower b).exchange c a,(h.swap.lower c).exchange c b]
  rw [show d c (d c q) = fun _ => d c (d c q) [] from funext (h.flat c)]
  simp only [d,Int.sub_self]

private theorem double (a b : A) (p : List A) :
    twice q p [a,b] = d a (d a q) [] + d b (d b q) [] + 2*d a (d b q) p := by
  have e := h.flat a (p ++ [b] ++ [b])
  have f := h.flat b (p ++ [a])
  have g := h.flat b p
  have s := h.swap p a b [a,b] (by simp)
  have t := h.swap (p ++ [b]) a b [a] (by simp)
  have j := h.swap (p ++ [b] ++ [a]) a b [] (by simp)
  have z := h.swap p a b [b] (by simp)
  have u := h.swap (p ++ [b]) a b [] (by simp)
  have v := h.swap p a b [] (by simp)
  simp only [d,twice,List.append_assoc,List.append_nil,List.cons_append,List.nil_append]
    at e f g s t j z u v ⊢
  omega

theorem bound (a b : A) (p : List A) :
    0 ≤ d a (d a q) [] + d b (d b q) [] + 2*d a (d b q) p := by
  let w := [a,b]
  let t (n : Nat) := p ++ Drift.train w n
  let f (n : Nat) := q (t n)
  have step (n) : t (n+1) = t n ++ w := by simp [t,Drift.train]
  have form (n) : Drift.delta f (n+1) - Drift.delta f n =
      d a (d a q) [] + d b (d b q) [] + 2*d a (d b q) (t n) := by
    rw [← h.double]
    unfold Drift.delta f twice
    rw [step (n+1),step,List.append_assoc]; unfold w; omega
  have stable (n) : d a (d b q) (t (n+1)) = d a (d b q) (t n) := by
    rw [step,show t n ++ w = t n ++ [a] ++ [b] by simp [w]]
    rw [h.swap.exchange a b,h.stay b a,h.swap.exchange b a,h.stay]
  have k := Drift.noDrop (f := f) ⟨0,fun _ => h.count _⟩ (by
    intro i lt
    have x := form i
    have y := form (i+1)
    rw [stable,show i+1+1 = i+2 from rfl] at y
    omega) 0
  have r := form 0
  rw [show t 0 = p by simp [t,Drift.train]] at r
  omega

theorem constant (a b : A) (p : List A) : d a (d b q) p = d a (d b q) [] := by
  apply h.level
  · intro i t
    apply forward (fun s => s ++ [i]) _ (-(d a (d a q) [] + d b (d b q) []))
    · intro s
      have := h.bound a b s
      have x := h.bound a a []
      have y := h.bound b b []
      omega
    exact fun s => Int.sub_eq_zero.mp (h.affine a b i s)
  exact detect a b

theorem law : PairLaw q := by
  refine ⟨h.blank,fun a b w => ?_⟩
  have delta (p : List A) : d b q (p ++ w) - d b q p = d b q w - d b q [] := by
    induction w generalizing p with
    | nil => simp
    | cons c w ih =>
      have k := ih (p ++ [c])
      have u := ih [c]
      have v := h.constant c b p
      change d b q (p ++ [c]) - d b q p = d b q [c] - d b q [] at v
      simp only [List.append_assoc,List.cons_append,List.nil_append] at k u
      omega
  have e := delta [a]
  simp only [d,List.cons_append,List.nil_append,h.blank,effect] at e ⊢
  omega

theorem route : Routing q := by
  apply (routingIff h.toInventory).mpr
  refine ⟨h.law,⟨0,h.count⟩,fun a => ?_⟩
  obtain ⟨u,e⟩ := h.reset [a]
  have silent := e [] (by simp)
  rw [List.append_nil,h.blank] at silent
  have swap (i : A) (w : List A) : effect q [i] w = effect q w [i] := by
    induction w with
    | nil => simp [effect,h.blank]
    | cons x w ih =>
      have k := h.swap [] i x [] (by simp)
      simp only [List.append_nil,List.nil_append] at k
      change effect q [i] ([x] ++ w) = effect q ([x] ++ w) [i]
      rw [h.law.right,h.law.left,ih]
      unfold effect
      rw [k]
      omega
  refine ⟨u,silent,fun i => ?_,fun i => e [i] (by simp)⟩
  have v := swap i ([a] ++ u)
  unfold effect at v
  rw [e [i] (by simp)] at v
  change q ([i] ++ ([a] ++ u)) = q [i]
  omega

end Source

theorem criterion (q : List A → Int) : Source q ↔ Routing q := by
  refine ⟨Source.route,fun h => ⟨h.toInventory,fun a => ?_,?_,?_⟩⟩
  · obtain ⟨u,e,_⟩ := h.port a
    exact ⟨u,fun r _ => e [] r⟩
  · intro p a b r _
    have k := h.experiment
    have s := k.symm [a] [b]
    have t := k.right [a] [b] r
    have u := k.right [b] [a] r
    have v := k.right p [a] ([b] ++ r)
    have x := k.right p [b] ([a] ++ r)
    have y := k.right p [b] r
    have z := k.right p [a] r
    simp only [effect,List.append_assoc] at s t u v x y z ⊢
    omega
  intro a b p
  have fixed (l) : d a (d a q) l = sq q [a] := by
    have k := h.twiceAt l [a] []
    simp only [d,List.append_nil,List.append_assoc] at k ⊢
    omega
  rw [fixed,fixed]
  exact Int.le_refl _

#print axioms Source.bound
#print axioms Source.law
#print axioms criterion
end OperationalNetwork.Bell.Local

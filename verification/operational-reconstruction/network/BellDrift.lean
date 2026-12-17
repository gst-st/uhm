import BellPrefix
import WordControls
set_option autoImplicit false

/-! Repeated increments of an ordered counter. The raw counter can
drift to minus infinity and can distinguish the two orders. Only its
measured second difference is used as the response channel. -/
namespace OperationalNetwork.Bell.Drift
open WordResponse
variable {A B : Type} {q : List A → Int}

def train (w : List A) : Nat → List A
  | 0 => []
  | n+1 => train w n ++ w

/-! A separate sign criterion requiring no pair law. If a strict
decrease in consecutive increments persists, integer increments
eventually become negative and force the readings below any floor. -/
def delta (f : Nat → Int) (n : Nat) := f (n+1) - f n

def Propagates (f : Nat → Int) :=
  ∀ i j, delta f i < delta f j → delta f (i+1) < delta f (j+1)

theorem noDrop {f : Nat → Int} (low : ∃ floor : Int, ∀ n, floor ≤ f n)
    (step : ∀ i, delta f (i+1) < delta f i → delta f (i+2) < delta f (i+1)) (n : Nat) :
    delta f n ≤ delta f (n+1) := by
  apply Int.le_of_not_gt
  intro bad
  have fall (k : Nat) : delta f (n+k+1) < delta f (n+k) ∧
      delta f (n+k) ≤ delta f n - k := by
    induction k with
    | zero => exact ⟨bad,by rw [Nat.add_zero]; omega⟩
    | succ k ih =>
      rw [← Nat.add_assoc]
      exact ⟨step _ ih.1,by omega⟩
  let m := (delta f n).toNat + 1
  have down (k : Nat) : f (n+m+k) ≤ f (n+m) - k := by
    induction k with
    | zero => rw [Nat.add_zero]; omega
    | succ k ih =>
      have e := (fall (m+k)).2
      rw [← Nat.add_assoc] at e
      have lt : delta f (n+m+k) < 0 := by unfold m at *; omega
      rw [delta] at lt
      rw [← Nat.add_assoc]
      omega
  obtain ⟨floor,safe⟩ := low
  let k := (f (n+m) - floor).toNat + 1
  have a := safe (n+m+k)
  have b := down k
  unfold k at *
  omega

theorem ordered {f : Nat → Int} (low : ∃ floor : Int, ∀ n, floor ≤ f n)
    (order : Propagates f) (n : Nat) : delta f n ≤ delta f (n+1) :=
  noDrop low (fun i => order (i+1) i) n

theorem positiveTwice (w : List A) (low : ∃ floor : Int, ∀ n, floor ≤ q (train w n))
    (order : Propagates (fun n => q (train w n))) : 0 ≤ twice q [] w := by
  have k := ordered low order 0
  simp only [twice,delta,train,List.nil_append] at k ⊢
  omega

namespace Cubic
def cube (x : Int) := x*x*x
def read (w : List Unit) := cube w.length

private theorem scale (w : List Unit) (n : Nat) :
    read (train w n) = cube n * read w := by
  have len : (train w n).length = n * w.length := by
    induction n with
    | zero => simp [train]
    | succ n ih => rw [train,List.length_append,ih,Nat.succ_mul]
  rw [read,len,Int.natCast_mul,read]
  simp only [cube,Int.mul_assoc,Int.mul_left_comm,Int.mul_comm]

private theorem strict (n : Nat) :
    delta (fun i => cube i) n < delta (fun i => cube i) (n+1) := by
  simp only [delta,cube,Int.natCast_succ,Int.add_mul,Int.mul_add,Int.one_mul,Int.mul_one,
    Int.mul_assoc]
  omega

private theorem propagate (w : List Unit) : Propagates (fun n => read (train w n)) := by
  have mono (i j : Nat) (le : i ≤ j) :
      delta (fun n => cube n) i ≤ delta (fun n => cube n) j := by
    induction le with
    | refl => exact Int.le_refl _
    | step _ ih => exact Int.le_trans ih (Int.le_of_lt (strict _))
  have factor (n : Nat) :
      delta (fun i => read (train w i)) n = delta (fun i => cube i) n * read w := by
    simp only [delta,scale,Int.sub_mul]
  intro i j lt
  rw [factor,factor] at lt ⊢
  by_cases nil : w.length = 0
  · rw [read,nil,show cube (↑(0 : Nat)) = 0 from rfl,Int.mul_zero,Int.mul_zero] at lt
    exact False.elim (Int.lt_irrefl _ lt)
  have pos : 0 < (w.length : Int) := by omega
  have live : 0 < read w := Int.mul_pos (Int.mul_pos pos pos) pos
  have small := Int.lt_of_mul_lt_mul_right lt (Int.le_of_lt live)
  have ij : i < j := by
    apply Decidable.byContradiction
    intro bad
    exact Int.not_lt_of_ge (mono j i (by omega)) small
  exact Int.mul_lt_mul_of_pos_right (Int.lt_of_le_of_lt (mono (i+1) j ij) (strict j)) live

/-- All powers of every program pass the order and floor tests.
The endpoint correction still varies with the middle word. -/
theorem control : (∀ w, 0 ≤ read w) ∧
    (∀ w, Propagates (fun n => read (train w n))) ∧ ¬ PairLaw read := by
  refine ⟨fun w => ?_,propagate,fun h => ?_⟩
  · have p := Int.natCast_nonneg w.length
    exact Int.mul_nonneg (Int.mul_nonneg p p) p
  have k := h.ends () () [()]
  exact (by decide : read [(),(),()] - read [(),()] - read [(),()] + read [()] ≠
      effect read [()] [()]) k
end Cubic

/-! From here on the endpoint law is assumed. It turns the entire
sequence of increments into an affine progression. -/
def increment (q : List A → Int) (p w : List A) (n : Nat) :=
  q (p ++ train w (n+1)) - q (p ++ train w n)

/-- A separate lower bound for each fixed program, starting at rest.
Neither the initial increment nor the bound has to be positive. -/
def Stable (q : List A → Int) :=
  ∀ w, ∃ floor : Int, ∀ n, floor ≤ increment q [] w n

theorem affine (h : PairLaw q) (p w : List A) (n : Nat) :
    increment q p w n = q (p ++ w) - q p + (n : Int) * sq q w := by
  induction n with
  | zero => simp [increment,train]
  | succ n ih =>
    have k := preparation h (p ++ train w n) w
    simp only [increment,train,twice,List.append_assoc,Int.natCast_succ,Int.add_mul,
      Int.one_mul] at k ih ⊢
    omega

/-- Negative curvature gives a finite crossing of every proposed
increment floor, from any prior history. -/
theorem runaway (h : PairLaw q) {w : List A} (neg : sq q w < 0) (p : List A) (floor : Int) :
    ∃ N : Nat, ∀ n ≥ N, increment q p w n < floor := by
  refine ⟨(q (p ++ w) - q p - floor).toNat + 1, fun n big => ?_⟩
  have k := Int.mul_le_mul_of_nonneg_left (show sq q w ≤ -1 by omega) (Int.natCast_nonneg n)
  rw [Int.mul_neg_one] at k
  rw [affine h]
  omega

theorem boundedIff (h : PairLaw q) (p w : List A) :
    (∃ floor : Int, ∀ n, floor ≤ increment q p w n) ↔ 0 ≤ sq q w := by
  constructor
  · rintro ⟨floor,low⟩
    apply Decidable.byContradiction
    intro bad
    obtain ⟨n,k⟩ := runaway h (w := w) (by omega) p floor
    exact Int.not_lt_of_ge (low n) (k n (Nat.le_refl _))
  intro pos
  refine ⟨q (p ++ w) - q p, fun n => ?_⟩
  rw [affine h]
  have := Int.mul_nonneg (Int.natCast_nonneg n) pos
  omega

theorem stableIff (h : PairLaw q) : Stable q ↔ ∀ w, 0 ≤ sq q w :=
  forall_congr' (boundedIff h [])

theorem flat (h : PairLaw q) (p w : List A) (zero : sq q w = 0) (n : Nat) :
    q (p ++ train w n) = q p + (n : Int) * (q (p ++ w) - q p) := by
  induction n with
  | zero => simp [train]
  | succ n ih =>
    have k := affine h p w n
    rw [increment,zero,Int.mul_zero] at k
    rw [Int.natCast_succ,Int.add_mul,Int.one_mul]
    omega

theorem polar (h : PairLaw q) (x y : List A) :
    effect (sq q) x y = effect q x y + effect q y x := by
  change sq q (x ++ y) - sq q x - sq q y = _
  unfold sq
  rw [h.left,h.right,h.right]
  omega

theorem doubled (h : PairLaw q) (w : List A) : sq (sq q) w = 2*sq q w := by
  rw [sq,polar h]
  unfold sq
  omega

theorem pairedLaw (h : PairLaw q) : PairLaw (sq q) := by
  refine ⟨by simp [sq,effect,h.zero],fun a b w => ?_⟩
  have e : effect (sq q) ([a] ++ w) [b] =
      effect (sq q) [a] [b] + effect (sq q) w [b] := by
    rw [polar h,polar h,polar h,h.left,h.right]
    omega
  simp only [effect,List.cons_append,List.nil_append] at e ⊢
  omega

/-- Each proposed reset need only avoid increasing the reading on
single-command probes placed after it. -/
def Cancel (q : List A → Int) :=
  ∀ a, ∃ u, ∀ b, sq q ((a :: u) ++ [b]) ≤ sq q [b]

theorem erases (h : PairLaw q) (s : Stable q) (d : List A)
    (test : ∀ b, sq q (d ++ [b]) ≤ sq q [b]) : Erases (sq q) d := by
  have law := pairedLaw h
  have pos := (stableIff h).mp s
  have nonpos (x : List A) : effect (sq q) d x ≤ 0 := by
    induction x with
    | nil => rw [effect,List.append_nil,law.zero,Int.sub_zero,Int.sub_self]; exact Int.le_refl _
    | cons b x ih =>
      have one : effect (sq q) d [b] ≤ 0 := by
        have := test b
        have := pos d
        unfold effect
        omega
      change effect (sq q) d ([b] ++ x) ≤ 0
      rw [law.right]
      omega
  have z : sq (sq q) d ≤ 0 := nonpos d
  rw [doubled h] at z
  have zero : sq q d = 0 := by have := pos d; omega
  have commute (x : List A) : sq q (x ++ d) = sq q (d ++ x) := by
    have a := polar h x d
    have b := polar h d x
    change sq q (x ++ d) - sq q x - sq q d = _ at a
    change sq q (d ++ x) - sq q d - sq q x = _ at b
    omega
  have keep (b : A) : sq q (d ++ [b]) = sq q [b] := by
    have k := test b
    apply Decidable.byContradiction
    intro bad
    let n := (sq q [b]).toNat + 1
    have p := pos ([b] ++ train d n)
    rw [flat law [b] d (by rw [doubled h,zero,Int.mul_zero]),commute] at p
    have l := Int.mul_le_mul_of_nonneg_left
      (show sq q (d ++ [b]) - sq q [b] ≤ -1 by omega) (Int.natCast_nonneg n)
    rw [Int.mul_neg_one] at l
    unfold n at *
    omega
  exact ⟨zero,fun a => (commute [a]).trans (keep a),keep⟩

theorem experiment (h : PairLaw q) (s : Stable q) (c : Cancel q) : Experiment (sq q) := by
  refine ⟨pairedLaw h,⟨0,(stableIff h).mp s⟩,fun a => ?_⟩
  obtain ⟨u,t⟩ := c a
  exact ⟨u,erases h s _ t⟩

theorem experimentIff (h : PairLaw q) : Experiment (sq q) ↔ Stable q ∧ Cancel q := by
  constructor
  · intro e
    refine ⟨(stableIff h).mpr (fun w => ?_),fun a => ?_⟩
    · have k : 0 ≤ sq (sq q) w := e.positive w
      rw [doubled h] at k
      omega
    obtain ⟨u,t⟩ := e.cancel a
    exact ⟨u,fun b => Int.le_of_eq (t.2.2 b)⟩
  rintro ⟨s,c⟩
  exact experiment h s c

theorem fromErasers (h : PairLaw q) (c : ∀ a, ∃ u, Erases q (a :: u)) : Cancel q := by
  intro a
  obtain ⟨u,t⟩ := c a
  have undo := (h.check _).mp t
  refine ⟨u,fun b => ?_⟩
  have f := undo [] ([b] ++ (a :: u) ++ [b])
  have g := undo [b] [b]
  have k := t.2.2 b
  simp only [sq,effect,List.append_assoc,List.nil_append] at f g k ⊢
  omega

theorem old (e : Experiment q) : Stable q ∧ Cancel q :=
  ⟨(stableIff e.toPairLaw).mpr e.positive,fromErasers e.toPairLaw e.cancel⟩

namespace Skew
open WordControls WordControls.Signed WordControls.Signed.Command

/-- Squared first displacement plus oriented area from the ordered
pairs of the two signed command axes. -/
def read (w : List Command) :=
  weight first w * weight first w + pairs first second w - pairs second first w

private theorem total (u : A → Int) (p t : List A) :
    weight u (p ++ t) = weight u p + weight u t := by
  induction p with
  | nil => simp [weight]
  | cons a p ih => simp only [List.cons_append,weight,ih,Int.add_assoc]

private theorem joinPairs (u v : A → Int) (p t : List A) :
    pairs u v (p ++ t) = pairs u v p + pairs u v t + weight u p * weight v t := by
  induction p with
  | nil => simp [weight,pairs]
  | cons a p ih =>
    simp only [List.cons_append,pairs,weight,total,ih,Int.mul_add,Int.add_mul]
    omega

theorem response (p t : List Command) :
    effect read p t = 2 * (weight first p * weight first t) +
      weight first p * weight second t - weight second p * weight first t := by
  simp only [effect,read,total,joinPairs,Int.mul_add,Int.mul_comm]
  omega

theorem law : PairLaw read := by
  refine ⟨rfl,fun a b w => ?_⟩
  have k : effect read ([a] ++ w) [b] = effect read [a] [b] + effect read w [b] := by
    simp only [response,total,Int.add_mul,Int.mul_add]
    omega
  simp only [effect,List.cons_append,List.nil_append] at k ⊢
  omega

theorem stable : Stable read := by
  apply (stableIff law).mpr
  intro w
  have p := Int.sq_nonneg (weight first w)
  simp only [sq,response,Int.pow_succ,Int.pow_zero,Int.one_mul,Int.mul_comm] at p ⊢
  omega

theorem eraser (a : Command) : Erases read [a,opposite a] := by
  refine ⟨?_,fun b => ?_,fun b => ?_⟩
  · cases a <;> decide
  · cases a <;> cases b <;> decide
  · cases a <;> cases b <;> decide

def loop := [y,x,negY,negX]

/-- Even exact raw erasers coexist with an asymmetric response,
a live direction and linear descent along a flat loop. -/
theorem control : PairLaw read ∧ Stable read ∧ Cancel read ∧ 0 < sq read [x] ∧
    effect read [x] [y] ≠ effect read [y] [x] ∧ sq read loop = 0 ∧
    (∀ n, read (train loop n) = -2*(n : Int)) ∧ ¬ (∃ floor, ∀ w, floor ≤ read w) := by
  have down (n : Nat) : read (train loop n) = -2*(n : Int) := by
    have k := flat law [] loop (by decide) n
    rw [List.nil_append,List.nil_append,law.zero,Int.sub_zero,Int.zero_add,Int.mul_comm] at k
    exact k
  refine ⟨law,stable,fromErasers law (fun a => ⟨[opposite a],eraser a⟩),
    by decide,by decide,by decide,down,?_⟩
  rintro ⟨floor,bound⟩
  have k := bound (train loop ((-floor).toNat + 1))
  rw [down] at k
  omega
end Skew

/-! Passing from q to sq q doubles the second differences. Rescale
the recorded masses by that same factor. This allows the original
signed-word experiment and its defect inequality to be used unchanged. -/
private def twiceCounts (c : Counts) : Counts :=
  ⟨2*c.pp,2*c.pm,2*c.mp,2*c.mm,by
    obtain ⟨a,b,d,e⟩ := c.nonneg
    exact ⟨by omega,by omega,by omega,by omega⟩⟩

private def lift (r : Row A) : Row A := ⟨sq r.q,r.a,r.b⟩

private theorem calibrate {r : Row A} {C : Bool → Counts} {D : Int}
    (h : PairLaw r.q) (dyn : Experiment (sq r.q))
    (mass : ∀ j, (C j).size = D) (fit : r.Match C) :
    (lift r).Calibrated (fun j => twiceCounts (C j)) (2*D) := by
  apply (lift r).calibrate dyn
  · intro j
    rw [← mass j]
    simp only [Counts.size,twiceCounts,Int.mul_add]
  intro j
  have k := fit j
  simp only [Counts.oneLeft,Counts.oneRight,Counts.together,lift,doubled h] at k ⊢
  rw [k.1,k.2.1,k.2.2]
  simp only [twiceCounts,Counts.size,Counts.agree]
  exact ⟨by omega,by omega,by omega⟩

private theorem doubleScore (C : Box) :
    score (fun i j => twiceCounts (C i j)) = 2*score C := by
  simp only [score,Counts.cross,twiceCounts,Int.mul_add,Int.mul_sub]

variable {C : Box} {D : Int} {l : Row A} {r : Row B}

theorem defect (f : Fair C D) (p : PairLaw l.q) (t : PairLaw r.q)
    (u : Stable l.q) (v : Stable r.q) (x : Cancel l.q) (y : Cancel r.q)
    (a : l.Match (C false)) (b : r.Match (C true)) :
    score C * score C ≤ allowance D (l.overlap-r.overlap) := by
  have pos := f.1
  have k := Bell.defect (C := fun i j => twiceCounts (C i j)) (D := 2*D) (by omega)
    (calibrate p (experiment p u x) (f.2 false) a)
    (calibrate t (experiment t v y) (f.2 true) b)
  have overL : (lift l).overlap = 2*l.overlap := doubled p _
  have overR : (lift r).overlap = 2*r.overlap := doubled t _
  rw [doubleScore,overL,overR,← Int.mul_sub] at k
  generalize l.overlap-r.overlap = gap at k ⊢
  generalize score C = S at k ⊢
  simp only [allowance,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] at k ⊢
  simp only [← Int.mul_assoc] at k ⊢
  omega

theorem tsirelson (f : Fair C D) (p : PairLaw l.q) (t : PairLaw r.q)
    (u : Stable l.q) (v : Stable r.q) (x : Cancel l.q) (y : Cancel r.q)
    (a : l.Match (C false)) (b : r.Match (C true)) (shared : l.overlap = r.overlap) :
    score C * score C ≤ 8*D*D := by
  have k := defect f p t u v x y a b
  simpa only [allowance,shared,Int.sub_self,Int.mul_zero,Int.add_zero] using k

theorem common {p a b : Bool → List A} (f : Fair C D) (h : PairLaw q)
    (s : Stable q) (c : Cancel q) (cal : Check q p a b C) :
    score C * score C ≤ 8*D*D := by
  have rows := (checked h).mp cal
  exact tsirelson f h h s s c c (rows false) (rows true) rfl

#print axioms positiveTwice
#print axioms Cubic.control
#print axioms stableIff
#print axioms experimentIff
#print axioms old
#print axioms Skew.control
#print axioms defect
#print axioms common
end OperationalNetwork.Bell.Drift

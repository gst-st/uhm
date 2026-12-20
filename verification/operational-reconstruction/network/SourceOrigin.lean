import Std
set_option autoImplicit false

/-! Start with an arbitrary operation on the successive stages of a
source. Even the size of a diagonal step is unknown. A shared readout
groups successive stages, starting at every possible origin. -/
namespace UHM.Source
abbrev Table := Nat → Nat → Nat

def address (m : Table) (i : Nat) : Nat → Nat
  | 0 => i
  | n+1 => m (address m i n) (address m i n)

def run (m : Table) (i j : Nat) : Nat → Nat
  | 0 => j
  | n+1 => m (address m i n) (run m i j n)

def observe (b s i : Nat) := (i+s)/b

structure Scale (m : Table) (b t : Nat) : Prop where
  wide : 1 < b
  same : ∀ i j s, observe b s (run m i j t) = m (observe b s i) (observe b s j)

variable {m : Table} {b t : Nat}

def speed (m : Table) := m 0 0

theorem Scale.shift (h : Scale m b t) (i j : Nat) : m (i+1) (j+1) = m i j+1 := by
  have pos : 0 < b := by have := h.wide; omega
  have e := h.same (b*i) (b*j) b
  have f := h.same (b*i) (b*j) 0
  simp only [observe,Nat.add_zero,Nat.add_div_right _ pos,Nat.mul_div_cancel_left _ pos] at e f
  omega

theorem Scale.translate (h : Scale m b t) (i j k : Nat) :
    m (i+k) (j+k) = m i j+k := by
  induction k with
  | zero => rfl
  | succ k ih => rw [←Nat.add_assoc,←Nat.add_assoc,h.shift,ih]; omega

theorem Scale.diagonal (h : Scale m b t) (i : Nat) : m i i = i+speed m := by
  have e := h.translate 0 0 i
  rw [Nat.zero_add,Nat.add_comm (m 0 0)] at e
  exact e

theorem Scale.orbit (h : Scale m b t) (i n : Nat) : address m i n = i+n*speed m := by
  induction n with
  | zero => simp [address]
  | succ n ih => rw [address,h.diagonal,ih,Nat.succ_mul,Nat.add_assoc]

theorem self (m : Table) (i n : Nat) : run m i i n = address m i n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih];rfl

theorem Scale.clock (h : Scale m b t) (active : 0 < speed m) : t = b := by
  have pos : 0 < b := by have := h.wide; omega
  have test (s : Nat) (lt : s < b) : (t * speed m+s)/b = speed m := by
    have e := h.same 0 0 s
    rw [self,h.orbit] at e
    simpa only [observe,Nat.zero_add,Nat.div_eq_of_lt lt,speed] using e
  have lo := (Nat.le_div_iff_mul_le pos).mp (Nat.le_of_eq (test 0 pos).symm)
  have hi := (Nat.div_lt_iff_lt_mul pos).mp
    (show (t*speed m+(b-1))/b < speed m+1 by rw [test _ (by omega)]; omega)
  rw [Nat.succ_mul] at hi
  have eq : t*speed m = b*speed m := by rw [Nat.mul_comm b]; omega
  exact Nat.eq_of_mul_eq_mul_right active eq

private theorem stepBin (wide : 1 < b) (i : Nat) :
    observe b 0 (b*i+(b-1)) = i ∧ observe b 1 (b*i+(b-1)) = i+1 ∧
    observe b 0 (b*i) = i ∧ observe b 1 (b*i) = i := by
  have pos : 0 < b := by omega
  unfold observe
  simp only [Nat.add_zero]
  rw [Nat.mul_add_div pos,
    Nat.div_eq_of_lt (show b-1 < b by omega),Nat.add_zero,
    Nat.add_assoc,show b-1+1=b by omega,Nat.mul_add_div pos,Nat.div_self pos,
    Nat.mul_div_cancel_left _ pos,Nat.mul_add_div pos,Nat.div_eq_of_lt wide]
  exact ⟨rfl,rfl,rfl,rfl⟩

/-- Monotonicity in the command slot follows from the scale experiment,
even when the underlying evaluation imposes it only in the signal slot. -/
theorem Scale.adjacent (h : Scale m b t) (i j : Nat) :
    m i j ≤ m (i+1) j ∧ m i j ≤ m i (j+1) := by
  obtain ⟨a,c,d,e⟩ := stepBin h.wide i
  obtain ⟨f,g,k,l⟩ := stepBin h.wide j
  have mono (x y : Nat) : m (observe b 0 x) (observe b 0 y) ≤ m (observe b 1 x) (observe b 1 y) := by
    rw [←h.same,←h.same]
    exact Nat.div_le_div_right (by omega)
  have left := mono (b*i+(b-1)) (b*j)
  have right := mono (b*i) (b*j+(b-1))
  rw [a,c,k,l] at left
  rw [d,e,f,g] at right
  exact ⟨left,right⟩

theorem Scale.left (h : Scale m b t) {i a : Nat} (le : i ≤ a) (j : Nat) :
    m i j ≤ m a j := by
  induction le with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (h.adjacent _ _).1

theorem Scale.right (h : Scale m b t) (i : Nat) {j x : Nat} (le : j ≤ x) :
    m i j ≤ m i x := by
  induction le with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (h.adjacent _ _).2

/-- Unsigned remaining gaps in the frame of the updating command.
Lag is the command's lead, lead is the signal's lead. -/
def lag (m : Table) (n : Nat) := n+speed m-m n 0
def lead (m : Table) (n : Nat) := m 0 n-speed m
def repeatGap (f : Nat → Nat) (n : Nat) : Nat → Nat
  | 0 => n
  | s+1 => f (repeatGap f n s)

structure Gap (f : Nat → Nat) (b : Nat) : Prop where
  wide : 1 < b
  below : ∀ x, f x ≤ x
  mono : ∀ x y, x ≤ y → f x ≤ f y
  slope : ∀ x y, x ≤ y → f y + x ≤ f x + y
  dilate : ∀ n, repeatGap f (n*b) b = f n*b

variable {f : Nat → Nat}

theorem Gap.shrink (g : Gap f b) (x s : Nat) : repeatGap f x s ≤ x := by
  induction s with
  | zero => exact Nat.le_refl _
  | succ s ih => exact Nat.le_trans (g.below _) ih

private theorem first (f : Nat → Nat) (x s : Nat) :
    repeatGap f x (s+1) = repeatGap f (f x) s := by
  induction s with
  | zero => rfl
  | succ s ih => exact congrArg f ih

private theorem cost (g : Gap f b) (x s n : Nat) (gt : f n < repeatGap f x s) :
    repeatGap f x s + n*s ≤ x + f n*s := by
  induction s generalizing x with
  | zero => simp only [repeatGap,Nat.mul_zero,Nat.add_zero];exact Nat.le_refl _
  | succ s ih =>
    rw [first] at gt ⊢
    have a := ih (f x) gt
    have u := g.shrink (f x) s
    have h : n ≤ x := by
      by_cases e : x ≤ n
      · have := g.mono _ _ e;omega
      omega
    have := g.slope _ _ h
    rw [Nat.mul_succ,Nat.mul_succ]
    omega

/-- Once some gap survives, the amount closed must remain constant.
This uses only aligned data after order has been recovered. -/
theorem Gap.plateau (g : Gap f b) {n : Nat} (pos : 0 < f n) :
    f (n*b)+n = f n+n*b := by
  have more : f n < f n*b := by
    have := Nat.mul_lt_mul_of_pos_left g.wide pos
    rwa [Nat.mul_one] at this
  have nn : n ≤ n*b := by
    have := Nat.mul_le_mul_left n (show 1 ≤ b by have := g.wide;omega)
    rwa [Nat.mul_one] at this
  have hi := g.slope _ _ nn
  have iter := g.dilate n
  cases b with
  | zero => omega
  | succ b =>
    rw [first] at iter
    have lo := cost g (f (n*(b+1))) b n (by omega)
    rw [iter,Nat.mul_succ (f n)] at lo
    rw [Nat.mul_succ n] at lo hi ⊢
    omega

theorem Gap.ray (g : Gap f b) {n : Nat} (pos : 0 < f n) (x : Nat) (le : n ≤ x) :
    f x+n = f n+x := by
  induction le with
  | refl => rfl
  | @step x le ih =>
    change n ≤ x at le
    change f (x+1)+n = f n+(x+1)
    have h := g.plateau (show 0 < f x by omega)
    have step : x+1 ≤ x*b := by
      have u := g.below n
      have := Nat.mul_lt_mul_of_pos_left g.wide (show 0 < x by omega)
      rw [Nat.mul_one] at this
      omega
    have hi := g.slope x (x+1) (by omega)
    have lo := g.slope (x+1) (x*b) step
    omega

theorem Scale.box (h : Scale m b t) (i j : Nat) :
    speed m ≤ m i j ∧ m i j ≤ max i j + speed m := by
  have a := Nat.le_trans (h.left (Nat.zero_le i) 0) (h.right i (Nat.zero_le j))
  have d := Nat.le_trans (h.left (Nat.le_max_left i j) j)
    (h.right (max i j) (Nat.le_max_right i j))
  rw [h.diagonal] at d
  exact ⟨a,d⟩

theorem Scale.aligned (h : Scale m b t) (i j : Nat) :
    run m (i*b) (j*b) t = m i j*b := by
  have pos : 0 < b := by have := h.wide;omega
  have pair (s : Nat) (lt : s < b) :
      (run m (i*b) (j*b) t+s)/b = m i j := by
    have e := h.same (i*b) (j*b) s
    have div (u : Nat) : observe b s (u*b) = u := by
      unfold observe
      rw [Nat.mul_comm,Nat.mul_add_div pos,Nat.div_eq_of_lt lt,Nat.add_zero]
    rw [div i,div j] at e
    exact e
  have lo := (Nat.le_div_iff_mul_le pos).mp (Nat.le_of_eq (pair 0 pos).symm)
  have hi := (Nat.div_lt_iff_lt_mul pos).mp
    (show (run m (i*b) (j*b) t+(b-1))/b < m i j+1 by rw [pair _ (by omega)];omega)
  rw [Nat.succ_mul] at hi
  omega

theorem Scale.behind (h : Scale m b t) (n s : Nat) :
    run m 0 n s = address m 0 s + repeatGap (lead m) n s := by
  induction s with
  | zero => rw [run,address,repeatGap,Nat.zero_add]
  | succ s ih =>
    rw [run,ih,address,h.diagonal,repeatGap]
    have step := h.translate 0 (repeatGap (lead m) n s) (address m 0 s)
    rw [Nat.zero_add,Nat.add_comm _ (address m 0 s)] at step
    rw [step]
    have := (h.box 0 (repeatGap (lead m) n s)).1
    unfold lead at *
    omega

theorem Scale.ahead (h : Scale m b t) (n s : Nat) :
    address m n s = run m n 0 s + repeatGap (lag m) n s := by
  induction s with
  | zero => rw [run,address,repeatGap,Nat.zero_add]
  | succ s ih =>
    rw [address,h.diagonal,run,ih,repeatGap]
    have step := h.translate (repeatGap (lag m) n s) 0 (run m n 0 s)
    rw [Nat.zero_add,Nat.add_comm _ (run m n 0 s)] at step
    rw [step]
    have u := (h.box (repeatGap (lag m) n s) 0).2
    unfold lag at *
    omega

private theorem diff (x y d b : Nat) (le : y ≤ x) (eq : x*b = y*b + d) :
    d = (x-y)*b := by
  have h := Nat.mul_le_mul_right b le
  rw [Nat.sub_mul]
  omega

theorem Scale.signal (h : Scale m b t) (pos : 0 < speed m) : Gap (lead m) b := by
  refine ⟨h.wide,?_,?_,?_,?_⟩
  · intro x; have := h.box 0 x; unfold lead; omega
  · intro x y le; have := h.right 0 le; unfold lead;omega
  · intro x y le
    have step := h.translate 0 x (y-x)
    rw [Nat.zero_add, Nat.add_sub_of_le le] at step
    have lo := (h.box 0 x).1
    have hi := h.left (Nat.zero_le (y-x)) y
    unfold lead; omega
  intro n
  have e := h.behind (n*b) t
  rw [show 0 = 0*b from (Nat.zero_mul b).symm] at e
  rw [h.aligned,Nat.zero_mul,h.orbit,h.clock pos,Nat.zero_add,Nat.mul_comm b] at e
  exact diff _ _ _ _ (h.box 0 n).1 e

theorem Scale.command (h : Scale m b t) (pos : 0 < speed m) : Gap (lag m) b := by
  refine ⟨h.wide,?_,?_,?_,?_⟩
  · intro x; have := h.box x 0; unfold lag; omega
  · intro x y le
    have step := h.translate x 0 (y-x)
    rw [Nat.zero_add, Nat.add_sub_of_le le] at step
    have := h.right y (Nat.zero_le (y-x))
    unfold lag;omega
  · intro x y le
    have := h.left le 0
    have z := h.box x 0
    unfold lag;omega
  intro n
  have e := h.ahead (n*b) t
  rw [show 0 = 0*b from (Nat.zero_mul b).symm] at e
  rw [h.aligned,h.orbit,h.clock pos,Nat.mul_comm b,←Nat.add_mul] at e
  exact diff _ _ _ _ (by have := h.box n 0;omega) e

/-- Some command slows the addressed signal relative to its own
autonomous continuation. This is an observable asymmetry, not a
prescribed boundary or a cardinality of the reply alphabet. -/
def Brake (m : Table) := ∃ i j, m i j < m j j

theorem Scale.slow (h : Scale m b t) (pos : 0 < speed m) (w : Brake m) : m 0 1 = speed m := by
  obtain ⟨i,j,lt⟩ := w
  have ij : i < j := Nat.lt_of_not_ge (fun le => Nat.not_le_of_gt lt (h.left le j))
  have e := h.translate 0 (j-i) i
  rw [Nat.zero_add,Nat.sub_add_cancel (Nat.le_of_lt ij)] at e
  rw [h.diagonal] at lt
  have base := h.box 0 1
  by_cases eq : m 0 1 = speed m
  · exact eq
  have gap := h.signal pos
  have one : lead m 1 = 1 := by unfold lead;omega
  have ray := gap.ray (n := 1) (by omega) (j-i) (by omega)
  unfold lead at ray
  omega

theorem Scale.pass (h : Scale m b t) (pos : 0 < speed m) (w : Brake m) (i j : Nat) :
    m j j ≤ m i j ↔ j ≤ i := by
  refine ⟨fun yes => ?_,fun le => h.left le j⟩
  by_cases le : j ≤ i
  · exact le
  have a := h.translate 0 1 (j-1)
  rw [Nat.zero_add,show 1+(j-1)=j by omega,h.slow pos w] at a
  have := h.left (show i ≤ j-1 by omega) j
  rw [h.diagonal] at yes
  omega

theorem Scale.unit (h : Scale m b t) (one : ∃ n, address m 0 n = 1) : speed m = 1 := by
  obtain ⟨n,hit⟩ := one
  rw [h.orbit,Nat.zero_add] at hit
  cases n with
  | zero => rw [Nat.zero_mul] at hit;omega
  | succ n =>
    rw [Nat.succ_mul] at hit
    cases e : speed m with
    | zero => rw [e,Nat.mul_zero] at hit;omega
    | succ d => omega

/-- Compare attainable outputs signal by signal, without assigning a
probability or optimizing a numerical score. -/
def Included (m g : Table) := ∀ i j, ∃ a, g a j = m i j

def leastRule (k : Nat) : Table := fun i j => (if j ≤ i then j+1 else j)+k

structure Candidate (k : Nat) (m : Table) : Prop where
  rate : speed m = k+1
  tested : ∃ b t, Scale m b t
  brake : Brake m

variable {k : Nat}

theorem Candidate.least (s : Candidate k m) : Included (leastRule k) m := by
  obtain ⟨_,_,h⟩ := s.tested
  have e := s.rate
  intro i j
  unfold leastRule
  split
  · exact ⟨j,by rw [h.diagonal];omega⟩
  · rename_i high
    have edge := h.translate 0 1 (j-1)
    rw [Nat.zero_add,show 1+(j-1)=j by omega,h.slow (by omega) s.brake] at edge
    exact ⟨j-1,by omega⟩

theorem Candidate.minimal (s : Candidate k m) :
    Included m (leastRule k) ↔ m = leastRule k := by
  obtain ⟨_,_,h⟩ := s.tested
  have e := s.rate
  constructor
  · intro sub
    funext i j
    obtain ⟨a,w⟩ := sub i j
    have cut := h.pass (by omega) s.brake i j
    rw [h.diagonal] at cut
    unfold leastRule at w ⊢
    by_cases le : j ≤ i
    · have := cut.mpr le
      rw [ite_eq_left le]; split at w <;> omega
    have : ¬ j + speed m ≤ m i j := fun z => le (cut.mp z)
    rw [ite_eq_right le]; split at w <;> omega
  rintro rfl
  exact fun i _ => ⟨i,rfl⟩

theorem least_address (k i n : Nat) :
    address (leastRule k) i n = i+n*(k+1) := by
  induction n with
  | zero => rw [address,Nat.zero_mul,Nat.add_zero]
  | succ n ih =>
    rw [address,ih,Nat.succ_mul]
    unfold leastRule
    rw [ite_eq_left (Nat.le_refl _)]
    omega

theorem least_run (k i j n : Nat) :
    run (leastRule k) i j n = max j (min (j+n) (i+n)) + n*k := by
  induction n with
  | zero => rw [run,Nat.zero_mul];omega
  | succ n ih =>
    rw [run,ih,least_address,Nat.succ_mul,Nat.mul_succ]
    rw [leastRule]
    split <;> omega

theorem least_scale (k : Nat) (wide : 1 < b) : Scale (leastRule k) b b := by
  have pos : 0 < b := by omega
  refine ⟨wide,fun i j s => ?_⟩
  rw [least_run]
  have shift (x : Nat) : observe b s (x+b*k) = observe b s x+k := by
    unfold observe
    rw [show x+b*k+s=x+s+b*k by omega,Nat.add_mul_div_left _ _ pos]
  have mono {x y} (le : x ≤ y) : observe b s x ≤ observe b s y :=
    Nat.div_le_div_right (by omega)
  have next (x) : observe b s (x+b) = observe b s x+1 := by
    unfold observe;rw [show x+b+s=x+s+b by omega,Nat.add_div_right _ pos]
  rw [shift]
  unfold leastRule
  by_cases back : i+b ≤ j
  · have a := mono back
    rw [next] at a
    rw [show max j (min (j+b) (i+b)) = j by omega,ite_eq_right (by omega)]
  by_cases front : j ≤ i
  · rw [show max j (min (j+b) (i+b)) = j+b by omega,next,ite_eq_left (mono front)]
  have a := mono (show i ≤ j by omega)
  have c := mono (show j ≤ i+b by omega)
  rw [next] at c
  rw [show max j (min (j+b) (i+b)) = i+b by omega,next]
  split <;> omega

theorem attained (k : Nat) : Candidate k (leastRule k) := by
  refine ⟨by unfold speed leastRule;rw [ite_eq_left (Nat.le_refl 0)];omega,
    ⟨2,2,least_scale k (by decide)⟩,0,1,?_⟩
  unfold leastRule
  rw [ite_eq_left (Nat.le_refl 1),ite_eq_right (by decide : ¬ 1 ≤ 0)]
  omega

end UHM.Source

import ActicaCorrelationRing
set_option autoImplicit false

/-! The weights are specified once on the whole environment. All masses
are integers. The record at every delay is read off the actual orbit. -/
namespace UHM.CorrelationLaw
open OrientationBias CorrelationAge CorrelationRing

variable (a b : Nat)

def weight : List Bool → Nat
  | [] => 1
  | c::l => (if c then b else a) * weight l

def ambient (x : Site) := weight a b x.2
def mark (x : Site) := !x.1
def start := restrict (ambient a b) mark

private theorem product (l t : List Bool) :
    weight a b (l ++ t) = weight a b l * weight a b t := by
  induction l with
  | nil => simp [weight]
  | cons c l ih => simp only [List.cons_append,weight,ih,Nat.mul_assoc]

theorem invariant (x : Site) :
    ambient a b (ring.step x) = ambient a b x ∧ ambient a b (ring.turn x) = ambient a b x := by
  have rev (l : List Bool) : weight a b l.reverse = weight a b l := by
    induction l with
    | nil => rfl
    | cons c l ih => simp [weight,product,ih,Nat.mul_comm]
  refine ⟨?_,rev x.2⟩
  rcases x with ⟨s,_|⟨c,l⟩⟩
  · rfl
  simp [ring,ambient,tick,product,weight,Nat.mul_comm]

def tally (n : Nat) (f : List Bool → Nat) :=
  ((words n).map fun l => weight a b l * f l).sum

def hits (n : Nat) (f : List Bool → Bool) :=
  tally a b n (fun l => (f l).toNat)

/-- Number of spins on after t actual collisions, starting in the marked sector. -/
def on (n t : Nat) := hits a b n (fun l => (Nat.repeat tick t (false,l)).1)

private theorem scale (ls : List (List Bool)) (f : List Bool → Nat) (c : Nat) :
    (ls.map (fun l => c * weight a b l * f l)).sum =
      c * (ls.map fun l => weight a b l * f l).sum := by
  induction ls with
  | nil => simp
  | cons l ls ih => simp only [List.map_cons,List.sum_cons,ih,Nat.mul_add]; rw [Nat.mul_assoc]

private theorem splitWord (n : Nat) (f : List Bool → Nat) :
    tally a b (n+1) f =
      a * tally a b n (fun l => f (false::l)) + b * tally a b n (fun l => f (true::l)) := by
  simp only [tally,words,List.map_append,List.map_map,Function.comp_def,List.sum_append,
    weight,Bool.false_eq_true,↓reduceIte,scale]

theorem total (n : Nat) (f : List Bool → Bool) :
    hits a b n f + hits a b n (fun l => !f l) = (a+b)^n := by
  have all : tally a b n (fun _ => 1) = (a+b)^n := by
    induction n with
    | zero => simp [tally,words,weight]
    | succ n ih => rw [splitWord,ih,← Nat.add_mul,Nat.pow_succ,Nat.mul_comm]
  rw [← all]
  unfold hits tally
  generalize words n = ls
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    simp only [List.map_cons,List.sum_cons]
    cases f l <;> simp at ih ⊢ <;> omega

private theorem matchRead (n : Nat) {f g : List Bool → Bool}
    (h : ∀ l : List Bool, l.length = n → f l = g l) :
    hits a b n f = hits a b n g := by
  unfold hits tally
  apply congrArg List.sum
  apply List.map_congr_left
  intro l mem
  simp only [h l ((lengthWord n l).mp mem)]

def first (k : Nat) (l : List Bool) := parity (l.take k)

theorem outward (n k : Nat) (le : k ≤ n) :
    on a b n k = hits a b n (first k) := by
  apply matchRead
  intro l len
  have top : (l.take k).length = k := by simp [len,Nat.min_eq_left le]
  have h := sweep false (l.take k) (l.drop k)
  rw [top,List.take_append_drop] at h
  simp [first,h]

theorem inward (n k : Nat) (le : k ≤ n) :
    on a b n (n+k) = hits a b n (fun l => parity (l.drop k)) := by
  apply matchRead
  intro l len
  have top : (l.take k).length = k := by simp [len,Nat.min_eq_left le]
  have h := replaySuffix false (l.take k) (l.drop k)
  rw [top,List.take_append_drop,len] at h
  simp [h]

private theorem balance (ab : b ≤ a) (n k : Nat) (le : k ≤ n) :
    2 * hits a b n (first k) + (a-b)^k * (a+b)^(n-k) = (a+b)^n := by
  induction k generalizing n with
  | zero =>
    have z : hits a b n (first 0) = 0 := by
      unfold hits tally
      generalize words n = ls
      induction ls with
      | nil => rfl
      | cons l ls ih => simp [first,parity] at ih ⊢; exact ih
    simp [z]
  | succ k ih =>
    cases n with
    | zero => omega
    | succ n =>
      have step : hits a b (n+1) (first (k+1)) =
          a * hits a b n (first k) + b * hits a b n (fun l => !first k l) := by
        unfold hits
        rw [splitWord]
        simp [first,parity] <;> rfl
      have recu := ih n (Nat.le_of_succ_le_succ le)
      have sum := total a b n (first k)
      rw [step,Nat.succ_sub_succ_eq_sub,Nat.pow_succ (a-b),Nat.pow_succ (a+b)]
      generalize hits a b n (first k) = p at *
      generalize hits a b n (fun l => !first k l) = q at *
      have ex (x : Nat) : a*x = (a-b)*x + b*x := by rw [← Nat.add_mul,Nat.sub_add_cancel ab]
      rw [ex p,Nat.add_assoc,← Nat.mul_add,sum,Nat.mul_add 2,Nat.mul_comm ((a+b)^n) (a+b)]
      calc
        _ = (a-b)*(2*p + (a-b)^k*(a+b)^(n-k)) + 2*(b*(a+b)^n) := by
          rw [Nat.mul_add (a-b) (2*p)]
          ac_rfl
        _ = (a+b)*(a+b)^n := by
          rw [recu,Nat.add_mul a b,ex ((a+b)^n),Nat.two_mul,Nat.add_assoc]

/-- The two halves of the recurrence use the SAME initial table. -/
theorem forward (ab : b ≤ a) (n k : Nat) (le : k ≤ n) :
    2 * on a b n k + (a-b)^k * (a+b)^(n-k) = (a+b)^n := by
  rw [outward a b n k le]
  exact balance a b ab n k le

private theorem suffix (n k : Nat) (le : k ≤ n) :
    hits a b n (fun l => parity (l.drop k)) =
      (a+b)^k * hits a b (n-k) (first (n-k)) := by
  induction k generalizing n with
  | zero =>
    rw [Nat.pow_zero,Nat.one_mul,Nat.sub_zero]
    apply matchRead
    intro l len
    simp [first,← len]
  | succ k ih =>
    cases n with
    | zero => omega
    | succ n =>
      have h : hits a b (n+1) (fun l => parity (l.drop (k+1))) =
          (a+b) * hits a b n (fun l => parity (l.drop k)) := by
        unfold hits
        rw [splitWord,Nat.add_mul]
        rfl
      rw [h,ih n (Nat.le_of_succ_le_succ le),Nat.succ_sub_succ_eq_sub,Nat.pow_succ]
      ac_rfl

theorem returning (ab : b ≤ a) (n k : Nat) (le : k ≤ n) :
    2 * on a b n (n+k) + (a-b)^(n-k) * (a+b)^k = (a+b)^n := by
  have eq := balance a b ab (n-k) (n-k) (Nat.le_refl _)
  rw [Nat.sub_self,Nat.pow_zero,Nat.mul_one] at eq
  rw [inward a b n k le,suffix a b n k le,Nat.mul_left_comm 2,
    Nat.mul_comm ((a-b)^(n-k)),← Nat.mul_add,eq,← Nat.pow_add,Nat.add_sub_of_le le]

theorem reflect (ab : b ≤ a) (n k : Nat) (le : k ≤ n) :
    on a b n (n+k) = on a b n (n-k) := by
  have h := returning a b ab n k le
  have j := forward a b ab n (n-k) (Nat.sub_le _ _)
  rw [Nat.sub_sub_self le] at j
  omega

theorem rising (pos : 0 < b) (lt : b < a) (n k : Nat) (le : k < n) :
    on a b n k < on a b n (k+1) := by
  have h := forward a b (Nat.le_of_lt lt) n k (Nat.le_of_lt le)
  have j := forward a b (Nat.le_of_lt lt) n (k+1) le
  rw [show n-k = n-(k+1)+1 by omega,Nat.pow_succ] at h
  rw [Nat.pow_succ,Nat.mul_assoc] at j
  have small := Nat.mul_lt_mul_of_pos_left (show a-b < a+b by omega)
    (Nat.pow_pos (n := n-(k+1)) (show 0 < a+b by omega))
  rw [Nat.mul_comm _ (a-b)] at small
  have gapLt := Nat.mul_lt_mul_of_pos_left small
    (Nat.pow_pos (n := k) (show 0 < a-b by omega))
  omega

private theorem marked (n : Nat) (f : Site → Bool) :
    mass (sites n) (ambient a b) (fun x => mark x && f x) =
      hits a b n (fun l => f (false,l)) := by
  unfold mass sites hits tally
  rw [List.map_append,List.sum_append,List.map_map,List.map_map]
  generalize words n = ls
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    simp only [List.map_cons,List.sum_cons,Function.comp_def,restrict,mark,ambient,
      Bool.not_false,Bool.not_true,Bool.true_and,Bool.false_and,Bool.false_eq_true,
      ↓reduceIte,Nat.zero_add] at ih ⊢
    cases f (false,l) <;> simp at ih ⊢ <;> omega

/-- An attainable, signed reading of orientation. No scan over all
microscopic sign tests is needed. -/
theorem detect (n k : Nat) :
    let u := aged ring (start a b) k
    surplus (sites n) ring.turn u = on a b n (k+k) ∧
    mass (sites n) u (mark ∘ Nat.repeat ring.back k) =
      mass (sites n) u (mark ∘ Nat.repeat ring.step k) + on a b n (k+k) := by
  have fixed := fun x => (invariant a b x).1
  have symm := fun x => (invariant a b x).2
  have even (x : Site) : mark (ring.turn x) = mark x := rfl
  have eq := markLoss ring (ambient a b) mark (catalogue n).2.1 fixed symm even k
  rw [marked] at eq
  simp only [mark,Bool.not_not] at eq
  have answer : surplus (sites n) ring.turn (aged ring (start a b) k) = on a b n (k+k) := eq
  exact ⟨answer,(attained ring (ambient a b) mark fixed symm even k (xs := sites n)).trans
    (congrArg (_ + ·) answer)⟩

theorem cycle (n k : Nat) : on a b n (n+n+k) = on a b n k := by
  apply matchRead
  intro l len
  have h := echo (false,l)
  change Nat.repeat tick (l.length + l.length) (false,l) = _ at h
  rw [len] at h
  simp only [join tick (n+n) k, h]

/-- Recurrence of the distinguishability does not consume further
independent cells. It includes a forced loss of orientation at every lap. -/
theorem renew (n k : Nat) :
    surplus (sites n) ring.turn (aged ring (start a b) (n+k)) =
    surplus (sites n) ring.turn (aged ring (start a b) k) := by
  rw [(detect a b n (n+k)).1,(detect a b n k).1,
    show n+k+(n+k) = n+n+(k+k) by omega,cycle]

theorem blindLap (n : Nat) :
    surplus (sites n) ring.turn (aged ring (start a b) n) = 0 := by
  have h := renew a b n 0
  rw [Nat.add_zero] at h
  rw [h,surplusZero (catalogue n).2.2 ring.invol]
  intro x _
  change start a b (ring.turn x) = start a b x
  have e : mark (ring.turn x) = mark x := rfl
  simp only [start,restrict,e,(invariant a b x).2]

theorem direction (ab : b ≤ a) (n k : Nat) (le : k ≤ n) :
    let d := 2 * min k (n-k)
    2 * surplus (sites n) ring.turn (aged ring (start a b) k) +
      (a-b)^d * (a+b)^(n-d) = (a+b)^n := by
  dsimp only
  rw [(detect a b n k).1]
  rcases Nat.le_total (k+k) n with h | h
  · rw [show 2 * min k (n-k) = k+k by omega]
    exact forward a b ab n _ h
  · have back := reflect a b ab n (k+k-n) (by omega)
    rw [show n + (k+k-n) = k+k by omega] at back
    rw [back,show 2 * min k (n-k) = n-(k+k-n) by omega]
    exact forward a b ab n _ (Nat.sub_le _ _)

/-- The boundary is an internal event on every orbit carrying a
switch. Hitting it and sampling a stationary occurrence have different laws. -/
theorem occurs (s : Bool) (l : List Bool) (active : true ∈ l) :
    ∃ k ≤ l.length, mark (Nat.repeat tick k (s,l)) = true := by
  cases s with
  | false => exact ⟨0,Nat.zero_le _,rfl⟩
  | true =>
    induction l with
    | nil => simp at active
    | cons c l ih =>
      cases c with
      | true => exact ⟨1,by simp,rfl⟩
      | false =>
        have hit : true ∈ l := by simpa using active
        obtain ⟨k,le,h⟩ := ih hit
        have pass (v : List Bool) (ok : k ≤ v.length) :
            mark (Nat.repeat tick k (true,v)) = !(true ^^ first k v) := by
          have eq := sweep true (v.take k) (v.drop k)
          rw [List.length_take,Nat.min_eq_left ok,List.take_append_drop] at eq
          simp only [eq,mark,first]
        refine ⟨1+k,by simp; omega,?_⟩
        rw [join]
        change mark (Nat.repeat tick k (true,l ++ [false])) = true
        rw [pass _ (by simp; omega)]
        rw [pass l le] at h
        simpa only [first,List.take_append_of_le_length le] using h

/-- All the tape weights stay fixed. The correlation encoding the
mark is exactly the parity of the traversed block, in reverse order. -/
theorem stored (k : Nat) (x : Site) (short : k ≤ width x) :
    aged ring (start a b) k x =
      if x.1 = first k x.2.reverse then ambient a b x else 0 := by
  have p := sweep x.1 (x.2.reverse.take k) (x.2.reverse.drop k)
  have le : k ≤ x.2.reverse.length := by simpa [width] using short
  rw [List.length_take,Nat.min_eq_left le,List.take_append_drop] at p
  have past : (Nat.repeat ring.back k x).1 = (x.1 ^^ first k x.2.reverse) := by
    have h := (flipIterate ring k (ring.turn x)).1
    rw [ring.invol] at h
    rw [← h]
    change (Nat.repeat tick k (x.1,x.2.reverse)).1 = _
    rw [p]
    rfl
  have fixed := (steady ring (ambient a b) (fun y => (invariant a b y).1) k x).2
  simp only [aged,Function.comp_def,start,restrict,mark,past,fixed]
  cases x.1 <;> cases first k x.2.reverse <;> rfl

theorem unchanged (s : Bool) (k : Nat) (l : List Bool) (le : k ≤ l.length) :
    aged ring (start a b) k (s,l) + aged ring (start a b) k (!s,l) = weight a b l := by
  rw [stored a b k (s,l) le,stored a b k (!s,l) le]
  simp only [ambient]
  cases s <;> cases first k l.reverse <;> simp

theorem neighbours (n k : Nat) :
    let u := aged ring (start a b) (k+1)
    mass (sites n) u (fun x => (ring.back x).1) = on a b n k ∧
    mass (sites n) u (fun x => (ring.step x).1) = on a b n (k+2) := by
  have event (f : Site → Bool) :
      mass (sites n) (aged ring (start a b) (k+1)) f =
      mass (sites n) (ambient a b) (fun x => mark x && f (Nat.repeat ring.step (k+1) x)) := by
    unfold mass
    rw [shift ring (catalogue n).2.1 _ (k+1)]
    apply congrArg List.sum
    apply List.map_congr_left
    intro x _
    simp only [aged,start,restrict,Function.comp_def,cancel]
    rcases Bool.eq_false_or_eq_true (f (Nat.repeat ring.step (k+1) x)) with h|h <;> simp [h]
  dsimp only
  rw [event,event,marked,marked]
  have back (x : Site) : ring.back (Nat.repeat ring.step (k+1) x) =
      Nat.repeat ring.step k x := ring.undo _
  simp only [back]
  exact ⟨rfl,rfl⟩

theorem localArrow (pos : 0 < b) (lt : b < a) (n k : Nat) (le : k+2 ≤ n) :
    let u := aged ring (start a b) (k+1)
    mass (sites n) u (fun x => (ring.back x).1) <
      mass (sites n) u (fun x => (ring.step x).1) := by
  dsimp only
  rw [(neighbours a b n k).1,(neighbours a b n k).2]
  exact Nat.lt_trans (rising a b pos lt n k (by omega)) (rising a b pos lt n (k+1) le)

end UHM.CorrelationLaw

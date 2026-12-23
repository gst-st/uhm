import ActicaSwitchSphere
import ActicaSwitchSplitter
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open OperationalNetwork.Bell.Plane ActicaBell

theorem reindex (h : Experiment q) (g : A → A) (inv : ∀ a, g (g a) = a) :
    Experiment (fun w => q (w.map g)) := by
  obtain ⟨lo,bound⟩ := h.bounded
  refine ⟨⟨h.zero,?_⟩,⟨lo,fun w => bound _⟩,?_⟩
  · intro a b w
    simpa only [effect,List.map_cons,List.map_nil,List.map_append] using h.ends (g a) (g b) (w.map g)
  intro a
  obtain ⟨v,zero,b,c⟩ := h.cancel (g a)
  have twice : (v.map g).map g = v := by
    clear zero b c
    induction v with
    | nil => rfl
    | cons t v ih => rw [List.map_cons,List.map_cons,inv,ih]
  refine ⟨v.map g,?_,fun i => ?_,fun i => ?_⟩
  · simp only [List.map_cons,twice,zero]
  · simpa only [List.map_cons,twice,List.map_nil] using b (g i)
  simpa only [List.map_append,List.map_cons,twice,List.map_nil] using c (g i)

def other (x : List V) := line (x.map (fun z => (z.2,z.1)))

theorem otherPair (x y : List V) :
    effect other x y = 8 * ((position x).2 * (position y).2) := by
  have same (w : List V) : (position (w.map (fun z => (z.2,z.1)))).1 = (position w).2 := by
    induction w with
    | nil => rfl
    | cons a v ih => simp only [List.map_cons,position,add,ih]
  unfold effect other
  rw [List.map_append]
  exact (linePair _ _).trans (by rw [same,same])

theorem splitMirror : Split reading line other mirror := by
  have k : Experiment line := thinEq ▸ derive thin thinLaw
  refine ⟨k,reindex k (fun z => (z.2,z.1)) (fun _ => rfl),?_,?_,?_⟩
  · intro a b
    rw [linePair,otherPair,response,dot,Int.mul_add]
  · intro a
    rw [sq,otherPair]
    simp [mirror,position,add,Int.add_right_neg]
  intro a
  simp only [separation,sq,linePair,mirror,position,add,Int.add_zero]
  omega

/-- Source-to-detector bridge, including the converse. A calibrated
bias test uses the two output channels, not the total quarter-turn. -/
theorem detection {p n : List A → Int} (h : Experiment q)
    (f : Split q p n s) (r : SwitchTest q t) :
    (∀ x, 2 * sq p x = sq q x + observe q s x ∧
          2 * sq n x = sq q x - observe q s x) ∧
    ((∀ x : List A, x.length ≤ 2 → effect p x (wire t x) = effect n x (wire t x)) ↔
      Quarter q s t) ∧
    (Quarter q s t ↔ Disk q s t) := by
  have l := calibration h f
  have eq := (orderIff h l r).trans (quarterIff h l r)
  exact ⟨fun x => (weights h f x).2,(balancedIff h f).symm.trans eq,
    eq.symm.trans (diskIff h l r).symm⟩

/-- No sampling postulate in the three channel laws. Even normalized
nonnegative, exchange-symmetric counts with the same dark outcomes
need not have the same frequencies. -/
theorem samplingGap :
    let w : List V := [(1,2)]
    let a := sq line w
    let b := sq other w
    0 < a ∧ 0 < b ∧ a * (a*a+b*b) ≠ (a*a) * (a+b) := by decide

/-- A separate counting experiment. Pooling independent batches without
a gain change is precisely the extra linearity assumption for a single
common integer counter. The continuous probability limit is not used. -/
theorem pooling (g : Nat → Nat) :
    (∀ a b, g (a+b) = g a + g b) ↔ ∀ a, g a = a * g 1 := by
  constructor
  · intro add a
    induction a with
    | zero =>
      have e := add 0 0
      rw [Nat.zero_add] at e
      rw [Nat.zero_mul]
      omega
    | succ n ih => rw [add n 1,ih,Nat.succ_mul]
  intro lin a b
  rw [lin (a+b),lin a,lin b,Nat.add_mul]

theorem countRatio {g : Nat → Nat} (add : ∀ i j, g (i+j) = g i + g j)
    (gain : 0 < g 1) (a b : Nat) (active : 0 < a+b) :
    0 < g a + g b ∧ g a * (a+b) = a * (g a + g b) := by
  rw [← add,(pooling g).mp add (a+b),(pooling g).mp add a]
  exact ⟨Nat.mul_pos active gain,by ac_rfl⟩

end UHM.Switch

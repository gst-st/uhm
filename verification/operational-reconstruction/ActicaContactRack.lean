import ActicaContactRelay
set_option autoImplicit false

/-! Exact stopping and optimality at an unknown first return. No period
or cardinality is passed to the working reader. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a b : X} {P : X → X}
variable {n : Nat} {s : Device X}

def need (n : Nat) (want : Bool) := (n + (if want then 1 else 0))/2

theorem Tour.marker (h : Tour P a n) (single : Single lamp) (on : lamp a = true)
    (i : Nat) (pos : 0 < i) (le : i ≤ n) :
    lamp (Nat.repeat P i a) = decide (i = n) := by
  by_cases e : i = n
  · subst i; rw [h.home,on,decide_eq_true rfl]
  · have off : lamp (Nat.repeat P i a) = false := by
      cases k : lamp (Nat.repeat P i a) with
      | false => rfl
      | true => exact False.elim (h.first i pos (by omega) (single _ _ k on))
    rw [off,decide_eq_false e]

variable (law : Law L) (single : Single lamp) (on : lamp a = true)
include law single on

theorem occupancy (h : Tour P a n) {j : Nat} (before : j < n)
    (f : Frame L P (Nat.repeat P j) P s)
    (want : Bool) (ts : List (Device X × Pause)) :
    (store L lamp a want s ts).length = min ts.length (need (n-j) want) := by
  induction ts generalizing j s with
  | nil => exact (Nat.zero_min _).symm
  | cons td ts ih =>
    obtain ⟨t,d⟩ := td
    have portsEq := signalAt (a := a) (lamp := lamp) f
    have firesEq : hit L lamp a s = ((pilot L lamp a s).1 || (pilot L lamp a s).2) := rfl
    rw [h.marker single on (j+1) (by omega) (by omega)] at portsEq
    rw [store,List.length_cons]
    by_cases last : j+1 = n
    · rw [decide_eq_true last] at portsEq
      rw [firesEq,portsEq]
      cases want <;> simp only [Bool.not_true,Bool.not_false,Bool.and_true,Bool.and_false,
        Bool.true_or,Bool.false_eq_true,ite_true,ite_false,List.length_cons,List.length_nil,need] <;> omega
    rw [decide_eq_false last,h.marker single on (j+2) (by omega) (by omega)] at portsEq
    by_cases edge : j+2 = n
    · rw [decide_eq_true edge] at portsEq
      rw [firesEq,portsEq]
      cases want <;> simp only [Bool.false_and,Bool.false_or,Bool.false_eq_true,ite_true,ite_false,
        List.length_cons,List.length_nil,need] <;> omega
    rw [decide_eq_false edge] at portsEq
    have no : hit L lamp a s = false := by rw [firesEq,portsEq]; rfl
    rw [portsEq,no]
    simp only [Bool.false_and,Bool.false_eq_true,ite_false,List.length_cons]
    rw [ih (by omega : j+2 < n) (missed law f no d)]
    cases want <;> simp only [need,Bool.false_eq_true,ite_true,ite_false] <;> omega

def prepare (L : X → X → X) (lamp : X → Bool) (a b : X) (s : Device X)
    (want : Bool) (ts : List (Device X × Pause)) :=
  store L lamp a want (start L a b b s) ts

theorem trained (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    (tour : Tour (L b ∘ L a) a n) (s : Device X) (want : Bool) (ts : List (Device X × Pause)) :
    let p := prepare L lamp a b s want ts
    p.length = min ts.length (need n want) ∧ Block L (L b ∘ L a) 0 p := by
  have f : Frame L (L b ∘ L a) (Nat.repeat (L b ∘ L a) 0) (L b ∘ L a) (start L a b b s) :=
    beginAt law a b b ha hb s
  exact ⟨occupancy law single on tour tour.positive f want ts,block law f want ts⟩

theorem enough {p : List (Device X)} (h : Block L P 0 p)
    (tour : Tour P a n) (span : Spans P a n) (inj : Function.Injective P)
    (budget : n / 2 ≤ p.length) :
    Function.Injective (report L lamp p) := by
  have remains (x : X) (off : visible L lamp p x = false) : Nat.repeat P (n-1) x = a := by
    obtain ⟨i,lt,ret⟩ := tour.returnOf (span x)
    by_cases small : i < 2*p.length
    · have litX := (h.range lamp x).mpr ⟨i,Nat.zero_le _,by omega,by rw [ret,on]⟩
      rw [off] at litX
      cases litX
    exact (show i = n-1 by omega) ▸ ret
  intro x y eq
  rcases (partition lamp law single p x y).mp eq with same|⟨u,v⟩
  · exact same
  exact cancelSteps inj (n-1) ((remains _ u).trans (remains _ v).symm)

/-- The two minima compare the actual device to *any* collection of
two-tap routes with these contact and lamp laws. -/
theorem optimum (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    (tour : Tour (L b ∘ L a) a n) (span : Spans (L b ∘ L a) a n)
    (s : Device X) (ts : List (Device X × Pause)) :
    (Function.Injective (report L lamp (prepare L lamp a b s false ts)) ↔ n/2 ≤ ts.length) ∧
    ((∀ x, visible L lamp (prepare L lamp a b s true ts) x = true) ↔ (n+1)/2 ≤ ts.length) := by
  have inj := (law.cancel b).comp (law.cancel a)
  obtain ⟨size,ok⟩ := trained law single on ha hb tour s false ts
  obtain ⟨other,bright⟩ := trained law single on ha hb tour s true ts
  change _ = min _ (n/2) at size
  change _ = min _ ((n+1)/2) at other
  constructor
  · constructor
    · intro full
      have l := tour.cost inj law single _ full
      omega
    · intro budget
      exact enough law single on ok tour span inj (by omega)
  · constructor
    · intro lights
      have l := tour.positiveCost inj law single _ lights
      omega
    · intro budget x
      obtain ⟨j,lt,e⟩ := tour.returnOf (span x)
      exact (bright.range lamp x).mpr ⟨j,Nat.zero_le _,by omega,by rw [e,on]⟩

end UHM.ContactTrace.Panel

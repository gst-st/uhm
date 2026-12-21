import Std
set_option autoImplicit false

/-! The register counts identical units. The measured reply can be a refusal.
No cost, barrier, linear law of energy or preferred direction is supplied. -/
namespace UHM.ContactRow

abbrev Raw := Nat → Option Nat
abbrev Row := Nat × Nat

def Spare (f : Raw) :=
  ∀ a b, f a = some b → ∀ k, f (a+k) = some (b+k)

def reply (p : Row) (n : Nat) : Option Nat :=
  if p.1 ≤ n then some (p.2 + (n - p.1)) else none

def cost (p : Row) : Int := (p.1 : Int) - p.2
def reserve (p : Row) := min p.1 p.2

theorem balance {p : Row} {n m : Nat} :
    reply p n = some m ↔ p.1 ≤ n ∧ (n : Int) - m = cost p := by
  simp only [reply,cost]
  split
  · simp only [Option.some.injEq]
    constructor
    · intro a
      exact ⟨by omega,by omega⟩
    · rintro ⟨_,e⟩
      omega
  · simp [*]

theorem runs (p : Row) (n : Nat) : (∃ m, reply p n = some m) ↔ p.1 ≤ n := by
  unfold reply
  split <;> simp [*]

theorem boundary (p : Row) : reply p p.1 = some p.2 := by simp [reply]

theorem unique {p q : Row} (h : reply p = reply q) : p = q := by
  have a := boundary p
  have b := boundary q
  rw [h,balance] at a
  rw [← h,balance] at b
  unfold cost at a b
  exact Prod.ext (by omega) (by omega)

theorem components (p q : Row) :
    reply p = reply q ↔ cost p = cost q ∧ reserve p = reserve q := by
  constructor
  · intro h
    rw [unique h]
    simp
  rintro ⟨a,b⟩
  unfold cost at a
  unfold reserve at b
  exact congrArg reply (Prod.ext (by omega) (by omega))

theorem backward (p : Row) (n m : Nat) :
    reply p n = some m ↔ reply p.swap m = some n := by
  simp only [balance, Prod.fst_swap, Prod.snd_swap,cost]
  constructor <;> rintro ⟨h,e⟩ <;> exact ⟨by omega,by omega⟩

theorem passes (p : Row) : Spare (reply p) := by
  intro a b e k
  rw [balance] at *
  exact ⟨by omega,by omega⟩

/-- Start with any successful probe. A finite search towards zero suffices. -/
def extract (f : Raw) : Nat → Row
  | 0 => (0,(f 0).getD 0)
  | n+1 => if (f n).isSome then extract f n else (n+1,(f (n+1)).getD 0)

private theorem first (f : Raw) (h : Spare f) (n b : Nat) (e : f n = some b)
    (low : ∀ t, t < n → f t = none) : f = reply (n,b) := by
  funext t
  by_cases k : n ≤ t
  · have g := h _ _ e (t-n)
    rw [Nat.add_sub_of_le k] at g
    simp [g,reply,k]
  simp [low t (by omega),reply,k]

theorem restore (f : Raw) (h : Spare f) (n b : Nat) (e : f n = some b) :
    f = reply (extract f n) := by
  induction n generalizing b with
  | zero =>
    simp only [extract,e,Option.getD_some]
    exact first f h _ _ e (by omega)
  | succ n ih =>
    rw [extract]
    cases a : f n with
    | some y => exact ih y a
    | none =>
      simp only [Option.isSome_none, Bool.false_eq_true, ite_false,e,Option.getD_some]
      apply first f h _ _ e
      intro t lt
      cases z : f t with
      | none => rfl
      | some v =>
        have g := h _ _ z (n-t)
        rw [Nat.add_sub_of_le (by omega : t ≤ n),a] at g
        contradiction

theorem normal (f : Raw) :
    Spare f ∧ (∃ n b, f n = some b) ↔ ∃ p, f = reply p := by
  constructor
  · rintro ⟨h,n,b,e⟩
    exact ⟨_,restore f h n b e⟩
  rintro ⟨p,rfl⟩
  exact ⟨passes _,_,_,boundary p⟩

/-- Minimum input and output of a serial execution, including every refusal. -/
def chain (p q : Row) : Row :=
  (p.1 + (q.1 - p.2), q.2 + (p.2 - q.1))

theorem serial (p q : Row) (n : Nat) :
    (reply p n).bind (reply q) = reply (chain p q) n := by
  change (reply p n).bind (reply q) = (if p.1 + (q.1-p.2) ≤ n then
    some (q.2 + (p.2-q.1) + (n-(p.1+(q.1-p.2)))) else none)
  rw [reply]
  split
  · simp only [Option.bind_some,reply]
    split <;> split <;> simp <;> omega
  · simp only [Option.bind_none]
    split <;> first | rfl | omega

theorem total (p q : Row) : cost (chain p q) = cost p + cost q := by
  unfold cost chain
  simp only
  omega

theorem threshold (p q : Row) :
    ((chain p q).1 : Int) = max (p.1 : Int) (cost p + q.1) := by
  simp only [chain,cost]
  omega

end UHM.ContactRow

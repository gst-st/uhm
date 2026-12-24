import ActicaOneContact
set_option autoImplicit false

/-! Two tracks made from the same autonomous action. The apparatus can
concatenate preparations, cross leads and test coincidence after independent
delays. There is no signed subtraction, inverse clock or marked phase. -/
namespace UHM.DelayPair
open OneContact MathFoundations.Autogeny.ActionObservation

abbrev Pair := Nat × Nat
def cross (p q : Pair) : Pair := (p.1+q.2,p.2+q.1)

/-- Even the raw words agree. No cancellation or sensor is used. -/
theorem exchange (a b c d : Pair) :
    cross (cross a b) (cross c d) = cross (cross a c) (cross b d) := by
  simp only [cross,Prod.mk.injEq]
  constructor <;> omega

variable {X : Type} (T : X → X) (o : X)
def atTick (i : Nat) := Nat.repeat T i o
def Match (p : Pair) := atTick T o p.1 = atTick T o p.2
def Cancel := ∀ i j, atTick T o (i+1) = atTick T o (j+1) → atTick T o i = atTick T o j

theorem advance {i j : Nat} (e : atTick T o i = atTick T o j) (k : Nat) :
    atTick T o (i+k) = atTick T o (j+k) := by
  induction k with
  | zero => exact e
  | succ k ih => exact congrArg T ih

theorem remove (c : Cancel T o) (i j k : Nat) :
    atTick T o (i+k) = atTick T o (j+k) ↔ atTick T o i = atTick T o j := by
  induction k with
  | zero => rfl
  | succ k ih => exact ⟨fun e => ih.mp (c _ _ e),fun e => advance _ _ e _⟩

/-- Waiting for eventual agreement ignores transient offsets.
No algorithm deciding this unbounded predicate is presumed. -/
def Later (p : Pair) := ∃ k, atTick T o (p.1+k) = atTick T o (p.2+k)
theorem shift (p : Pair) (t : Nat) :
    Later T o (p.1+t,p.2+t) ↔ Later T o p := by
  constructor
  · rintro ⟨k,h⟩
    exact ⟨t+k,by simpa only [Nat.add_assoc] using h⟩
  · rintro ⟨k,h⟩
    exact ⟨k,by simpa only [Nat.add_right_comm _ t k] using advance T o h t⟩

theorem transient : (∀ p, Later T o p ↔ Match T o p) ↔ Cancel T o := by
  constructor
  · exact fun h i j e => (h (i,j)).mp ⟨1,e⟩
  · exact fun c _ => ⟨fun ⟨k,h⟩ => (remove T o c _ _ k).mp h,fun e => ⟨0,e⟩⟩

variable [DecidableEq X]

def lab : Source Pair Pair where
  z := (0,0)
  f := cross
  read u v := if atTick T o (v.1+u.1) = atTick T o (v.2+u.2) then 1 else 0

/-- Equal shifts on both tracks survive *every* subsequent command.
The sensor only tests equality after separately chosen delays. -/
theorem shifted (c : Cancel T o) (p : Pair) (t : Nat) :
    Equivalent (lab T o).primitive (p.1+t,p.2+t) p := by
  intro f hf
  induction hf generalizing p with
  | seed u =>
    change (if atTick T o (p.1+t+u.1) = atTick T o (p.2+t+u.2) then (1:Int) else 0) =
      if atTick T o (p.1+u.1) = atTick T o (p.2+u.2) then 1 else 0
    rw [Nat.add_right_comm _ t, Nat.add_right_comm p.2 t]
    simp only [remove T o c]
  | pullback a f hf ih =>
    obtain ⟨b,v⟩ := a
    cases b
    · change f (v.1+(p.2+t),v.2+(p.1+t)) = f (cross v p)
      rw [← Nat.add_assoc,← Nat.add_assoc]
      exact ih (cross v p)
    · change f (p.1+t+v.2,p.2+t+v.1) = f (cross p v)
      rw [Nat.add_right_comm _ t,Nat.add_right_comm _ t]
      exact ih (cross p v)

theorem read (a b u : Pair) (e : Equivalent (lab T o).primitive a b) :
    (atTick T o (a.1+u.1) = atTick T o (a.2+u.2)) ↔
      (atTick T o (b.1+u.1) = atTick T o (b.2+u.2)) := by
  have h := e _ (.seed u)
  change (if atTick T o (a.1+u.1) = atTick T o (a.2+u.2) then (1:Int) else 0) =
    (if atTick T o (b.1+u.1) = atTick T o (b.2+u.2) then 1 else 0) at h
  split at h <;> split at h <;> simp_all

theorem criterion : (lab T o).Tested ↔ Cancel T o := by
  constructor
  · intro h i j a
    have e := read T o _ _ (i,j) (h.dark (1,0))
    change (atTick T o (1+i) = atTick T o (1+j)) ↔
      (atTick T o (0+i) = atTick T o (0+j)) at e
    rw [Nat.add_comm 1, Nat.add_comm 1, Nat.zero_add,Nat.zero_add] at e
    exact e.mp a
  · intro c
    refine ⟨fun p => equivalent_refl _ p,?_,fun a b u v => ?_⟩
    · intro p
      change Equivalent _ (p.1+p.2,p.2+p.1) (0,0)
      rw [Nat.add_comm p.2]
      simpa only [Nat.zero_add] using shifted T o c (0,0) (p.1+p.2)
    · change Equivalent _ (cross (cross a b) (cross u v)) _
      rw [exchange]
      exact equivalent_refl _ _

theorem merger : ¬ (lab (fun _ : Bool => false) true).Tested := by
  intro h
  exact (by decide : true ≠ false) ((criterion _ _).mp h 0 1 rfl)

end UHM.DelayPair

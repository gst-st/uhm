import ActionTime
import ActionCharge
set_option autoImplicit false

/-! Does the phase of an isolated reversible gate survive wiring?
A state is a finite set of occupied sites presented by a duplicate-free
list. Reordering the presentation is invisible. An action selects one
ordered pair. No simultaneous update or independent counter is available.
We allow arbitrary functions of the full state, not just site sums. -/
namespace OperationalNetwork.PhaseComposition
open ActionCharge.Controls

variable {I : Type} {edges : List (I × I)} {i j k : I} {p : Nat}
  {f : List I → Nat}

def Uses (edges : List (I × I)) (i j : I) := (i,j) ∈ edges ∧ i ≠ j

def Separated (edges : List (I × I)) :=
  ∀ ⦃i j k⦄, Uses edges i j → Uses edges j k → False

def occupied (i j : I) (s : List I) : Bool × Bool → List I
  | (false,false) => s
  | (true,false) => i :: s
  | (false,true) => j :: s
  | (true,true) => i :: j :: s

def Tick (p a b : Nat) := b % p = (a+1) % p

structure Dial (edges : List (I × I)) (p : Nat) (f : List I → Nat) : Prop where
  order : ∀ ⦃s t⦄, List.Perm s t → s.Nodup → f s % p = f t % p
  advance : ∀ ⦃i j⦄, Uses edges i j → ∀ s, s.Nodup → i ∉ s → j ∉ s →
    ∀ a, cycle.run a ≠ a →
      Tick p (f (occupied i j s a)) (f (occupied i j s (cycle.run a)))

theorem Dial.localCycle (h : Dial edges p f) (e : Uses edges i j) (s : List I)
    (good : s.Nodup) (left : i ∉ s) (right : j ∉ s) :
    Tick p (f (i :: s)) (f (j :: s)) ∧ Tick p (f (j :: s)) (f (i :: j :: s)) ∧
    Tick p (f (i :: j :: s)) (f (i :: s)) :=
  ⟨h.advance e s good left right (true,false) (by decide),
   h.advance e s good left right (false,true) (by decide),
   h.advance e s good left right (true,true) (by decide)⟩

theorem Dial.period (h : Dial edges p f) (e : Uses edges i j) : p = 1 ∨ p = 3 := by
  obtain ⟨a,b,c⟩ := h.localCycle e [] (by simp) (by simp) (by simp)
  unfold Tick at a b c
  have r : (f [i] + 0) % p = (f [i] + 3) % p := by
    rw [Nat.add_zero, c, ← Nat.mod_add_mod, b, Nat.mod_add_mod, Nat.add_assoc (f [j]),
        ← Nat.mod_add_mod (f [j]), a, Nat.mod_add_mod, Nat.add_assoc]
  have m := ActionTime.cancelPhase r
  have le := Nat.le_of_dvd (by decide : 0 < 3) (Nat.dvd_of_mod_eq_zero
    (show 3 % p = 0 by rw [← m, Nat.zero_mod]))
  have := Nat.zero_mod p
  have ne : p ≠ 2 := by intro eq; rw [eq] at m; contradiction
  have pos : p ≠ 0 := by intro eq; rw [eq] at m; contradiction
  omega

variable [DecidableEq I]

/-- Opposite edges return in two changes. With three distinct sites
the return is 010 → 110 → 101 → 011 → 010 in addition to the local
three-cycle. This obstruction does not assume additive clock readings. -/
theorem Dial.separated (h : Dial edges 3 f) : Separated edges := by
  intro x y z a b
  obtain ⟨xy,yxy,_⟩ := h.localCycle a [] (by simp) (by simp) (by simp)
  by_cases e : x = z
  · subst z
    have yx := (h.localCycle b [] (by simp) (by simp) (by simp)).1
    unfold Tick at xy yx
    omega
  have step := (h.localCycle b [x] (by simp) (by simp [Ne.symm a.2]) (by simp [Ne.symm e])).1
  have next := (h.localCycle a [z] (by simp) (by simp [e]) (by simp [b.2])).1
  have last := (h.localCycle b [] (by simp) (by simp) (by simp)).2.2
  have t := h.order (List.Perm.swap x y []) (by simp [Ne.symm a.2])
  have u := h.order (List.Perm.swap x z []) (by simp [Ne.symm e])
  unfold Tick at yxy step next last
  omega

def weight (edges : List (I × I)) (x : I) : Nat :=
  if edges.any (fun e => decide (x = e.1 ∧ x ≠ e.2)) then 1 else 2

def reading (edges : List (I × I)) (s : List I) := (s.map (weight edges)).sum

theorem roles (h : Separated edges) (e : Uses edges i j) :
    weight edges i = 1 ∧ weight edges j = 2 := by
  have a : edges.any (fun t => decide (i = t.1 ∧ i ≠ t.2)) = true :=
    List.any_eq_true.mpr ⟨(i,j),e.1,decide_eq_true ⟨rfl,e.2⟩⟩
  have b : ¬ edges.any (fun t => decide (j = t.1 ∧ j ≠ t.2)) = true := by
    intro on
    obtain ⟨t,mem,r⟩ := List.any_eq_true.mp on
    obtain ⟨eq,ne⟩ := of_decide_eq_true r
    apply h e (k := t.2)
    exact ⟨by rw [eq]; exact mem,ne⟩
  exact ⟨ite_eq_left a,ite_eq_right b⟩

private theorem permSum {s t : List Nat} (h : List.Perm s t) : s.sum = t.sum := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp only [List.sum_cons,ih]
  | swap a b l => simp only [List.sum_cons,Nat.add_left_comm]
  | trans _ _ ab bc => exact ab.trans bc

theorem realizes (h : Separated edges) : Dial edges 3 (reading edges) := by
  constructor
  · intro s t perm _
    exact congrArg (· % 3) (permSum (perm.map (weight edges)))
  intro x y e s _ _ _ a ha
  obtain ⟨l,r⟩ := roles h e
  rcases a with ⟨_|_,_|_⟩
  · exact False.elim (ha rfl)
  all_goals simp only [Tick,cycle,occupied,reading,List.map_cons,List.sum_cons,l,r]
  all_goals omega

theorem spectrum (active : Uses edges i j) :
    (∃ f, Dial edges p f) ↔ p = 1 ∨ (p = 3 ∧ Separated edges) := by
  constructor
  · rintro ⟨_,h⟩
    rcases h.period active with eq|eq
    · exact .inl eq
    subst p
    exact .inr ⟨rfl,h.separated⟩
  rintro (rfl|⟨rfl,h⟩)
  · exact ⟨fun _ => 0,fun _ _ _ _ => rfl,fun _ _ _ _ _ _ _ _ _ => rfl⟩
  exact ⟨_,realizes h⟩

#print axioms Dial.period
#print axioms Dial.separated
#print axioms realizes
#print axioms spectrum
end OperationalNetwork.PhaseComposition

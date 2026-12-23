import ActicaContactCapacity
set_option autoImplicit false

/-! A first return certifies the explored orbit, not its exhaustiveness.
The drive need only be injective. Only the final global statements
require every probe value to be on the orbit of the marker. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} {P : X → X} {a : X} {n : Nat}

structure Tour (P : X → X) (a : X) (n : Nat) : Prop where
  positive : 0 < n
  home : Nat.repeat P n a = a
  first : ∀ j, 0 < j → j < n → Nat.repeat P j a ≠ a

def walk (P : X → X) (a : X) (n : Nat) :=
  (List.range n).map (fun j => Nat.repeat P j a)

def Spans (P : X → X) (a : X) (n : Nat) :=
  ∀ x, x ∈ walk P a n

theorem join (P : X → X) (i j : Nat) (x : X) :
    Nat.repeat P i (Nat.repeat P j x) = Nat.repeat P (i+j) x := by
  induction i with
  | zero => rw [Nat.zero_add]; rfl
  | succ i ih =>
    rw [Nat.succ_add]
    exact congrArg P ih

theorem cancelSteps (inj : Function.Injective P) (i : Nat) :
    Function.Injective (Nat.repeat P i) := by
  induction i with
  | zero => exact fun _ _ h => h
  | succ i ih => exact inj.comp ih

private theorem ordered (k : Nat) : List.Pairwise (· < ·) (List.range k) := by
  induction k with
  | zero => exact .nil
  | succ k ih =>
    rw [List.range_succ,List.pairwise_append]
    refine ⟨ih, List.pairwise_singleton _ _, ?_⟩
    intro i mi j mj
    rw [List.mem_singleton.mp mj]
    exact List.mem_range.mp mi

theorem Tour.once (h : Tour P a n) (inj : Function.Injective P) :
    (walk P a n).Nodup := by
  unfold walk List.Nodup
  apply List.pairwise_map.mpr
  apply (ordered n).imp_of_mem
  intro i j _ mj lt eq
  have small := List.mem_range.mp mj
  apply h.first (j-i) (by omega) (by omega)
  apply cancelSteps inj i
  rw [join,show i+(j-i)=j by omega]
  exact eq.symm

theorem Tour.returnOf (h : Tour P a n) {x : X} (mem : x ∈ walk P a n) :
    ∃ j, j < n ∧ Nat.repeat P j x = a := by
  obtain ⟨i,mi,rfl⟩ := List.mem_map.mp mem
  have small := List.mem_range.mp mi
  by_cases z : i = 0
  · subst i
    exact ⟨0,small,rfl⟩
  · refine ⟨n-i,by omega,?_⟩
    rw [join,Nat.sub_add_cancel (Nat.le_of_lt small)]
    exact h.home

theorem Tour.cost (h : Tour P a n) (inj : Function.Injective P)
    {L : X → X → X} {lamp : X → Bool} (law : Law L) (single : Single lamp)
    (p : List (Device X)) (full : Function.Injective (report L lamp p)) :
    n / 2 ≤ p.length := by
  have l := lower law single p _ (h.once inj) full
  rw [walk,List.length_map,List.length_range] at l
  omega

theorem Tour.positiveCost (h : Tour P a n) (inj : Function.Injective P)
    {L : X → X → X} {lamp : X → Bool} (law : Law L) (single : Single lamp)
    (p : List (Device X)) (litAll : ∀ x, visible L lamp p x = true) :
    (n+1)/2 ≤ p.length := by
  have h1 := capacity law single p _ (h.once inj)
  have h2 := complement (visible L lamp p) (walk P a n)
  have h3 : ¬ 0 < tally (fun x => !visible L lamp p x) (walk P a n) := by
    intro yes
    obtain ⟨x,_,w⟩ := (Panel.positive _ _).mp yes
    rw [litAll] at w
    cases w
  rw [walk,List.length_map,List.length_range] at h2
  unfold walk at h1 h3
  omega

end UHM.ContactTrace.Panel

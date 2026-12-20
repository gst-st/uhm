import ActicaWindowVolume
import ActicaVital
import ActicaArrowCut
import ActicaLateService
set_option autoImplicit false

/-! The observer is fixed before examining the waiting dynamics:
it tests whether indefinite production is still possible after
a last offer made now. The two regions are not fitted to an orbit. -/
namespace UHM.ReturnBudget
open Fluctuation WindowVolume FibreCost Vital
variable {X : Type} {xs : List X} {p : Shuffle X} {q : X → Bool} {n : Nat}

theorem lost {G : X → X → Prop} {x y : X} :
    ArrowCut.Signal G id x y ↔
      ∃ a, Continuation.Possible G Eq x a ∧ ¬ Continuation.Possible G Eq y a :=
  ArrowCut.full.trans Continuation.lostTarget.symm

def Window (q : X → Bool) (f : X → X) (n : Nat) :=
  ∀ x, q x = false → ∀ k, 0 < k → k ≤ n → q (Nat.repeat f k x) = true

theorem invert {f g : X → X} (inv : ∀ x, f (g x) = x) (ok : Window q f n) :
    Window q g n := by
  intro x before k pos le
  cases e : q (Nat.repeat g k x) with
  | true => rfl
  | false =>
    have bad := ok _ e _ pos le
    rw [retrace inv _ _ (Nat.le_refl k),Nat.sub_self] at bad
    exact False.elim (Bool.false_ne_true (before.symm.trans bad))

theorem symmetric : Window q p.run n ↔ Window q p.undo n :=
  ⟨invert p.right,invert p.left⟩

theorem split (xs : List X) (q : X → Bool) :
    volume xs q false + volume xs q true = xs.length := by
  have h := (List.filter_append_perm q xs).length_eq
  rw [List.length_append,Nat.add_comm] at h
  simpa [volume,cell,Bool.not_eq_true] using h

theorem disjoint (x : X) (h : x ∈ cell xs q false) : x ∉ cell xs q true := by
  intro g
  exact Bool.false_ne_true ((of_decide_eq_true (List.mem_filter.mp h).2).symm.trans
    (of_decide_eq_true (List.mem_filter.mp g).2))

variable (once : xs.Nodup) (full : ∀ x, x ∈ xs)
include full in
theorem inventory (f : X → X) : Window q f n ↔
    Holds (cell xs q false) (cell xs q true) f n := by
  simp only [Window,Holds,cell,List.mem_filter,full,true_and,decide_eq_true_eq]

include once full in
theorem capacity [DecidableEq X] :
    (∃ s : Shuffle X, Window q s.run n) ↔ volume xs q false * n ≤ volume xs q true := by
  simp only [inventory full]
  exact exactCapacity (List.Pairwise.filter _ once) disjoint (List.Pairwise.filter _ once) _

include once full in
theorem bound (ok : Window q p.run n) :
    volume xs q false * n ≤ volume xs q true :=
  packing (List.Pairwise.filter _ once) disjoint ((inventory full _).mp ok)

include once full in
theorem preparation (ok : Window q p.run n) :
    volume xs q false * (n+1) ≤ xs.length := by
  rw [Nat.mul_succ]
  have h := bound once full ok
  have total := split xs q
  omega

include once full in
/-- Forward traffic back into the initial region at a *specified*
delay. The inverse dynamic need not be physically available. -/
theorem odds (ok : Window q p.run n) {k : Nat} (pos : 0 < k) (le : k ≤ n) :
    transitions xs q p.run k false true = volume xs q false ∧
    transitions xs q p.run k true false = volume xs q false ∧
    transitions xs q p.run k true false * n ≤ volume xs q true := by
  have all (f) (works : Window q f n) :
      transitions xs q f k false true = volume xs q false := by
    apply List.countP_eq_length.mpr
    exact fun x hx => decide_eq_true
      (works x (of_decide_eq_true (List.mem_filter.mp hx).2) k pos le)
  rw [reverseTransitions once full p.left q k true false, all _ (invert p.right ok)]
  exact ⟨all _ ok,rfl,bound once full ok⟩

/-- Observation up to and including the sampled delay. After a return
a trajectory no longer contributes, even when it later succeeds again. -/
def remains (q : X → Bool) (f : X → X) (x : X) (k : Nat) :=
  (List.range k).all fun j => q (Nat.repeat f (j+1) x)

def survivors (xs : List X) (q : X → Bool) (f : X → X) (k : Nat) :=
  (cell xs q false).filter (fun x => remains q f x k)

theorem kept {f : X → X} {x : X} {k : Nat} :
    remains q f x k = true ↔ ∀ j, 0 < j → j ≤ k → q (Nat.repeat f j x) = true := by
  rw [remains,List.all_eq_true]
  refine ⟨?_,fun h i hi => h _ (Nat.zero_lt_succ _) (List.mem_range.mp hi)⟩
  intro h j pos le
  cases j with
  | zero => exact False.elim (Nat.lt_irrefl _ pos)
  | succ j => exact h _ (List.mem_range.mpr le)

def wave (xs : List X) (q : X → Bool) (f : X → X) (j : Nat) :=
  (survivors xs q f (j+1)).map (Nat.repeat f (j+1))

theorem previous {f : X → X} {x : X} {i j : Nat} (le : i ≤ j)
    (h : x ∈ survivors xs q f j) : x ∈ survivors xs q f i := by
  obtain ⟨h0,pass⟩ := List.mem_filter.mp h
  exact List.mem_filter.mpr ⟨h0,kept.mpr fun _ a b => kept.mp pass _ a (Nat.le_trans b le)⟩

theorem distinctTimes {i j : Nat} (lt : i < j) {v : X} (early : v ∈ wave xs q p.run i)
    (late : v ∈ wave xs q p.run j) : False := by
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp early
  obtain ⟨y,hy,e⟩ := List.mem_map.mp late
  have back := congrArg (Nat.repeat p.undo (i+1)) e
  rw [retrace p.left _ _ (Nat.succ_le_succ (Nat.le_of_lt lt)),
      retrace p.left _ _ (Nat.le_refl _),Nat.sub_self] at back
  have visible := kept.mp (List.mem_filter.mp hy).2 _ (Nat.sub_pos_of_lt
    (Nat.succ_lt_succ lt)) (Nat.sub_le _ _)
  rw [back] at visible
  have before : q x = false :=
    of_decide_eq_true (List.mem_filter.mp (List.mem_filter.mp hx).1).2
  exact Bool.false_ne_true (before.symm.trans visible)

include once in
theorem stack (p : Shuffle X) (q : X → Bool) (n : Nat) :
    ((List.range n).flatMap (wave xs q p.run)).Nodup := by
  induction n with
  | zero => exact List.nodup_nil
  | succ n ih =>
    rw [List.range_succ,List.flatMap_append,List.flatMap_cons,List.flatMap_nil,List.append_nil]
    apply List.nodup_append.mpr
    have back (x : X) : Nat.repeat p.undo (n+1) (Nat.repeat p.run (n+1) x) = x := by
      rw [retrace p.left _ _ (Nat.le_refl _),Nat.sub_self]; rfl
    have nd : (survivors xs q p.run (n+1)).Nodup :=
      List.Pairwise.filter _ (List.Pairwise.filter _ once)
    refine ⟨ih,List.Pairwise.map _ (fun x y diff eq =>
      diff ((back x).symm.trans ((congrArg (Nat.repeat p.undo (n+1)) eq).trans (back y)))) nd,?_⟩
    rintro a ha b hb rfl
    obtain ⟨i,hi,early⟩ := List.mem_flatMap.mp ha
    exact distinctTimes (List.mem_range.mp hi) early hb

def budget (xs : List X) (q : X → Bool) (f : X → X) (n : Nat) :=
  ((List.range n).map fun i => (survivors xs q f (i+1)).length).sum

include once full in
/-- Finite tail-sum bound. No reliability hypothesis at all. -/
theorem tailSum (p : Shuffle X) (q : X → Bool) (n : Nat) :
    budget xs q p.run n ≤ volume xs q true := by
  have sub : (List.range n).flatMap (wave xs q p.run) ⊆ cell xs q true := by
    intro z hz
    obtain ⟨i,_,h⟩ := List.mem_flatMap.mp hz
    obtain ⟨x,start,rfl⟩ := List.mem_map.mp h
    exact List.mem_filter.mpr ⟨full _,decide_eq_true
      (kept.mp (List.mem_filter.mp start).2 _ (Nat.zero_lt_succ _) (Nat.le_refl _))⟩
  have h := fit (stack once p q n) sub
  rw [List.length_flatMap] at h
  simpa only [wave,List.length_map,budget,volume] using h

theorem budgetStep (xs : List X) (q : X → Bool) (f : X → X) (n : Nat) :
    budget xs q f (n+1) = budget xs q f n + (survivors xs q f (n+1)).length := by
  simp [budget,List.range_succ]

theorem spent (ok : Window q p.run n) (states : List X) :
    budget states q p.run n = volume states q false * n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have all : survivors states q p.run (n+1) = cell states q false :=
      List.filter_eq_self.mpr (fun x hx => kept.mpr (ok _
        (of_decide_eq_true (List.mem_filter.mp hx).2)))
    rw [budgetStep,all,ih (fun x h k a b => ok x h k a (Nat.le_succ_of_le b)),Nat.mul_succ]
    rfl

include once full in
theorem saturated (ok : Window q p.run n) (tight : volume xs q false * n = volume xs q true)
    (x : X) (zero : q x = false) : q (Nat.repeat p.run (n+1) x) = false := by
  have h := tailSum once full p q (n+1)
  rw [budgetStep,spent ok, tight] at h
  cases e : q (Nat.repeat p.run (n+1) x) with
  | false => rfl
  | true =>
    have survives : x ∈ survivors xs q p.run (n+1) := by
      refine List.mem_filter.mpr ⟨List.mem_filter.mpr ⟨full _,decide_eq_true zero⟩,kept.mpr ?_⟩
      intro j pos le
      rcases Nat.lt_or_eq_of_le le with lt|rfl
      · exact ok x zero j pos (Nat.le_of_lt_succ lt)
      exact e
    have pos := List.length_pos_of_mem survives
    omega

end UHM.ReturnBudget

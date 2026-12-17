import InquiryRefinement
set_option autoImplicit false

/-! A parent's command depends only on its record. Each occurrence of a
site is a separate contact with its own addresses. The contact law never
receives the record, controller, lineage size, or a progress indicator. -/
namespace OperationalNetwork.Inquiry.Brood
variable {W A D R S : Type}

structure Bed (W A D : Type) where
  sites : List W
  slots : W → A → List D

namespace Bed
variable (b : Bed W A D) (r : W → R)

def children (p : R → A) := b.sites.flatMap fun w => b.slots w (p (r w))
def count (p : R → A) := (b.children r p).length

theorem tally (p : R → A) :
    b.count r p = (b.sites.map fun w => (b.slots w (p (r w))).length).sum := by
  simp [count,children,List.length_flatMap]

def Best (p : R → A) := ∀ q, b.count r q ≤ b.count r p

variable [DecidableEq R]

/-- Change exactly one output of the controller. -/
def set (p : R → A) (v : R) (a : A) : R → A := fun y => if y = v then a else p y

def localCount (v : R) (a : A) :=
  (b.sites.map fun w => if r w = v then (b.slots w a).length else 0).sum

def Maximizes (v : R) (a : A) := ∀ u, b.localCount r v u ≤ b.localCount r v a

theorem exchange (p : R → A) (v : R) (a : A) :
    b.count r (set p v a) + b.localCount r v (p v) =
      b.count r p + b.localCount r v a := by
  rw [tally,tally]
  unfold localCount
  induction b.sites with
  | nil => rfl
  | cons w ws ih =>
    simp only [List.map_cons,List.sum_cons]
    by_cases h : r w = v
    · simp only [set,h,↓reduceIte] at ih ⊢
      omega
    simp only [set,h,↓reduceIte] at ih ⊢
    omega

/-- Fiberwise optimality and whole-brood optimality are equivalent.
The proof sequentially exchanges the outputs that actually occur. -/
theorem bestIff (p : R → A) :
    b.Best r p ↔ ∀ w ∈ b.sites, b.Maximizes r (r w) (p (r w)) := by
  constructor
  · intro opt w _ a
    have h := opt (set p (r w) a)
    have e := b.exchange r p (r w) a
    omega
  intro h q
  have patch (xs : List W) (sub : xs ⊆ b.sites) :
      ∃ f : R → A, b.count r q ≤ b.count r f ∧ ∀ w ∈ xs, f (r w) = p (r w) := by
    induction xs with
    | nil => exact ⟨q,Nat.le_refl _,by simp⟩
    | cons w ws ih =>
      obtain ⟨f,le,eq⟩ := ih (fun _ m => sub (List.mem_cons_of_mem _ m))
      refine ⟨set f (r w) (p (r w)),?_,?_⟩
      · have v := h w (sub List.mem_cons_self) (f (r w))
        have e := b.exchange r f (r w) (p (r w))
        omega
      intro x mem
      by_cases same : r x = r w
      · simp [set,same]
      have tail := (List.mem_cons.mp mem).resolve_left (fun e => same (congrArg r e))
      simp [set,same,eq x tail]
  obtain ⟨f,le,eq⟩ := patch b.sites (fun _ m => m)
  have e : b.count r f = b.count r p := by
    rw [tally,tally]
    exact congrArg List.sum (List.map_congr_left (fun x m => by rw [eq x m]))
  exact e ▸ le

/-- A complete finite stock is an explicit preparation, not a claim
that every source already expresses all sensor-to-command maps. -/
def Covers (stock : List (R → A)) :=
  ∀ p : R → A, ∃ q ∈ stock, ∀ w ∈ b.sites, q (r w) = p (r w)

def vary (seed : A) (actions : List A) : List R → List (R → A)
  | [] => [fun _ => seed]
  | x::xs => (vary seed actions xs).flatMap fun p => actions.map fun a => set p x a

theorem coverage (seed : A) (actions : List A) (full : ∀ a, a ∈ actions) :
    b.Covers r (vary seed actions (b.sites.map r)) := by
  intro p
  have h (xs : List R) :
      ∃ q ∈ vary seed actions xs, ∀ v ∈ xs, q v = p v := by
    induction xs with
    | nil => exact ⟨_,List.mem_cons_self,by simp⟩
    | cons x xs ih =>
      obtain ⟨q,m,e⟩ := ih
      refine ⟨set q x (p x),List.mem_flatMap.mpr
        ⟨q,m,List.mem_map.mpr ⟨p x,full _,rfl⟩⟩,?_⟩
      intro v hv
      by_cases same : v = x
      · simp [set,same]
      simp [set,same,e v ((List.mem_cons.mp hv).resolve_left same)]
  obtain ⟨q,m,e⟩ := h (b.sites.map r)
  exact ⟨q,m,fun w hw => e _ (List.mem_map.mpr ⟨w,hw,rfl⟩)⟩

private theorem greatest {T : Type} (f : T → Nat) (xs : List T) (y : T) (hy : y ∈ xs) :
    ∃ x ∈ xs, ∀ z ∈ xs, f z ≤ f x := by
  induction xs generalizing y with
  | nil => cases hy
  | cons a l ih =>
    cases l with
    | nil => exact ⟨a,List.mem_cons_self,by simp⟩
    | cons b l =>
      obtain ⟨c,m,h⟩ := ih b List.mem_cons_self
      rcases Nat.le_total (f a) (f c) with le|le
      · refine ⟨c,List.mem_cons_of_mem _ m,fun z hz => ?_⟩
        rcases List.mem_cons.mp hz with rfl|k
        · exact le
        exact h _ k
      refine ⟨a,List.mem_cons_self,fun z hz => ?_⟩
      rcases List.mem_cons.mp hz with rfl|k
      · exact Nat.le_refl _
      exact Nat.le_trans (h _ k) le

omit [DecidableEq R] in
theorem strongest (seed : A) {stock : List (R → A)} (full : b.Covers r stock) :
    ∃ p ∈ stock, b.Best r p := by
  obtain ⟨p,m,_⟩ := full (fun _ => seed)
  obtain ⟨q,k,opt⟩ := greatest (b.count r) stock p m
  refine ⟨q,k,fun u => ?_⟩
  obtain ⟨v,d,e⟩ := full u
  have eq : b.count r v = b.count r u := by
    rw [tally,tally]
    exact congrArg List.sum (List.map_congr_left (fun w hw => by rw [e w hw]))
  exact eq ▸ opt _ d

end Bed
end OperationalNetwork.Inquiry.Brood

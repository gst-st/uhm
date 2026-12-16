import InquiryGame
set_option autoImplicit false

/-! Two checkable policies. A winning choice counts down to the next
split. Outside the winning region a reply can force loss, or spend at
least one unit of a finite reserve each time the controller splits. -/
namespace OperationalNetwork.Inquiry.Arena
variable {X A : Type} (g : Arena X A) [DecidableEq X]

def wait (x : X) := first (fun n => g.reach g.selected n x) g.size

def ask (x : X) : Option A :=
  (g.menu x).find? (g.safe g.selected (g.reach g.selected (g.wait x - 1)) x)

def reserve (x : X) := first (fun n => !(g.rounds n x)) g.size

def block (x : X) (a : A) (u : X) :=
  !(g.pass (g.rounds (g.reserve x - 1)) (g.rounds (g.reserve x)) x a u)

/-- On the losing side find an adverse reply. Else any actual reply
suffices. The current mode is returned only to totalize an empty list;
such a move always loses. -/
def answer (x : X) (a : A) : X :=
  ((g.replies x a).find? (g.block x a)).getD ((g.replies x a).headD x)

theorem answers (x : X) (a : A) :
    g.answer x a ∈ g.replies x a ∨ (g.replies x a = [] ∧ g.answer x a = x) := by
  unfold answer
  cases h : (g.replies x a).find? (g.block x a) with
  | some u => exact .inl (List.mem_of_find?_eq_some h)
  | none => cases g.replies x a <;> simp

theorem waiting {x : X} (hit : g.selected x = true) :
    0 < g.wait x ∧ g.wait x ≤ g.size ∧
      g.reach g.selected (g.wait x) x = true := by
  have d := earliest (f := fun i => g.reach g.selected i x) (g.firstSplit hit)
  have eq : g.reach g.selected (g.wait x) x = true := d.2.1
  refine ⟨?_,d.1,eq⟩
  cases t : g.wait x with
  | zero => rw [t] at eq; exact False.elim (Bool.false_ne_true eq)
  | succ => exact Nat.zero_lt_succ _

theorem chosen {x : X} (hit : g.selected x = true) :
    ∃ a, g.ask x = some a := by
  obtain ⟨p,_,h⟩ := g.waiting hit
  rw [← Nat.sub_add_cancel p,g.next] at h
  obtain ⟨a,m,e⟩ := List.any_eq_true.mp h
  unfold ask
  cases b : (g.menu x).find? (g.safe g.selected (g.reach g.selected (g.wait x - 1)) x) with
  | some v => exact ⟨v,rfl⟩
  | none => exact False.elim (List.find?_eq_none.mp b _ m e)

theorem policy {x : X} {a : A} (hit : g.selected x = true) (pick : g.ask x = some a) :
    a ∈ g.menu x ∧ g.replies x a ≠ [] ∧
    ∀ u ∈ g.replies x a, g.keeps x a u = true ∧ g.selected u = true ∧
      (g.splits x a u = false → g.wait u < g.wait x) := by
  obtain ⟨live,test⟩ := (g.safeIff ..).mp (List.find?_some pick)
  refine ⟨List.mem_of_find?_eq_some pick,live,fun u m => ?_⟩
  obtain ⟨k,d⟩ := Bool.and_eq_true_iff.mp (test u m)
  refine ⟨k,?_⟩
  split at d
  next yes => exact ⟨d,fun no => False.elim (Bool.false_ne_true (no.symm.trans yes))⟩
  obtain ⟨p,le,_⟩ := g.waiting hit
  have bound : g.wait x - 1 ≤ g.size := by omega
  have high (i : Nat) (l : g.wait x - 1 ≤ i) : g.reach g.selected i u = true := by
    induction l with
    | refl => exact d
    | step _ ih => exact g.longer _ _ _ ih
  have win : g.selected u = true := (congrFun g.closed u).trans (high _ bound)
  have low := (earliest (f := fun i => g.reach g.selected i u)
    (g.firstSplit win)).2.2 _ bound d
  exact ⟨win,fun _ => Nat.lt_of_le_of_lt low (by omega)⟩

theorem rejected {x : X} (no : g.selected x = false) :
    0 < g.reserve x ∧ g.reserve x ≤ g.size ∧ g.rounds (g.reserve x) x = false := by
  have d := earliest (f := fun i => !(g.rounds i x)) (n := g.size)
    (show !(g.rounds g.size x) = true by rw [show g.rounds g.size x = false from no]; rfl)
  have eq : g.rounds (g.reserve x) x = false := Bool.not_eq_true' _ |>.mp d.2.1
  refine ⟨?_,d.1,eq⟩
  cases t : g.reserve x with
  | zero => rw [t] at eq; exact False.elim (Bool.false_ne_true eq.symm)
  | succ => exact Nat.zero_lt_succ _

theorem blocked {x : X} {a : A} (no : g.selected x = false)
    (ok : a ∈ g.menu x) (live : g.replies x a ≠ []) :
    g.block x a (g.answer x a) = true := by
  obtain ⟨p,_,h⟩ := g.rejected no
  have e : g.rounds (g.reserve x) =
      g.step (g.rounds (g.reserve x - 1)) (g.rounds (g.reserve x)) := by
    cases t : g.reserve x with
    | zero => exact False.elim (by omega)
    | succ n => exact g.reached (g.rounds n)
  unfold answer
  cases f : (g.replies x a).find? (g.block x a) with
  | some u => exact List.find?_some f
  | none =>
    rw [e] at h
    refine False.elim (Bool.false_ne_true (h.symm.trans (List.any_eq_true.mpr
      ⟨a,ok,(g.safeIff ..).mpr ⟨live,fun u m => ?_⟩⟩)))
    have v := List.find?_eq_none.mp f u m
    unfold block at v
    exact (Bool.not_eq_false' _).mp (Bool.eq_false_iff.mpr v)

theorem counter {x : X} {a : A} (no : g.selected x = false)
    (ok : a ∈ g.menu x) (live : g.replies x a ≠ [])
    (kept : g.keeps x a (g.answer x a) = true) :
    let u := g.answer x a
    g.selected u = false ∧ g.reserve u ≤ g.reserve x ∧
      (g.splits x a u = true → g.reserve u < g.reserve x) := by
  let u := g.answer x a
  have lose (k : Nat) (l : k ≤ g.size) (bad : g.rounds k u = false) :
      g.selected u = false ∧ g.reserve u ≤ k := by
    have high (i : Nat) (le : k ≤ i) : g.rounds i u = false := by
      induction le with
      | refl => exact bad
      | step j ih => exact Bool.eq_false_iff.mpr fun h =>
          Bool.false_ne_true (ih.symm.trans (g.harder _ _ h))
    have f := high _ l
    have p := earliest (f := fun i => !(g.rounds i u)) (n := g.size)
      (by rw [f]; rfl)
    exact ⟨f,p.2.2 _ l (by rw [bad]; rfl)⟩
  obtain ⟨pos,bound,_⟩ := g.rejected no
  have b := g.blocked no ok live
  unfold block pass at b
  rw [kept,Bool.true_and] at b
  cases t : g.splits x a u with
  | false =>
    rw [show g.splits x a (g.answer x a) = false from t] at b
    have h := lose _ bound (by simpa [u] using b)
    exact ⟨h.1,h.2,fun y => False.elim (Bool.false_ne_true (t.symm.trans y))⟩
  | true =>
    rw [show g.splits x a (g.answer x a) = true from t] at b
    have h := lose (g.reserve x-1) (by omega) (by simpa [u] using b)
    have e := h.2
    exact ⟨h.1,Nat.le_trans e (by omega),fun _ => Nat.lt_of_le_of_lt e (by omega)⟩

#print axioms answers
#print axioms blocked
#print axioms rejected
#print axioms policy
#print axioms counter
end OperationalNetwork.Inquiry.Arena

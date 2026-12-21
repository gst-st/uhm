import ActicaMeetingMemory
import ActicaEventOrder
set_option autoImplicit false

/-! Executable content of the strict order. A list is a possible
serialization of one finite experiment, not an input time coordinate. -/
namespace UHM.MeetingPlan
open EventOrder MeetingMemory

variable {X : Type} [DecidableEq X] {a b : X} {w : List X}

theorem position (nd : w.Nodup) (h : Pair a b w) : w.idxOf a < w.idxOf b := by
  unfold Pair at h
  induction w with
  | nil => simp at h
  | cons c w ih =>
    by_cases ha : c = a
    · by_cases hb : c = b
      · subst a; subst b
        -- Repeated names do not supply two distinct ports.
        have clean := List.Pairwise.filter (relevant c c) nd
        rw [h] at clean
        simp at clean
      simp [List.idxOf_cons,ha,(ha ▸ hb : a ≠ b)]
    by_cases hb : c = b
    · have he : relevant a b c = true := by simp [relevant,hb]
      rw [List.filter_cons,ite_eq_left he] at h
      exact False.elim (ha (List.cons.inj h).1)
    have h0 : relevant a b c = false := by simp [relevant,ha,hb]
    rw [List.filter_cons,ite_eq_right (by simp [h0])] at h
    simpa [List.idxOf_cons,ha,hb] using ih (List.nodup_cons.mp nd).2 h

private theorem orient (nd : w.Nodup) (all : ∀ x, x ∈ w)
    (r : X → Nat) (ordered : w.Pairwise (fun i j => r i ≤ r j)) (lt : r a < r b) :
    Pair a b w := by
  let l := w.filter (relevant a b)
  have ha : a ∈ l := List.mem_filter.mpr ⟨all _,by simp [relevant]⟩
  have hb : b ∈ l := List.mem_filter.mpr ⟨all _,by simp [relevant]⟩
  have part : ∀ c ∈ l, c = a ∨ c = b := by
    intro c h
    simpa [relevant] using (List.mem_filter.mp h).2
  have sort : l.Pairwise (fun i j => r i ≤ r j) := List.Pairwise.filter _ ordered
  have clean : l.Nodup := List.Pairwise.filter _ nd
  have ne : a ≠ b := fun eq => Nat.ne_of_lt lt (congrArg r eq)
  change l = [a,b]
  generalize l = z at *
  cases z with
  | nil => simp at ha
  | cons c t =>
    have hd : c = a := by
      rcases part c List.mem_cons_self with h|h
      · exact h
      subst c
      exact False.elim (Nat.not_le_of_lt lt ((List.pairwise_cons.mp sort).1 a
        ((List.mem_cons.mp ha).resolve_left ne)))
    subst c
    have out := (List.nodup_cons.mp clean).1
    have bmem := (List.mem_cons.mp hb).resolve_left (Ne.symm ne)
    cases t with
    | nil => simp at bmem
    | cons d u =>
      have head : d = b := (part _ (List.mem_cons_of_mem a List.mem_cons_self)).resolve_left
        (fun eq => out (eq ▸ List.mem_cons_self))
      subst d
      have no := (List.nodup_cons.mp (List.nodup_cons.mp clean).2).1
      cases u with
      | nil => rfl
      | cons e l =>
        rcases part e (by simp) with h|h
        · subst e; simp at out
        · subst e; simp at no

variable (R : X → X → Prop)

def Plays (R : X → X → Prop) (w : List X) :=
  w.Nodup ∧ (∀ x, x ∈ w) ∧
  ∀ a b, R a b → Pair a b w ∧ (run a b w blank).2 = true

theorem fromRank (xs : List X) (nd : xs.Nodup) (all : ∀ x, x ∈ xs)
    {r : X → Nat} (ok : Ranking R r) : ∃ w, Plays R w := by
  let le := fun a b => decide (r a ≤ r b)
  have trans : ∀ a b c, le a b = true → le b c = true → le a c = true := by
    simp only [le,decide_eq_true_eq]
    exact fun _ _ _ => Nat.le_trans
  have tot : ∀ a b, (le a b || le b a) = true := by
    simp only [le,Bool.or_eq_true,decide_eq_true_eq]
    exact fun a b => Nat.le_total _ _
  have perm := List.mergeSort_perm xs le
  have sort := List.pairwise_mergeSort trans tot xs
  have clean := perm.symm.nodup nd
  have full := fun x => perm.mem_iff.mpr (all x)
  refine ⟨_,clean,full,?_⟩
  intro a b h
  have cmp : (xs.mergeSort le).Pairwise (fun i j => r i ≤ r j) :=
    sort.imp (fun e => of_decide_eq_true e)
  have p := orient clean full r cmp (ok h)
  have ne : a ≠ b := fun eq => Nat.ne_of_lt (ok h) (congrArg r eq)
  exact ⟨p,(read a b ne _ (.inl p)).mpr p⟩

theorem plays_iff [DecidableRel R] (xs : List X) (nd : xs.Nodup) (all : ∀ x, x ∈ xs) :
    (∃ w, Plays R w) ↔ Acyclic R := by
  constructor
  · rintro ⟨w,clean,_,valid⟩
    have rank : Ranking R (fun x => w.idxOf x) := by
      intro a b e
      exact position clean (valid a b e).1
    exact rank.acyclic
  intro h
  obtain ⟨r,ok⟩ := (finite_iff R xs all).mp h
  exact fromRank R xs nd all ok

end UHM.MeetingPlan

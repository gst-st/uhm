import ActicaNecessityScale
import ActicaPredictTrial
set_option autoImplicit false

/-! Which interactions suffice, and which are forced by a deadline?
The barrier is on the largest inward excursion of an actual input word.
No controller is assumed to minimize the time to handoff. -/
namespace UHM.NecessityMeeting
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)
open StockScale Necessity PredictPair
open ExistenceLaw (state)

variable {Q : Type} [Zero Q] [Add Q] {u b : Q} {x : Nat × Nat}

/-- Remaining distance to the last possible separated aligned pair. -/
def debt (x : Nat × Nat) := if x.1 = x.2 then 0 else max x.1 x.2 - 1

/-- Maximum excess of inward over outward moves among all prefixes. -/
def peak : List Bool → Nat
  | [] => 0
  | true :: w => peak w + 1
  | false :: w => peak w - 1

theorem excursion (w : List Bool) (i : Nat) :
    i ≤ peak w ↔ ∃ p q, w = p ++ q ∧ i + p.count false ≤ p.count true := by
  induction w generalizing i with
  | nil =>
    constructor
    · intro h
      exact ⟨[],[],rfl,h⟩
    · rintro ⟨p,q,e,h⟩
      have t := (List.append_eq_nil_iff.mp e.symm).1
      subst p
      exact h
  | cons a w ih =>
    constructor
    · intro h
      cases i with
      | zero => exact ⟨[],_,rfl,Nat.le_refl _⟩
      | succ i =>
        cases a
        · change i+1 ≤ peak w - 1 at h
          obtain ⟨p,q,rfl,le⟩ := (ih (i+2)).mp (by omega)
          refine ⟨false::p,q,rfl,?_⟩
          simp only [List.count_cons_self,List.count_cons_of_ne (by decide : false ≠ true)]
          omega
        · obtain ⟨p,q,rfl,le⟩ := (ih i).mp (Nat.le_of_succ_le_succ h)
          refine ⟨true::p,q,rfl,?_⟩
          simp only [List.count_cons_self,List.count_cons_of_ne (by decide : true ≠ false)]
          omega
    rintro ⟨p,q,e,le⟩
    cases p with
    | nil =>
      change i+0 ≤ 0 at le
      omega
    | cons d p =>
      obtain ⟨rfl,rfl⟩ := List.cons.inj e
      cases a
      · simp only [List.count_cons_self,List.count_cons_of_ne (by decide : false ≠ true)] at le
        have b := (ih (i+1)).mpr ⟨p,q,rfl,by omega⟩
        change i ≤ peak _ - 1
        omega
      · simp only [List.count_cons_self,List.count_cons_of_ne (by decide : true ≠ false)] at le
        by_cases z : i = 0
        · exact z ▸ Nat.zero_le _
        have b := (ih (i-1)).mpr ⟨p,q,rfl,by omega⟩
        change i ≤ peak _ + 1
        omega

theorem empty (h : Aligned x) : debt x = 0 ↔ x.1 = x.2 := by
  unfold Aligned at h
  unfold debt
  split
  · exact iff_of_true rfl (by assumption)
  · constructor <;> intro <;> omega

theorem inward (h : Aligned x) : debt (move true x) = debt x - 1 := by
  rcases x with ⟨i,j⟩
  change i % 2 = j % 2 at h
  change debt (reflect i,reflect j) = debt (i,j) - 1
  unfold debt
  by_cases e : i = j
  · subst j
    rw [ite_eq_left rfl,ite_eq_left rfl]
  rw [ite_eq_right e]
  by_cases f : reflect i = reflect j
  · rw [ite_eq_left f]
    change 0 = max i j - 1 - 1
    cases i <;> cases j <;> simp only [reflect] at f <;> omega
  rw [ite_eq_right f]
  change max (reflect i) (reflect j) - 1 = max i j - 1 - 1
  cases i <;> cases j <;> simp only [reflect] <;> omega

theorem outward (ne : x.1 ≠ x.2) (h : Aligned x) :
    debt (move false x) = debt x + 1 := by
  change debt (x.1+1,x.2+1) = debt x + 1
  unfold debt
  simp only [Nat.succ.injEq]
  unfold Aligned at h
  split <;> omega

theorem meet (h : Aligned x) (w : List Bool) :
    (run lab w x).1 = (run lab w x).2 ↔ debt x ≤ peak w := by
  induction w generalizing x with
  | nil => exact (empty h).symm.trans Nat.le_zero.symm
  | cons a w ih =>
    change (run lab w (move a x)).1 = (run lab w (move a x)).2 ↔ _
    rw [ih ((aligned a x).mpr h)]
    cases a
    · by_cases e : x.1 = x.2
      · have d := (empty h).mpr e
        have k := (empty ((aligned false x).mpr h)).mpr (congrArg (localStep false) e)
        rw [k,d]
        exact iff_of_true (Nat.zero_le _) (Nat.zero_le _)
      rw [outward e h,peak]
      have k : debt x ≠ 0 := fun b => e ((empty h).mp b)
      constructor <;> intro <;> omega
    · rw [inward h,peak]
      constructor <;> intro <;> omega

theorem fastest (w : List Bool) :
    peak w ≤ w.length ∧ (w.length ≤ peak w ↔ w = List.replicate w.length true) := by
  induction w with
  | nil => exact ⟨Nat.le_refl _,iff_of_true (Nat.le_refl _) rfl⟩
  | cons a w ih =>
    rw [List.length_cons,List.replicate_succ,List.cons.injEq]
    cases a
    · rw [peak]
      constructor
      · omega
      exact iff_of_false (by omega) (fun z => Bool.false_ne_true z.1)
    · rw [peak,Nat.succ_le_succ_iff,Nat.succ_le_succ_iff]
      exact ⟨ih.1,fun e => ⟨rfl,ih.2.mp e⟩,fun e => ih.2.mpr e.2⟩

variable (s : Scale Q) (pos : u ≠ 0)
include s pos

theorem admissible (x : Nat × Nat) :
    Admits lab x u b ↔ Fits (copies u 2) b ∧ Simple x := by
  have all : ∀ a : Bool, a ∈ [false,true] := by intro a; cases a <;> simp
  constructor
  · intro h
    obtain ⟨n,lim⟩ := limit s pos b
    obtain ⟨xs,_,cov⟩ := required s pos lim h _ all
    have ok := (classification x).mp ⟨xs,cov⟩
    have nd : ([[],[true]].map (atWord lab x)).Nodup :=
      List.nodup_cons.mpr ⟨fun e => (two ok).1 (List.mem_singleton.mp e),by simp⟩
    have hn : 2 ≤ n := separated s pos lim h _ nd
    exact ⟨s.trans ((s.copies_order pos _ _).mpr hn) lim.1,ok⟩
  rintro ⟨room,h⟩
  exact sufficient s pos room _ all [()] (by intro i; cases i; simp) ⟨_,rfl,(two h).2⟩

variable (room : Fits (copies u 2) b)
include room

theorem handoff (h : Aligned x) (w : List Bool) :
    Admits lab (run lab w x) u b ↔ debt x ≤ peak w := by
  have same : Aligned (run lab w x) := by
    induction w generalizing x with
    | nil => exact h
    | cons a w ih => exact ih ((aligned a _).mpr h)
  rw [admissible s pos,← meet h]
  exact ⟨fun e => e.2.resolve_right (fun k => k same),fun e => ⟨room,.inl e⟩⟩

theorem deadline (h : Aligned x) (w : List Bool) (time : w.length ≤ debt x) :
    Admits lab (run lab w x) u b ↔ w = List.replicate (debt x) true := by
  rw [handoff s pos room h]
  constructor
  · intro e
    have l := Nat.le_antisymm time (Nat.le_trans e (fastest w).1)
    rw [← l]
    exact (fastest w).2.mp (Nat.le_trans time e)
  intro e
  have l : w.length = debt x := by rw [e,List.length_replicate]
  rw [← l] at e ⊢
  exact (fastest w).2.mpr e

omit s pos room in
theorem repayment (h : Aligned x) (n : Nat) :
    debt (state source x n) = debt x - n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    let z := state source x n
    have ph := (phase x n).mpr h
    change debt (move (!together z) z) = _
    rw [← Nat.sub_sub,← ih]
    by_cases e : z.1 = z.2
    · have k := (empty ((aligned (!together z) z).mpr ph)).mpr
        (congrArg (localStep (!together z)) e)
      rw [k,(empty ph).mpr e]
    have cmd : (!together z) = true := by simp only [together,decide_eq_false e,Bool.not_false]
    rw [cmd]
    exact inward ph

theorem selfApplication (h : Aligned x) (n : Nat) :
    Admits lab (state source x n) u b ↔ debt x ≤ n := by
  have same := (phase x n).mpr h
  rw [admissible s pos]
  have eq : (state source x n).1 = (state source x n).2 ↔ debt x ≤ n := by
    rw [← empty same,repayment h,Nat.sub_eq_zero_iff_le]
  exact ⟨fun e => eq.mp (e.2.resolve_right (fun k => k same)),fun e => ⟨room,.inl (eq.mpr e)⟩⟩

end UHM.NecessityMeeting

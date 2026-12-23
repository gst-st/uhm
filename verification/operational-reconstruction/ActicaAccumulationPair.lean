import ActicaAccumulationGrowth
set_option autoImplicit false

/-! A question and a candidate return travel together. Their ordinary
path is fixed by two drives. Residuals intervene on the second port
alone. Reachability is distinct from correctness as a prediction. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X} {d r : X × X} {x y u v : X} {ps : Path X}

inductive Joint (L : X → X → X) (d r : X × X) (ps : Path X) (x y : X) : X → X → Prop
  | initial : Joint L d r ps x y x y
  | step {t z} : Joint L d r ps x y t z →
      Joint L d r ps x y (effect L d t) (effect L r z)
  | probe {t z p} : Joint L d r ps x y t z → p ∈ ps →
      Joint L d r ps x y t (effect L p z)

theorem Joint.ask (n : Nat) : Joint L d r ps x y (run L d x n) (run L r y n) := by
  induction n with
  | zero => exact .initial
  | succ n ih => exact .step ih

theorem Joint.vary {w : Path X} (reached : Joint L d r ps x y u v)
    (legal : Legal ps w) : Joint L d r ps x y u (play L w v) := by
  induction w with
  | nil => exact reached
  | cons p w ih =>
    exact .probe (ih (fun z m => legal z (List.mem_cons_of_mem _ m))) (legal p (by simp))

theorem factor (h : Flat L) :
    Joint L d r ps x y u v ↔
      ∃ n, run L d x n = u ∧ Accessible L (run L r y n) ps v := by
  constructor
  · intro j
    induction j with
    | initial => exact ⟨0,rfl,root _ _⟩
    | step _ ih =>
      obtain ⟨n,rfl,w,legal,rfl⟩ := ih
      exact ⟨n+1,rfl,w,legal,route h _ _ _⟩
    | probe _ m ih =>
      obtain ⟨n,rfl,a⟩ := ih
      exact ⟨n,rfl,add m a⟩
  rintro ⟨n,rfl,w,legal,rfl⟩
  exact (Joint.ask n).vary legal

theorem fiber {F : X → X} (h : Flat L) (all : Visits L d x)
    (agree : Sends F (effect L d) (effect L r)) :
    Joint L d r ps x (F x) u v ↔ Accessible L (F u) ps v := by
  rw [factor h]
  constructor
  · rintro ⟨n,rfl,a⟩
    rwa [agree.path]
  intro hit
  obtain ⟨n,rfl⟩ := all u
  rw [agree.path] at hit
  exact ⟨n,rfl,hit⟩

/-- One more operation increases the joint repertoire at every
question or at none. Even a silent old bank allows the base tour. -/
theorem increase {F : X → X} (h : Flat L) (all : ∀ t, Visits L d t)
    (agree : Sends F (effect L d) (effect L r)) (p : X × X) (t : X) :
    (∃ w, Legal ps w ∧ play L w = effect L p) ↔
      ∀ z, Joint L d r (p::ps) x (F x) t z ↔ Joint L d r ps x (F x) t z := by
  rw [← synthesizes h (all (F t))]
  refine ⟨fun ok z => ?_,fun same => ?_⟩
  · rw [fiber h (all x) agree,fiber h (all x) agree]
    exact (unchanged h (all (F t)) p ps).mpr ok _ _
  rw [← fiber h (all x) agree,← same,fiber h (all x) agree]
  exact add (by simp) (root _ _)

end UHM.Accumulation

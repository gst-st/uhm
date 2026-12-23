import ActicaAccumulationAccess
set_option autoImplicit false

/-! Strict growth concerns executable operations. A previously unseen
carrier pair may already be synthesized by a long route. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X} {ps w : Path X} {p d : X × X} {t : X}

theorem playAlong (h : Flat L) (w : Path X) (d : X × X) (x : X) (n : Nat) :
    play L w (run L d x n) = run L d (play L w x) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change play L w (effect L d (run L d x n)) = effect L d (run L d _ n)
    rw [route h,ih]

theorem oneWitness (h : Flat L) (v : Visits L d t) (u w : Path X) :
    play L u t = play L w t ↔ play L u = play L w := by
  refine ⟨fun eq => funext fun y => ?_,fun eq => congrFun eq t⟩
  obtain ⟨n,rfl⟩ := v y
  rw [playAlong h,playAlong h,eq]

theorem synthesizes (h : Flat L) (v : Visits L d t) :
    Accessible L t ps (effect L p t) ↔ ∃ w, Legal ps w ∧ play L w = effect L p := by
  constructor
  · rintro ⟨w,m,e⟩
    exact ⟨w,m,(oneWitness h v w [p]).mp e⟩
  rintro ⟨w,m,e⟩
  exact ⟨w,m,congrFun e _⟩

theorem concatenate (u w : Path X) (t : X) :
    play L (u ++ w) t = play L u (play L w t) := by
  induction u with
  | nil => rfl
  | cons p ps ih => rw [List.cons_append,play,ih,play]

theorem substitute (p : X × X) (program : ∃ u, Legal ps u ∧ play L u = effect L p)
    (ok : Legal (p::ps) w) : ∃ v, Legal ps v ∧ play L v = play L w := by
  induction w with
  | nil => exact ⟨[],by simp [Legal],rfl⟩
  | cons q w ih =>
    have sub : ∃ u, Legal ps u ∧ play L u = effect L q := by
      rcases List.mem_cons.mp (ok q (by simp)) with e|m
      · exact e.symm ▸ program
      exact ⟨[q],by simpa [Legal] using m,rfl⟩
    obtain ⟨u,mu,eu⟩ := sub
    obtain ⟨v,mv,ev⟩ := ih (fun z hz => ok z (List.mem_cons_of_mem _ hz))
    refine ⟨u ++ v,fun z hz => (List.mem_append.mp hz).elim (mu z) (mv z),?_⟩
    funext x
    rw [concatenate,eu,ev,play]

/-- An exact test of equality of entire repertoires by a single
member test against the old orbit. The orbit still has to be explored. -/
theorem unchanged (h : Flat L) (v : Visits L d t) (p : X × X) (ps : Path X) :
    (∀ x y, Accessible L x (p::ps) y ↔ Accessible L x ps y) ↔
      Accessible L t ps (effect L p t) := by
  refine ⟨fun same => (same _ _).mp (add (by simp) (root _ _)),fun hit x y =>
    ⟨?_,(prior p ps).mono⟩⟩
  rintro ⟨w,m,rfl⟩
  obtain ⟨u,l,e⟩ := substitute p ((synthesizes h v).mp hit) m
  exact ⟨u,l,congrFun e x⟩

theorem audit {lamp : X → Bool} {n : Nat} (bench : Bench L lamp t)
    (h : Flat L) (v : Visits L d t)
    (endOfSearch : closed L lamp t ps (layer L lamp t ps n) = true) (p : X × X) :
    knows L lamp t (layer L lamp t ps n) [p] = true ↔
      ∀ x y, Accessible L x (p::ps) y ↔ Accessible L x ps y := by
  rw [unchanged h v,recognized bench]
  constructor
  · rintro ⟨w,m,e⟩
    exact ⟨w,(actual m).1,e⟩
  exact (fixed bench).mp endOfSearch _

end UHM.Accumulation

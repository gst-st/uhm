import TurnSelection
set_option autoImplicit false

/-! Closure under all rational linear constructions that have actual
programs as outputs. There is no decision procedure or length bound
on the search for solutions. -/
namespace OperationalNetwork.ActionSpan
open WordResponse TurnSelection
variable {A : Type} {q : List A → Int} {bs : List (List A)} {w : List A}

/-- The solve rule permits sums, signed repetitions, undo, substitution
by equivalent histories, and extraction of any realizable positive root. -/
inductive Made (q : List A → Int) (seeds : List (List A)) : List A → Prop where
  | empty : Made q seeds []
  | seed {a} : a ∈ seeds → Made q seeds a
  | solve {a b u} (n m : Int) : 0 < n → Made q seeds a → Made q seeds b →
      (∀ t, n * effect q u t = m * effect q a t + effect q b t) → Made q seeds u

def Normal (q : List A → Int) (bs : List (List A)) (a : List A) :=
  ∀ b ∈ bs, effect q a b = 0

theorem Made.vanish (h : WordResponse.Experiment q) (built : Made q bs w)
    (a : List A) (n : Normal q bs a) : effect q w a = 0 := by
  induction built with
  | empty => exact h.emptyLeft a
  | seed mem => exact (h.symm _ _).trans (n _ mem)
  | solve k m pos _ _ row i j =>
    have e := row a
    rw [i,j,Int.mul_zero,Int.add_zero] at e
    exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos) (e.trans (Int.mul_zero k).symm)

/-- Clear orthogonal components without division. Each step can be
reversed by a single solve using the discarded seed. -/
private theorem clearAxes (h : WordResponse.Experiment q) (axes : Axes q bs)
    {seeds : List (List A)} (inc : ∀ b ∈ bs, Made q seeds b) (y : List A) :
    ∃ u, Normal q bs u ∧ (Made q seeds u → Made q seeds y) ∧
      ∀ a, Normal q bs a → (effect q u a = 0 ↔ effect q y a = 0) := by
  induction bs generalizing y with
  | nil => exact ⟨y,(fun _ m => by cases m),id,fun _ _ => Iff.rfl⟩
  | cons b rest ih =>
    obtain ⟨pos,free,tail⟩ := axes
    obtain ⟨v,hv⟩ := h.signed y (sq q b)
    obtain ⟨w,hw⟩ := h.signed b (-effect q y b)
    have proj (a : List A) : effect q (v ++ w) a =
        sq q b * effect q y a - effect q y b * effect q b a := by
      rw [h.left,hv,hw,Int.neg_mul,Int.sub_eq_add_neg]
    obtain ⟨u,norm,back,iff⟩ := ih tail (fun j m => inc j (.tail _ m)) (v ++ w)
    refine ⟨u,?_,?_,?_⟩
    · intro a mem
      rcases List.mem_cons.mp mem with e | later
      · rw [e]
        apply (iff b free).mpr
        rw [proj,sq,Int.mul_comm,Int.sub_self]
      exact norm a later
    · intro built
      refine .solve (sq q b) (effect q y b) pos (inc b (.head _)) (back built) ?_
      intro t
      rw [proj]
      omega
    intro a n
    rw [iff a (fun i m => n i (.tail _ m)),proj,h.symm b a,n b (.head _),
      Int.mul_zero,Int.sub_zero]
    exact ⟨fun e => Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos)
      (e.trans (Int.mul_zero _).symm),fun e => by rw [e,Int.mul_zero]⟩

/-- If construction fails, a single actual program detects the failure.
No coordinates, finite command catalogue or decidable membership used. -/
theorem distinguish (h : WordResponse.Experiment q) (axes : Axes q bs) (w : List A) :
    Made q bs w ∨ ∃ a, Normal q bs a ∧ 0 < sq q a ∧ effect q w a ≠ 0 := by
  obtain ⟨u,n,back,check⟩ := clearAxes h axes (seeds := bs) (fun _ m => .seed m) w
  by_cases e : sq q u = 0
  · left
    apply back
    have same := (h.sameRows u []).mpr (fun z => (h.flat u).mp e z)
    refine .solve 1 0 (by decide) .empty .empty ?_
    intro t
    rw [same,Int.one_mul,Int.zero_mul,Int.zero_add]
  have nn : 0 ≤ sq q u := h.positive u
  exact .inr ⟨u,n,by omega,fun z => e ((check u n).mpr z)⟩

theorem exactSpan (h : WordResponse.Experiment q) (axes : Axes q bs) :
    Made q bs w ↔ ∀ a, Normal q bs a → effect q w a = 0 := by
  refine ⟨fun m => m.vanish h,?_⟩
  intro van
  rcases distinguish h axes w with built|⟨a,n,_,diff⟩
  · exact built
  exact False.elim (diff (van a n))

theorem escape (h : WordResponse.Experiment q) {T : Turn A} (L : Law q T)
    {x y : List A} (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0) :
    ¬ Made q [x,y] (T x y) := by
  intro built
  apply Int.ne_of_gt (L.active x y px py xy)
  apply built.vanish h
  intro a mem
  rcases List.mem_cons.mp mem with e|later
  · rw [e]; exact L.normal _ _
  rw [List.mem_singleton.mp later]
  exact L.normalRight _ _

/-- Simultaneous inversion preserves all pairings. A live balanced
turn cannot be equivariant under this operation. -/
theorem orientation (h : WordResponse.Experiment q) {T : Turn A} (L : Law q T)
    {x y u v : List A} (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0)
    (a : Undo q x u) (b : Undo q y v) :
    effect q u v = effect q x y ∧
    (∀ t, effect q (T u v) t = effect q (T x y) t) ∧ ¬ Undo q (T x y) (T u v) := by
  have same (t : List A) : effect q (T u v) t = effect q (T x y) t := by
    rw [L.cycle,h.symm _ u,a.first h.toPairLaw,h.symm x,L.cycle v t x,
      h.symm _ v,b.first h.toPairLaw,Int.neg_neg,h.symm y,L.cycle t x y]
  refine ⟨?_,same,?_⟩
  · rw [a.first h.toPairLaw,h.symm x,b.first h.toPairLaw,Int.neg_neg,h.symm]
  intro undo
  have e := undo.first h.toPairLaw (T x y)
  rw [same] at e
  have pos := L.active x y px py xy
  unfold sq at pos
  omega

#print axioms distinguish
#print axioms exactSpan
#print axioms escape
#print axioms orientation
end OperationalNetwork.ActionSpan

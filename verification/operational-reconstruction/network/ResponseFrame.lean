import ResponseLocality
set_option autoImplicit false

/-! Construct independent directions by running programs. Orthogonalization
uses signed repetitions, so it never needs a division, a field, or a
choice of representatives of a quotient. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int}

def Agree (q : List A → Int) (bs : List (List A)) (x y : List A) :=
  ∀ b ∈ bs, effect q x b = effect q y b

def Axes (q : List A → Int) : List (List A) → Prop
  | [] => True
  | b::bs => 0 < sq q b ∧ (∀ t ∈ bs, effect q b t = 0) ∧ Axes q bs

structure Frame (q : List A → Int) (bs : List (List A)) : Prop where
  axes : Axes q bs
  separates : ∀ x y, Agree q bs x y → ∀ z, q (x ++ z) = q (y ++ z)

theorem PairLaw.emptyLeft (h : PairLaw q) (z : List A) : effect q [] z = 0 := by
  rw [effect,List.nil_append,h.zero,Int.sub_zero,Int.sub_self]

theorem PairLaw.emptyRight (h : PairLaw q) (z : List A) : effect q z [] = 0 := by
  rw [effect,List.append_nil,h.zero,Int.sub_self,Int.sub_zero]

/-- Replace y by an executable multiple of its component off b. -/
theorem Experiment.remove (h : Experiment q) (b y : List A) (pos : 0 < sq q b) :
    ∃ u, effect q b u = 0 ∧ ∀ x z, effect q x b = effect q z b →
      (effect q x u = effect q z u ↔ effect q x y = effect q z y) := by
  obtain ⟨v,hv⟩ := h.signed y (sq q b)
  obtain ⟨w,hw⟩ := h.signed b (-effect q b y)
  have row (x : List A) : effect q x (v ++ w) =
      sq q b * effect q x y - effect q b y * effect q x b := by
    rw [h.symm,h.left,hv,hw,Int.neg_mul,Int.sub_eq_add_neg,h.symm y x,h.symm b x]
  refine ⟨v ++ w,?_,?_⟩
  · rw [row,sq,Int.mul_comm,Int.sub_self]
  intro x z eq
  rw [row,row,eq]
  constructor
  · intro e
    have same : sq q b * effect q x y = sq q b * effect q z y := by omega
    exact Int.le_antisymm (Int.le_of_mul_le_mul_left (Int.le_of_eq same) pos)
      (Int.le_of_mul_le_mul_left (Int.le_of_eq same.symm) pos)
  intro e
  rw [e]

theorem Experiment.residual (h : Experiment q) {bs : List (List A)} (axes : Axes q bs)
    (y : List A) :
    ∃ u, (∀ t ∈ bs, effect q u t = 0) ∧ ∀ x z, Agree q bs x z →
      (effect q x u = effect q z u ↔ effect q x y = effect q z y) := by
  induction bs generalizing y with
  | nil => exact ⟨y,by simp,fun _ _ _ => Iff.rfl⟩
  | cons b bs ih =>
    obtain ⟨pos,orth,tail⟩ := axes
    obtain ⟨v,zero,proj⟩ := h.remove b y pos
    obtain ⟨u,perp,sep⟩ := ih tail v
    refine ⟨u,?_,?_⟩
    · intro t e
      rcases List.mem_cons.mp e with rfl|later
      · rw [h.symm]
        have a : Agree q bs t [] := fun j m => (orth j m).trans (h.emptyLeft j).symm
        have eq := (sep t [] a).mpr (zero.trans (h.emptyLeft v).symm)
        exact eq.trans (h.emptyLeft u)
      exact perp _ later
    intro x z a
    exact (sep x z (fun j m => a j (.tail _ m))).trans (proj x z (a b (.head _)))

/-- No dimension in the inputs. Obtain a frame for the complete alphabet,
with its size bounded by the given list length even if labels repeat. -/
theorem Experiment.frame (h : Experiment q) (alphabet : List A)
    (full : ∀ a, a ∈ alphabet) : ∃ bs, Frame q bs ∧ bs.length ≤ alphabet.length := by
  have build (xs : List A) :
      ∃ bs, Axes q bs ∧ bs.length ≤ xs.length ∧
        ∀ x y, Agree q bs x y → ∀ a ∈ xs, effect q x [a] = effect q y [a] := by
    induction xs with
    | nil => exact ⟨[],True.intro,Nat.le_refl _,fun _ _ _ _ e => by cases e⟩
    | cons a xs ih =>
      obtain ⟨bs,axes,sz,last⟩ := ih
      obtain ⟨u,orth,proj⟩ := h.residual axes [a]
      by_cases flat : sq q u = 0
      · refine ⟨bs,axes,by simp only [List.length_cons]; omega,?_⟩
        intro x y eq j mem
        rcases List.mem_cons.mp mem with rfl|tail
        · apply (proj x y eq).mp
          have same : ∀ w, effect q u w = effect q [] w :=
            (h.sameRows u []).mpr (fun w => (h.flat u).mp flat w)
          rw [h.symm x u,h.symm y u,same,same,h.emptyLeft,h.emptyLeft]
        exact last x y eq _ tail
      have nn : 0 ≤ sq q u := h.positive u
      refine ⟨u::bs,⟨by omega,orth,axes⟩,Nat.succ_le_succ sz,?_⟩
      intro x y eq j mem
      have rest : Agree q bs x y := fun k m => eq k (.tail _ m)
      rcases List.mem_cons.mp mem with rfl|tail
      · exact (proj x y rest).mp (eq u (.head _))
      exact last x y rest _ tail
  obtain ⟨bs,axes,sz,sep⟩ := build alphabet
  exact ⟨bs,⟨axes,fun x y eq => (h.singleProbes x y).mp (fun a => sep x y eq a (full a))⟩,sz⟩

#print axioms Experiment.frame
end OperationalNetwork.WordResponse

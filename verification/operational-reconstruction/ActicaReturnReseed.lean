import ActicaReturnSelection
set_option autoImplicit false

/-! Seeding a new queue from a returned signal acts differently from
shifting the clock of an existing queue. The result also holds for
irreversible returns, on the stabilized depth classes. -/
namespace UHM.ReturnReseed

open ReturnQueue ReturnOrbit ReturnCriterion ReturnTest ReturnSelection DepthKernel ReachableMemory
variable {X : Type} {l r : X → X} {s t : X} {E : X → X → Prop}

private theorem last (H : Returns l r E (q l r t)) (loop : Repeats E (q l r t)) :
    ∃ i, E (q l r t i) (l (q l r t i)) ∧ E t (r (q l r t i)) := by
  obtain ⟨_,p,pos,tail⟩ := loop
  have h := pure H tail
  refine ⟨p-1,?_,?_⟩
  · rw [← H.left,show 2*(p-1)+1=p-1+p by omega]
    exact h _
  rw [← H.right,show 2*(p-1)+2=0+p+p by omega]
  exact H.eqv.trans (h 0) (h (0+p))

theorem pin (H : Returns l r E (q l r s)) (f : Follows E (q l r s))
    (j : Nat) (fixedPoint : E (q l r s j) (l (q l r s j))) :
    E s (r (q l r s j)) := by
  rw [← H.left,show 2*j+1=j+(j+1) by omega] at fixedPoint
  have first := pull H f (p:=j+1) fixedPoint 0
  have right := f _ _ fixedPoint
  rw [← H.right,show 2*j+2=j+(j+1)+1 by omega]
  exact H.eqv.trans (by simpa only [Nat.zero_add,q_zero] using first) right

theorem unique (A : Returns l r E (q l r s)) (B : Returns l r E (q l r t))
    (f : Follows E (q l r s)) (loop : Repeats E (q l r t))
    (hit : ∃ i, E (q l r s i) t) : E s t := by
  have lift : ∀ i, ∃ j, E (q l r s j) (q l r t i) := by
    apply generated (fun x => ∃ j, E (q l r s j) x) hit
    rintro x ⟨j,h⟩
    have e := (A.stable _ _).mp h
    exact ⟨⟨2*j+1,by rw [A.left]; exact e.1⟩,⟨2*j+2,by rw [A.right]; exact e.2⟩⟩
  obtain ⟨i,fixedPoint,back⟩ := last B loop
  obtain ⟨j,h⟩ := lift i
  have e := (A.stable _ _).mp h
  have a := pin A f j (A.eqv.trans h (A.eqv.trans fixedPoint (A.eqv.symm e.1)))
  exact A.eqv.trans a (A.eqv.trans e.2 (A.eqv.symm back))

variable [DecidableEq X] (l r : X → X) (s : X) (xs : List X) (full : ∀ x, x ∈ xs)
include full

theorem switch (i : Nat) (period : FiniteExact (plant l r s))
    (changed : ¬ Same l r (xs.length-1) s (q l r s i)) :
    ∀ n, Growth (plant l r (q l r s i)) n := by
  let t := q l r s i
  have A := fixed l r _ (q_left l r s) (q_right l r s) xs full
  have B := fixed l r _ (q_left l r t) (q_right l r t) xs full
  have f := (check l r s xs full).mp ((decision l r s xs full).mpr period)
  apply (grows l r t xs full).mp
  cases h : closes l r t xs with
  | false => rfl
  | true =>
    obtain ⟨a,p,pos,per⟩ := (finite l r t).mp ((decision l r t xs full).mp h)
    exfalso
    apply changed
    apply unique A B f _ ⟨i,A.eqv.refl _⟩
    exact ⟨a,p,pos,fun j ge => by rw [per j ge]; exact A.eqv.refl _⟩

/-- The root and both of its returns suffice. No examination of a longer
list of hypothetical seeds is needed. -/
theorem launch :
    ((∀ n, Growth (plant l r s) n) ∨ (∀ n, Growth (plant l r (l s)) n) ∨
      (∀ n, Growth (plant l r (r s)) n)) ↔ ¬ Rest l r (Same l r (xs.length-1)) s := by
  let E := Same l r (xs.length-1)
  have A := fixed l r _ (q_left l r s) (q_right l r s) xs full
  have no (x : X) (h : Rest l r E s) (start : E s x) :
      ¬ ∀ n, Growth (plant l r x) n := by
    have stay : ∀ i, E s (q l r x i) := by
      apply generated (E s) start
      intro y e
      have p := (A.stable _ _).mp e
      exact ⟨A.eqv.trans h.1 p.1,A.eqv.trans h.2 p.2⟩
    have closed := (check l r x xs full).mpr
      (fun i j _ => A.eqv.trans (A.eqv.symm (stay (i+1))) (stay (j+1)))
    rw [← grows l r x xs full,closed]
    decide
  constructor
  · rintro (g|g|g) h
    · exact no s h (A.eqv.refl _) g
    · exact no _ h h.1 g
    · exact no _ h h.2 g
  intro depart
  cases p : closes l r s xs with
  | false => exact .inl ((grows l r s xs full).mp p)
  | true =>
    have go := fun i => switch l r s xs full i ((decision l r s xs full).mp p)
    have a : q l r s 1 = l s := q_left _ _ _ 0
    have b : q l r s 2 = r s := q_right _ _ _ 0
    have left := go 1
    have right := go 2
    rw [a] at left
    rw [b] at right
    by_cases h : Same l r (xs.length-1) s (l s)
    · exact .inr (.inr (right (fun e => depart ⟨h,e⟩)))
    exact .inr (.inl (left h))

end UHM.ReturnReseed

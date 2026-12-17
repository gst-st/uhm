import EchoObserver
set_option autoImplicit false

namespace OperationalNetwork.EchoSource
open WordResponse
variable {A I R : Type} {D : Drive A I} {q : List A → Int}

/-- For any single probe, produce a nonzero program in its kernel
by clearing a ratio using repetitions and reversals. -/
theorem pluralOfPair (h : WordResponse.Experiment q) {x y : List A}
    (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0) : Plural q := by
  intro b
  by_cases e : effect q x b = 0
  · refine ⟨x,[],e.trans (h.emptyLeft b).symm,?_⟩
    intro same
    have z := (h.sameRows x []).mpr same x
    rw [h.emptyLeft] at z
    exact Int.ne_of_gt px z
  obtain ⟨u,hu⟩ := h.signed y (effect q x b)
  obtain ⟨v,hv⟩ := h.signed x (-effect q y b)
  refine ⟨u ++ v,[],?_,?_⟩
  · rw [h.left,hu,hv,Int.neg_mul,Int.mul_comm,h.emptyLeft,Int.add_right_neg]
  intro same
  have z := (h.sameRows _ _).mpr same y
  rw [h.left,hu,hv,xy,Int.mul_zero,Int.add_zero,h.emptyLeft] at z
  exact (Int.mul_ne_zero e (Int.ne_of_gt py)) z

/-- A powered order contrast and a failure of one-probe separation
are equivalent. No live pair is supplied by the device interface. -/
theorem Wiring.orderIff (W : Wiring D R) (B : Bench D) :
    Plural B.q ↔ ∃ x y, 0 < sq B.q (W.turn x y) := by
  have h := W.valid B
  constructor
  · intro p
    obtain ⟨x,y,a,b,e⟩ := p.start h
    exact ⟨x,y,(W.law B p).active x y a b e⟩
  rintro ⟨x,y,live⟩
  have pos : 0 < sq B.q x := by
    have nn : 0 ≤ sq B.q x := h.positive _
    by_cases e : sq B.q x = 0
    · have same := (h.sameRows x []).mpr (fun t => (h.flat x).mp e t)
      unfold sq at live
      rw [W.contraction B,same,same,h.emptyLeft,h.emptyLeft,Int.zero_mul,Int.mul_zero] at live
      omega
    omega
  exact pluralOfPair h live pos ((W.balanced B).normal x y)

theorem Wiring.ranks (W : Wiring D R) (B : Bench D)
    (labels : List A) (full : ∀ a, a ∈ labels) :
    (Growth B.q steps 0 ∧ Growth B.q (ball B.q) 0) ∨
    (Growth B.q steps 1 ∧ Growth B.q (ball B.q) 1) ∨
    (Plural B.q ∧ Growth B.q steps 3 ∧ Growth B.q (ball B.q) 3) := by
  have h := W.valid B
  obtain ⟨bs,fr,_,time,space,_⟩ := h.dimension labels full
  match bs with
  | [] => exact .inl ⟨time,space⟩
  | [_] => exact .inr (.inl ⟨time,space⟩)
  | x::y::_ =>
    have pair := fr.axes
    rw [Axes,Axes] at pair
    have p := pluralOfPair h pair.1 pair.2.2.1 (pair.2.1 y (.head _))
    exact .inr (.inr ⟨p,W.dimension B p labels full⟩)

def area (q : List A → Int) (x y : List A) :=
  sq q x * sq q y - effect q x y * effect q x y

theorem Wiring.areaLaw (W : Wiring D R) (B : Bench D) (x y : List A) :
    sq B.q (W.turn x y) = 2 * area B.q x y := by
  unfold area sq
  rw [W.contraction B,(W.valid B).symm y x]

private theorem findLetter {f : List A → Int} (add : ∀ x y, f (x ++ y) = f x + f y)
    (x : List A) (diff : f x ≠ 0) : ∃ a, f [a] ≠ 0 := by
  induction x with
  | nil =>
    have e := add [] []
    rw [List.nil_append] at e
    exact False.elim (diff (by omega))
  | cons a x ih =>
    by_cases e : f [a] = 0
    · apply ih
      intro n
      apply diff
      exact (add [a] x).trans (by rw [e,n,Int.add_zero])
    exact ⟨a,e⟩

/-- A nonzero two-letter determinant suffices. If the full system
has no separating single probe, such letters are already present. -/
theorem Wiring.detector (W : Wiring D R) (B : Bench D) :
    Plural B.q ↔ ∃ a b, 0 < area B.q [a] [b] := by
  rw [W.orderIff B]
  have h := W.valid B
  have k := W.balanced B
  constructor
  · rintro ⟨x,y,p⟩
    let u := W.turn x y
    obtain ⟨a,pa⟩ := findLetter (f := fun i => effect B.q (W.turn i y) u)
      (fun i j => k.add i j y u) x (Int.ne_of_gt p)
    obtain ⟨b,pb⟩ := findLetter (f := fun i => effect B.q (W.turn i [a]) u)
      (fun i j => k.add i j [a] u) y (by rw [k.flip h]; omega)
    have live : 0 < sq B.q (W.turn [b] [a]) := by
      have nn : 0 ≤ sq B.q (W.turn [b] [a]) := h.positive _
      by_cases e : sq B.q (W.turn [b] [a]) = 0
      · have rows := (h.sameRows _ []).mpr (fun t => (h.flat _).mp e t)
        exact False.elim (pb ((rows u).trans (h.emptyLeft _)))
      omega
    rw [W.areaLaw B] at live
    exact ⟨b,a,by omega⟩
  rintro ⟨a,b,pos⟩
  exact ⟨[a],[b],by rw [W.areaLaw B]; omega⟩

theorem Wiring.cubicIff (W : Wiring D R) (B : Bench D) (labels : List A)
    (full : ∀ a, a ∈ labels) :
    Growth B.q steps 3 ↔ ∃ a b, 0 < area B.q [a] [b] := by
  rw [← W.detector B]
  refine ⟨?_,fun p => (W.dimension B p labels full).1⟩
  intro cubic
  obtain ⟨_,_,_,_,_,unique⟩ := (W.valid B).dimension labels full
  have e := unique _ (.inl cubic)
  rcases W.ranks B labels full with zero | line | three
  · have z := unique _ (.inl zero.1)
    exact False.elim ((by decide : (3 : Nat) ≠ 0) (e.trans z.symm))
  · have z := unique _ (.inl line.1)
    exact False.elim ((by decide : (3 : Nat) ≠ 1) (e.trans z.symm))
  exact three.1

#print axioms Wiring.cubicIff

#print axioms Wiring.ranks
#print axioms Wiring.orderIff
end OperationalNetwork.EchoSource

import ActicaSwitchPhase
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

variable {j c u : A → List A}

theorem even (h : Experiment q) (k : SwitchTest q s) (f : Phase q j) (l : Flips q j s) (r : Flips q c s) :
    Shares q (chain j c) s := by
  intro x y
  rw [compose,compose,f.change,f.change (wire c x),r]
  rw [h.symm (wire c x) (wire j (wire s y)),l,h.symm (wire j y),adj h k]

theorem odd (h : Experiment q) (k : SwitchTest q s) (f : Phase q j) (l : Flips q j s) (r : Shares q c s) :
    Flips q (chain j c) s := by
  intro x y
  rw [compose,compose,f.change,f.change (wire c x),r,h.symm (wire c x) (wire j (wire s y)),
    l,h.symm (wire j y),adj h k]
  omega

variable (h : Experiment q) (l : SwitchTest q s) (r : SwitchTest q t)
    (m : Independent q s t)
include h l r m

/-- A third independent switch supplies a phase compatible with all three. -/
theorem third (k : SwitchTest q u) (a : Independent q u s) (b : Independent q u t) :
    let i := chain (chain s t) u
    Phase q i ∧ Shares q i s ∧ Shares q i t ∧ Shares q i u := by
  have j := localPhase h l r m
  have p := (flipIff h k l).mpr a
  have d := (flipIff h k r).mpr b
  refine ⟨⟨?_,?_⟩,even h l j (localLeft h l r m) p,even h r j (localRight h l r m) d,?_⟩
  · intro x y
    rw [compose (chain s t),compose (chain s t),j.metric,iso h k]
  · intro x y
    rw [compose (chain s t),compose (chain s t),j.change,compose,compose,adj h k,
      h.symm x (wire u (wire s (wire t y))),p,d,Int.neg_neg,adj h k,
      h.symm y,adj h k,adj h r,adj h l]
  · intro x y
    rw [compose (chain s t),compose (chain s t),j.change,j.change (wire u x),twice h k,compose,compose]
    rw [adj h k,
      h.symm x (wire u (wire s (wire t (wire u y)))),p,d,Int.neg_neg,twice h k,h.symm y,adj h r,adj h l]

/-- Conversely, a common orientation constructs the missing switch. -/
theorem complete (f : Phase q c) (a : Shares q c s) (b : Shares q c t) :
    let u := chain (chain t s) c
    SwitchTest q u ∧ Independent q u s ∧ Independent q u t := by
  have rev := independentSymm h m
  have j := localPhase h r l rev
  have k : SwitchTest q (chain (chain t s) c) := by
    constructor
    · intro i k
      rw [← one (chain (chain t s) c) i,← one (chain (chain t s) c) k,
        compose (chain t s),compose (chain t s),j.metric,f.metric]
    intro i k
    rw [← one (chain (chain t s) c) i,← one (chain (chain t s) c) k,compose (chain t s),compose (chain t s),
      j.change,f.change,Int.neg_neg,compose,compose]
    have e := b (wire s [k]) [i]
    rw [a] at e
    rw [h.symm [i],e,h.symm (wire c [k]),adj h l,adj h r]
  exact ⟨k,(flipIff h k l).mp (odd h l j (localRight h r l rev) a),
    (flipIff h k r).mp (odd h r j (localLeft h r l rev) b)⟩

theorem commonIff :
    (∃ c, Phase q c ∧ Shares q c s ∧ Shares q c t) ↔
    ∃ u, SwitchTest q u ∧ Independent q u s ∧ Independent q u t := by
  constructor
  · rintro ⟨v,k,a,b⟩
    exact ⟨_,complete h l r m k a b⟩
  rintro ⟨v,k,a,b⟩
  obtain ⟨f,i,j,_⟩ := third h l r m k a b
  exact ⟨_,f,i,j⟩

end UHM.Switch

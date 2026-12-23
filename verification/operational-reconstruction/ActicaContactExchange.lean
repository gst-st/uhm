import ActicaContactMonitor
set_option autoImplicit false

/-! Safe reconfiguration concerns discrimination. It need not preserve
the individual bits or a decoder permanently tied to their order. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {P : X → X} {a : X} {n : Nat}

theorem criterion (old fresh : X → Bool) (xs : List X) (unique : xs.Nodup)
    (all : ∀ x, x ∈ xs) :
    accept (census old fresh xs) = true ↔
      ∀ x y, fresh x = false → fresh y = false → x = y ∨ (old x = false ∧ old y = false) := by
  let off := fun x => !fresh x
  let lost := fun x => old x && !fresh x
  have singleton := oneAtMost off xs unique
  have loss := positive lost xs
  have noLoss (none : ¬ 0 < tally lost xs) (z : X) (hz : fresh z = false) : old z = false := by
    cases o : old z with
    | false => rfl
    | true =>
      exact False.elim (none (loss.mpr ⟨z,all z,by unfold lost; rw [o,hz]; rfl⟩))
  change (!(decide (1 < tally off xs) && decide (0 < tally lost xs))) = true ↔ _
  by_cases few : tally off xs ≤ 1
  · rw [decide_eq_false (Nat.not_lt.mpr few)]
    exact ⟨fun _ x y u v => .inl (singleton.mp few x (all x) y (all y)
      (by unfold off;rw [u];rfl) (by unfold off;rw [v];rfl)),fun _ => rfl⟩
  rw [decide_eq_true (Nat.lt_of_not_ge few)]
  by_cases someLost : 0 < tally lost xs
  · rw [decide_eq_true someLost]
    constructor
    · intro e; cases e
    intro ok
    obtain ⟨x,_,hx⟩ := loss.mp someLost
    have pair := Bool.and_eq_true _ _ |>.mp hx
    have darkX := (Bool.not_eq_true' _).mp pair.2
    have only (z : X) (darkZ : off z = true) : x = z := by
      rcases ok x z darkX ((Bool.not_eq_true' _).mp darkZ) with e|⟨bad,_⟩
      · exact e
      · exact False.elim (by have err := pair.1.symm.trans bad; cases err)
    exact False.elim (few (singleton.mpr fun u _ v _ f g => (only u f).symm.trans (only v g)))
  rw [decide_eq_false someLost]
  exact ⟨fun _ x y u v => .inr ⟨noLoss someLost x u,noLoss someLost y v⟩,fun _ => rfl⟩

theorem certified (law : Law L) (single : Single lamp) (on : lamp a = true)
    (tour : Tour P a n) (inj : Function.Injective P) (span : Spans P a n)
    (p q : List (Device X)) (fuel : Nat) :
    judge P a lamp (visible L lamp p) (visible L lamp q) fuel = some true ↔
      n ≤ fuel ∧ Keeps L lamp p q := by
  rw [stops _ _ tour single on,keepsIff law single,
    ← criterion _ _ _ (tour.once inj) span]
  by_cases e : n ≤ fuel
  · rw [ite_eq_left e,Option.some.injEq,and_iff_right e]
  · rw [ite_eq_right e]
    constructor
    · intro eq; cases eq
    · exact fun h => False.elim (e h.1)

/-- The comparator may use the very same drive as the reader. -/
theorem internal (law : Law L) (single : Single lamp) (on : lamp a = true)
    {b : X} (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    (tour : Tour (L b ∘ L a) a n) (span : Spans (L b ∘ L a) a n)
    (s : Device X) (d : Pause) (p q : List (Device X)) (fuel : Nat) :
    let reader := idle L (start L a b b s) d
    judge (effect L reader.drive) a lamp (visible L lamp p) (visible L lamp q) fuel =
      some true ↔ n ≤ fuel ∧ Keeps L lamp p q := by
  dsimp only
  rw [((beginAt law a b b ha hb s).durable law d).drive]
  exact certified law single on tour ((law.cancel b).comp (law.cancel a)) span p q fuel

end UHM.ContactTrace.Panel

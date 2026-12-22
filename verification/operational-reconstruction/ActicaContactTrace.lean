import ActicaContactFormation
set_option autoImplicit false

/-! A retained action from actual production. No code map, stationary
cell or observer of the private renewal count is supplied. -/
namespace UHM.ContactTrace
open ContactTransport ActicaContactFormation
open MathFoundations.Autogeny.Autopoiema

variable {X : Type} {L : X → X → X}

def imprint (L : X → X → X) (p : X × X) (a b : X) :=
  applyPair L b (applyPair L a p)

def wait (L : X → X → X) (p : X × X) (n : Nat) := line L p.1 p.2 n

theorem paid (L : X → X → X) (p : X × X) (v : X) :
    (plant L).prod p v 0 = none ∧ (plant L).prod p v 1 = some (applyPair L v p) :=
  ⟨rfl,rfl⟩

theorem actual (cert : SelfReproCert (plant L)) (p : X × X) (n : Nat) :
    (Nat.repeat (SelfTrace.update cert) n ⟨p,trivial⟩).val = wait L p n :=
  trajectory L cert p.1 p.2 n

theorem stable (braid : Braid L) (p : X × X) (n : Nat) :
    effect L (wait L p n) = effect L p := by
  induction n with
  | zero => rfl
  | succ n ih => exact ((organization L).mpr braid _).trans ih

theorem incoming (braid : Braid L) (p : X × X) (v : X) :
    effect L (applyPair L v p) = L v ∘ L p.1 :=
  funext ((overlap L).mp braid v p.1)

/-- Two adjacent contacts erase the dependence on the old pair. The
external environment need not erase the discarded information. -/
theorem formed (braid : Braid L) (p : X × X) (a b : X) (n : Nat) :
    imprint L p a b = (b,L b a) ∧
    effect L (wait L (imprint L p a b) n) = L b ∘ L a :=
  ⟨rfl,(stable braid _ n).trans (incoming braid _ b)⟩

/-- The last command by itself is insufficient when two distinct old
first rows are possible. This concerns this physical production interface. -/
theorem one (law : Law L) (p q : X × X) (v : X) :
    effect L (applyPair L v p) = effect L (applyPair L v q) ↔ L p.1 = L q.1 := by
  rw [incoming law.consistency,incoming law.consistency]
  exact ⟨fun h => funext fun x => law.cancel v (congrFun h x),fun h => by rw [h]⟩

/-- A hidden intervening renewal may change the writing address. -/
theorem writeWindow (law : Law L) (p : X × X) (a b : X) (n : Nat) :
    effect L (applyPair L b (wait L (applyPair L a p) n)) = L b ∘ L a ↔
    L (wait L (applyPair L a p) n).1 = L a := by
  change _ ↔ _ = L (applyPair L a p).1
  rw [← one law _ _ b]
  exact iff_of_eq (congrArg (effect L (applyPair L b (wait L (applyPair L a p) n)) = ·)
    (incoming law.consistency (applyPair L a p) b).symm)

theorem separates (law : Law L) (p q : X × X) (a b c : X) (n m : Nat) :
    effect L (wait L (imprint L p a b) n) = effect L (wait L (imprint L q a c) m) ↔
    L b = L c := by
  rw [(formed law.consistency p a b n).2,(formed law.consistency q a c m).2]
  constructor
  · intro h
    funext y
    obtain ⟨x,rfl⟩ := law.onto a y
    exact congrFun h x
  · intro h
    rw [h]

/-- The result seen by one fixed test, with no post-hoc observation
function chosen on the carrier. -/
def view (L : X → X → X) (lamp : X → Bool) (p : X × X) (x : X) :=
  lamp (effect L p x)

theorem observable (braid : Braid L) (p q : X × X) (lamp : X → Bool) (a b c : X) :
    (∃ x, ∀ n m, view L lamp (wait L (imprint L p a b) n) x ≠
      view L lamp (wait L (imprint L q a c) m) x) ↔
    ∃ x, lamp (L b (L a x)) ≠ lamp (L c (L a x)) := by
  have eq (s : X × X) (d x : X) (n : Nat) :
      view L lamp (wait L (imprint L s a d) n) x = lamp (L d (L a x)) :=
    congrArg lamp (congrFun (formed braid s a d n).2 x)
  constructor
  · rintro ⟨x,h⟩
    exact ⟨x,by simpa only [eq] using h 0 0⟩
  · rintro ⟨x,h⟩
    exact ⟨x,fun n m => by rw [eq,eq]; exact h⟩

end UHM.ContactTrace

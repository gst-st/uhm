import ContactOrbit
set_option autoImplicit false

/-! An unordered pair of involutive responses. No inspection of
names, no orientation tag and no independently supplied target. -/
namespace UHM.ContactTransport
open Recipe
variable {X : Type}

def index : Recipe Bool → Int
  | .leaf i => if i then 1 else 0
  | .join s t => 2 * index s - index t

/-- A concrete sequence of available recipes. Adjacent entries generate
the next one. No equality or oracle on the carrier is used. -/
def adjacent : Nat → Recipe Bool × Recipe Bool
  | 0 => (.leaf false,.leaf true)
  | n+1 => let (u,v) := adjacent n; (v,.join v u)

theorem indices (n : Nat) :
    index (adjacent n).1 = n ∧ index (adjacent n).2 = (n : Int)+1 := by
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    constructor
    · exact ih.2
    · change 2 * index (adjacent n).2 - index (adjacent n).1 = _
      rw [ih.2,ih.1]
      omega

namespace Mirror
variable (p : Mirror X)

def swap (W : X → X) := p.B ∘ W ∘ p.A

theorem image (i : Int) : p.swap (p.row i) = p.row (1-i) := by
  funext x
  change p.B (p.row i (p.A x)) = _
  rw [← p.seedB,← p.seedA,p.product,row,row,← p.add]
  rw [Int.add_zero]

theorem selected (i : Int) : p.swap (p.row i) = p.row i ↔ p.Period (2*i-1) := by
  rw [p.image,eq_comm,p.coincidence,show i-(1-i) = 2*i-1 by omega]

def OddReturn := ∃ n : Nat, ∀ x, Nat.repeat p.step (2*n+1) x = x

theorem construction (n : Nat) (ret : ∀ x, Nat.repeat p.step (2*n+1) x = x) :
    p.Period (2 * index (adjacent n).2 - 1) := by
  rw [(indices n).2,show 2*((n:Int)+1)-1 = ↑(2*n+1:Nat) by omega]
  exact ret

theorem bound (i j : Int) (u : p.swap (p.row i) = p.row i)
    (v : p.swap (p.row j) = p.row j) : p.row i = p.row j :=
  p.unique ((p.selected i).mp u) ((p.selected j).mp v)

end Mirror

variable {L : X → X → X}

/-- Only the two initial rows need the double-use test. -/
structure Encounter (L : X → X → X) (a b : X) : Prop extends Law L where
  twiceA : ∀ x, L a (L a x) = x
  twiceB : ∀ x, L b (L b x) = x

def Neutral (L : X → X → X) (a b : X) (W : X → X) :=
  ∃ t : Recipe Bool, L (t.make L (pair a b)) = W ∧ L (t.make L (pair b a)) = W

namespace Encounter
variable {a b : X} (e : Encounter L a b)

def frame := Mirror.mk (L a) (L b) e.twiceA e.twiceB

theorem represent (t : Recipe Bool) :
    L (t.make L (pair a b)) = e.frame.row (index t) ∧
    L (t.make L (pair b a)) = e.frame.row (1 - index t) := by
  induction t with
  | leaf i =>
    cases i
    · exact ⟨e.frame.seedA.symm,e.frame.seedB.symm⟩
    · exact ⟨e.frame.seedB.symm,e.frame.seedA.symm⟩
  | join t u ht hu =>
    have step {x y : X} {i j : Int} (f : L x = e.frame.row i)
        (g : L y = e.frame.row j) : L (L x y) = e.frame.row (2*i-j) := by
      apply ((e.toLaw.unique x y _).mp _).symm
      intro z
      rw [f,g,← e.frame.conjugate,e.frame.square]
    constructor
    · exact step ht.1 hu.1
    · rw [index,show 1-(2*index t-index u)=2*(1-index t)-(1-index u) by omega]
      exact step ht.2 hu.2

/-- Exchanging the participants induces a well-defined involution on
responses, even if many recipes or names implement the same one. -/
theorem flip (t : Recipe Bool) :
    e.frame.swap (L (t.make L (pair a b))) = L (t.make L (pair b a)) := by
  rw [(e.represent t).1,e.frame.image,(e.represent t).2]

theorem characterize (W : X → X) : Neutral L a b W ↔
    (∃ c, Available L (pair a b) c ∧ L c = W) ∧ e.frame.swap W = W := by
  constructor
  · rintro ⟨t,h,k⟩
    exact ⟨⟨_,⟨t,rfl⟩,h⟩,(congrArg e.frame.swap h.symm).trans ((e.flip t).trans k)⟩
  · rintro ⟨⟨_,⟨t,rfl⟩,rfl⟩,h⟩
    exact ⟨t,rfl,(e.flip t).symm.trans h⟩

theorem exactChoice : (∃ W, Neutral L a b W) ↔ e.frame.OddReturn := by
  constructor
  · rintro ⟨W,ok⟩
    have fixed := ((e.characterize W).mp ok).2
    obtain ⟨t,h,_⟩ := ok
    rw [← h,(e.represent t).1] at fixed
    exact e.frame.odd _ ((e.frame.selected _).mp fixed)
  · rintro ⟨n,ret⟩
    have u := e.frame.construction n ret
    let t := (adjacent n).2
    refine ⟨_,t,(e.represent t).1,?_⟩
    rw [← e.flip,(e.represent t).1]
    exact (e.frame.selected _).mpr u

include e in
theorem only {U V : X → X} (u : Neutral L a b U) (v : Neutral L a b V) : U = V := by
  have hu := ((e.characterize _).mp u).2
  have hv := ((e.characterize _).mp v).2
  obtain ⟨t,rfl,_⟩ := u
  obtain ⟨s,rfl,_⟩ := v
  rw [(e.represent t).1] at hu ⊢
  rw [(e.represent s).1] at hv ⊢
  exact e.frame.bound _ _ hu hv

include e in
theorem distinct {W : X → X} (h : Neutral L a b W) (diff : L a ≠ L b) :
    W ≠ L a ∧ W ≠ L b := by
  have fix := ((e.characterize _).mp h).2
  have revA : e.frame.swap (L a) = L b :=
    e.flip (.leaf false)
  have revB : e.frame.swap (L b) = L a :=
    e.flip (.leaf true)
  constructor
  · intro k; rw [k,revA] at fix; exact diff fix.symm
  · intro k; rw [k,revB] at fix; exact diff fix

end Encounter
end UHM.ContactTransport

import ActicaLoss
import ActicaBalance
set_option autoImplicit false

/-! Derive the fibres, then measure them by comparing populations.
The address of the positive end of each pair is a coordinate choice.
Neither the hidden multiplicity nor a signed scale enters Finest. -/
namespace OperationalNetwork.Actica
open ActicaBalance
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul

structure Pairing {A I : Type} {G : Arena A} (V : View G I) where
  j : A
  hidden : Inside G V j
  live : j ≠ G.e
  only : ∀ k, Inside G V k → k = G.e ∨ k = j

variable [DecidableEq A]

def pair (all : Finest G V) [DecidableEq I] : Pairing V :=
  let k := pick G (fun k => k ≠ G.e ∧ V.atPort k = V.atPort G.e) V.hidden
  ⟨k.val,k.property.2,k.property.1,fun _ h =>
    all.involution k.property.1 (all.short k.property.2) h⟩

namespace Pairing
variable (P : Pairing V)

theorem returns : P.j ◇ P.j = G.e := by
  rcases P.only _ (P.hidden.prod P.hidden) with e|e
  · exact e
  exact False.elim (P.live (G.sameLeft (e.trans (G.right P.j).symm)))

theorem twice (x : A) : x ◇ P.j ◇ P.j = x := by rw [G.assoc,P.returns,G.right]

theorem distinct (x : A) : x ◇ P.j ≠ x :=
  fun e => P.live (G.sameLeft (e.trans (G.right x).symm))

theorem fibre (x y : A) :
    V.atPort x = V.atPort y ↔ y = x ∨ y = x ◇ P.j := by
  constructor
  · intro h
    have alt := P.only _ ((V.diff x y).mp h)
    rcases alt with e|e
    · exact .inl (by rw [← G.restore x y,e,G.right])
    exact .inr (by rw [← G.restore x y,e])
  rintro (rfl|rfl)
  · rfl
  exact (P.hidden.shift x).symm

/-- No cross-port sign convention is required. A chosen orientation
just picks one existing state in each fibre. -/
structure Frame {A I : Type} {G : Arena A} (V : View G I) where
  rep : I → A
  sectionAt : ∀ i, V.atPort (rep i) = i

def frame [DecidableEq I] (V : View G I) : Frame V where
  rep i := (pick G (fun x => V.atPort x = i) (V.onto i)).val
  sectionAt i := (pick G (fun x => V.atPort x = i) (V.onto i)).property

variable (F : Frame V)

def lift (v : I → Int) (x : A) :=
  if x = F.rep (V.atPort x) then v (V.atPort x) else -v (V.atPort x)

theorem atRep (v : I → Int) (i : I) : lift F v (F.rep i) = v i := by
  simp only [lift,F.sectionAt,ite_true]

theorem opposite (v : I → Int) (x : A) : lift F v (x ◇ P.j) = -lift F v x := by
  have h := (P.fibre (F.rep (V.atPort x)) x).mp (F.sectionAt _)
  unfold lift
  rw [P.hidden.shift]
  rcases h with e|e
  · rw [ite_eq_left e,ite_eq_right (fun eq => P.distinct x (eq.trans e.symm))]
  have d : x ≠ F.rep (V.atPort x) := fun same => P.distinct _ (e.symm.trans same)
  have eq := P.twice (F.rep (V.atPort x))
  rw [← e] at eq
  rw [ite_eq_left eq,ite_eq_right d,Int.neg_neg]

theorem recover {f : A → Int} (swap : ∀ x, f (x ◇ P.j) = -f x) (x : A) :
    lift F (fun i => f (F.rep i)) x = f x := by
  rcases (P.fibre (F.rep (V.atPort x)) x).mp (F.sectionAt _) with h|h
  · generalize e : V.atPort x = i at *
    rw [h,atRep]
  generalize e : V.atPort x = i at *
  rw [h,P.opposite,atRep,swap]

def counts (n : A → Nat) (x : A) : Counts := (n x,n (x ◇ P.j))

def read (n : A → Nat) (i : I) := balance (P.counts n (F.rep i))

theorem lifted (n : A → Nat) (x : A) : lift F (P.read F n) x = balance (P.counts n x) := by
  apply P.recover F (f := fun z => balance (P.counts n z))
  intro y
  simp only [counts,P.twice,balance,Int.neg_sub]

theorem prepares (v : I → Int) : ∃ n : A → Nat, P.read F n = v := by
  refine ⟨fun x => (lift F v x).toNat,?_⟩
  funext i
  simp only [read,counts,P.opposite,atRep]
  exact balance_represent _

def place (a : A) (n : A → Nat) (x : A) := n (G.rev a ◇ x)
def run (a : A) (v : I → Int) (i : I) := lift F v (G.rev a ◇ F.rep i)

theorem records (n : A → Nat) (a : A) : P.read F (place (G := G) a n) = run F a (P.read F n) := by
  funext i
  unfold run
  rw [P.lifted]
  simp only [read,counts,place,G.assoc]

include P in
theorem rich (a : A) (v : I → Int) (x : A) :
    lift F (run F a v) x = lift F v (G.rev a ◇ x) := by
  apply P.recover F (f := fun y => lift F v (G.rev a ◇ y))
  intro y
  rw [← G.assoc,P.opposite]

#print axioms fibre
#print axioms prepares
#print axioms records
end Pairing
end OperationalNetwork.Actica

import Std
set_option autoImplicit false

/-! Complete lexicographic sets of pairs and triples on seven labelled sites. -/
namespace UHM.Triples

def pair (e : Fin 21) : Fin 7 × Fin 7 :=
  #[(0,1), (0,2), (0,3), (0,4), (0,5), (0,6), (1,2),
    (1,3), (1,4), (1,5), (1,6), (2,3), (2,4), (2,5),
    (2,6), (3,4), (3,5), (3,6), (4,5), (4,6), (5,6)][e.val]

def triple (b : Fin 35) : Fin 7 × Fin 7 × Fin 7 :=
  #[(0,1,2), (0,1,3), (0,1,4), (0,1,5), (0,1,6), (0,2,3), (0,2,4),
    (0,2,5), (0,2,6), (0,3,4), (0,3,5), (0,3,6), (0,4,5), (0,4,6),
    (0,5,6), (1,2,3), (1,2,4), (1,2,5), (1,2,6), (1,3,4), (1,3,5),
    (1,3,6), (1,4,5), (1,4,6), (1,5,6), (2,3,4), (2,3,5), (2,3,6),
    (2,4,5), (2,4,6), (2,5,6), (3,4,5), (3,4,6), (3,5,6), (4,5,6)][b.val]

def has (b : Fin 35) (i : Fin 7) : Bool :=
  let t := triple b
  i.val == t.1.val || i.val == t.2.1.val || i.val == t.2.2.val

def hits (e : Fin 21) (b : Fin 35) : Bool :=
  has b (pair e).1 && has b (pair e).2

def total {n : Nat} {F : Type} [Zero F] [Add F] (f : Fin n → F) : F :=
  Fin.foldr n (fun i acc => f i + acc) 0

def mass {F : Type} [Add F] (p : Fin 7 → F) (b : Fin 35) : F :=
  p (triple b).1 + p (triple b).2.1 + p (triple b).2.2

def pairSum {F : Type} [Zero F] [Add F] (z : Fin 35 → F) (e : Fin 21) : F :=
  total fun b => if hits e b then z b else 0

def first (i : Fin 7) : Int := #[1,2,3,4,5,6,7][i.val]
def second (i : Fin 7) : Int := #[1,3,2,6,4,7,5][i.val]

end UHM.Triples

namespace UHM.Triples

theorem pair_order : ∀ e, (pair e).1 < (pair e).2 := by decide
theorem triple_order : ∀ b, (triple b).1 < (triple b).2.1 ∧
    (triple b).2.1 < (triple b).2.2 := by decide

set_option maxHeartbeats 2000000 in
theorem enumeration :
    (∀ i j : Fin 7, i < j → ∃ e, pair e = (i, j)) ∧
    (∀ i j k : Fin 7, i < j → j < k → ∃ b, triple b = (i, j, k)) ∧
    (∀ b c, triple b = triple c → b = c) ∧
    (∀ e f, pair e = pair f → e = f) := by decide

end UHM.Triples

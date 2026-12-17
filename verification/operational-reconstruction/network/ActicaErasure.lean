import ActicaCycles
import ActicaSearch
set_option autoImplicit false

/-! Does observing even one effect of order
require a lossless memory? Only stability under common *future* steps
is required of the records. -/
namespace OperationalNetwork.Actica

def Fragile {A : Type} (G : Arena A) :=
  ∀ R, Loss G R → ∀ x y, R (G.mul x y) (G.mul y x)

namespace Cycles
variable {A : Type} [DecidableEq A] {G : Arena A} {a b c x y : A} {n : Nat}
local infixl:70 " ◇ " => G.mul

def delta (G : Arena A) (a b : A) := G.mul (G.rev (G.mul b a)) (G.mul a b)

theorem cross (a b : A) : a ◇ b = b ◇ a ◇ delta G a b :=
  (G.restore _ _).symm

theorem live (ne : a ◇ b ≠ b ◇ a) : delta G a b ≠ G.e := by
  intro h
  exact ne ((cross _ _).trans (by rw [h,G.right]))

theorem cyclicLoss (ne : x ≠ G.e) :
    Loss G (fun u v => ∃ i, u = v ◇ rep G x i) := by
  obtain ⟨m,p⟩ := period G x
  refine ⟨⟨fun z => ⟨0,(G.right _).symm⟩,?_,?_⟩,?_,⟨x,G.e,ne,1,by rw [one,G.left]⟩⟩
  · rintro u v ⟨i,rfl⟩
    refine ⟨m - i % m,?_⟩
    rw [G.assoc,← reduce p.endAt i,← add,Nat.add_sub_of_le
      (Nat.le_of_lt (Nat.mod_lt _ p.pos)),p.endAt,G.right]
  · rintro u v w ⟨i,rfl⟩ ⟨j,rfl⟩
    exact ⟨j+i,by rw [add,G.assoc]⟩
  rintro t u v ⟨i,rfl⟩
  exact ⟨i,(G.assoc _ _ _).symm⟩

variable (h : Fragile G)
include h

/-- A swapped pair differs by a power of *every* nonidle command. -/
theorem contained (a b : A) (ne : x ≠ G.e) : ∃ i, rep G x i = delta G a b := by
  obtain ⟨i,eq⟩ := h _ (cyclicLoss ne) a b
  exact ⟨i,G.sameLeft (eq.symm.trans (cross a b))⟩

theorem central (a b : A) : Quiet G (delta G a b) := by
  intro t
  by_cases e : t = G.e
  · rw [e,G.left,G.right]
  obtain ⟨i,eq⟩ := contained h a b e
  rw [← eq]
  exact powers rfl i

theorem allPowers (ne : a ◇ b ≠ b ◇ a) (endAt : rep G (delta G a b) n = G.e)
    (x y : A) : rep G (delta G x y) n = G.e := by
  obtain ⟨k,eq⟩ := contained h x y (live ne)
  rw [← eq,← times,Nat.mul_comm,times,endAt,idle]

theorem move (a b : A) (i : Nat) :
    rep G a i ◇ b = b ◇ rep G a i ◇ rep G (delta G a b) i := by
  induction i with
  | zero => rw [rep,rep,G.left,G.right,G.right]
  | succ i ih =>
    rw [rep,G.assoc,cross a b,← G.assoc,← G.assoc,ih,G.assoc (b ◇ _),
      quiet (central h a b) i a,← G.assoc,rep]
    simp only [G.assoc]

theorem high (ne : a ◇ b ≠ b ◇ a) (p : Period G (delta G a b) n) (x : A) :
    Quiet G (rep G x n) := by
  intro y
  rw [move h x y n, allPowers h ne p.endAt,G.right]

theorem kernel (p : Period G (delta G a b) n)
    (eq : rep G x n = G.e) : ∃ i, i < n ∧ rep G (delta G a b) i = x := by
  by_cases e : x = G.e
  · exact ⟨0,p.pos,e.symm⟩
  exact exhaust p eq (contained h a b e)

theorem kernelQuiet (p : Period G (delta G a b) n)
    (eq : rep G x n = G.e) : Quiet G x := by
  obtain ⟨i,_,rfl⟩ := kernel h p eq
  exact quiet (central h a b) i

theorem oneInvolution (ne : a ◇ b ≠ b ◇ a) (sq : x ◇ x = G.e) (d : x ≠ G.e) :
    delta G a b = x := by
  have hit := h _ (blendLoss d sq) a b
  exact G.sameLeft ((cross a b).symm.trans (hit.resolve_left ne))

/-- Effects of order cannot have an independent hidden refinement.
In particular every failed swap is in the same cyclic subgroup. -/
theorem samePeriod (ne : a ◇ b ≠ b ◇ a) (p : Period G (delta G a b) n)
    (d : x ◇ y ≠ y ◇ x) : Period G (delta G x y) n := by
  refine ⟨p.pos,allPowers h ne p.endAt _ _,?_⟩
  obtain ⟨k,hk⟩ := contained h a b (live d)
  intro i j li lj eq
  apply p.unique i j li lj
  rw [← hk,← times,← times,Nat.mul_comm k i,Nat.mul_comm k j,times,times,eq]

#print axioms contained
#print axioms kernelQuiet
#print axioms samePeriod
end Cycles
end OperationalNetwork.Actica

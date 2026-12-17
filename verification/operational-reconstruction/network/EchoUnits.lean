import EchoRigidity
set_option autoImplicit false

/-! A single diagonal reading determines the direction-forgotten
response. For reversible devices the integer resolution restricts
that reading to zero or a unit. -/
namespace OperationalNetwork.EchoSource.Menu.Source

variable {A I : Type} [DecidableEq I] {M : Menu A I}

def diagonal (s : M.Source) (a : A) := M.run a (pulse s.port) s.port

/-- The symmetric response is a common scalar on all ports. -/
theorem symmetric (s : M.Source) (a : A) (v : I → Int) (i : I) :
    M.run a v i + M.run (M.back a) v i = v i * (2 * s.diagonal a) := by
  let f := fun n : Int =>
    M.run a (fun _ => n) s.port + M.run (M.back a) (fun _ => n) s.port
  have add (n m : Int) : f (n+m) = f n + f m := by
    unfold f
    rw [M.add a (fun _ => n) (fun _ => m),M.add (M.back a) (fun _ => n) (fun _ => m)]
    omega
  have ref : f 1 = 2 * s.diagonal a := by
    have e := s.unaddressed a (pulse s.port) s.port
    rw [show pulse s.port s.port = 1 by simp [pulse],s.reciprocal] at e
    exact e.trans (Int.two_mul _).symm
  rw [← s.unaddressed,← ref]
  exact integerScale f add _

theorem constant (s : M.Source) (a : A) (i : I) :
    M.run a (pulse i) i = s.diagonal a := by
  have eq := s.symmetric a (pulse i) i
  rw [s.reciprocal,show pulse i i = 1 by simp [pulse],Int.one_mul] at eq
  omega

omit [DecidableEq I] in
private theorem twoEntries (f : I → Int) (l : List I) {i j : I}
    (mi : i ∈ l) (mj : j ∈ l) (ne : i ≠ j) :
    (f i)^2 + (f j)^2 ≤ (l.map (fun k => (f k)^2)).sum := by
  induction l with
  | nil => cases mi
  | cons a l ih =>
    rw [List.map_cons,List.sum_cons]
    rcases List.mem_cons.mp mi with rfl | left
    · have right := (List.mem_cons.mp mj).resolve_left (Ne.symm ne)
      exact Int.add_le_add_left ((sumBound f l).2 _ right) _
    rcases List.mem_cons.mp mj with rfl | right
    · have := (sumBound f l).2 _ left
      omega
    have := ih left right
    have := Int.sq_nonneg (f a)
    omega

private theorem unitEntry {d : Int} (le : d^2 ≤ 1) (live : d ≠ 0) :
    d = 1 ∨ d = -1 := by
  have lo := Int.sq_nonneg (d+1)
  have hi := Int.sq_nonneg (d-1)
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul,Int.add_mul,Int.sub_mul,
    Int.mul_add,Int.mul_sub,Int.mul_one] at le lo hi
  omega

/-- A nonzero integer on the diagonal exhausts the squared norm of
each column. Every off-diagonal pulse response must then vanish. -/
theorem scalar (s : M.Source) (a : A)
    (unit : ∀ v, M.run (M.back a) (M.run a v) = v) (live : s.diagonal a ≠ 0) :
    (s.diagonal a = 1 ∨ s.diagonal a = -1) ∧
    ∀ v i, M.run a v i = s.diagonal a * v i := by
  have mag : (s.diagonal a)^2 ≤ 1 := by
    have bound := (sumBound (M.run a (pulse s.port)) (addresses s.ports)).2
      s.port (covered _ _ (s.full s.port))
    rw [s.unitColumn a unit,s.constant] at bound
    exact bound
  have sign := unitEntry mag live
  have norm : (s.diagonal a)^2 = 1 := by
    rcases sign with pos | neg
    · rw [pos]; decide
    · rw [neg]; decide
  refine ⟨sign,fun v i => ?_⟩
  apply pulseExt s.ports s.full (fun w => M.run a w i) (fun w => s.diagonal a * w i)
    (fun x y => M.add a x y i) (fun _ _ => Int.mul_add _ _ _) _ v
  intro j
  by_cases eq : i = j
  · subst j
    rw [s.constant,pulse,ite_eq_left rfl,Int.mul_one]
  have bound := twoEntries (M.run a (pulse j)) (addresses s.ports)
    (covered _ _ (s.full i)) (covered _ _ (s.full j)) eq
  rw [s.unitColumn a unit,s.constant,norm] at bound
  have zero : (M.run a (pulse j) i)^2 = 0 := Int.le_antisymm (by omega) (Int.sq_nonneg _)
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at zero
  rw [show pulse j i = 0 from ite_eq_right eq,Int.mul_zero]
  exact (Int.mul_eq_zero.mp zero).elim id id

/-- Classification of a reversible device on the original integer
signals. No finiteness of the alphabet or group law is needed. -/
theorem kind (s : M.Source) (a : A)
    (unit : ∀ v, M.run (M.back a) (M.run a v) = v) :
    (∀ v, M.run a v = v) ∨ (∀ v i, M.run a v i = -v i) ∨
    (∀ v i, M.run (M.back a) v i = -M.run a v i) := by
  by_cases zero : s.diagonal a = 0
  · refine .inr (.inr (fun v i => ?_))
    have eq := s.symmetric a v i
    rw [zero,Int.mul_zero,Int.mul_zero] at eq
    omega
  obtain ⟨pos | neg,row⟩ := s.scalar a unit zero
  · exact .inl fun v => funext fun i => by rw [row,pos,Int.one_mul]
  · exact .inr (.inl fun v i => by rw [row,neg,Int.neg_one_mul])

#print axioms scalar
#print axioms kind
#print axioms symmetric
#print axioms constant
end OperationalNetwork.EchoSource.Menu.Source

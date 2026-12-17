import BellControl
set_option autoImplicit false

/-! At the algebraic maximum the two right buttons have forced
operational meanings, even on private continuations outside the
right-hand dictionary. No realization or microscopic coupling is fixed. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A B : Type} {C : Box} {D : Int} {l : Row A} {r : Row B}

def slack (l : Row A) (r : Row B) :=
  separation l.q (l.b false) (l.b true) + r.overlap

def Locked (l : Row A) (r : Row B) :=
  (∀ u, l.q (l.b false ++ u) = l.q (l.b true ++ u)) ∧
  (∀ v, r.q ((r.b false ++ r.b true) ++ v) = r.q v)

theorem slackIdentity (p : l.Calibrated (C false) D) (r : Row B) :
    slack l r + (l.overlap-r.overlap) = 4*D := by
  rw [slack,separation,p.unitB,p.unitB,l.overlapLaw p,Row.internal]
  omega

theorem slackIff (a : Experiment l.q) (b : Experiment r.q) :
    slack l r = 0 ↔ Locked l r := by
  have x := a.nonnegative (l.b false) (l.b true)
  have y : 0 ≤ r.overlap := b.positive _
  rw [Locked,← a.zeroIff,← b.flat]
  change slack l r = 0 ↔ _ ∧ r.overlap = 0
  unfold slack
  constructor
  · intro e; exact ⟨by omega,by omega⟩
  rintro ⟨u,v⟩
  rw [u,v,Int.add_zero]

theorem remainder (n : 0 < D) (p : l.Calibrated (C false) D)
    (q : r.Calibrated (C true) D) :
    score C * score C + 2*D*slack l r ≤ (4*D)*(4*D) := by
  have c := Int.add_le_add_left (defect n p q) (2*D*slack l r)
  have e := congrArg (fun x => 2*D*x) (slackIdentity p r)
  rw [Int.mul_add] at e
  unfold allowance at c
  rw [Int.mul_assoc 2 D (4*D),Int.mul_left_comm D 4 D,← Int.mul_assoc 2 4] at e
  rw [Int.mul_assoc 4 D (4*D),Int.mul_left_comm D 4 D,← Int.mul_assoc 4 4]
  rw [Int.mul_assoc 8 D D] at c
  omega

theorem forced (n : 0 < D) (p : l.Calibrated (C false) D) (q : r.Calibrated (C true) D)
    (peak : score C * score C = (4*D)*(4*D)) :
    Locked l r ∧ l.overlap = 4*D ∧ r.overlap = 0 := by
  have k := remainder n p q
  rw [peak] at k
  have x := p.dynamics.nonnegative (l.b false) (l.b true)
  have y : 0 ≤ r.overlap := q.dynamics.positive _
  have a : 0 ≤ slack l r := Int.add_nonneg x y
  have b : slack l r ≤ 0 := Int.le_of_mul_le_mul_left
    (by rw [Int.mul_zero]; omega : 2*D*slack l r ≤ 2*D*0) (by omega)
  have h := slackIdentity p r
  refine ⟨(slackIff p.dynamics q.dynamics).mp (by omega),?_⟩
  unfold slack at *
  exact ⟨by omega,by omega⟩

/-- If the two preparations agree, departure from the optimal score
also bounds the interference of the two right programs. -/
private theorem scalar (D b x y : Int) (n : 0 < D)
    (u : x*x ≤ D*(D+D+2*b)) (v : y*y ≤ D*(D+D-2*b)) :
    (x+y)*(x+y) + 2*b*b ≤ 8*D*D := by
  have pos (t : Int) : 0 ≤ t*t := by
    simpa only [Int.pow_succ,Int.pow_zero,Int.one_mul] using Int.sq_nonneg t
  have mul := Int.le_trans (Int.mul_le_mul_of_nonneg_right u (pos y))
    (Int.mul_le_mul_of_nonneg_left v (Int.le_trans (pos x) u))
  have sqr := pos (x*y-2*D*D)
  have cross : 2*(x*y) + 2*b*b ≤ 4*D*D := by
    apply Int.le_of_mul_le_mul_left (a := D*D) _ (Int.mul_pos n n)
    simp only [Int.mul_sub,Int.mul_add,Int.add_mul,
      Int.mul_assoc,Int.mul_left_comm,Int.mul_comm] at mul sqr ⊢
    simp only [← Int.mul_assoc] at mul sqr ⊢
    omega
  simp only [Int.mul_sub,Int.mul_add,Int.mul_assoc,Int.mul_comm] at u v cross ⊢
  simp only [← Int.mul_assoc] at u v cross ⊢
  omega

theorem orthogonal (n : 0 < D) (p : l.Calibrated (C false) D)
    (q : r.Calibrated (C true) D) (same : l.overlap = r.overlap) :
    score C * score C + 2*l.internal*l.internal ≤ 8*D*D := by
  have left := p.dynamics.cauchy l.a (l.b false ++ l.b true)
  rw [p.dynamics.right,p.joint,p.joint,p.unitA,← Row.overlap,l.overlapLaw p] at left
  have agree : l.internal = r.internal := by
    rw [l.overlapLaw p,r.overlapLaw q] at same
    omega
  obtain ⟨w,e⟩ := q.dynamics.inverse (r.b true)
  have erase : Undo r.q (r.b true) w := e
  have right := q.dynamics.cauchy r.a (r.b false ++ w)
  rw [q.dynamics.right,erase.last q.dynamics.toPairLaw,q.joint,q.joint,
    q.unitA,← q.dynamics.distance (y := r.b true) _ erase,separation,q.unitB,q.unitB,
    ← Row.internal,← agree,← Int.sub_eq_add_neg] at right
  exact scalar D l.internal _ _ n left right

#print axioms orthogonal
#print axioms slackIff
#print axioms remainder
#print axioms forced
end OperationalNetwork.Bell

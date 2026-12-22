import OrbitSupport
set_option autoImplicit false

/-! A spanning pair puts an orientation on its response differences.
Every simultaneous action reverses that orientation. The degree
bound and a finite odd coordinate follow without a finiteness axiom. -/
namespace UHM.OrbitSupport
open ContactTransport

variable {X : Type} {L : X → X → X} {a b : X}

private theorem chain {R : X → X → Prop} {x y z : X}
    (p : Path R x y) (q : Path R y z) : Path R x z := by
  induction q with
  | start => exact p
  | add _ h ih => exact .add ih h

private theorem reverseBond {x y : X} (p : Path (Bond L a b) x y) :
    Path (Bond L a b) y x := by
  induction p with
  | start => exact .start
  | add _ h ih => exact chain (.add .start h.flip) ih

private theorem carryBond {x y : X} (z : X) (p : Path (Bond L a b) x y) :
    Path (Bond L a b) (L z x) (L z y) := by
  induction p with
  | start => exact .start
  | add _ h ih => exact .add ih (h.move z)

variable (e : Encounter L a b)

private theorem allConnected (faithful : Function.Injective L) (span : e.frame.Spans a) :
    Connected (Bond L a b) := by
  have aa : L a a = a := e.honest faithful a
  have bb : L b b = b := e.honest faithful b
  have seed : Path (Bond L a b) a b := .add .start .seed
  have links (x : X) : Path (Bond L a b) a x := by
    induction span x with
    | start => exact .start
    | left _ ih =>
      have h := carryBond a ih
      rw [aa] at h
      exact h
    | right _ ih =>
      have h := carryBond b (chain (reverseBond seed) ih)
      rw [bb] at h
      exact chain seed h
  exact fun x y => chain (reverseBond (links x)) (links y)

/-- The coordinate is a word in the two generators. Negative steps use
the opposite order. Its values are defined before any period is known. -/
def point (i : Int) := e.frame.shift i a

private theorem translates (i : Int) (x y : X) :
    L (e.frame.shift i x) (e.frame.shift i y) = e.frame.shift i (L x y) := by
  cases i with
  | ofNat n =>
    induction n with
    | zero => rfl
    | succ n ih =>
      change L (L b (L a _)) (L b (L a _)) = L b (L a _)
      rw [e.moves,e.moves]
      exact congrArg (L b ∘ L a) ih
  | negSucc n =>
    induction n with
    | zero =>
      change L (L a (L b x)) (L a (L b y)) = L a (L b (L x y))
      rw [e.moves,e.moves]
    | succ n ih =>
      change L (L a (L b _)) (L a (L b _)) = L a (L b _)
      rw [e.moves,e.moves]
      exact congrArg (L a ∘ L b) ih

theorem reflectPoint (aa : e.frame.A a = a) (i j : Int) :
    L (point e i) (point e j) = point e (2*i-j) := by
  unfold point
  have eq := e.frame.add i (j-i) a
  rw [show i+(j-i)=j by omega] at eq
  rw [eq,translates e]
  change e.frame.shift i (e.frame.A (e.frame.shift (j-i) a)) = _
  rw [e.frame.reflect,aa,← e.frame.add,show i+ -(j-i) = 2*i-j by omega]

theorem covers (aa : e.frame.A a = a) (span : e.frame.Spans a) :
    Function.Surjective (point e) := by
  have ba : e.frame.B a = e.frame.shift 1 a := by
    change e.frame.B a = e.frame.B (e.frame.A a)
    rw [aa]
  intro x
  induction span x with
  | start => exact ⟨0,rfl⟩
  | left _ ih =>
    obtain ⟨i,rfl⟩ := ih
    exact ⟨-i,by rw [point,point,e.frame.reflect,aa]⟩
  | right _ ih =>
    obtain ⟨i,rfl⟩ := ih
    exact ⟨-i+1,by rw [point,point,e.frame.flipB,ba,e.frame.add]⟩

theorem samePoint (span : e.frame.Spans a) (i j : Int) :
    point e i = point e j ↔ e.frame.Period (i-j) := by
  constructor
  · intro eq x
    apply e.frame.propagate _ _ (span x)
    unfold point at eq
    rw [show i-j = -j+i by omega,e.frame.add,eq,← e.frame.add,Int.add_left_neg,e.frame.zero]
  · intro period
    unfold point
    rw [show i=i-j+j by omega,e.frame.add,period]

private theorem least {P : Nat → Prop} [DecidablePred P] {n : Nat} (h : P n) :
    ∃ m, P m ∧ ∀ t < m, ¬ P t := by
  have scan (k : Nat) : (∃ m, P m ∧ ∀ t < m, ¬ P t) ∨ ∀ i ≤ k, ¬ P i := by
    induction k with
    | zero =>
      by_cases p : P 0
      · exact .inl ⟨0,p,fun t ht => False.elim (Nat.not_lt_zero _ ht)⟩
      · exact .inr (fun i hi => Nat.eq_zero_of_le_zero hi ▸ p)
    | succ k ih =>
      rcases ih with done|all
      · exact .inl done
      by_cases p : P (k+1)
      · exact .inl ⟨_,p,fun t lt => all t (Nat.le_of_lt_succ lt)⟩
      · refine .inr (fun i hi => ?_)
        rcases Nat.eq_or_lt_of_le hi with rfl|lt
        · exact p
        · exact all i (Nat.le_of_lt_succ lt)
  exact (scan n).resolve_right (fun all => all n (Nat.le_refl _) h)

/-- A unique odd length recovered by comparing returns at a alone.
Every other integer period is a multiple of it. -/
theorem lengthLaw [DecidableEq X] (span : e.frame.Spans a) :
    ∃ m : Nat, 0 < m ∧ m % 2 = 1 ∧ ∀ i : Int, e.frame.Period i ↔ (m : Int) ∣ i := by
  have atHome (i : Int) : point e i = a ↔ e.frame.Period i := by
    have h := samePoint e span i 0
    rw [Int.sub_zero] at h
    exact h
  obtain ⟨n,h⟩ := EncounterGeneration.oddFromPath L e (span b)
  have odd : e.frame.Period (↑(2*n+1 : Nat)) := h
  obtain ⟨m,⟨pos,hit⟩,first⟩ := least (P := fun k => 0 < k ∧ point e k = a)
    (n := 2*n+1) ⟨Nat.succ_pos _,(atHome _).mpr odd⟩
  have period := (atHome _).mp hit
  have divides (i : Int) (r : e.frame.Period i) : (m : Int) ∣ i := by
    rw [Int.dvd_iff_emod_eq_zero]
    have small : e.frame.Period (i % m) := by
      rw [Int.emod_def,Int.mul_comm]
      exact e.frame.sub r (e.frame.scale period _)
    have nonneg := Int.emod_nonneg i (Int.ne_of_gt (Int.natCast_pos.mpr pos))
    have lt := Int.emod_lt_of_pos i (Int.natCast_pos.mpr pos)
    by_cases zero : i % (m : Int) = 0
    · exact zero
    · refine False.elim (first (i % m).toNat (by omega) ⟨by omega,?_⟩)
      rw [Int.toNat_of_nonneg nonneg]
      exact (atHome _).mpr small
  refine ⟨m,pos,?_,fun i => ⟨divides i,?_⟩⟩
  · have div := Int.ofNat_dvd.mp (divides _ odd)
    by_cases even : 2 ∣ m
    · have bad := Nat.dvd_trans even div
      omega
    · omega
  · rintro ⟨k,rfl⟩
    rw [Int.mul_comm]
    exact e.frame.scale period _

theorem rowPoint (aa : e.frame.A a = a) (span : e.frame.Spans a) (i : Int) :
    L (point e i) = e.frame.row (2*i) := by
  funext x
  obtain ⟨j,rfl⟩ := covers e aa span x
  rw [reflectPoint e aa,point,point,Mirror.row,e.frame.reflect,aa,← e.frame.add,Int.sub_eq_add_neg]

/-- One fixed seed suffices. Equal rows would give a doubled
period, and the odd return lets us cancel the factor two. -/
theorem distinctOfCenter (aa : e.frame.A a = a) (span : e.frame.Spans a) :
    Function.Injective L := by
  intro x y eq
  obtain ⟨i,rfl⟩ := covers e aa span x
  obtain ⟨j,rfl⟩ := covers e aa span y
  rw [rowPoint e aa span,rowPoint e aa span] at eq
  have twice := (e.frame.coincidence _ _).mp eq
  rw [← Int.mul_sub] at twice
  obtain ⟨n,p⟩ := EncounterGeneration.oddFromPath L e (span b)
  have odd : e.frame.Period (↑(2*n+1 : Nat)) := p
  have d := e.frame.sub (e.frame.scale odd (i-j)) (e.frame.scale twice n)
  rw [Int.natCast_add,Int.natCast_mul,show (↑(2:Nat):Int) = 2 by rfl,show (↑(1:Nat):Int) = 1 by rfl,
    Int.mul_add,Int.mul_one,Int.mul_comm (i-j) (2*n),← Int.mul_assoc (n:Int),
    Int.mul_comm (n:Int) 2,show ∀ x y : Int, x+y-x=y by omega] at d
  exact (samePoint e span i j).mpr d

private theorem turns (faithful : Function.Injective L) (span : e.frame.Spans a) (z t : X) :
    L z (e.frame.step t) = e.frame.back (L z t) := by
  obtain ⟨i,rfl⟩ := covers e (e.honest faithful a) span z
  rw [rowPoint e (e.honest faithful a) span]
  change e.frame.row (2*i) (e.frame.shift 1 t) = _
  rw [Mirror.row,e.frame.reflect,← e.frame.add,Int.sub_eq_add_neg.symm,e.frame.down]
  rfl

private def Forward (p : Mirror X) (L : X → X → X) (x y : X) :=
  ∀ t, L y t = p.step (L x t)

private theorem reverses (faithful : Function.Injective L) (span : e.frame.Spans a) {x y : X}
    (h : Forward e.frame L x y) (z : X) : Forward e.frame L (L z y) (L z x) := by
  intro t
  obtain ⟨s,rfl⟩ := e.onto z t
  rw [e.moves,e.moves,h,turns e faithful span,e.frame.fwd]

private theorem orient (faithful : Function.Injective L) (span : e.frame.Spans a)
    {x y : X} (edge : Bond L a b x y) :
    Forward e.frame L x y ∨ Forward e.frame L y x := by
  induction edge with
  | seed =>
    left
    intro t
    change L b t = L b (L a (L a t))
    rw [e.twiceA]
  | flip _ ih => exact ih.symm
  | move z _ ih =>
    exact ih.elim (fun h => .inr (reverses e faithful span h z))
      (fun h => .inl (reverses e faithful span h z))

theorem converse (faithful : Function.Injective L) (span : e.frame.Spans a) :
    Connected (Bond L a b) ∧ Thin (Bond L a b) := by
  refine ⟨allConnected e faithful span,?_⟩
  intro x y z w xy xz xw
  have out {u v : X} (h : Forward e.frame L x u) (k : Forward e.frame L x v) : u = v :=
    faithful (funext fun t => (h t).trans (k t).symm)
  have inward {u v : X} (h : Forward e.frame L u x) (k : Forward e.frame L v x) : u = v := by
    apply faithful
    funext t
    have eq := congrArg e.frame.back ((h t).symm.trans (k t))
    rwa [e.frame.rev,e.frame.rev] at eq
  rcases orient e faithful span xy with h|h <;> rcases orient e faithful span xz with k|k
  · exact .inl (out h k)
  · exact .inr ((orient e faithful span xw).imp (out h) (inward k))
  · exact .inr (((orient e faithful span xw).symm).imp (inward h) (out k))
  · exact .inl (inward h k)

/-- A cyclic carrier of odd order with the second seed a half-step
away in the shift coordinate. The period is derived from local return
and the proof does not require a finite domain as input. -/
theorem normal [DecidableEq X] (faithful : Function.Injective L) (span : e.frame.Spans a) :
    ∃ m : Nat, 0 < m ∧ m % 2 = 1 ∧ Function.Surjective (point e) ∧
      (∀ i j : Int, point e i = point e j ↔ i % m = j % m) ∧
      (∀ i j : Int, L (point e i) (point e j) = point e (2*i-j)) ∧
      point e 0 = a ∧ point e ↑((m+1)/2) = b := by
  obtain ⟨m,pos,odd,criterion⟩ := lengthLaw e span
  refine ⟨m,pos,odd,covers e (e.honest faithful a) span,?_,reflectPoint e (e.honest faithful a),rfl,?_⟩
  · intro i j
    rw [samePoint e span,criterion,Int.emod_eq_emod_iff_emod_sub_eq_zero,
      Int.dvd_iff_emod_eq_zero]
  · apply faithful
    rw [rowPoint e (e.honest faithful a) span]
    change e.frame.row _ = e.frame.B
    rw [← e.frame.seedB,e.frame.coincidence,criterion]
    exact ⟨1,by omega⟩

/-- The first positive return of the shift counts the states exactly. -/
theorem periodSize (faithful : Function.Injective L) (span : e.frame.Spans a)
    {m : Nat} (pos : 0 < m) (criterion : ∀ i : Int, e.frame.Period i ↔ (m : Int) ∣ i) :
    let label := fun k : Fin m => point e k.val
    Function.Injective label ∧ Function.Surjective label := by
  have residue (i j : Int) : point e i = point e j ↔ i % m = j % m := by
    rw [samePoint e span,criterion,Int.emod_eq_emod_iff_emod_sub_eq_zero,
      Int.dvd_iff_emod_eq_zero]
  constructor
  · intro x y eq
    have r := (residue x.val y.val).mp eq
    rw [← Int.natCast_emod,← Int.natCast_emod,Nat.mod_eq_of_lt x.isLt,
      Nat.mod_eq_of_lt y.isLt,Int.natCast_inj] at r
    exact Fin.ext r
  · intro x
    obtain ⟨i,rfl⟩ := covers e (e.honest faithful a) span x
    have above := Int.emod_nonneg i (Int.ne_of_gt (Int.natCast_pos.mpr pos))
    have below := Int.emod_lt_of_pos i (Int.natCast_pos.mpr pos)
    refine ⟨⟨(i % m).toNat,by omega⟩,(residue _ i).mpr ?_⟩
    change (↑(i % m).toNat : Int) % m = _
    rw [Int.toNat_of_nonneg above,Int.emod_emod]

end UHM.OrbitSupport

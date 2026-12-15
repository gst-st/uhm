import GrowthDimension
set_option autoImplicit false

/-! The growth exponent alone says nothing about access to individual
points. Here every point in the response ball has a short executable
representative. Eliminate loops in the finite residue table, then correct
the integral coordinates by signed repetitions. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {bs : List (List A)}

private def residue (q : List A → Int) : List (List A) → List A → Nat
  | [],_ => 0
  | b::ts,x => (sq q b).toNat * residue q ts x + (effect q x b % sq q b).toNat

private def capacity (q : List A → Int) : List (List A) → Nat
  | [] => 1
  | b::ts => (sq q b).toNat * capacity q ts

private theorem digit {a : Int} (pos : 0 < a) (x : Int) : (x % a).toNat < a.toNat := by
  have := Int.emod_lt_of_pos x pos
  omega

private theorem below (axes : Axes q bs) (x : List A) : residue q bs x < capacity q bs := by
  induction bs with
  | nil => exact Nat.zero_lt_one
  | cons b ts ih =>
    obtain ⟨pos,_,tail⟩ := axes
    have head := digit pos (effect q x b)
    have le := Nat.mul_le_mul_left (sq q b).toNat (ih tail)
    rw [Nat.mul_succ] at le
    rw [residue,capacity]
    omega

private theorem equalResidues (axes : Axes q bs) {x y : List A} :
    residue q bs x = residue q bs y ↔
      ∀ b ∈ bs, effect q x b % sq q b = effect q y b % sq q b := by
  induction bs with
  | nil => simp [residue]
  | cons b ts ih =>
    obtain ⟨pos,_,tail⟩ := axes
    have nz : 0 < (sq q b).toNat := by omega
    constructor
    · intro eq
      have rest := congrArg (fun n => n / (sq q b).toNat) eq
      simp only [residue,Nat.mul_add_div nz,Nat.div_eq_of_lt (digit pos _),Nat.add_zero] at rest
      intro v m
      rcases List.mem_cons.mp m with rfl|inTail
      · rw [residue,residue,rest] at eq
        have := Int.emod_nonneg (effect q x v) (Int.ne_of_gt pos)
        have := Int.emod_nonneg (effect q y v) (Int.ne_of_gt pos)
        omega
      exact (ih tail).mp rest v inTail
    intro eq
    rw [residue,residue,eq b (.head _),(ih tail).mpr (fun j m => eq j (.tail _ m))]

/-- A prefix residue collision is constructive, even for an infinite
hidden state type. Only equality on the computed digits is needed. -/
private theorem repeatCode {n : Nat} (f : Nat → Nat) (small : ∀ i, f i < n) :
    ∃ i < n+1, ∃ j < n+1, i < j ∧ f i = f j := by
  by_cases yes : ∃ i < n+1, ∃ j < n+1, i < j ∧ f i = f j
  · exact yes
  have inj : ∀ i j, i < n+1 → j < n+1 → f i = f j → i = j := by
    intro i j pi pj e
    by_cases lt : i < j
    · exact False.elim (yes ⟨i,pi,j,pj,lt,e⟩)
    by_cases gt : j < i
    · exact False.elim (yes ⟨j,pj,i,pi,gt,e.symm⟩)
    omega
  have := countCodes f (fun i _ => small i) inj
  omega

private theorem shorten (h : Experiment q) (axes : Axes q bs) (x : List A) :
    ∃ y, y.length ≤ capacity q bs ∧ residue q bs x = residue q bs y := by
  suffices go : ∀ n (w : List A), w.length ≤ n →
      ∃ y, y.length ≤ capacity q bs ∧ residue q bs w = residue q bs y from
    go x.length x (Nat.le_refl _)
  intro n
  induction n with
  | zero => intro w le; exact ⟨w,by omega,rfl⟩
  | succ n ih =>
    intro w le
    by_cases fits : w.length ≤ capacity q bs
    · exact ⟨w,fits,rfl⟩
    obtain ⟨i,_,j,lt,ij,eq⟩ := repeatCode (fun i => residue q bs (w.take i))
      (fun i => below axes _)
    obtain ⟨y,sy,ey⟩ := ih (w.take i ++ w.drop j)
      (by rw [List.length_append,List.length_take,List.length_drop];omega)
    refine ⟨y,sy,Eq.trans ?_ ey⟩
    apply (equalResidues axes).mpr
    intro b m
    have r := (equalResidues axes).mp eq b m
    have step := h.left (w.take j) (w.drop j) b
    rw [List.take_append_drop] at step
    rw [step,h.left,Int.add_emod,Int.add_emod _ (effect q (w.drop j) b) (sq q b),r]

private theorem signedCost (h : Experiment q) (b : List A) :
    ∃ c : Nat, ∀ i : Int, ∃ w, w.length ≤ c*i.natAbs ∧
      ∀ z, effect q w z = i * effect q b z := by
  obtain ⟨u,inv⟩ := h.inverse b
  have undo : Undo q b u := inv
  refine ⟨b.length+u.length,?_⟩
  intro i
  cases i with
  | ofNat n =>
    exact ⟨copiesOf b n,by rw [copiesLength];exact Nat.mul_le_mul_right n (by omega),fun z => copiesPair h b z n⟩
  | negSucc n =>
    refine ⟨copiesOf u (n+1),?_,?_⟩
    · rw [copiesLength]
      exact Nat.mul_le_mul_right (n+1) (by omega)
    intro z
    rw [copiesPair h,undo.first h.toPairLaw,Int.mul_neg,
        show Int.negSucc n = -((↑(n+1 : Nat)) : Int) from rfl,Int.neg_mul]

private theorem combine (h : Experiment q) (axes : Axes q bs) :
    ∃ c : Nat, ∀ m (v : List A → Int), (∀ b ∈ bs, (v b).natAbs ≤ m) →
      ∃ w, w.length ≤ c*m ∧ (∀ b ∈ bs, effect q w b = v b * sq q b) ∧
        ∀ t, (∀ b ∈ bs, effect q b t = 0) → effect q w t = 0 := by
  induction bs with
  | nil => exact ⟨0,fun _ _ _ => ⟨[],Nat.zero_le _,(fun _ e => by cases e),fun t _ => h.emptyLeft t⟩⟩
  | cons b ts ih =>
    obtain ⟨_,orth,tail⟩ := axes
    obtain ⟨a,head⟩ := signedCost h b
    obtain ⟨c,rest⟩ := ih tail
    refine ⟨a+c,?_⟩
    intro m v p
    obtain ⟨u,cost,term⟩ := head (v b)
    obtain ⟨z,cz,zh,zt⟩ := rest m v (fun i g => p i (.tail _ g))
    refine ⟨u ++ z,?_,?_,?_⟩
    · rw [List.length_append,Nat.add_mul]
      exact Nat.add_le_add (Nat.le_trans cost (Nat.mul_le_mul_left _ (p _ (.head _)))) cz
    · intro t mem
      rw [h.left,term]
      rcases List.mem_cons.mp mem with rfl|later
      · rw [zt t (fun j e => (h.symm j t).trans (orth j e)),Int.add_zero,sq]
      rw [orth _ later,Int.mul_zero,Int.zero_add,zh _ later]
    intro t all
    rw [h.left,term,all b (.head _),Int.mul_zero,Int.zero_add,zt t (fun j e => all j (.tail _ e))]

private theorem Axes.live (axes : Axes q bs) {b : List A} (mem : b ∈ bs) :
    0 < sq q b := by
  induction bs with
  | nil => cases mem
  | cons a ts ih =>
    obtain ⟨pos,_,tail⟩ := axes
    rcases List.mem_cons.mp mem with rfl|later
    · exact pos
    exact ih tail later

/-- Replace a history by an equivalent word of length linear in its
radius. The finite residue correction has fixed cost independent of x. -/
theorem Frame.lift (fr : Frame q bs) (h : Experiment q) (alphabet : List A)
    (full : ∀ a, a ∈ alphabet) :
    ∃ k : Nat, ∀ n x, ball q n x →
      ∃ w, steps (k*n) w ∧ ∀ z, q (w ++ z) = q (x ++ z) := by
  obtain ⟨r,box⟩ := menuRadius q bs
  obtain ⟨v,speed⟩ := h.speed alphabet full
  obtain ⟨c,build⟩ := combine h fr.axes
  let N := capacity q bs
  let J := (v*N)*r
  refine ⟨N + c*(r+J),?_⟩
  intro n x small
  by_cases e : n = 0
  · have flat : sq q x = 0 := by
      subst n
      unfold ball at small
      omega
    refine ⟨[],Nat.zero_le _,fun z => ?_⟩
    exact ((h.flat x).mp flat z).symm
  obtain ⟨y,sy,ey⟩ := shorten h fr.axes x
  let m (b : List A) := (effect q x b - effect q y b) / sq q b
  have fitted (b : List A) (mem : b ∈ bs) :
      effect q x b - effect q y b = m b * sq q b := by
    have eq := (equalResidues fr.axes).mp ey b mem
    have zero := Int.emod_eq_emod_iff_emod_sub_eq_zero.mp eq
    have split := Int.emod_add_mul_ediv (effect q x b - effect q y b) (sq q b)
    rw [zero,Int.zero_add,Int.mul_comm] at split
    exact split.symm
  have bound (b : List A) (mem : b ∈ bs) : (m b).natAbs ≤ (r+J)*n := by
    have a := h.crossBound small (box b mem)
    have l : (effect q y b).natAbs ≤ J := h.crossBound (speed N y sy) (box b mem)
    have eq := congrArg Int.natAbs (fitted b mem)
    rw [Int.natAbs_mul] at eq
    have pos := fr.axes.live mem
    have lo := Nat.le_mul_of_pos_right (m b).natAbs (show 0 < (sq q b).natAbs by omega)
    have more := Nat.le_mul_of_pos_right J (by omega : 0 < n)
    rw [Nat.add_mul,Nat.mul_comm r n]
    omega
  obtain ⟨w,len,fit,_⟩ := build _ m bound
  refine ⟨y ++ w,?_,fr.separates _ _ ?_⟩
  · unfold steps
    rw [List.length_append,Nat.add_mul,Nat.mul_assoc c]
    exact Nat.add_le_add (Nat.le_trans sy (Nat.le_mul_of_pos_right _ (by omega))) len
  intro b mem
  rw [h.left,fit _ mem,← fitted _ mem]
  omega

def Reached (q : List A → Int) (n : Nat) (x y : List A) :=
  ∃ w, steps n w ∧ ∀ z, q ((x ++ w) ++ z) = q (y ++ z)

def Near (q : List A → Int) (n : Nat) (x y : List A) :=
  (separation q x y).natAbs ≤ n*n

theorem Reached.join {x y z : List A} {n m : Nat} (a : Reached q n x y)
    (b : Reached q m y z) : Reached q (n+m) x z := by
  obtain ⟨u,cu,eu⟩ := a
  obtain ⟨v,cv,ev⟩ := b
  refine ⟨u ++ v,?_,fun t => ?_⟩
  · unfold steps
    rw [List.length_append]
    exact Nat.add_le_add cu cv
  rw [← List.append_assoc x, List.append_assoc (x ++ u),eu,← List.append_assoc,ev]

/-- Two uniform constants work simultaneously at all origins. The
deadlines are directed, even though the response distance is symmetric. -/
theorem Experiment.comparison (h : Experiment q) (alphabet : List A)
    (full : ∀ a, a ∈ alphabet) :
    ∃ v k : Nat, ∀ n x y, (Reached q n x y → Near q (v*n) x y) ∧
      (Near q n x y → Reached q (k*n) x y) := by
  obtain ⟨bs,fr,_⟩ := h.frame alphabet full
  obtain ⟨v,upper⟩ := h.speed alphabet full
  obtain ⟨k,lower⟩ := fr.lift h alphabet full
  refine ⟨v,k,?_⟩
  intro n x y
  constructor
  · rintro ⟨w,cost,eq⟩
    have same : separation q x y = sq q w := by
      rw [h.congruent (u := x) (v := x ++ w) (fun _ => rfl) (fun z => (eq z).symm),
        separation,h.plus,h.right]
      unfold sq
      omega
    unfold Near
    rw [same]
    exact upper _ _ cost
  intro small
  obtain ⟨u,inv⟩ := h.inverse x
  have back : Undo q x u := inv
  have move : ball q n (y ++ u) := by
    unfold Near at small
    rw [h.symmetric,h.distance y back] at small
    exact small
  obtain ⟨w,cost,eq⟩ := lower n _ move
  refine ⟨w,cost,fun z => ?_⟩
  have right (t : List A) : q ((x ++ t) ++ z) = q (t ++ (x ++ z)) := by
    rw [h.commute x t,List.append_assoc]
  rw [right,eq,← right,h.commute _ (y ++ u),List.append_assoc y,
    h.commute y (u ++ x),List.append_assoc (u ++ x) y z,h.commute u x]
  simpa only [List.nil_append,List.append_assoc] using inv [] (y ++ z)

#print axioms Frame.lift
#print axioms Experiment.comparison

#print axioms shorten
#print axioms combine
end OperationalNetwork.WordResponse

import ActicaLawDepth
set_option autoImplicit false

/-! A one-dimensional test for arbitrary term trees. The path carries
a reference position u and an actual position x. Each edge advances
the reference by b and may use any threshold met in the actual block.
There is no bound on the number of edges. -/
namespace UHM.LawPaths
open UHM.LawScale UHM.LawInterval UHM.LawDepth

inductive Walk (p : Int → Int) (b : Nat) : Int → Int → Prop
  | start {u x} : x ≤ u → Walk p b u x
  | step {u x z} (prev : Walk p b u x) (t : Nat) (early : t < b)
      (can : z ≤ p (x+t)) : Walk p b (u+b) z

variable {p : Int → Int} {b : Nat} {u x z c : Int}

theorem Walk.weaken (w : Walk p b u x) {v : Int} (e : u ≤ v) : Walk p b v x := by
  induction w generalizing v with
  | start h => exact .start (by omega)
  | step _ t ht ok ih =>
    rw [show v = (v-b)+b by omega]
    exact .step (ih (by omega)) t ht ok

/-- Reversing a tick at z always succeeds. A threshold reaching z
makes the predecessor strictly smaller, unless a later tick has
already done so. -/
theorem predecessor (live : ∀ i, i < p i) (x z : Int) (n : Nat) :
    ∃ j, block p true x j n = z ∧ j ≤ z ∧
      (∀ t : Nat, t < n → z ≤ p (x+t) → j < z) := by
  induction n generalizing z with
  | zero => exact ⟨z,rfl,Int.le_refl _,by intro t lt; omega⟩
  | succ n ih =>
    by_cases up : z ≤ p (x+n)
    · obtain ⟨j,e,le,_⟩ := ih (z-1)
      refine ⟨j,?_,by omega,by intros;omega⟩
      rw [block,running live,e,gate,tick,ite_eq_left (by omega)]
      omega
    obtain ⟨j,e,le,prev⟩ := ih z
    refine ⟨j,?_,le,?_⟩
    · rw [block,running live,e,gate,tick,ite_eq_right (by omega)]
    intro t ht ok
    by_cases h : t=n
    · subst t;omega
    exact prev t (by omega) ok

private theorem lower (live : ∀ i, i < p i) (x j : Int) (n : Nat) :
    clip (x+n) j n ≤ block p true x j n := by
  unfold clip
  induction n with
  | zero => rw [block];omega
  | succ n ih =>
    have h := live (x+n)
    rw [block,running live,gate,tick]
    split <;> omega

private theorem upper (live : ∀ i, i < p i) (x j : Int) (n : Nat)
    (moved : j < block p true x j n) :
    ∃ t : Nat, t < n ∧ block p true x j n ≤ p (x+t) := by
  induction n with
  | zero => rw [block] at moved;omega
  | succ n ih =>
    rw [block,running live,gate,tick] at moved ⊢
    by_cases h : block p true x j n < p (x+n)
    · rw [ite_eq_left h]
      exact ⟨n,by omega,by omega⟩
    rw [ite_eq_right h] at moved ⊢
    obtain ⟨t,lt,can⟩ := ih moved
    exact ⟨t,by omega,can⟩

def Related (p : Int → Int) (b : Nat) (u x : Int) := u ≤ x ∧ Walk p b u x

theorem join (live : ∀ i, i < p i) (hb : 0 < b) {v j : Int}
    (left : Related p b u x) (right : Related p b v j) :
    Related p b (ideal b 1 u v) (raw p true b x j) := by
  obtain ⟨le,l⟩ := left
  obtain ⟨lt,r⟩ := right
  unfold Related ideal raw
  rw [Int.one_mul]
  constructor
  · have h := lower live x j b
    unfold clip at *
    omega
  have lim := bounds p true x j b
  by_cases eq : block p true x j b = j
  · rw [eq]
    exact r.weaken (by unfold clip;omega)
  by_cases hi : v ≤ u
  · have endStep : block p true x j b ≤ p (j+↑(b-1)) := by
      have := live (j+↑(b-1))
      omega
    exact (Walk.step r (b-1) (by omega) endStep).weaken (by unfold clip;omega)
  obtain ⟨t,ht,edge⟩ := upper live x j b (by omega)
  exact (Walk.step l t ht edge).weaken (by unfold clip;omega)

theorem reduce_tree (live : ∀ i, i < p i) (hb : 0 < b) {I : Type} (v : I → Int)
    (t : Term I) : Related p b (eval (diag (ideal b 1)) v t) (eval (diag (raw p true b)) v t) := by
  induction t with
  | input => exact ⟨Int.le_refl _,.start (Int.le_refl _)⟩
  | apply a x ha hx => exact join live hb ha hx
  | renew x hx => exact join live hb hx hx

def Attained (p : Int → Int) (b : Nat) (u x : Int) :=
  ∃ e : Term Int, eval (diag (raw p true b)) id e = x ∧ eval (diag (ideal b 1)) id e ≤ u

theorem construct (live : ∀ i, i < p i) (w : Walk p b u x) : Attained p b u x := by
  induction w with
  | start h => exact ⟨.input _,rfl,h⟩
  | @step a i z _ t ht can ih =>
    obtain ⟨left,e,le⟩ := ih
    have aux (n : Nat) (k : Int) (small : k ≤ a+b+n) (within : k ≤ p (i+t)) :
        Attained p b (a+b) k := by
      induction n generalizing k with
      | zero => exact ⟨.input k,rfl,show k ≤ a+b by omega⟩
      | succ n prev =>
        obtain ⟨j,m,_,h⟩ := predecessor live i k b
        have := h t ht within
        obtain ⟨right,f,lt⟩ := prev j (by omega) (by omega)
        refine ⟨.apply left right,?_,?_⟩
        · rw [eval,e,f];exact m
        rw [eval]
        change ideal b 1 _ _ ≤ _
        exact (show ∀ x y : Int, x ≤ a → y ≤ a+b → ideal b 1 x y ≤ a+b from by
          intro x y lx ly
          unfold ideal clip
          rw [Int.one_mul]
          omega) _ _ le lt
    exact aux (z-(a+b)).toNat z (by omega) can

def Safe (p : Int → Int) (b : Nat) (c : Int) :=
  ∀ ⦃u x⦄, Walk p b u x → x ≤ u+c

def Stable (p : Int → Int) (b : Nat) (c : Int) :=
  ∀ (I : Type) (v : I → Int) (e : Term I) (a : Int),
    error (raw p true b) (gate (offset 1)) b v e a ≤ c

/-- A single path outside the bound gives an executable counterexample.
No restriction on threshold offsets, tree width, sharing or depth. -/
theorem criterion (live : ∀ i, i < p i) (hb : 0 < b) :
    Stable p b c ↔ Safe p b c := by
  constructor
  · intro holds u x w
    obtain ⟨e,out,ref⟩ := construct live w
    have h := holds Int id e 0
    rw [identity hb,out] at h
    unfold dist at h
    omega
  intro safe I v t a
  obtain ⟨le,w⟩ := reduce_tree live hb v t
  have := safe w
  rw [identity hb]
  unfold dist
  omega

/-- Arbitrary enhancements confined to a finite interval, with a
finite ceiling on the last output. The bound ignores multiplicity. -/
theorem local_defects (live : ∀ i, i < p i) (hb : 0 < b) {lo hi : Int} (ord : lo ≤ hi)
    (support : ∀ i, p i ≤ i+1 ∨ (lo ≤ i ∧ p i ≤ hi+1)) :
    Stable p b (hi-lo) := by
  apply (criterion live hb).mpr
  intro u x w
  suffices x ≤ u+(hi-lo) ∧ (u < lo → x ≤ u) from this.1
  induction w with
  | start h => exact ⟨by omega,fun _ => h⟩
  | @step a i z _ t ht can ih =>
    have dichotomy : i ≤ a ∨ (lo ≤ a ∧ i ≤ a+(hi-lo)) := by
      by_cases h : a < lo
      · exact .inl (ih.2 h)
      exact .inr ⟨Int.le_of_not_gt h,ih.1⟩
    clear ih
    rcases support (i+t) with normal|defect <;> constructor <;> first | intro; omega | omega

private theorem forward (live : ∀ i, i < p i) (w : Walk p 1 u x) (n : Nat) :
    Walk p 1 (u+n) (x+n) := by
  induction n with
  | zero => simpa using w
  | succ n ih =>
    have h : x+n+1 ≤ p (x+n+↑(0:Nat)) := by
      have := live (x+n)
      simpa using (show x+n+1 ≤ p (x+n) by omega)
    simpa [Int.add_assoc] using Walk.step ih 0 (by decide) h

/-- Refine each path edge, including a threshold strictly inside a block. -/
theorem refine (live : ∀ i, i < p i) (w : Walk p b u x) : Walk p 1 u x := by
  induction w with
  | start h => exact .start h
  | @step _ _ z _ t ht can ih =>
    have edge := Walk.step (forward live ih t) 0 (by decide) (z := z) (by simpa using can)
    exact edge.weaken (by omega)

/-- Finite ordered collections of nonoverlapping jumps with right
endpoints at most x. A jump i → z earns z-i-1 units beyond free motion.
There is no charge for any gap between jumps. -/
inductive Packing (p : Int → Int) : Int → Int → Prop
  | empty (x : Int) : Packing p x 0
  | append {i z x m : Int} (pre : Packing p i m) (gain : i+1 < z)
      (can : z ≤ p i) (endAt : z ≤ x) : Packing p x (m+(z-i-1))

theorem packed {m : Int} (live : ∀ i, i < p i) (w : Packing p x m) :
    Walk p 1 (x-m) x := by
  induction w with
  | empty y => exact .start (by omega)
  | @append i z y j _ _ can limit ih =>
    have edge := Walk.step ih 0 (by decide) (z := z) (by simpa using can)
    have jump := forward live edge (y-z).toNat
    rw [show z+↑(y-z).toNat = y by omega] at jump
    exact jump.weaken (by omega)

/-- A backtrack cannot secretly earn extra credit. Cut the preceding
path at the last departure and discard any overshoot. -/
theorem pack (w : Walk p 1 u x) (y : Int) (le : y ≤ x) :
    ∃ m, Packing p y m ∧ y ≤ u+m := by
  induction w generalizing y with
  | start h => exact ⟨0,.empty _,by omega⟩
  | @step a i z _ t ht can ih =>
    have h : t = 0 := by omega
    subst t
    simp only [Int.natCast_zero,Int.add_zero] at can
    by_cases prev : y ≤ i
    · obtain ⟨m,s,l⟩ := ih y prev
      exact ⟨m,s,by omega⟩
    obtain ⟨m,s,l⟩ := ih i (Int.le_refl _)
    by_cases extra : i+1 < y
    · exact ⟨_,.append s extra (by omega) (Int.le_refl _),by omega⟩
    have extend {x m : Int} (d : Packing p x m) (e : x ≤ y) : Packing p y m := by
      cases d with
      | empty => exact .empty _
      | append pre gain cap fin => exact .append pre gain cap (Int.le_trans fin e)
    exact ⟨m,extend s (by omega),by omega⟩

/-- The optimal common numerator for all scales and all terms is
specified entirely by a packing property of the source. -/
theorem uniform (live : ∀ i, i < p i) :
    (∀ b : Nat, 0 < b → Stable p b c) ↔
    ∀ ⦃x m⦄, Packing p x m → m ≤ c := by
  constructor
  · intro all x m s
    have := (criterion live (by decide : 0 < 1)).mp (all 1 (by decide)) (packed live s)
    omega
  intro cap b hb
  apply (criterion live hb).mpr
  intro u x w
  obtain ⟨m,s,l⟩ := pack (refine live w) x (Int.le_refl _)
  have := cap s
  omega

end UHM.LawPaths

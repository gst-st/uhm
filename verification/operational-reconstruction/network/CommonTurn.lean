import TurnSelection
import ObserverRigidity
set_option autoImplicit false

/-! Agreement of observers derived from a common deflection experiment.
A second instrument may initially discard directions. It must not
distinguish a null program of the joint instrument. -/
namespace OperationalNetwork.TurnSelection
open WordResponse
variable {A : Type} {q s : List A → Int} {T : Turn A} {bs : List (List A)}

def Factor (q s : List A → Int) := ∀ x, sq q x = 0 → sq s x = 0

def Transverse (s : List A → Int) (T : Turn A) :=
  ∀ x y, effect s (T x y) x = 0

def Live (s : List A → Int) := ∃ w, 0 < sq s w

private theorem silent (h : WordResponse.Experiment q) {x : List A} (flat : sq q x = 0)
    (z : List A) : effect q x z = 0 := by
  have e := (h.sameRows x []).mpr (fun t => (h.flat x).mp flat t)
  exact (e z).trans (h.emptyLeft z)

/-- A shared zero transfers all additive identities of programs.
This uses the same word for both experiments, never a shared undo. -/
theorem Factor.rows (f : Factor q s) (h : WordResponse.Experiment q)
    (k : WordResponse.Experiment s) {a b : List A}
    (e : ∀ t, effect q a t = effect q b t) : ∀ t, effect s a t = effect s b t := by
  obtain ⟨u,inv⟩ := h.inverse b
  have back : Undo q b u := inv
  have flat : sq q (a ++ u) = 0 := (h.separate a back).mp ((h.sameRows a b).mp e)
  have zero : sq q (b ++ u) = 0 := (h.separate b back).mp (fun _ => rfl)
  intro t
  have ea := silent k (f _ flat) t
  have eb := silent k (f _ zero) t
  rw [k.left] at ea eb
  omega

private theorem repeatF {F : List A → Int} (add : ∀ x y, F (x ++ y) = F x + F y)
    (b : List A) (n : Nat) : F (copiesOf b n) = (n : Int) * F b := by
  induction n with
  | zero =>
    have e := add [] []
    rw [copiesOf,Int.natCast_zero,Int.zero_mul]
    simp only [List.nil_append] at e
    omega
  | succ n ih => rw [copiesOf,add,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]

/-- A scalar additive test vanishing on the axes and on the residual
orthogonal complement vanishes everywhere. Clear denominators by
positive multiples of each program. -/
private theorem propagate (h : WordResponse.Experiment q) (axes : Axes q bs)
    (F : List A → Int) (add : ∀ x y, F (x ++ y) = F x + F y)
    (null : ∀ x, sq q x = 0 → F x = 0) (test : ∀ b ∈ bs, F b = 0)
    (rest : ∀ y, (∀ b ∈ bs, effect q y b = 0) → F y = 0) : ∀ x, F x = 0 := by
  induction bs with
  | nil => exact fun x => rest x (fun _ e => by cases e)
  | cons b ts ih =>
    obtain ⟨pos,free,tail⟩ := axes
    apply ih tail (fun j m => test j (.tail _ m))
    intro y vanish
    let n := (sq q b).toNat
    have cast : (n : Int) = sq q b := Int.toNat_of_nonneg (Int.le_of_lt pos)
    obtain ⟨u,row⟩ := h.signed b (-effect q y b)
    have Fu : F u = 0 := by
      generalize e : -effect q y b = t at row
      have zero := test b (.head _)
      cases t with
      | ofNat j =>
        obtain ⟨v,back⟩ := h.inverse (copiesOf b j)
        have inv : Undo q (copiesOf b j) v := back
        have same : ∀ t, effect q u t = effect q (copiesOf b j) t :=
          fun t => (row t).trans (copiesPair h _ _ j).symm
        have a := null _ ((h.separate u inv).mp ((h.sameRows _ _).mp same))
        have c := null _ ((h.separate _ inv).mp (fun _ => rfl))
        rw [add] at a
        rw [add,repeatF add,zero,Int.mul_zero] at c
        omega
      | negSucc j =>
        have a := null (u ++ copiesOf b (j+1)) (by
          unfold sq
          rw [h.left,row,copiesPair h,show Int.negSucc j = -((↑(j+1 : Nat)) : Int) from rfl,
            Int.neg_mul,Int.add_left_neg])
        rw [add,repeatF add,zero,Int.mul_zero] at a
        omega
    have z : F (copiesOf y n ++ u) = 0 := by
      apply rest
      intro a mem
      rw [h.left,copiesPair h,cast,row,Int.neg_mul]
      rcases List.mem_cons.mp mem with rfl|later
      · rw [sq,Int.mul_comm,Int.add_right_neg]
      rw [vanish _ later,free _ later,Int.mul_zero,Int.mul_zero]
      rfl
    rw [add,Fu,Int.add_zero,repeatF add,cast] at z
    exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos) (z.trans (Int.mul_zero _).symm)

private theorem extend (h : WordResponse.Experiment q) (fr : Frame q bs)
    (F : List A → Int) (add : ∀ x y, F (x ++ y) = F x + F y)
    (null : ∀ x, sq q x = 0 → F x = 0) (test : ∀ b ∈ bs, F b = 0) :
    ∀ x, F x = 0 := by
  apply propagate h fr.axes F add null test
  intro y van
  have e := fr.separates y [] (fun b m => (van b m).trans (h.emptyLeft b).symm)
  exact null y ((h.flat _).mpr e)

private theorem onThree {x y z : List A} (h : WordResponse.Experiment q) (fr : Frame q [x,y,z])
    (F : List A → Int) (add : ∀ a b, F (a ++ b) = F a + F b)
    (null : ∀ a, sq q a = 0 → F a = 0) (fx : F x = 0) (fy : F y = 0) (fz : F z = 0) :
    ∀ a, F a = 0 := by
  refine extend h fr F add null ?_
  intro a mem
  simp only [List.mem_cons,List.not_mem_nil,or_false] at mem
  rcases mem with e | e | e
  · rw [e]; exact fx
  · rw [e]; exact fy
  · rw [e]; exact fz

/-- Five scalar tests on the second channel. z is computed, never
an independently selected third axis. -/
def Five (s : List A → Int) (T : Turn A) (x y : List A) :=
  let z := T x y
  effect s z x = 0 ∧ effect s z y = 0 ∧ effect s (T z x) x = 0 ∧
    effect s (T (z ++ y) x) (z ++ y) = 0 ∧ effect s (T (z ++ x) y) (z ++ x) = 0

theorem Law.five (L : Law q T) (h : WordResponse.Experiment q)
    (k : WordResponse.Experiment s) (f : Factor q s) (live : Live s)
    {x y : List A} (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0)
    (tests : Five s T x y) : SameGeometry q s := by
  let z := T x y
  have pz : 0 < sq q z := L.active x y px py xy
  have zx : effect q z x = 0 := L.normal x y
  have fr := L.frame h px py xy
  have row := L.frame h pz px zx
  let F := fun a b => sq s z * effect q a b - sq q z * effect s a b
  have sym (a b : List A) : F a b = F b a := by unfold F; rw [h.symm a,k.symm a]
  have add (a b c : List A) : F (a ++ b) c = F a c + F b c := by
    unfold F
    rw [h.left,k.left,Int.mul_add,Int.mul_add]
    omega
  have null (a b : List A) (e : sq q a = 0) : F a b = 0 := by
    unfold F
    rw [silent h e,silent k (f _ e),Int.mul_zero,Int.mul_zero,Int.sub_self]
  have zero (a b : List A) (u : effect q a b = 0) (v : effect s a b = 0) : F a b = 0 := by
    unfold F
    rw [u,v,Int.mul_zero,Int.mul_zero,Int.sub_self]
  have span {a b c : List A} (frame : Frame q [a,b,c]) (v : List A)
      (i : F v a = 0) (j : F v b = 0) (l : F v c = 0) (w : List A) : F v w = 0 := by
    rw [sym]
    exact onThree h frame (fun t => F t v) (fun r u => add r u v)
      (fun t e => null t v e) ((sym a v).trans i) ((sym b v).trans j) ((sym c v).trans l) w
  obtain ⟨sx,sy,su,suy,svx⟩ := tests
  have anchor := span fr z (zero _ _ zx sx) (zero _ _ (L.normalRight x y) sy)
    (Int.sub_eq_zero.mpr (Int.mul_comm (sq s z) (sq q z)))
  have atZ (a : List A) : F a z = 0 := (sym a z).trans (anchor a)
  have split (a b c d : List A) : F (T (a ++ b) c) d = F (T a c) d + F (T b c) d := by
    rw [← add]
    have e : ∀ t, effect q (T (a ++ b) c) t = effect q (T a c ++ T b c) t :=
      fun t => by rw [L.add,h.left]
    unfold F
    rw [f.rows h k e,e]
  have flip (a b c : List A) : F (T a b) c = -F (T b a) c := by
    have e := f.rows h k (a := T a b ++ T b a) (b := [])
      (fun t => by rw [h.left,L.flip h a b,Int.add_left_neg,h.emptyLeft]) c
    rw [k.left,k.emptyLeft] at e
    have n : effect s (T a b) c = -effect s (T b a) c := by omega
    unfold F
    rw [n,L.flip h a b,Int.mul_neg,Int.mul_neg]
    omega
  have mixed (a b : List A) (test : effect s (T (z ++ a) b) (z ++ a) = 0)
      (cross : ∀ c, F (T a b) c = 0) : F (T z b) a = 0 := by
    have n := zero _ _ (L.normal _ _) test
    rw [split,cross,Int.add_zero,sym,add,sym z,atZ,Int.zero_add,sym] at n
    exact n
  have u := span fr (T z x) (zero _ _ (L.normalRight z x) su)
    (mixed y x suy (fun c => by rw [flip,anchor,Int.neg_zero])) (atZ _)
  have v := span row (T z y) (atZ _) (mixed x y svx anchor)
    ((sym _ _).trans (u _))
  have via (a b : List A) : F (T z a) b = 0 := by
    have dist (i j : List A) : F (T z (i ++ j)) b = F (T z i) b + F (T z j) b := by
      rw [flip,split,flip i z,flip j z]
      omega
    have flat (i : List A) (e : sq q i = 0) : F (T z i) b = 0 := by
      apply null
      unfold sq
      rw [L.cycle,L.cycle,h.symm _ i,silent h e]
    have diag : F (T z z) b = 0 := by have e := flip z z b; omega
    exact onThree h fr (fun i => F (T z i) b) dist flat (u b) (v b) diag a
  have new := L.frame h pz (L.active z x pz px zx)
    (show effect q z (T z x) = 0 from (h.symm _ _).trans (L.normal z x))
  have all (a b : List A) : F a b = 0 :=
    onThree h new (fun i => F i b) (fun i j => add i j b)
      (fun i e => null i b e) (anchor b) (u b) (via _ b) a
  have eq (a b : List A) : sq s z * effect q a b = sq q z * effect s a b :=
    Int.sub_eq_zero.mp (all a b)
  obtain ⟨a,pa⟩ := live
  have pos : 0 < sq s z := by
    have lhs : sq s z * sq q a = sq q z * sq s a := eq a a
    have gt := Int.mul_pos pz pa
    have nn : 0 ≤ sq s z := k.positive _
    by_cases e : sq s z = 0
    · rw [e,Int.zero_mul] at lhs; omega
    omega
  refine ⟨_,_,pos,pz,?_⟩
  intro u v
  unfold separation
  rw [Int.mul_sub,Int.mul_sub,Int.mul_add,Int.mul_add,Int.mul_left_comm _ 2,
    Int.mul_left_comm (sq q z) 2,eq u v]
  have es (i : List A) : sq s z * sq q i = sq q z * sq s i := eq i i
  rw [es,es]

theorem Transverse.five (tr : Transverse s T) (f : Factor q s)
    (h : WordResponse.Experiment q) (k : WordResponse.Experiment s)
    (B : Balanced q T) (x y : List A) : Five s T x y := by
  have right (a b : List A) : effect s (T a b) b = 0 := by
    have e := f.rows h k (a := T a b ++ T b a) (b := [])
      (fun t => by rw [h.left,B.flip h a b,Int.add_left_neg,h.emptyLeft]) b
    rw [k.left,k.emptyLeft,tr b a,Int.add_zero] at e
    exact e
  exact ⟨tr x y,right x y,right _ x,tr _ x,tr _ y⟩

theorem Law.rigidity (L : Law q T) (h : WordResponse.Experiment q)
    (k : WordResponse.Experiment s) (f : Factor q s) (tr : Transverse s T) (live : Live s) :
    SameGeometry q s := by
  obtain ⟨x,y,px,py,xy⟩ := L.start
  exact L.five h k f live px py xy (tr.five f h k L.toBalanced x y)

theorem Law.iff_transverse (L : Law q T) (h : WordResponse.Experiment q)
    (k : WordResponse.Experiment s) (f : Factor q s) (live : Live s) :
    SameGeometry q s ↔ Transverse s T := by
  refine ⟨?_,fun tr => L.rigidity h k f tr live⟩
  rintro ⟨p,t,_,pos,g⟩ x y
  have e := g.squares h k (T x y ++ x)
  rw [h.plus,k.plus,L.normal,Int.mul_zero,Int.add_zero,Int.mul_add,
    g.squares h k,g.squares h k,← Int.mul_add] at e
  have same := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos) e
  omega

theorem sharedDimension (g : SameGeometry q s) (h : WordResponse.Experiment q)
    (k : WordResponse.Experiment s) (labels : List A) (full : ∀ a, a ∈ labels)
    {d : Nat} (growth : Growth q steps d) :
    Growth s steps d ∧ Growth s (ball s) d := by
  have qs : Embeds q steps s steps :=
    ⟨1,0,fun _ => ⟨id,by simp,fun x y _ _ e => (g.futures h k x y).mpr e⟩⟩
  have sq' : Embeds s steps q steps :=
    ⟨1,0,fun _ => ⟨id,by simp,fun x y _ _ e => (g.futures h k x y).mp e⟩⟩
  obtain ⟨bs,_,_,st,met,_⟩ := k.dimension labels full
  have eq := Nat.le_antisymm (growth.monotone st qs) (st.monotone growth sq')
  rw [eq]
  exact ⟨st,met⟩

/-- Pool responses before checking which directions are live.
The shared word condition concerns erasure only. -/
def pool (s t : List A → Int) (w : List A) := s w + t w

variable {t : List A → Int}

theorem poolEffect (x y : List A) :
    effect (pool s t) x y = effect s x y + effect t x y := by
  unfold effect pool
  omega

theorem poolExperiment (h : WordResponse.Experiment s) (k : WordResponse.Experiment t)
    (undo : ∀ a, ∃ u, Erases s (a::u) ∧ Erases t (a::u)) :
    WordResponse.Experiment (pool s t) := by
  obtain ⟨l,p⟩ := h.bounded
  obtain ⟨m,r⟩ := k.bounded
  refine ⟨⟨by rw [pool,h.zero,k.zero,Int.add_zero],?_⟩,⟨l+m,fun w => Int.add_le_add (p w) (r w)⟩,?_⟩
  · intro a b w
    rw [poolEffect]
    unfold pool
    have e := h.ends a b w
    have f := k.ends a b w
    omega
  intro a
  obtain ⟨u,⟨s₀,s₁,s₂⟩,⟨t₀,t₁,t₂⟩⟩ := undo a
  exact ⟨u,by rw [pool,s₀,t₀,Int.add_zero],fun b => by rw [pool,pool,s₁,t₁],
    fun b => by rw [pool,pool,s₂,t₂]⟩

/-- No assumption about matching null spaces of individual observers.
On a joint law, just one observer's transverse test decides agreement. -/
theorem jointObservers (h : WordResponse.Experiment s) (k : WordResponse.Experiment t)
    (undo : ∀ a, ∃ u, Erases s (a::u) ∧ Erases t (a::u))
    (L : Law (pool s t) T) (a : Live s) (b : Live t)
    (labels : List A) (full : ∀ i, i ∈ labels) :
    (SameGeometry s t ∧ Growth s steps 3 ∧ Growth s (ball s) 3 ∧
      Growth t steps 3 ∧ Growth t (ball t) 3) ↔ Transverse s T := by
  have e := poolExperiment h k undo
  have inv (x y : List A) : effect s (T x y) x + effect t (T x y) x = 0 :=
    (poolEffect _ _).symm.trans (L.normal x y)
  constructor
  · rintro ⟨⟨p,r,pp,pr,g⟩,_⟩ x y
    have eq := g.squares h k (T x y ++ x)
    rw [h.plus,k.plus,Int.mul_add,Int.mul_add r,Int.mul_add p,Int.mul_add r,
        g.squares h k,g.squares h k] at eq
    have v : p * (2 * effect s (T x y) x) = r * (2 * effect t (T x y) x) := by omega
    have neg : effect t (T x y) x = -effect s (T x y) x := by have := inv x y; omega
    rw [neg,Int.mul_neg,Int.mul_neg] at v
    have z : (p+r) * (2 * effect s (T x y) x) = 0 := by rw [Int.add_mul,v]; omega
    have zero := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt (Int.add_pos pp pr))
      (z.trans (Int.mul_zero _).symm)
    omega
  intro tr
  have tr' : Transverse t T := by
    intro x y
    have sum := inv x y
    rw [tr,Int.zero_add] at sum
    exact sum
  have kernel (x : List A) (flat : sq (pool s t) x = 0) : sq s x = 0 ∧ sq t x = 0 := by
    have ps : 0 ≤ sq s x := h.positive _
    have pt : 0 ≤ sq t x := k.positive _
    have total : sq s x + sq t x = 0 := (poolEffect x x).symm.trans flat
    constructor <;> omega
  have gs := L.rigidity e h (fun x u => (kernel x u).1) tr a
  have gt := L.rigidity e k (fun x u => (kernel x u).2) tr' b
  have scale := (geometry_iff_order h k labels full).mpr
    (fun x y => (gs.order e h x y).symm.trans (gt.order e k x y))
  have growth := (L.dimension e labels full).1
  obtain ⟨st,sm⟩ := sharedDimension gs e h labels full growth
  exact ⟨scale,st,sm,sharedDimension gt e k labels full growth⟩

/-- Finite decision for agreement, conditional on the pooled source tests.
The probe words x and y can be any live orthogonal pair. -/
theorem jointFive (h : WordResponse.Experiment s) (k : WordResponse.Experiment t)
    (undo : ∀ a, ∃ u, Erases s (a::u) ∧ Erases t (a::u))
    (L : Law (pool s t) T) (a : Live s) (b : Live t)
    (labels : List A) (full : ∀ i, i ∈ labels)
    {x y : List A} (px : 0 < sq (pool s t) x) (py : 0 < sq (pool s t) y)
    (xy : effect (pool s t) x y = 0) :
    (SameGeometry s t ∧ Growth s steps 3 ∧ Growth s (ball s) 3 ∧
      Growth t steps 3 ∧ Growth t (ball t) 3) ↔ Five s T x y := by
  have e := poolExperiment h k undo
  have f : Factor (pool s t) s := by
    intro i flat
    have ps : 0 ≤ sq s i := h.positive _
    have pt : 0 ≤ sq t i := k.positive _
    have total : sq s i + sq t i = 0 := (poolEffect i i).symm.trans flat
    omega
  rw [jointObservers h k undo L a b labels full]
  exact ⟨fun tr => tr.five f e h L.toBalanced x y,
    fun tests => (L.iff_transverse e h f a).mp (L.five e h f a px py xy tests)⟩

#print axioms jointFive
#print axioms poolExperiment
#print axioms jointObservers
#print axioms Law.iff_transverse
#print axioms sharedDimension
end OperationalNetwork.TurnSelection

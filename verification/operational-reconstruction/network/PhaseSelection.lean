import SevenGap
import DynamicSpectrum
set_option autoImplicit false

/-! A calibrated sign experiment on the observed changes. The zero change
is a testable input here even when the missing preparation is not.
No coordinate dimension, error code or minimum state count is assumed. -/
namespace OperationalNetwork.ChangeSpectrum.Phase
variable {n : Nat} {A D : Support n} {x y z w : BitVec n}

abbrev Signs (n : Nat) := BitVec n → BitVec n → Bool

private def sign (b : Bool) : Int := if b then -1 else 1

/-- For two pairs of equally weighted inputs separated by the same
nonzero change, the two output addresses are distinct. The phase flip
is applied on the second input. Both tests must have a visible output. -/
def Visible (a b c d : Bool) : Prop :=
  (sign a + sign b, sign c + sign d) ≠ (0, 0) ∧
  (sign a - sign b, sign d - sign c) ≠ (0, 0)

theorem visible_iff : ∀ a b c d, Visible a b c d ↔ (a ^^ b ^^ c ^^ d) = true := by
  unfold Visible
  decide

/-- Signed fusion of x and y is supported at x XOR y. The four input
amplitudes below are taken from two paths to each output address. -/
def NoDark (D : Support n) (f : Signs n) :=
  ∀ p r h, D p → D r → D h → h ≠ 0#n →
    Visible (f p r) (f (p ^^^ h) (r ^^^ h)) (f p (r ^^^ h)) (f (p ^^^ h) r)

def calibrate (f : Signs n) : Signs n := fun a b =>
  f a b ^^ f a 0#n ^^ f 0#n b ^^ f 0#n 0#n

def defect (f : Signs n) (a b c : BitVec n) :=
  (f a b ^^ f (a ^^^ b) c) ^^ (f b c ^^ f a (b ^^^ c))

def Signal (D : Support n) (f : Signs n) : Prop :=
  ∃ a b c, D a ∧ D b ∧ D c ∧ defect (calibrate f) a b c = true

/-- No choice of independent sign conventions on the inputs or output
changes the calibrated reassociation test. -/
def rephase (f : Signs n) (l r o : BitVec n → Bool) : Signs n :=
  fun a b => f a b ^^ l a ^^ r b ^^ o (a ^^^ b)

theorem defect_invariant (f : Signs n) (l r o : BitVec n → Bool) (x y z : BitVec n) :
    defect (calibrate (rephase f l r o)) x y z = defect (calibrate f) x y z := by
  have shift (a b : BitVec n) :
      calibrate (rephase f l r o) a b = (calibrate f a b ^^
        (o (a ^^^ b) ^^ o a ^^ o b ^^ o 0#n)) := by
    simp only [calibrate,rephase,BitVec.xor_zero,BitVec.zero_xor]
    generalize f a b = i, f a 0#n = j, f 0#n b = k, f 0#n 0#n = t,
      l a = la, l 0#n = lb, r b = ra, r 0#n = rb, o (a ^^^ b) = oc,
      o a = oa, o b = ob, o 0#n = od
    simp [Bool.xor_comm,Bool.xor_left_comm]
  simp only [defect,shift,BitVec.xor_assoc]
  generalize calibrate f x y = i, calibrate f (x ^^^ y) z = j, calibrate f y z = k,
    calibrate f x (y ^^^ z) = t, o (x ^^^ (y ^^^ z)) = v, o (x ^^^ y) = p,
    o (y ^^^ z) = q, o x = a, o y = b, o z = c, o 0#n = d
  simp [Bool.xor_comm,Bool.xor_left_comm]

variable {f : Signs n}

theorem calibrate_visible (f : Signs n) : NoDark D (calibrate f) ↔ NoDark D f := by
  have invariant : ∀ a b c d i j k l m : Bool,
      Visible (a ^^ i ^^ k ^^ m) (b ^^ j ^^ l ^^ m)
        (c ^^ i ^^ l ^^ m) (d ^^ j ^^ k ^^ m) ↔ Visible a b c d := by
    simp [visible_iff,Bool.xor_comm,Bool.xor_left_comm]
  simp only [NoDark,calibrate,invariant]

structure Law (D : Support n) (g : Signs n) : Prop where
  idle : D 0#n
  close : Closed D
  left : ∀ u, g 0#n u = false
  right : ∀ u, g u 0#n = false
  odd : ∀ p r h, D p → D r → D h → h ≠ 0#n →
    (g p r ^^ g (p ^^^ h) (r ^^^ h) ^^ g p (r ^^^ h) ^^ g (p ^^^ h) r) = true

theorem calibrated (idle : D 0#n) (closed : Closed D) (visible : NoDark D f) :
    Law D (calibrate f) := by
  refine ⟨idle,closed,fun u => ?_,fun u => ?_,fun p r h hp hr hh ne =>
    (visible_iff _ _ _ _).mp ((calibrate_visible f).mpr visible p r h hp hr hh ne)⟩
  · unfold calibrate
    exact (show ∀ a b : Bool, (a ^^ b ^^ a ^^ b) = false by decide) _ _
  · unfold calibrate
    exact (show ∀ a b : Bool, (a ^^ a ^^ b ^^ b) = false by decide) _ _

variable {g : Signs n}

theorem Law.turnL (h : Law D g) (hx : D x) (hy : D y) (nx : x ≠ 0#n) :
    g x (x ^^^ y) = !(g x y) := by
  have e := h.odd 0#n y x h.idle hy hx nx
  rw [BitVec.zero_xor,BitVec.xor_comm y x,h.left,h.left] at e
  exact (show ∀ a b : Bool, (false ^^ a ^^ false ^^ b) = true → a = !b by decide) _ _ e

theorem Law.turnR (h : Law D g) (hx : D x) (hy : D y) (ny : y ≠ 0#n) :
    g (x ^^^ y) y = !(g x y) := by
  have e := h.odd x 0#n y hx h.idle hy ny
  rw [BitVec.zero_xor,h.right,h.right] at e
  exact (show ∀ a b : Bool, (false ^^ a ^^ b ^^ false) = true → a = !b by decide) _ _ e

theorem Law.square (h : Law D g) (hx : D x) (nx : x ≠ 0#n) : g x x = true := by
  simpa [h.right] using h.turnL hx h.idle nx

theorem Law.skew (h : Law D g) (hx : D x) (hy : D y)
    (nx : x ≠ 0#n) (ny : y ≠ 0#n) (ne : x ≠ y) : g y x = !(g x y) := by
  have e := h.odd x x (x ^^^ y) hx hx (h.close _ _ hx hy)
    (fun eq => ne (BitVec.xor_eq_zero_iff.mp eq))
  rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor,h.square hx nx,h.square hy ny] at e
  exact (show ∀ a b : Bool, (true ^^ true ^^ b ^^ a) = true → a = !b by decide) _ _ e

/-- Independence in the observed group of changes. -/
def Free (x y z : BitVec n) :=
  x ≠ 0#n ∧ y ≠ 0#n ∧ y ≠ x ∧ z ≠ 0#n ∧ z ≠ x ∧ z ≠ y ∧ z ≠ x ^^^ y

theorem Law.onFree (h : Law D g) (hx : D x) (hy : D y) (hz : D z)
    (free : Free x y z) : defect g x y z = true := by
  obtain ⟨nx,ny,yx,nz,zx,zy,zt⟩ := free
  have t := h.close _ _ hx hy
  have nt : x ^^^ y ≠ 0#n := fun e => yx (BitVec.xor_eq_zero_iff.mp e).symm
  have e := h.odd x y (x ^^^ z) hx hy (h.close _ _ hx hz)
    (fun eq => zx (BitVec.xor_eq_zero_iff.mp eq).symm)
  have red : x ^^^ (x ^^^ z) = z := by rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
  rw [red,show y ^^^ (x ^^^ z) = z ^^^ (x ^^^ y) by ac_rfl,h.turnL hz t nz,
    h.skew t hz nt nz (Ne.symm zt),
    show z ^^^ (x ^^^ y) = x ^^^ (y ^^^ z) by ac_rfl,
    h.turnL hx (h.close _ _ hy hz) nx,h.skew hy hz ny nz (Ne.symm zy)] at e
  exact (show ∀ a b c d : Bool, (a ^^ (!!b) ^^ (!d) ^^ (!c)) = true →
    ((a ^^ b) ^^ (c ^^ d)) = true by decide) _ _ _ _ e

/-- Reassociation detects exactly independence, without a coordinate
frame for the measured subspace. -/
theorem Law.defect_iff (h : Law D g) (hx : D x) (hy : D y) (hz : D z) :
    defect g x y z = true ↔ Free x y z := by
  refine ⟨fun hit => ?_,h.onFree hx hy hz⟩
  by_cases nx : x = 0#n
  · subst x; simp [defect,h.left] at hit
  by_cases ny : y = 0#n
  · subst y; simp [defect,h.left,h.right] at hit
  by_cases nz : z = 0#n
  · subst z; simp [defect,h.right] at hit
  by_cases yx : y = x
  · subst y
    rw [defect,h.square hx nx,BitVec.xor_self,h.left,h.turnL hx hz nx] at hit
    simp at hit
  by_cases zx : z = x
  · subst z
    rw [defect,BitVec.xor_comm x y,h.turnR hy hx nx,BitVec.xor_comm y x,
        h.turnL hx hy nx] at hit
    cases e : g x y <;> cases k : g y x <;> simp [e,k] at hit
  by_cases zy : z = y
  · subst z
    rw [defect,h.square hy ny,BitVec.xor_self,h.right,h.turnR hx hy ny] at hit
    simp at hit
  refine ⟨nx,ny,yx,nz,zx,zy,fun eq => ?_⟩
  subst z
  rw [defect,h.square (h.close _ _ hx hy) nz,BitVec.xor_comm x y,
      ← BitVec.xor_assoc y y x,BitVec.xor_self,BitVec.zero_xor,h.square hx nx,
      h.turnL hy hx ny,h.skew hx hy nx ny (Ne.symm yx)] at hit
  simp at hit

/-- The product of signs around a reassociation pentagon is positive.
This identity holds for every sign table, even a failed calibration. -/
theorem pentagon (g : Signs n) (x y z w : BitVec n) :
    (defect g x y z ^^ defect g y z w ^^ defect g (x ^^^ y) z w ^^
      defect g x (y ^^^ z) w ^^ defect g x y (z ^^^ w)) = false := by
  simp only [defect,BitVec.xor_assoc]
  generalize g x y = a, g (x ^^^ y) z = b, g y z = c, g x (y ^^^ z) = d,
    g (y ^^^ z) w = e, g z w = i, g y (z ^^^ w) = j, g (x ^^^ (y ^^^ z)) w = k,
    g (x ^^^ y) (z ^^^ w) = l, g x (y ^^^ (z ^^^ w)) = s
  simp [Bool.xor_comm,Bool.xor_left_comm]

def plane (x y : BitVec n) : List (BitVec n) := [0#n,x,y,x ^^^ y]

def span (x y z : BitVec n) := plane x y ++ (plane x y).map (· ^^^ z)

/-- A fourth independent change would put a minus sign on all five
edges of a closed pentagon. -/
theorem Law.spans (h : Law D g) (hx : D x) (hy : D y) (hz : D z)
    (free : Free x y z) (hw : D w) : w ∈ span x y z := by
  by_cases mem : w ∈ span x y z
  · exact mem
  exfalso
  simp only [span,plane,List.map_cons,List.map_nil,List.cons_append,List.nil_append,
    List.mem_cons,List.not_mem_nil,or_false,not_or,BitVec.zero_xor] at mem
  obtain ⟨nw,wx,wy,wt,wz,wu,wv,ws⟩ := mem
  obtain ⟨nx,ny,yx,nz,zx,zy,zt⟩ := free
  have nt : x ^^^ y ≠ 0#n := fun e => yx (BitVec.xor_eq_zero_iff.mp e).symm
  have nv : y ^^^ z ≠ 0#n := fun e => zy (BitVec.xor_eq_zero_iff.mp e).symm
  have vx : y ^^^ z ≠ x := by
    intro e
    exact zt (by rw [← e,BitVec.xor_comm y z,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero])
  have last (d : BitVec n) (e : w ≠ d ^^^ z) : z ^^^ w ≠ d := by
    intro he
    exact e (by rw [← he,BitVec.xor_comm z w,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero])
  have r : Free x y (z ^^^ w) :=
    ⟨nx,ny,yx,fun e => wz (BitVec.xor_eq_zero_iff.mp e).symm,last _ wu,last _ wv,last _ ws⟩
  have p := pentagon g x y z w
  rw [h.onFree hx hy hz ⟨nx,ny,yx,nz,zx,zy,zt⟩,
      h.onFree hy hz hw ⟨ny,nz,zy,nw,wy,wz,wv⟩,
      h.onFree (h.close _ _ hx hy) hz hw ⟨nt,nz,zt,nw,wt,wz,ws⟩,
      h.onFree hx (h.close _ _ hy hz) hw ⟨nx,nv,vx,nw,wx,wv,by rwa [← BitVec.xor_assoc]⟩,
      h.onFree hx hy (h.close _ _ hz hw) r] at p
  contradiction

private theorem inPlane {u v : BitVec n} (hu : u ∈ plane x y) (hv : v ∈ plane x y) :
    u ^^^ v ∈ plane x y := by
  have twice (a b : BitVec n) : a ^^^ (b ^^^ a) = b := by
    rw [BitVec.xor_comm b a,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
  simp only [plane,List.mem_cons,List.not_mem_nil,or_false] at *
  rcases hu with rfl|rfl|rfl|rfl <;> rcases hv with rfl|rfl|rfl|rfl <;>
    simp [BitVec.xor_comm,twice]

theorem spanUnique (h : Free x y z) : (span x y z).Nodup := by
  obtain ⟨nx,ny,yx,nz,zx,zy,zt⟩ := h
  have distinct : (plane x y).Nodup := by
    have nt : x ^^^ y ≠ 0#n := fun e => yx (BitVec.xor_eq_zero_iff.mp e).symm
    have xt : x ≠ x ^^^ y := fun e => ny ((BitVec.xor_right_inj x).mp
      (e.symm.trans BitVec.xor_zero.symm))
    have yt : y ≠ x ^^^ y := fun e => nx ((BitVec.xor_left_inj y).mp
      (e.symm.trans BitVec.zero_xor.symm))
    simp only [plane,List.nodup_cons,List.mem_cons,List.not_mem_nil,or_false,not_or]
    exact ⟨⟨Ne.symm nx,Ne.symm ny,Ne.symm nt⟩,⟨Ne.symm yx,xt⟩,yt,by simp⟩
  apply List.nodup_append.mpr
  refine ⟨distinct,distinct.map _ (fun _ _ ne e => ne ((BitVec.xor_left_inj z).mp e)),?_⟩
  intro a ha b hb e
  obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hb
  have absurd := inPlane hv ha
  rw [e,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor] at absurd
  simp only [plane,List.mem_cons,List.not_mem_nil,or_false] at absurd
  exact absurd.elim nz fun h => h.elim zx fun t => t.elim zy zt

theorem Law.eight (h : Law D g) (hx : D x) (hy : D y) (hz : D z)
    (free : Free x y z) : size D = 8 := by
  have sub : span x y z ⊆ roster D := by
    have planeIn (p) (hp : p ∈ plane x y) : D p := by
      simp only [plane,List.mem_cons,List.not_mem_nil,or_false] at hp
      rcases hp with rfl|rfl|rfl|rfl
      · exact h.idle
      · exact hx
      · exact hy
      · exact h.close _ _ hx hy
    intro t ht
    apply (listed_iff _ _).mpr
    rcases List.mem_append.mp ht with ht|ht
    · exact planeIn _ ht
    obtain ⟨_,hp,rfl⟩ := List.mem_map.mp ht
    exact h.close _ _ (planeIn _ hp) hz
  have back : roster D ⊆ span x y z := fun {_} ht =>
    h.spans hx hy hz free ((listed_iff _ _).mp ht)
  rw [← census]
  exact Nat.le_antisymm (Gap.subsetLength (listedOnce D) back) (Gap.subsetLength (spanUnique free) sub)

private theorem outside (s : List (BitVec n)) (lt : s.length < size D) :
    ∃ u, D u ∧ u ∉ s := by
  by_cases e : (roster D).any (fun a => !s.contains a) = true
  · obtain ⟨u,hu,ne⟩ := List.any_eq_true.mp e
    exact ⟨u,(listed_iff _ _).mp hu,by simpa using ne⟩
  have sub : roster D ⊆ s := by
    intro u hu
    by_cases m : u ∈ s
    · exact m
    exact False.elim (e (List.any_eq_true.mpr ⟨u,hu,by simp [m]⟩))
  rw [← census] at lt
  exact False.elim (Nat.not_le.mpr lt (Gap.subsetLength (listedOnce D) sub))

private theorem basis (many : 4 < size D) :
    ∃ a b c, D a ∧ D b ∧ D c ∧ Free a b c := by
  obtain ⟨a,ha,na⟩ := outside [0#n] (Nat.lt_trans (show 1 < 4 by decide) many)
  obtain ⟨b,hb,nb⟩ := outside [0#n,a] (Nat.lt_trans (show 2 < 4 by decide) many)
  obtain ⟨c,hc,nc⟩ := outside (plane a b) many
  simp only [plane,List.mem_cons,List.not_mem_nil,or_false,not_or] at na nb nc
  exact ⟨a,b,c,ha,hb,hc,na,nb.1,nb.2,nc⟩

/-- For arbitrary bit width the calibrated signal selects the top size.
The upper bound is a consequence of the test, not an input to it. -/
theorem classify (idle : D 0#n) (closed : Closed D) (visible : NoDark D f) :
    (Signal D f ↔ size D = 8) ∧ (¬ Signal D f ↔ size D ≤ 4) := by
  have h := calibrated idle closed visible
  have top : Signal D f → size D = 8 := by
    rintro ⟨_,_,_,hx,hy,hz,hit⟩
    exact h.eight hx hy hz ((h.defect_iff hx hy hz).mp hit)
  have above (gt : 4 < size D) : Signal D f := by
    obtain ⟨_,_,_,hx,hy,hz,free⟩ := basis gt
    exact ⟨_,_,_,hx,hy,hz,h.onFree hx hy hz free⟩
  exact ⟨⟨top, fun e => above (by omega)⟩,
    fun missing => Nat.le_of_not_gt (fun gt => missing (above gt)),
    fun small sig => (by have := top sig; omega)⟩

/-- At the operational entry point, the row hypotheses reconstruct the
closed change register. A phase test on this same register selects the
number of distinguishable profiles. -/
theorem selection (law : Complete A D) {u : BitVec n} (hu : A u)
    (rows : ∀ a, A a = true → ∃ R, Row A a R) (visible : NoDark D f) :
    (Signal D f ↔ size A = 7 ∧ size D = 8) ∧ (¬ Signal D f ↔ size A ≤ 3) := by
  obtain ⟨_,chart,_⟩ := recover law hu rows
  have sizeEq := chartSize chart
  have zero : D 0#n := (law _).mpr ⟨_,_,hu,hu,BitVec.xor_self.symm⟩
  obtain ⟨yes,no⟩ := classify zero (chartClosed law chart) visible
  rw [no,yes]
  exact ⟨⟨fun eq => ⟨by omega,eq⟩,And.right⟩,⟨fun _ => by omega,fun _ => by omega⟩⟩

/-- A concrete sign table given by two doublings. Truncation to the
two low bits is the smaller associative control. -/
private def signTwo (x y : BitVec n) : Bool :=
  (x.getLsbD 0 && y.getLsbD 0) ^^ (x.getLsbD 1 && (y.getLsbD 0 ^^ y.getLsbD 1))

def doubling : Signs 3 := fun x y =>
  let a := x.getLsbD 2
  let b := y.getLsbD 2
  (if b then signTwo y x else signTwo x y) ^^
    (a && (b ^^ (y.getLsbD 0 || y.getLsbD 1)))

def allChanges (n : Nat) : Support n := fun _ => true

theorem witness : NoDark (allChanges 3) doubling ∧ Signal (allChanges 3) doubling := by
  have ok : ∀ p r h : Fin 8, BitVec.ofFin (w := 3) h ≠ 0#3 →
      let i : BitVec 3 := BitVec.ofFin p
      let j : BitVec 3 := BitVec.ofFin r
      let k : BitVec 3 := BitVec.ofFin h
      (doubling i j ^^ doubling (i ^^^ k) (j ^^^ k) ^^
        doubling i (j ^^^ k) ^^ doubling (i ^^^ k) j) = true := by decide +kernel
  exact ⟨fun p r h _ _ _ ne => (visible_iff _ _ _ _).mpr (ok p.toFin r.toFin h.toFin ne),
    1,2,4,rfl,rfl,rfl,by decide⟩

theorem smallControl : NoDark (allChanges 2) signTwo ∧ ¬ Signal (allChanges 2) signTwo := by
  have ok : ∀ p r h : Fin 4, BitVec.ofFin (w := 2) h ≠ 0#2 →
      let i : BitVec 2 := BitVec.ofFin p
      let j : BitVec 2 := BitVec.ofFin r
      let k : BitVec 2 := BitVec.ofFin h
      (signTwo i j ^^ signTwo (i ^^^ k) (j ^^^ k) ^^
        signTwo i (j ^^^ k) ^^ signTwo (i ^^^ k) j) = true := by decide +kernel
  have visible : NoDark (allChanges 2) signTwo := fun p r h _ _ _ ne =>
    (visible_iff _ _ _ _).mpr (ok p.toFin r.toFin h.toFin ne)
  exact ⟨visible,(classify rfl (fun _ _ _ _ => rfl) visible).2.mpr (by decide)⟩

/-- A sign convention on just one input leg can fake a raw defect on
an associative example. Both visibility and the calibrated signal survive
this convention change. -/
theorem rawControl :
    ∃ f : Signs 2, NoDark (allChanges 2) f ∧ ¬ Signal (allChanges 2) f ∧
      defect f 1 2 3 = true := by
  let f : Signs 2 := fun x y => signTwo x y ^^ x.getLsbD 0
  have eq (x y : BitVec 2) : calibrate f x y = calibrate signTwo x y := by
    simp [f,calibrate,BitVec.getLsbD,Bool.xor_comm,Bool.xor_left_comm]
  have vis := (calibrate_visible (D := allChanges 2) signTwo).mpr smallControl.1
  rw [show calibrate signTwo = calibrate f from funext fun x => funext fun y => (eq x y).symm] at vis
  refine ⟨f,(calibrate_visible f).mp vis,?_,by rfl⟩
  rintro ⟨a,b,c,ha,hb,hc,hit⟩
  simp only [defect,eq] at hit
  exact smallControl.2 ⟨_,_,_,ha,hb,hc,hit⟩

/-- Keep a reassociation signal in a larger register by ignoring
one coordinate. A rectangle in that direction goes dark. -/
theorem largeControl :
    ∃ f : Signs 4, Signal (allChanges 4) f ∧ ¬ NoDark (allChanges 4) f ∧
      size (allChanges 4) = 16 := by
  let f : Signs 4 := fun a b => doubling (a.truncate 3) (b.truncate 3)
  refine ⟨f,⟨1,2,4,rfl,rfl,rfl,?_⟩,fun vis => ?_,by decide⟩
  · rfl
  exact (show ¬ Visible false false false false by unfold Visible; decide)
    (vis 0 0 8 rfl rfl rfl (by decide))

#print axioms selection
#print axioms defect_invariant
#print axioms witness
#print axioms smallControl
#print axioms rawControl
#print axioms largeControl
end OperationalNetwork.ChangeSpectrum.Phase

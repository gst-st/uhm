import TwoExperiments
set_option autoImplicit false

/-!
Change of resolution for a reconstructed action law. The observer is
given only on visible profiles. Equality of changes determines its
linear part on the spectrum and its value at the missing point.
Strict preservation of the partial domains and a quotient that hides a
whole fibre are then two different, experimentally distinguishable tests.
-/
namespace OperationalNetwork.ChangeSpectrum.Scale

variable {n k l : Nat} {D A : Support n} {E : Support k} {F : Support l}
variable {m a x y u v : BitVec n} {b : BitVec k}
variable {q L : BitVec n → BitVec k} {M : BitVec k → BitVec l}

def Visible (D : Support n) (x : BitVec n) := D x = true ∧ x ≠ 0#n

/-- The label zero is idle. A nonzero label is also the one forbidden input. -/
def Step (D : Support n) (a x y : BitVec n) :=
  D a = true ∧ Visible D x ∧ x ≠ a ∧ y = x ^^^ a

private theorem twice (r s : BitVec n) : r ^^^ s ^^^ s = r := by
  rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

private theorem both (r s t : BitVec n) :
    r ^^^ t ^^^ (s ^^^ t) = r ^^^ s := by
  rw [← show r ^^^ s ^^^ t ^^^ t = r ^^^ s from twice _ _]; ac_rfl

private theorem nz (h : x ≠ a) : x ^^^ a ≠ 0#n :=
  fun e => h (BitVec.xor_eq_zero_iff.mp e)

theorem stepEnd (hd : Closed D) (s : Step D a x y) : Visible D y := by
  rw [s.2.2.2]
  exact ⟨hd _ _ s.2.1.1 s.1, nz s.2.2.1⟩

theorem measured (h : Chart A D m) : Visible D x ↔ A (x ^^^ m) = true := by
  refine ⟨fun p => ((h.2 _).mp p.1).resolve_left p.2, fun p =>
    ⟨(h.2 _).mpr (.inr p), fun e => h.1 ?_⟩⟩
  rwa [e, BitVec.zero_xor] at p

/-- Normalizing by the derived omission preserves the exact input
domain and endpoints of each row. -/
theorem graph_iff (h : Chart A D m) (ha : A a) :
    graph A a m x y ↔ Step D (a ^^^ m) (x ^^^ m) (y ^^^ m) := by
  have label : D (a ^^^ m) := (h.2 _).mpr (.inr (by rwa [twice]))
  have vis : Visible D (x ^^^ m) ↔ A x = true := by rw [measured h, twice]
  have eq : x ^^^ (a ^^^ m) ^^^ m = x ^^^ m ^^^ (a ^^^ m) := by ac_rfl
  constructor
  · rintro ⟨hx,ne,rfl⟩
    exact ⟨label,vis.mpr hx,fun e => ne ((BitVec.xor_left_inj _).mp e),eq⟩
  · rintro ⟨_,hx,ne,he⟩
    exact ⟨vis.mp hx,fun e => ne (e ▸ rfl), (BitVec.xor_left_inj m).mp (he.trans eq.symm)⟩

/-- Compare pairs of actual observations only. In particular the observer
need not encode the missing point and need not separate the inputs. -/
def Compatible (D : Support n) (q : BitVec n → BitVec k) :=
  ∀ r s t w, Visible D r → Visible D s → Visible D t → Visible D w →
    r ^^^ s = t ^^^ w → q r ^^^ q s = q t ^^^ q w

def Linear (D : Support n) (L : BitVec n → BitVec k) :=
  L 0#n = 0#k ∧ ∀ r s, D r = true → D s = true → L (r ^^^ s) = L r ^^^ L s

def Extends (D : Support n) (q L : BitVec n → BitVec k) (b : BitVec k) :=
  Linear D L ∧ ∀ r, Visible D r → q r = L r ^^^ b

/-- Compute the missing reading from three measured readings. -/
def anchor (q : BitVec n → BitVec k) (u v : BitVec n) := q u ^^^ q v ^^^ q (u ^^^ v)

def center (q : BitVec n → BitVec k) (b : BitVec k) (r : BitVec n) :=
  if r = 0#n then 0#k else q r ^^^ b

private theorem triangle (hd : Closed D) (hu : Visible D u) (hv : Visible D v)
    (ne : u ≠ v) : Visible D (u ^^^ v) := ⟨hd _ _ hu.1 hv.1,nz ne⟩

private theorem symmetry (q : BitVec n → BitVec k) (u v : BitVec n) :
    anchor q u v = anchor q v u := by
  unfold anchor
  rw [BitVec.xor_comm (q u),BitVec.xor_comm u]

private theorem pivot (hd : Closed D) (ok : Compatible D q)
    (hu : Visible D u) (hv : Visible D v) (hx : Visible D x)
    (uv : u ≠ v) (ux : u ≠ x) : anchor q u v = anchor q u x := by
  have edge := ok _ _ _ _ hv (triangle hd hu hv uv) hx (triangle hd hu hx ux)
    (by rw [BitVec.xor_comm v, twice, BitVec.xor_comm x, twice])
  unfold anchor
  rw [BitVec.xor_assoc, edge, BitVec.xor_assoc]

theorem sameAnchor (hd : Closed D) (ok : Compatible D q)
    (hu : Visible D u) (hv : Visible D v) (hx : Visible D x) (hy : Visible D y)
    (uv : u ≠ v) (xy : x ≠ y) : anchor q u v = anchor q x y := by
  by_cases e : u = x
  · subst x
    exact pivot hd ok hu hv hy uv xy
  rw [pivot hd ok hu hv hx uv e, symmetry]
  exact pivot hd ok hx hu hy (Ne.symm e) xy

private theorem centered (q : BitVec n → BitVec k) (b : BitVec k) (hx : Visible D x) :
    center q b x = q x ^^^ b := ite_eq_right hx.2

theorem extend (hd : Closed D) (ok : Compatible D q)
    (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v) :
    Extends D q (center q (anchor q u v)) (anchor q u v) := by
  have z : center q (anchor q u v) 0#n = 0#k := ite_eq_left rfl
  refine ⟨⟨z,?_⟩,fun x hx => by rw [centered _ _ hx, twice]⟩
  intro x y hx hy
  by_cases x0 : x = 0#n
  · rw [x0,z,BitVec.zero_xor,BitVec.zero_xor]
  by_cases y0 : y = 0#n
  · rw [y0,z,BitVec.xor_zero,BitVec.xor_zero]
  by_cases xy : x = y
  · rw [xy,BitVec.xor_self,z,BitVec.xor_self]
  have px : Visible D x := ⟨hx,x0⟩
  have py : Visible D y := ⟨hy,y0⟩
  rw [centered _ _ px,centered _ _ py,centered _ _ (triangle hd px py xy),both,
    sameAnchor hd ok hu hv px py uv xy,anchor,BitVec.xor_comm (q (x ^^^ y)),twice]

theorem compatible_iff (hd : Closed D)
    (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v) :
    Compatible D q ↔ ∃ L b, Extends D q L b := by
  constructor
  · intro ok
    exact ⟨_,_,extend hd ok hu hv uv⟩
  · rintro ⟨f,c,lin,h⟩ r s t w hr hs ht hw e
    rw [h r hr,h s hs,h t ht,h w hw,both,both,← lin.2 _ _ hr.1 hs.1,
      ← lin.2 _ _ ht.1 hw.1,e]

theorem unique (hd : Closed D) (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v)
    (e : Extends D q L b) : b = anchor q u v ∧
      ∀ x, D x = true → L x = center q (anchor q u v) x := by
  have eq : b = anchor q u v := by
    rw [anchor,e.2 u hu,e.2 v hv,e.2 _ (triangle hd hu hv uv),both,
      e.1.2 _ _ hu.1 hv.1,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
  refine ⟨eq,fun x hx => ?_⟩
  by_cases zero : x = 0#n
  · rw [zero,e.1.1]; exact (ite_eq_left rfl).symm
  rw [← eq,centered _ _ (show Visible D x from ⟨hx,zero⟩),e.2 x ⟨hx,zero⟩,twice]

/-- End-to-end entry point. A scale test on seven raw records can start
with only two observed exclusions. The chart and the observer's affine
extension are conclusions. -/
theorem fromTwo (law : Complete A D) (seven : size A = 7)
    {R S : Experiment n} (ha : A a) (hx : A x) (ax : a ≠ x)
    (p : Row A a R) (r : Row A x S) (obs : BitVec n → BitVec k) :
    ∃ m, Chart A D m ∧ Predicts R (a ^^^ m) ∧ Predicts S (x ^^^ m) ∧
      (Compatible D (fun z => obs (z ^^^ m)) ↔
       ∃ L b, Extends D (fun z => obs (z ^^^ m)) L b) := by
  obtain ⟨u,c,hp,hr⟩ := twoExperiments law seven ha hx ax p r
  have vis {z} (hz : A z) : Visible D (z ^^^ u) := (measured c).mpr (by rwa [twice])
  exact ⟨u,c,hp,hr,compatible_iff (chartClosed law c) (vis ha) (vis hx)
    (fun e => ax ((BitVec.xor_left_inj u).mp e))⟩

/-- Only reported changes are retained at the coarse scale. -/
def Image (D : Support n) (E : Support k) (L : BitVec n → BitVec k) :=
  ∀ t, E t = true ↔ ∃ x, D x = true ∧ L x = t

/-- The measured coarse spectrum is the exact image of the linear
part. The argument uses only actual pairs of visible observations. -/
theorem actualImage (law : Complete A D) (h : Chart A D m) (e : Extends D q L b)
    {B : Support k} (seen : ∀ t, B t = true ↔ ∃ x, Visible D x ∧ q x = t)
    (coarse : Complete B E) : Image D E L := by
  intro t
  constructor
  · intro ht
    obtain ⟨r,s,hr,hs,rfl⟩ := (coarse _).mp ht
    obtain ⟨x,hx,rfl⟩ := (seen _).mp hr
    obtain ⟨y,hy,rfl⟩ := (seen _).mp hs
    exact ⟨x ^^^ y,chartClosed law h _ _ hx.1 hy.1, by
      rw [e.1.2 _ _ hx.1 hy.1,e.2 x hx,e.2 y hy,both]⟩
  · rintro ⟨d,hd,rfl⟩
    obtain ⟨x,y,hx,hy,rfl⟩ := (law _).mp hd
    have vis {z} (hz : A z) : Visible D (z ^^^ m) := (measured h).mpr (by rwa [twice])
    apply (coarse _).mpr
    refine ⟨_,_,(seen _).mpr ⟨_,vis hx,rfl⟩,(seen _).mpr ⟨_,vis hy,rfl⟩,?_⟩
    rw [e.2 _ (vis hx),e.2 _ (vis hy),both,
      ← e.1.2 _ _ (vis hx).1 (vis hy).1,both]

theorem imageClosed (hd : Closed D) (lin : Linear D L) (im : Image D E L) :
    Closed E := by
  intro t w ht hw
  obtain ⟨x,hx,rfl⟩ := (im _).mp ht
  obtain ⟨y,hy,rfl⟩ := (im _).mp hw
  exact (im _).mpr ⟨_,hd _ _ hx hy,lin.2 _ _ hx hy⟩

def Faithful (D : Support n) (L : BitVec n → BitVec k) :=
  ∀ x, D x = true → L x = 0#k → x = 0#n

def Separates (D : Support n) (q : BitVec n → BitVec k) :=
  ∀ x y, Visible D x → Visible D y → q x = q y → x = y

private theorem reflects (hd : Closed D) (lin : Linear D L) (ok : Faithful D L)
    (hx : D x) (hy : D y) (eq : L x = L y) : x = y :=
  BitVec.xor_eq_zero_iff.mp (ok _ (hd _ _ hx hy) (by rw [lin.2 _ _ hx hy,eq,BitVec.xor_self]))

theorem separates_iff (hd : Closed D) (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v)
    (e : Extends D q L b) : Separates D q ↔ Faithful D L := by
  constructor
  · intro s x hx h0
    by_cases zero : x = 0#n
    · exact zero
    have p : Visible D x := ⟨hx,zero⟩
    have one {z} (hz : Visible D z) (ne : z ≠ x) : x = 0#n := by
      have t := triangle hd hz p ne
      have eq := s z _ hz t (by rw [e.2 _ hz,e.2 _ t,e.1.2 _ _ hz.1 hx,h0,BitVec.xor_zero])
      exact (BitVec.xor_right_inj z).mp (eq.symm.trans BitVec.xor_zero.symm)
    by_cases hit : u = x
    · exact one hv (fun f => uv (hit.trans f.symm))
    exact one hu hit
  · intro f x y hx hy eq
    rw [e.2 _ hx,e.2 _ hy] at eq
    exact reflects hd e.1 f hx.1 hy.1 ((BitVec.xor_left_inj b).mp eq)

/-- Strict transport requires every original step to remain observable.
Even preserving all idle steps already enforces the kernel condition. -/
def Strict (D : Support n) (E : Support k) (L : BitVec n → BitVec k) :=
  ∀ a x y, Step D a x y → Step E (L a) (L x) (L y)

theorem strict_iff (hd : Closed D) (idle : D 0#n) (lin : Linear D L) (im : Image D E L) :
    Strict D E L ↔ Faithful D L := by
  constructor
  · intro s x hx hit
    by_cases eq : x = 0#n
    · exact eq
    exact False.elim ((s 0 x x ⟨idle,⟨hx,eq⟩,eq,BitVec.xor_zero.symm⟩).2.1.2 hit)
  · rintro f a x _ ⟨ha,hx,ne,rfl⟩
    exact ⟨(im _).mpr ⟨_,ha,rfl⟩,
      ⟨(im _).mpr ⟨_,hx.1,rfl⟩,fun z => hx.2 (f _ hx.1 z)⟩,
      fun e => ne (reflects hd lin f hx.1 ha e),lin.2 _ _ hx.1 ha⟩

/-- No linearity hypothesis for the necessity direction. Reading the
idle step fixes zero. Unequal nonzero pairs supply the remaining sums. -/
theorem forced (idle : D 0#n) (hu : Visible D u) (s : Strict D E L) : Linear D L := by
  have p := (s _ _ _ ⟨idle,hu,hu.2,BitVec.xor_zero.symm⟩).2.2.2
  have z : L 0#n = 0#k := (BitVec.xor_right_inj (L u)).mp (p.symm.trans BitVec.xor_zero.symm)
  refine ⟨z,fun x y hx hy => ?_⟩
  by_cases hit : x = 0#n
  · rw [hit,z,BitVec.zero_xor,BitVec.zero_xor]
  by_cases eq : x = y
  · rw [eq,BitVec.xor_self,z,BitVec.xor_self]
  exact (s _ _ _ ⟨hy,⟨hx,hit⟩,eq,rfl⟩).2.2.2

/-- Raw data criterion. No coordinate map is postulated on completed
spectra. Every term in the right-hand test can be read at visible points. -/
theorem strictTest (law : Complete A D) (h : Chart A D m)
    (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v)
    {B : Support k} (seen : ∀ t, B t = true ↔ ∃ x, Visible D x ∧ q x = t)
    (coarse : Complete B E) :
    Strict D E (center q b) ↔ Compatible D q ∧ Separates D q ∧ b = anchor q u v := by
  have hd := chartClosed law h
  have idle := (h.2 _).mpr (.inl rfl)
  constructor
  · intro s
    have e : Extends D q (center q b) b := ⟨forced idle hu s,fun x hx => by rw [centered _ _ hx,twice]⟩
    have im := actualImage law h e seen coarse
    exact ⟨(compatible_iff hd hu hv uv).mpr ⟨_,_,e⟩,
      (separates_iff hd hu hv uv e).mpr ((strict_iff hd idle e.1 im).mp s),
      (unique hd hu hv uv e).1⟩
  · rintro ⟨ok,sep,rfl⟩
    have e := extend hd ok hu hv uv
    exact (strict_iff hd idle e.1 (actualImage law h e seen coarse)).mpr
      ((separates_iff hd hu hv uv e).mp sep)

/-- If two records merge, the would-be missing point becomes an actual
reading. It is the only point that can change the puncture status. -/
theorem origin_iff (e : Extends D q L b) {B : Support k}
    (seen : ∀ t, B t = true ↔ ∃ x, Visible D x ∧ q x = t) :
    B b ≠ true ↔ Faithful D L := by
  constructor
  · intro absent x hx zero
    by_cases hit : x = 0#n
    · exact hit
    have p : Visible D x := ⟨hx,hit⟩
    exact False.elim (absent ((seen _).mpr ⟨_,p,by rw [e.2 x p,zero,BitVec.zero_xor]⟩))
  · intro f hb
    obtain ⟨x,hx,eq⟩ := (seen _).mp hb
    exact hx.2 (f _ hx.1 ((BitVec.xor_left_inj b).mp
      ((e.2 _ hx).symm.trans (eq.trans BitVec.zero_xor.symm))))

theorem imageRecord (e : Extends D q L b) (im : Image D E L)
    {B : Support k} (seen : ∀ t, B t = true ↔ ∃ x, Visible D x ∧ q x = t)
    (t : BitVec k) (ne : t ≠ 0#k) : B (t ^^^ b) = true ↔ E t = true := by
  constructor
  · intro hit
    obtain ⟨x,hx,eq⟩ := (seen _).mp hit
    exact (im _).mpr ⟨_,hx.1,(BitVec.xor_left_inj b).mp ((e.2 _ hx).symm.trans eq)⟩
  · intro ht
    obtain ⟨x,hx,rfl⟩ := (im _).mp ht
    have p : Visible D x := ⟨hx,fun h => ne (h ▸ e.1.1)⟩
    exact (seen _).mpr ⟨_,p,e.2 x p⟩

/-- Removing the whole origin fibre recovers exactly the punctured
image. The projected spectrum here is the full image of changes. -/
def hide (B : Support k) (b : BitVec k) : Support k := fun t => B t && t != b

theorem quotientChart (idle : D 0#n) (e : Extends D q L b) (im : Image D E L)
    {B : Support k} (seen : ∀ t, B t = true ↔ ∃ x, Visible D x ∧ q x = t) :
    Chart (hide B b) E b := by
  refine ⟨by simp [hide],fun t => ?_⟩
  by_cases hit : t = 0#k
  · subst t
    exact ⟨fun _ => .inl rfl,fun _ => (im _).mpr ⟨_,idle,e.1.1⟩⟩
  have ne : t ^^^ b ≠ b :=
    fun eq => hit ((BitVec.xor_left_inj b).mp (eq.trans BitVec.zero_xor.symm))
  simp only [hide,Bool.and_eq_true,bne_iff_ne,hit,false_or]
  exact ⟨fun z => ⟨(imageRecord e im seen t hit).mpr z,ne⟩,
    fun z => (imageRecord e im seen t hit).mp z.1⟩

/-- A punctured spectrum is still measured by differences of its own
surviving records exactly when at least two distinct nonzero labels
remain. A one-bit image loses its sole nonzero difference. -/
theorem remeasure (h : Chart A D m) (hd : Closed D) :
    Complete A D ↔ ∃ r s, Visible D r ∧ Visible D s ∧ r ≠ s := by
  have vis {z} (hz : A z) : Visible D (z ^^^ m) := (measured h).mpr (by rwa [twice])
  constructor
  · intro law
    obtain ⟨x,_,hx,_⟩ := (law _).mp ((h.2 _).mpr (.inl rfl))
    obtain ⟨y,z,hy,hz,eq⟩ := (law _).mp (vis hx).1
    refine ⟨_,_,vis hy,vis hz,fun same => (vis hx).2 ?_⟩
    rw [eq,(BitVec.xor_left_inj m).mp same,BitVec.xor_self]
  · rintro ⟨r,s,hr,hs,ne⟩ t
    constructor
    · intro ht
      have pair {x} (p : Visible D x) (nx : x ≠ t) :
          ∃ a b, A a = true ∧ A b = true ∧ t = a ^^^ b := by
        have q : Visible D (x ^^^ t) := ⟨hd _ _ p.1 ht,nz nx⟩
        exact ⟨_,_,(measured h).mp q,(measured h).mp p,by rw [both,BitVec.xor_comm x,twice]⟩
      by_cases hit : r = t
      · exact pair hs (fun eq => ne (hit.trans eq.symm))
      exact pair hr hit
    · rintro ⟨x,y,hx,hy,rfl⟩
      have e := hd _ _ (vis hx).1 (vis hy).1
      rwa [both] at e

/-- Exact domain rule, including idle. Only the input and output
must avoid the kernel. This deliberately permits a fine action to
become idle. -/
theorem survives (lin : Linear D L) (im : Image D E L) (s : Step D a x y) :
    Step E (L a) (L x) (L y) ↔ L x ≠ 0#k ∧ L y ≠ 0#k := by
  obtain ⟨ha,hx,_,rfl⟩ := s
  rw [lin.2 _ _ hx.1 ha]
  constructor
  · intro t
    exact ⟨t.2.1.2,nz t.2.2.1⟩
  · rintro ⟨i,j⟩
    exact ⟨(im _).mpr ⟨_,ha,rfl⟩,⟨(im _).mpr ⟨_,hx.1,rfl⟩,i⟩,
      fun e => j (BitVec.xor_eq_zero_iff.mpr e),rfl⟩

/-- Lifting works for every already chosen representative of the
input and label. Consecutive steps can share a real intermediate point. -/
theorem liftAt (hd : Closed D) (lin : Linear D L) (ha : D a) (hx : D x)
    {w : BitVec k} (s : Step E (L a) (L x) w) : ∃ y, Step D a x y ∧ D y = true ∧ L y = w := by
  have vx : Visible D x := ⟨hx,fun e => s.2.1.2 (e ▸ lin.1)⟩
  exact ⟨_,⟨ha,vx,fun e => s.2.2.1 (congrArg L e),rfl⟩,hd _ _ hx ha,
    (lin.2 _ _ hx ha).trans s.2.2.2.symm⟩

theorem quotientStep (hd : Closed D) (lin : Linear D L) (im : Image D E L)
    (t r s : BitVec k) :
    Step E t r s ↔ ∃ a x y, Step D a x y ∧ L a = t ∧ L x = r ∧ L y = s ∧ r ≠ 0#k ∧ s ≠ 0#k := by
  constructor
  · intro h
    obtain ⟨a,ha,rfl⟩ := (im _).mp h.1
    obtain ⟨x,hx,rfl⟩ := (im _).mp h.2.1.1
    obtain ⟨y,hy,_,e⟩ := liftAt hd lin ha hx h
    exact ⟨_,_,_,hy,rfl,rfl,e,h.2.1.2,(stepEnd (imageClosed hd lin im) h).2⟩
  · rintro ⟨_,_,_,fine,rfl,rfl,rfl,p⟩
    exact (survives lin im fine).mpr p

theorem compose (lin : Linear D L) (im : Image D E L) (lin' : Linear E M)
    (im' : Image E F M) : Linear D (M ∘ L) ∧ Image D F (M ∘ L) := by
  refine ⟨⟨by simp only [Function.comp_apply,lin.1,lin'.1],?_⟩,?_⟩
  · intro x y hx hy
    simp only [Function.comp_apply,lin.2 _ _ hx hy]
    exact lin'.2 _ _ ((im _).mpr ⟨_,hx,rfl⟩) ((im _).mpr ⟨_,hy,rfl⟩)
  · intro t
    constructor
    · intro ht
      obtain ⟨w,hw,rfl⟩ := (im' _).mp ht
      obtain ⟨x,hx,rfl⟩ := (im _).mp hw
      exact ⟨_,hx,rfl⟩
    · rintro ⟨x,hx,rfl⟩
      exact (im' _).mpr ⟨_,(im _).mpr ⟨_,hx,rfl⟩,rfl⟩

/-- A path hidden on an earlier level cannot reappear as a visible
step later. Filtering at each level equals a single final filter. -/
theorem staged (lin : Linear D L) (im : Image D E L) (lin' : Linear E M)
    (im' : Image E F M) (s : Step D a x y) :
    Step F (M (L a)) (M (L x)) (M (L y)) ↔
    Step E (L a) (L x) (L y) ∧ M (L x) ≠ 0#l ∧ M (L y) ≠ 0#l := by
  obtain ⟨f,g⟩ := compose lin im lin' im'
  constructor
  · intro last
    have p := (survives f g s).mp last
    refine ⟨(survives lin im s).mpr ⟨?_,?_⟩,p⟩
    · intro e; exact p.1 ((congrArg M e).trans lin'.1)
    · intro e; exact p.2 ((congrArg M e).trans lin'.1)
  · rintro ⟨middle,p⟩
    exact (survives lin' im' middle).mpr p

theorem strictComposition (hd : Closed D) (idle : D 0#n) (lin : Linear D L)
    (im : Image D E L) (lin' : Linear E M) (im' : Image E F M) :
    Strict D F (M ∘ L) ↔ Strict D E L ∧ Strict E F M := by
  obtain ⟨f,g⟩ := compose lin im lin' im'
  have he := imageClosed hd lin im
  have ez : E 0#k := (im _).mpr ⟨_,idle,lin.1⟩
  rw [strict_iff hd idle f g, strict_iff hd idle lin im, strict_iff he ez lin' im']
  constructor
  · intro p
    refine ⟨fun x hx e => p _ hx ((congrArg M e).trans lin'.1),?_⟩
    intro u hu zero
    obtain ⟨x,hx,rfl⟩ := (im _).mp hu
    exact (congrArg L (p _ hx zero)).trans lin.1
  · rintro ⟨p,r⟩ x hx zero
    exact p _ hx (r _ ((im _).mpr ⟨_,hx,rfl⟩) zero)

/-- Seven visible inputs to three. The nonzero input 4 shares the
origin reading. Input 5 is valid for label 1 but its output is hidden.
The step from 2 to 3 remains visible. -/
def full (n : Nat) : Support n := fun _ => true
def dropHigh (x : BitVec 3) : BitVec 2 := x.truncate 2

theorem projection :
    Linear (full 3) dropHigh ∧ Image (full 3) (full 2) dropHigh ∧
    ¬ Strict (full 3) (full 2) dropHigh ∧
    Step (full 3) 1 5 4 ∧ ¬ Step (full 2) (dropHigh 1) (dropHigh 5) (dropHigh 4) ∧
    Step (full 2) (dropHigh 1) (dropHigh 2) (dropHigh 3) ∧
    Step (full 2) (dropHigh 4) (dropHigh 2) (dropHigh 6) := by
  have add : ∀ x y, dropHigh (x ^^^ y) = dropHigh x ^^^ dropHigh y := by decide
  have onto : ∀ t : BitVec 2, dropHigh (t.zeroExtend 3) = t := by decide
  refine ⟨⟨rfl,fun x y _ _ => add x y⟩, fun t => ⟨fun _ => ⟨_,rfl,onto t⟩,fun _ => rfl⟩,
    fun s => (s 1 5 4 ?_).2.2.1 rfl,?_,fun s => s.2.2.1 rfl,?_,?_⟩ <;>
    unfold Step Visible full <;> decide

/-- Even a bijection of all seven sites that fixes zero need not
transport the partial law. The equal changes 1+4 and 3+6 separate. -/
def swap12 (x : BitVec 3) := if x = 1 then 2 else if x = 2 then 1 else x

theorem relabelling : swap12 0 = 0 ∧ (∀ x, swap12 (swap12 x) = x) ∧
    ¬ Compatible (full 3) swap12 := by
  refine ⟨rfl,by decide,fun ok => ?_⟩
  have e := ok 1 4 3 6 ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ rfl
  exact (by decide : swap12 1 ^^^ swap12 4 ≠ swap12 3 ^^^ swap12 6) e


/-! At seven profiles even the resolution test needs only two rows.
Their two directions span a four-point subgroup. Every remaining pair
either meets that subgroup or has its difference in it. -/

def Uniform (D : Support n) (q : BitVec n → BitVec k) (d : BitVec n) :=
  ∀ r s t w, Step D d r s → Step D d t w → q r ^^^ q s = q t ^^^ q w

private def Good (D : Support n) (L : BitVec n → BitVec k) (d : BitVec n) :=
  D d = true ∧ ∀ r, D r = true → L (r ^^^ d) = L r ^^^ L d

private theorem plus (hd : Closed D) (hu : Good D L u) (hv : Good D L v) :
    Good D L (u ^^^ v) := by
  refine ⟨hd _ _ hu.1 hv.1,fun r hr => ?_⟩
  rw [← BitVec.xor_assoc,hv.2 _ (hd _ _ hr hu.1), hu.2 _ hr,hv.2 _ hu.1,BitVec.xor_assoc]

private theorem uniformGood (hd : Closed D) (hu : Visible D u) (hv : Visible D v)
    (uv : u ≠ v) (p : Uniform D q u) : Good D (center q (anchor q u v)) u := by
  refine ⟨hu.1, fun r hr => ?_⟩
  have z : center q (anchor q u v) 0#n = 0#k := ite_eq_left rfl
  by_cases hit : r = 0#n
  · rw [hit,z,BitVec.zero_xor,BitVec.zero_xor]
  by_cases eq : r = u
  · rw [eq,BitVec.xor_self,z,BitVec.xor_self]
  have h : Visible D r := ⟨hr,hit⟩
  have same := p _ _ _ _ ⟨hu.1,h,eq,rfl⟩ ⟨hu.1,hv,uv.symm,rfl⟩
  have calcAnchor : anchor q u v = anchor q r u := by
    rw [anchor,anchor,BitVec.xor_comm (q r) (q u),BitVec.xor_comm u v,
      BitVec.xor_assoc,BitVec.xor_assoc (q u) (q r),same]
  rw [centered _ _ (triangle hd h hu eq),centered _ _ h,centered _ _ hu,both,
    calcAnchor,anchor,BitVec.xor_comm (q (r ^^^ u)),twice]

private theorem doubles (hd : Closed D) (count : size D = 8)
    (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v) (z : L 0#n = 0#k)
    (p : Good D L u) (r : Good D L v) : Linear D L := by
  have u0 : u ≠ u ^^^ v :=
    fun e => hv.2 ((BitVec.xor_right_inj u).mp (e.symm.trans BitVec.xor_zero.symm))
  have v0 : v ≠ u ^^^ v :=
    fun e => hu.2 ((BitVec.xor_left_inj v).mp (e.symm.trans BitVec.zero_xor.symm))
  let H := [0#n,u,v,u ^^^ v]
  have nd : H.Nodup := by
    simp only [H,List.nodup_cons,List.mem_cons,List.not_mem_nil,or_false,not_or]
    exact ⟨⟨hu.2.symm,hv.2.symm,(nz uv).symm⟩,⟨uv,u0⟩,v0,id,List.nodup_nil⟩
  have good (w) (hw : w ∈ H) : Good D L w := by
    simp only [H,List.mem_cons,List.not_mem_nil,or_false] at hw
    rcases hw with rfl | rfl | rfl | rfl
    · exact ⟨by simpa using hd u u hu.1 hu.1,fun _ _ => by rw [BitVec.xor_zero,z,BitVec.xor_zero]⟩
    · exact p
    · exact r
    · exact plus hd p r
  refine ⟨z,fun x y hx hy => ?_⟩
  by_cases eq : L (x ^^^ y) = L x ^^^ L y
  · exact eq
  exfalso
  have gx : ¬ Good D L x := fun h => eq (by rw [BitVec.xor_comm x,h.2 _ hy,BitVec.xor_comm])
  have gy : ¬ Good D L y := fun h => eq (h.2 _ hx)
  have gxy : ¬ Good D L (x ^^^ y) := by
    intro h
    apply eq
    have v := h.2 y hy
    rw [BitVec.xor_comm y,twice,BitVec.xor_comm (L y)] at v
    rw [v,twice]
  let K := H.map (x ^^^ ·)
  have sep (s) (hs : s ∈ H) (t) (ht : t ∈ K) : s ≠ t := by
    obtain ⟨w,hw,rfl⟩ := List.mem_map.mp ht
    rintro rfl
    apply gx
    have g := plus hd (good _ hs) (good _ hw)
    rwa [twice] at g
  have ny : y ∉ K := by
    intro h
    obtain ⟨w,hw,rfl⟩ := List.mem_map.mp h
    apply gxy
    rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
    exact good _ hw
  have no : y ∉ H ++ K := fun h => (List.mem_append.mp h).elim (fun t => gy (good _ t)) ny
  have nk : K.Nodup := nd.map _ (fun _ _ ne e => ne ((BitVec.xor_right_inj x).mp e))
  have distinct := List.nodup_cons.mpr ⟨no,List.nodup_append.mpr ⟨nd,nk,sep⟩⟩
  have sub : y :: (H ++ K) ⊆ roster D := by
    intro t ht
    apply (listed_iff _ _).mpr
    rcases List.mem_cons.mp ht with rfl | h
    · exact hy
    rcases List.mem_append.mp h with h | h
    · exact (good _ h).1
    obtain ⟨w,hw,rfl⟩ := List.mem_map.mp h
    exact hd _ _ hx (good _ hw).1
  have absurd := Gap.subsetLength distinct sub
  rw [census,count] at absurd
  exact (by decide : ¬ 9 ≤ 8) absurd

theorem twoDirections (hd : Closed D) (count : size D = 8)
    (hu : Visible D u) (hv : Visible D v) (uv : u ≠ v) :
    Compatible D q ↔ Uniform D q u ∧ Uniform D q v := by
  constructor
  · intro ok
    have all (d) : Uniform D q d := by
      intro r s t w rs tw
      exact ok _ _ _ _ rs.2.1 (stepEnd hd rs) tw.2.1 (stepEnd hd tw)
        (by rw [rs.2.2.2,tw.2.2.2,← BitVec.xor_assoc,BitVec.xor_self,
          ← BitVec.xor_assoc,BitVec.xor_self])
    exact ⟨all _,all _⟩
  · rintro ⟨p,r⟩
    have f := uniformGood hd hu hv uv p
    have g := uniformGood hd hv hu uv.symm r
    rw [symmetry] at g
    have lin := doubles (L := center q (anchor q u v)) hd count hu hv uv (ite_eq_left rfl) f g
    exact (compatible_iff hd hu hv uv).mpr ⟨_,_,lin,fun _ hx => by rw [centered _ _ hx,twice]⟩

def OnRow (obs : BitVec n → BitVec k) (R : Experiment n) :=
  ∀ r s t w, R r s → R t w → obs r ^^^ obs s = obs t ^^^ obs w

private theorem rowTest (h : Chart A D m) (ha : A a) {R : Experiment n} (p : Row A a R)
    (e : Predicts R (a ^^^ m)) (obs : BitVec n → BitVec k) :
    Uniform D (fun z => obs (z ^^^ m)) (a ^^^ m) ↔ OnRow obs R := by
  have edge (r s) : R r s ↔ Step D (a ^^^ m) (r ^^^ m) (s ^^^ m) := by
    rw [← graph_iff h ha]
    refine ⟨fun t => ⟨(p.ends t).1,(p.ends t).2.1,e t⟩,?_⟩
    rintro ⟨hr,nr,rfl⟩
    obtain ⟨y,hy⟩ := p.total _ hr nr
    rwa [← e hy]
  constructor
  · intro f r s t w rs tw
    simpa only [twice] using f _ _ _ _ ((edge _ _).mp rs) ((edge _ _).mp tw)
  · intro f r s t w rs tw
    exact f _ _ _ _ ((edge _ _).mpr (by rwa [twice,twice])) ((edge _ _).mpr (by rwa [twice,twice]))

/-- Two recorded rows suffice to decide compatibility on the full
seven-profile chart, even for observations that merge sites. There is no
requirement to realize the other five rows as physical experiments. -/
theorem twoRowCriterion (law : Complete A D) (seven : size A = 7)
    {R S : Experiment n} (ha : A a) (hx : A x) (ax : a ≠ x)
    (p : Row A a R) (r : Row A x S) (obs : BitVec n → BitVec k) :
    ∃ m, Chart A D m ∧ Predicts R (a ^^^ m) ∧ Predicts S (x ^^^ m) ∧
      (OnRow obs R ∧ OnRow obs S ↔
       ∃ L b, Extends D (fun z => obs (z ^^^ m)) L b) := by
  obtain ⟨u,c,hp,hr,test⟩ := fromTwo law seven ha hx ax p r obs
  have vis {z} (hz : A z) : Visible D (z ^^^ u) := (measured c).mpr (by rwa [twice])
  have count : size D = 8 := (chartSize c).trans (by rw [seven])
  refine ⟨u,c,hp,hr,?_⟩
  rw [← test,twoDirections (chartClosed law c) count (vis ha) (vis hx)
    (fun e => ax ((BitVec.xor_left_inj _).mp e)),rowTest c ha p hp,rowTest c hx r hr]

private theorem direction {d : BitVec n} {c : BitVec k}
    (h : ∀ x, q (x ^^^ d) = q x ^^^ c) : Uniform D q d := by
  rintro r _ t _ ⟨_,_,_,rfl⟩ ⟨_,_,_,rfl⟩
  rw [h,h,← BitVec.xor_assoc,BitVec.xor_self,← BitVec.xor_assoc,BitVec.xor_self]

/-- A single direction does not suffice even for a bijective observer. -/
theorem oneDirectionFails : Uniform (full 3) swap12 3 ∧ ¬ Compatible (full 3) swap12 :=
  ⟨direction (c := 3) (by decide),relabelling.2.2⟩

/-- On fifteen sites an observer can be constant on each coset of the
two measured directions and still violate the test on another row. -/
def jointBit (x : BitVec 4) : BitVec 1 :=
  if x.getLsbD 2 && x.getLsbD 3 then 1 else 0

theorem twoDirectionsCanFail :
    Uniform (full 4) jointBit 1 ∧ Uniform (full 4) jointBit 2 ∧
    ¬ Compatible (full 4) jointBit := by
  refine ⟨direction (c := 0) (by decide),direction (c := 0) (by decide),fun ok => ?_⟩
  have e := ok 1 9 4 12 ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ ⟨rfl,by decide⟩ rfl
  exact (by decide : jointBit 1 ^^^ jointBit 9 ≠ jointBit 4 ^^^ jointBit 12) e

end OperationalNetwork.ChangeSpectrum.Scale

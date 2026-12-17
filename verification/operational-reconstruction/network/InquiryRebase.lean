import InquiryCoupling
set_option autoImplicit false

/-! Changing the base state reverses selected cuts. Work with the
survey's actual ports and the very same executable words in both
charts. No assumption of a full Boolean cube is needed. -/
namespace OperationalNetwork.Inquiry.Rebase
open Cuts
variable {X A B V : Type} (s : Survey X A) (y : X)

def atBase : Survey X A := {s with base := y}
def orient (y : X) (f : X → Bool) (x : X) := f x ^^ f y
def shifted (x : X) (i : s.Port) := s.code x i ^^ s.code y i

private theorem undo (z : X) (f : X → Bool) (norm : f z = false) :
    orient z (orient y f) = f := by
  funext x
  simp only [orient,norm,Bool.false_xor,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

theorem cut_shift (x : X) (a : A) :
    (atBase s y).cut x a = orient y (s.cut x a) := by
  funext z
  change (s.closer x a z ^^ s.closer x a y) =
    ((s.closer x a z ^^ s.closer x a s.base) ^^ (s.closer x a y ^^ s.closer x a s.base))
  generalize s.closer x a z = p
  generalize s.closer x a y = q
  generalize s.closer x a s.base = b
  cases p <;> cases q <;> cases b <;> rfl

theorem cut_iff (x z : X) (a b : A) :
    (atBase s y).cut x a = (atBase s y).cut z b ↔ s.cut x a = s.cut z b := by
  rw [cut_shift,cut_shift]
  constructor
  · intro h
    have e := congrArg (orient s.base) h
    rwa [undo y s.base (s.cut x a) (Bool.xor_self _),
      undo y s.base (s.cut z b) (Bool.xor_self _)] at e
  exact congrArg (orient y)

/-- The list of tests is transported with all occurrence multiplicities. -/
theorem tests : (atBase s y).tests = s.tests.map (orient y) := by
  unfold Survey.tests
  rw [List.map_flatMap]
  apply congrArg (fun g : X → List (X → Bool) => s.points.flatMap g)
  funext x
  rw [List.map_map]
  exact List.map_congr_left fun a _ => cut_shift s y x a

def port (i : s.Port) : (atBase s y).Port :=
  ⟨orient y i.val,by rw [tests]; exact List.mem_map_of_mem i.property⟩

theorem code_port (x : X) (i : s.Port) :
    (atBase s y).code x (port s y i) = shifted s y x i := rfl

theorem restore (i : s.Port) : port (atBase s y) s.base (port s y i) = i :=
  Subtype.ext (undo y s.base i.val (s.at_base i))

theorem injective : Function.Injective (port s y) := by
  intro i j eq
  have e := congrArg (port (atBase s y) s.base) eq
  rwa [restore,restore] at e

theorem surjective (j : (atBase s y).Port) : ∃ i, port s y i = j :=
  ⟨port (atBase s y) s.base j,restore (atBase s y) s.base j⟩

theorem only_iff (x z : X) (i : s.Port) :
    (atBase s y).Only x z (port s y i) ↔ s.Only x z i := by
  simp only [Survey.Only,code_port,shifted,ne_eq,Bool.xor_left_inj]
  constructor
  · rintro ⟨diff,rest⟩
    refine ⟨diff,fun j ne => ?_⟩
    exact Bool.xor_left_inj.mp (rest (port s y j) ((injective s y).ne ne))
  rintro ⟨diff,rest⟩
  refine ⟨diff,fun p ne => ?_⟩
  obtain ⟨j,rfl⟩ := surjective s y p
  exact Bool.xor_left_inj.mpr (rest j (fun e => ne (congrArg (port s y) e)))

theorem thin_iff : (atBase s y).Thin ↔ s.Thin := by
  constructor
  · intro thin x a live
    obtain ⟨p,h⟩ := thin x a live
    obtain ⟨i,rfl⟩ := surjective s y p
    exact ⟨i,(only_iff s y _ _ _).mp h⟩
  intro thin x a live
  obtain ⟨i,h⟩ := thin x a live
  exact ⟨port s y i,(only_iff s y _ _ _).mpr h⟩

theorem exposed_iff : (atBase s y).Exposed ↔ s.Exposed := by
  constructor
  · intro ex x i
    obtain ⟨a,diff⟩ := ex x (port s y i)
    exact ⟨a,fun eq => diff (Bool.xor_left_inj.mpr eq)⟩
  intro ex x p
  obtain ⟨i,rfl⟩ := surjective s y p
  obtain ⟨a,diff⟩ := ex x i
  exact ⟨a,fun eq => diff (Bool.xor_left_inj.mp eq)⟩

private theorem fill_shift (full : s.Full) (v : s.Port → Bool) :
    ∃ x, shifted s y x = v := by
  obtain ⟨x,eq⟩ := full fun i => v i ^^ s.code y i
  exact ⟨x,funext fun i => by
    simp only [shifted,eq,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]⟩

private theorem fill (full : s.Full) : (atBase s y).Full := by
  intro v
  obtain ⟨x,eq⟩ := fill_shift s y full (v ∘ port s y)
  refine ⟨x,funext fun p => ?_⟩
  obtain ⟨i,rfl⟩ := surjective s y p
  exact congrFun eq i

theorem full_iff : (atBase s y).Full ↔ s.Full :=
  ⟨fill (atBase s y) s.base,fill s y⟩

/-! An exchange with sign true complements both transferred bits. All
other positions stay unchanged. For coincident endpoints this convention
complements the single bit once. -/

def exchange [DecidableEq V] (i j : V) (r : Bool) (v : V → Bool) (k : V) :=
  if k = i then v j ^^ r else if k = j then v i ^^ r else v k

theorem plain [DecidableEq V] (i j : V) :
    exchange i j false = Routes.permute [(i,j)] := by
  funext v k
  change exchange i j false v k = v (Routes.swap i j k)
  unfold exchange Routes.swap
  split <;> first | exact Bool.xor_false _ | split <;> simp

variable (op : B → X → X)

def Signed (i j : s.Port) (r : Bool) (w : List B) :=
  Access.realizes s op (exchange i j r) w

def SignedLink (i j : s.Port) := ∃ r w, Signed s op i j r w

variable {s op} {i j : s.Port} {r t : Bool} {w : List B}

theorem Signed.unique (h : Signed s op i j r w) (g : Signed s op i j t w) : r = t := by
  have eq := congrFun ((h s.base).symm.trans (g s.base)) i
  simpa only [exchange,↓reduceIte,Bool.xor_right_inj] using eq

private theorem change_left (x r u v : Bool) :
    ((x ^^ r) ^^ u) = ((x ^^ v) ^^ (r ^^ (u ^^ v))) := by
  cases x <;> cases r <;> cases u <;> cases v <;> rfl

private theorem change_right (x r u v : Bool) :
    ((x ^^ r) ^^ v) = ((x ^^ u) ^^ (r ^^ (u ^^ v))) := by
  rw [Bool.xor_comm u v]
  exact change_left _ _ _ _

theorem Signed.transfer (h : Signed s op i j r w) :
    Signed (atBase s y) op (port s y i) (port s y j) (r ^^ (s.code y i ^^ s.code y j)) w := by
  intro x
  funext p
  obtain ⟨k,rfl⟩ := surjective s y p
  rw [code_port,shifted,h x]
  by_cases hi : k = i
  · subst k
    simp only [exchange,↓reduceIte,code_port,shifted]
    exact change_left _ _ _ _
  have ni := (injective s y).ne hi
  by_cases hj : k = j
  · subst k
    simp only [exchange,ni,hi,↓reduceIte,code_port,shifted]
    exact change_right _ _ _ _
  have nj := (injective s y).ne hj
  simp only [exchange,ni,nj,hi,hj,↓reduceIte,code_port,shifted]

theorem signed_iff :
    Signed (atBase s y) op (port s y i) (port s y j) r w ↔
      Signed s op i j (r ^^ (s.code y i ^^ s.code y j)) w := by
  constructor
  · intro h
    have back := h.transfer s.base
    rw [restore,restore,code_port,code_port,shifted,shifted,s.at_base,s.at_base,
      Bool.false_xor,Bool.false_xor] at back
    exact back
  intro h
  have back := h.transfer y
  rw [Bool.xor_assoc r,Bool.xor_self,Bool.xor_false] at back
  exact back

theorem Signed.pure_iff (h : Signed s op i j r w) :
    Access.realizes (atBase s y) op (Routes.permute [(port s y i,port s y j)]) w ↔
    r = (s.code y i ^^ s.code y j) := by
  rw [← plain]
  change Signed (atBase s y) op _ _ false w ↔ _
  rw [signed_iff,Bool.false_xor]
  exact ⟨h.unique,fun e => e ▸ h⟩

/-- Purity of a given word survives precisely on equal shifts. This
statement does not preclude a different word exchanging the same pair. -/
theorem pure_iff (h : Access.realizes s op (Routes.permute [(i,j)]) w) :
    Access.realizes (atBase s y) op (Routes.permute [(port s y i,port s y j)]) w ↔
    s.code y i = s.code y j := by
  rw [← plain] at h
  have old : Signed s op i j false w := h
  rw [old.pure_iff]
  cases s.code y i <;> cases s.code y j <;> decide

/-- A signed exchange fixes a state precisely when its two measured
bits differ by the sign. The reverse implication uses faithful coding. -/
theorem Signed.fixed_iff (h : Signed s op i j r w) :
    run op w y = y ↔ r = (s.code y i ^^ s.code y j) := by
  constructor
  · intro fixed
    have eq := congrFun (h y) i
    rw [fixed] at eq
    simp only [exchange,↓reduceIte] at eq
    rw [eq]
    cases s.code y j <;> cases r <;> rfl
  intro sign
  have plainWord := (h.pure_iff y).mpr sign
  apply (atBase s y).faithful
  rw [plainWord y]
  funext k
  change (atBase s y).code y (Routes.swap (port s y i) (port s y j) k) = _
  exact ((atBase s y).at_base _).trans ((atBase s y).at_base k).symm

theorem signed_link_iff :
    SignedLink (atBase s y) op (port s y i) (port s y j) ↔ SignedLink s op i j := by
  constructor
  · rintro ⟨a,u,h⟩
    exact ⟨_,u,(signed_iff y).mp h⟩
  rintro ⟨a,u,h⟩
  exact ⟨_,u,h.transfer y⟩

/-- The graph seen as pure exchanges at any prescribed origin. -/
theorem link_iff :
    Coupling.Link (atBase s y) op (port s y i) (port s y j) ↔
      ∃ u, Signed s op i j (s.code y i ^^ s.code y j) u := by
  unfold Coupling.Link Access.Available
  rw [← plain]
  change (∃ u, Signed (atBase s y) op (port s y i) (port s y j) false u) ↔ _
  simp only [signed_iff,Bool.false_xor]

variable {y}

/-- All signed words must become pure, retaining their original
commands. Merely finding one pure word per unordered pair is weaker. -/
def Calibrates (s : Survey X A) (op : B → X → X) (y : X) :=
  ∀ i j r w, Signed s op i j r w →
    Access.realizes (atBase s y) op (Routes.permute [(port s y i,port s y j)]) w

theorem calibrates_iff :
    Calibrates s op y ↔ ∀ i j r w, Signed s op i j r w → run op w y = y := by
  constructor
  · intro calibrated i j r w h
    exact (h.fixed_iff y).mpr ((h.pure_iff y).mp (calibrated i j r w h))
  intro fixed i j r w h
  exact (h.pure_iff y).mpr ((h.fixed_iff y).mp (fixed i j r w h))

/-- A common fixed point for the executable alphabet suffices. The
survey commands used to measure the cuts need not fix that point. -/
theorem calibration (s : Survey X A) (fixed : ∀ a, op a y = y) : Calibrates s op y := by
  have all (u : List B) : run op u y = y := by
    induction u with
    | nil => rfl
    | cons a u ih => rw [run,fixed,ih]
  exact calibrates_iff.mpr fun _ _ _ u _ => all u

/-- The survey alphabet itself permits descent to every state. Requiring
that entire alphabet to fix the origin would leave a singleton space. -/
theorem survey_fixed_iff (s : Survey X A) (y : X) :
    (∀ a, s.step a y = y) ↔ ∀ x : X, x = y := by
  constructor
  · intro fixed x
    apply (s.zero x y).mp
    by_cases zero : s.d x y = 0
    · exact zero
    obtain ⟨a,less⟩ := s.descent y x (fun eq => zero ((s.zero x y).mpr eq.symm))
    rw [fixed] at less
    exact False.elim (Nat.lt_irrefl _ less)
  exact fun one _ => one _

theorem Calibrates.sign (h : Calibrates s op y) (g : Signed s op i j r w) :
    r = (s.code y i ^^ s.code y j) := (g.pure_iff y).mp (h i j r w g)

theorem Calibrates.links (h : Calibrates s op y) (i j : s.Port) :
    Coupling.Link (atBase s y) op (port s y i) (port s y j) ↔ SignedLink s op i j := by
  rw [link_iff]
  constructor
  · rintro ⟨u,g⟩
    exact ⟨_,u,g⟩
  rintro ⟨a,u,g⟩
  exact ⟨u,h.sign g ▸ g⟩

/-- Any two words for this pair must agree in sign if one calibration
is to make both pure. -/
theorem conflict (positive : Coupling.Link s op i j)
    (negative : Access.Available s op (exchange i j true)) : ¬ ∃ z, Calibrates s op z := by
  rintro ⟨z,h⟩
  obtain ⟨u,pos⟩ := positive
  obtain ⟨v,neg⟩ := negative
  rw [← plain] at pos
  have a : Signed s op i j false u := pos
  have b : Signed s op i j true v := neg
  exact Bool.false_ne_true ((h.sign a).trans (h.sign b).symm)

private theorem rectangle (a b c d : Bool) :
    (a ^^ b) = (c ^^ d) ↔ (a ^^ c) = (b ^^ d) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- Among actual survey states, the remaining freedom is a common
reversal on each connected component. Nothing asserts that every
componentwise reversal is represented by a state of a partial code. -/
theorem Calibrates.relative_iff (h : Calibrates s op y) (z : X) :
    Calibrates s op z ↔
      ∀ i j, Routes.Reach (SignedLink s op) i j → shifted s y z i = shifted s y z j := by
  constructor
  · intro other i j path
    induction path with
    | refl => rfl
    | edge link =>
      obtain ⟨a,u,g⟩ := link
      exact (rectangle _ _ _ _).mp ((other.sign g).symm.trans (h.sign g))
    | symm _ ih => exact ih.symm
    | trans _ _ ih ik => exact ih.trans ik
  intro constant i j r w g
  have eq := constant i j (.edge ⟨r,w,g⟩)
  apply (g.pure_iff z).mpr
  exact (h.sign g).trans ((rectangle _ _ _ _).mpr eq).symm

/-- With a full code every assignment of one reversal per component
is realized by a calibrated base state. -/
theorem Calibrates.shifts (h : Calibrates s op y) (full : s.Full) (v : s.Port → Bool) :
    (∃ z, Calibrates s op z ∧ shifted s y z = v) ↔
      ∀ i j, Routes.Reach (SignedLink s op) i j → v i = v j := by
  constructor
  · rintro ⟨z,other,rfl⟩
    exact (h.relative_iff z).mp other
  intro constant
  obtain ⟨z,eq⟩ := fill_shift s y full v
  exact ⟨z,(h.relative_iff z).mpr (by rw [eq]; exact constant),eq⟩

#print axioms undo
#print axioms cut_shift
#print axioms cut_iff
#print axioms tests
#print axioms code_port
#print axioms restore
#print axioms injective
#print axioms surjective
#print axioms only_iff
#print axioms thin_iff
#print axioms exposed_iff
#print axioms fill_shift
#print axioms fill
#print axioms full_iff
#print axioms plain
#print axioms Signed.unique
#print axioms change_left
#print axioms change_right
#print axioms Signed.transfer
#print axioms signed_iff
#print axioms Signed.pure_iff
#print axioms pure_iff
#print axioms Signed.fixed_iff
#print axioms signed_link_iff
#print axioms link_iff
#print axioms calibrates_iff
#print axioms calibration
#print axioms survey_fixed_iff
#print axioms Calibrates.sign
#print axioms Calibrates.links
#print axioms conflict
#print axioms rectangle
#print axioms Calibrates.relative_iff
#print axioms Calibrates.shifts
end OperationalNetwork.Inquiry.Rebase

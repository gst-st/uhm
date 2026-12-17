import ActicaCovariance
set_option autoImplicit false

/-! Distinguish a symmetry of possible outcomes from one of actual
operations. The new parameter changes evaluation, not naming. -/
namespace UHM.Selective
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open Threshold Point FirstSource Covariance

section Reading
variable {X O : Type} (m : X → X → X) (A : X → X) (test : X → X → O)

theorem detect (allow : X → X → X → Prop)
    (valid : ∀ x y, allow x y (m x y))
    (transport : ∀ x y z, allow x y z → allow (A x) (A y) (A z))
    (separate : ∀ x y u v, allow x y u → allow x y v → test y u = test y v → u = v)
    (invariant : ∀ y z, test (A y) (A z) = test y z) :
    Respects m A ↔ ∀ x y, test (A y) (m (A x) (A y)) = test y (m x y) := by
  constructor
  · intro h x y
    rw [← h x y,invariant]
  intro h x y
  exact separate _ _ _ _ (transport _ _ _ (valid x y)) (valid _ _)
    ((invariant _ _).trans (h x y).symm)

theorem refusal (inj : Function.Injective A) (two : ∀ x y, m x y = y ∨ m x y = A y) :
    Respects m A ↔ ∀ x y, (m (A x) (A y) = A y ↔ m x y = y) := by
  constructor
  · intro h x y
    rw [← h x y]
    exact ⟨fun e => inj e,congrArg A⟩
  intro h x y
  rcases two x y with e | e
  · exact (congrArg A e).trans ((h _ _).mpr e).symm
  rcases two (A x) (A y) with f|f
  · exact (congrArg A ((h _ _).mp f)).trans f.symm
  exact (congrArg A e).trans f.symm
end Reading

def code (p : Int → Int) : Point → Point
  | cell x => cell (p x)
  | a => a

abbrev table (p : Int → Int) (a : Point) := applyAt (code p a)
abbrev system (p : Int → Int) : Actica13Sig :=
  { model 0 with
    ρ := id
    eval := fun a => lift (table p a) (monotone _)
    act := table p }

variable (p : Int → Int)
abbrev D (x : Point) := table p x x

theorem signature : SatAll13Act (system p) ∧ SatA5_inj (system p) := by
  obtain ⟨h0,h1,_,h3,_,_,_,_,_,h9,vis,s,t⟩ := FirstSource.all 0
  have active : (system p).IsA high := fun h => nomatch h
  have ne : ¬ ObjEquiv space (cell 1) anchor :=
    fun e => (by decide : (1 : Int) ≠ 0) (Point.cell.inj ((equivalent _ _).mp e))
  refine ⟨⟨h0,h1,⟨fun _ => rfl,high,active⟩,h3,fun _ _ => rfl,
    ⟨cell 1,anchor,ne⟩,⟨high,active,anchor,ne⟩,
    ⟨idStrict2Functor _,rfl,high,active,fun _ => objEquiv_refl _ _⟩,
    ⟨high,active,anchor,rfl,⟨show (0:Int) ≤ 1 by decide⟩,?_⟩,h9,vis,s,t⟩,
    fun _ _ eq => eq⟩
  intro u rep
  have orbit (n : Nat) : iterA (system p) high n anchor = cell n := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg (shift 1) ih
  apply nonprincipal
  refine ⟨u,fun x => ⟨?_,?_⟩⟩
  · rintro ⟨n,h⟩
    exact (rep.toRep x ⟨n,⟨by rwa [orbit]⟩⟩).down
  intro e
  let g := rep.fromRep x ⟨e⟩
  exact ⟨g.stage,by rw [show stages g.stage = iterA (system p) high g.stage anchor from
    (orbit _).symm]; exact g.hom.down⟩

theorem two (x y : Point) : table p x y = y ∨ table p x y = shift 1 y := by
  cases x with
  | low => exact .inl rfl
  | high => exact .inr rfl
  | cell i =>
    cases y with
    | low => exact .inl rfl
    | high => exact .inl rfl
    | cell j =>
      change cell (if j < p i then j+1 else j) = cell j ∨
        cell (if j < p i then j+1 else j) = cell (j+1)
      split
      · exact .inr rfl
      exact .inl rfl

theorem finite_test :
    Respects (table p) (shift 1) ↔
      ∀ x y, (table p (shift 1 x) (shift 1 y) = shift 1 y ↔ table p x y = y) :=
  refusal _ _ (fun {x y} eq =>
    (unshift 1 x).symm.trans ((congrArg (shift (-1)) eq).trans (unshift 1 y))) (two p)

theorem full :
    Respects (table p) (shift 1) ↔ ∀ i, p i = i + p 0 := by
  constructor
  · intro h
    apply rigid
    intro i
    have eq : applyAt (cell (p i + 1)) = applyAt (cell (p (i+1))) := by
      funext z
      obtain ⟨x,rfl⟩ := shift_onto z
      have k := shift_respects 0 (cell (p i)) x
      change shift 1 (applyAt (cell (p i + 0)) x) =
        applyAt (cell (p i + 1 + 0)) (shift 1 x) at k
      rw [Int.add_zero,Int.add_zero] at k
      exact k.symm.trans (h (cell i) x)
    exact (Point.cell.inj (Threshold.separate eq)).symm
  intro offset
  have eq : table p = (model (p 0)).act := by
    funext x
    cases x with
    | cell i => exact congrArg (fun z => applyAt (cell z)) (offset i)
    | low => rfl
    | high => rfl
  rw [eq]
  exact shift_respects _

/-- Recover *all* nontrivial internal symmetries without prescribing a
name or even assuming the threshold function is monotone or faithful. -/
theorem internal (a : Point) :
    (Respects (table p) (table p a) ∧ table p a ≠ id) ↔
      a = high ∧ ∀ i, p i = i + p 0 := by
  constructor
  · rintro ⟨h,ne⟩
    cases a with
    | low => exact False.elim (ne rfl)
    | high => exact ⟨rfl,(full p).mp h⟩
    | cell i =>
      let y := cell (p i - 1)
      have bad : applyAt (cell (p i)) (shift 1 y) =
          shift 1 (applyAt (cell (p i)) y) := h high y
      change cell (if p i - 1 + 1 < p i then p i - 1 + 1 + 1 else p i - 1 + 1) =
        cell ((if p i - 1 < p i then p i - 1 + 1 else p i - 1) + 1) at bad
      rw [ite_eq_right (show ¬ p i - 1 + 1 < p i by omega),
          ite_eq_left (show p i - 1 < p i by omega)] at bad
      exact False.elim ((show p i - 1 + 1 ≠ p i - 1 + 1 + 1 by omega) (Point.cell.inj bad))
  rintro ⟨rfl,offset⟩
  refine ⟨(full p).mpr offset,?_⟩
  intro eq
  exact (by decide : (1:Int) ≠ 0) (Point.cell.inj (congrFun eq anchor))

/-- When an internal symmetry moves anything, its interaction with
self-application is forced. The diagonal can still be stationary. -/
theorem internal_diagonal (a : Point) (law : Respects (table p) (table p a))
    (nontrivial : table p a ≠ id) :
    D p = if 0 < p 0 then table p a else id := by
  obtain ⟨rfl,offset⟩ := (internal p a).mp ⟨law,nontrivial⟩
  funext x
  cases x with
  | low => split <;> rfl
  | high => split <;> rfl
  | cell i =>
    have eq : i < p i ↔ 0 < p 0 := by rw [offset i]; constructor <;> intro h <;> omega
    simp only [D,table,code,applyAt,eq]
    split <;> rfl

theorem diagonal_only :
    (∀ x, shift 1 (D p x) = D p (shift 1 x)) ↔
      ∀ i, (i < p i ↔ i+1 < p (i+1)) := by
  constructor
  · intro h i
    have e := h (cell i)
    simp only [D,table,code,applyAt,shift] at e
    have q := Point.cell.inj e
    by_cases hi : i < p i
    · rw [ite_eq_left hi] at q
      by_cases hj : i+1 < p (i+1)
      · exact iff_of_true hi hj
      rw [ite_eq_right hj] at q
      exact False.elim ((show i+1 ≠ i+1+1 by omega) q.symm)
    rw [ite_eq_right hi] at q
    by_cases hj : i+1 < p (i+1)
    · rw [ite_eq_left hj] at q
      exact False.elim ((show i+1 ≠ i+1+1 by omega) q)
    exact iff_of_false hi hj
  intro h x
  cases x with
  | low => rfl
  | high => rfl
  | cell i =>
    simp only [D,table,code,applyAt,shift,← h i]
    split <;> rfl

def bend (c i : Int) := i + max c i

theorem ordered (c : Int) :
    Function.Injective (system (bend c)).act ∧
    ∀ a b x y, arrow a b → arrow x y →
      arrow (table (bend c) a x) (table (bend c) b y) := by
  have reflect (a b) : arrow (code (bend c) a) (code (bend c) b) ↔ arrow a b := by
    cases a <;> cases b <;> simp [code,bend,arrow]
    constructor <;> intro h <;> omega
  constructor
  · intro x y eq
    have e := Threshold.separate eq
    exact antisymm ((reflect x y).mp (e.symm ▸ refl _)) ((reflect y x).mp (e ▸ refl _))
  intro a b x y ab xy
  exact trans ((order_iff _ _).mp ((reflect a b).mpr ab) _) (monotone _ xy)

theorem split_cases :
    shift 1 (D (bend 0) anchor) ≠ D (bend 0) (shift 1 anchor) ∧
    (∀ x, D (bend 1) x = shift 1 x) ∧ ¬ Respects (table (bend 1)) (shift 1) := by
  refine ⟨by decide,?_,?_⟩
  · intro x
    cases x with
    | low => rfl
    | high => rfl
    | cell i =>
      change cell (if i < bend 1 i then i+1 else i) = cell (i+1)
      rw [ite_eq_left (show i < bend 1 i by unfold bend; omega)]
  intro h
  exact (by decide : bend 1 2 ≠ 2 + bend 1 0) ((full _).mp h 2)
end UHM.Selective

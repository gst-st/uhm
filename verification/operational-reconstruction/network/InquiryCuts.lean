import Std
set_option autoImplicit false

/-! Start with a directed action table. A distance certificate uses
only one-step inequalities and descent. No location, two-valued state,
undirected graph or assignment of actions to coordinates is supplied. -/
namespace OperationalNetwork.Inquiry.Cuts
variable {X A : Type}

def run (act : A → X → X) : List A → X → X
  | [], x => x
  | a::w, x => run act w (act a x)

theorem append (act : A → X → X) (u v : List A) (x : X) :
    run act (u ++ v) x = run act v (run act u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih _

structure Survey (X A : Type) where
  step : A → X → X
  points : List X
  allPoints : ∀ x, x ∈ points
  commands : List A
  allCommands : ∀ a, a ∈ commands
  base : X
  d : X → X → Nat
  zero : ∀ x y, d x y = 0 ↔ x = y
  bound : ∀ x y a, d x y ≤ d (step a x) y + 1
  descent : ∀ x y, x ≠ y → ∃ a, d (step a x) y < d x y

namespace Survey
variable (s : Survey X A)

theorem lower (w : List A) (x : X) : s.d x (run s.step w x) ≤ w.length := by
  induction w generalizing x with
  | nil => exact Nat.le_of_eq ((s.zero x x).mpr rfl)
  | cons a w ih =>
    exact Nat.le_trans (s.bound x _ a) (Nat.succ_le_succ (ih _))

theorem shortest (x y : X) : ∃ w, run s.step w x = y ∧ w.length = s.d x y := by
  suffices h : ∀ n x, s.d x y ≤ n → ∃ w, run s.step w x = y ∧ w.length = s.d x y from
    h _ x (Nat.le_refl _)
  intro n
  induction n with
  | zero =>
    intro z le
    exact ⟨[],(s.zero _ _).mp (Nat.eq_zero_of_le_zero le),(Nat.eq_zero_of_le_zero le).symm⟩
  | succ n ih =>
    intro z le
    by_cases eq : s.d z y = 0
    · exact ⟨[],(s.zero _ _).mp eq,eq.symm⟩
    obtain ⟨a,lt⟩ := s.descent z y (fun e => eq ((s.zero _ _).mpr e))
    obtain ⟨w,h,len⟩ := ih (s.step a z) (by omega)
    have upper := s.bound z y a
    exact ⟨a::w,h,by rw [List.length_cons,len]; omega⟩

theorem unique (t : Survey X A) (same : s.step = t.step) (x y : X) : s.d x y = t.d x y := by
  obtain ⟨u,a,b⟩ := s.shortest x y
  obtain ⟨v,c,d⟩ := t.shortest x y
  have i := t.lower u x
  have j := s.lower v x
  rw [← same,a,b] at i
  rw [same,c,d] at j
  exact Nat.le_antisymm j i

def closer (x : X) (a : A) (y : X) := decide (s.d (s.step a x) y < s.d x y)
def cut (x : X) (a : A) (y : X) := s.closer x a y ^^ s.closer x a s.base

def live (x : X) (a : A) := decide (0 < s.d x (s.step a x))
def tests := s.points.flatMap fun x =>
  (s.commands.filter (s.live x)).map (s.cut x)

abbrev Port := {f : X → Bool // f ∈ s.tests}
def ports : List s.Port := s.tests.attach

def same (p q : s.Port) := s.points.all fun x => p.val x == q.val x

theorem same_iff (p q : s.Port) : s.same p q = true ↔ p = q := by
  constructor
  · intro h
    exact Subtype.ext (funext fun i => eq_of_beq ((List.all_eq_true.mp h) i (s.allPoints i)))
  rintro rfl
  simp [same]

instance portEq : DecidableEq s.Port := fun p q =>
  if e : s.same p q = true then isTrue ((s.same_iff _ _).mp e)
  else isFalse (fun h => e ((s.same_iff _ _).mpr h))

theorem occurs (x : X) (a : A) (h : s.step a x ≠ x) : s.cut x a ∈ s.tests := by
  refine List.mem_flatMap.mpr ⟨x,s.allPoints x,List.mem_map.mpr ⟨a,?_,rfl⟩⟩
  refine List.mem_filter.mpr ⟨s.allCommands a,decide_eq_true ?_⟩
  exact Nat.pos_of_ne_zero (fun e => h ((s.zero _ _).mp e).symm)

def code (x : X) (i : s.Port) := i.val x

theorem at_base (p : s.Port) : s.code s.base p = false := by
  obtain ⟨x,_,hx⟩ := List.mem_flatMap.mp p.property
  obtain ⟨a,_,ha⟩ := List.mem_map.mp hx
  rw [code,← ha,cut,Bool.xor_self]

/-- The first successful descent supplies a test separating the two
points. The same test separates the endpoints of the move. -/
theorem split {x y : X} (a : A) (h : s.d (s.step a x) y < s.d x y) :
    ∃ i, s.code x i ≠ s.code y i ∧ s.code x i ≠ s.code (s.step a x) i := by
  have diff : s.step a x ≠ x := fun eq => by rw [eq] at h; exact Nat.lt_irrefl _ h
  have pos := Nat.pos_of_ne_zero (show s.d x (s.step a x) ≠ 0 from
    fun e => diff ((s.zero _ _).mp e).symm)
  refine ⟨⟨_,s.occurs x a diff⟩,?_,?_⟩
  · simp [code,cut,closer,h,(s.zero x x).mpr rfl]
  simp [code,cut,closer,(s.zero x x).mpr rfl,
    (s.zero (s.step a x) (s.step a x)).mpr rfl,pos]

theorem faithful {x y : X} (eq : s.code x = s.code y) : x = y := by
  by_cases e : s.d x y = 0
  · exact (s.zero _ _).mp e
  obtain ⟨a,h⟩ := s.descent x y (fun h => e ((s.zero _ _).mpr h))
  obtain ⟨i,ne,_⟩ := s.split a h
  exact False.elim (ne (congrFun eq i))

def Only (x y : X) (i : s.Port) : Prop :=
  s.code x i ≠ s.code y i ∧ ∀ j, j ≠ i → s.code x j = s.code y j

def Thin := ∀ x a, s.step a x ≠ x → ∃ i, s.Only x (s.step a x) i
def Exposed := ∀ x (i : s.Port), ∃ a, s.code x i ≠ s.code (s.step a x) i
def Full := ∀ v : s.Port → Bool, ∃ x, s.code x = v

theorem isolated (thin : s.Thin) {x y : X} {i : s.Port}
    (h : s.code x i ≠ s.code y i) {a : A} (eq : s.step a x = y) :
    s.Only x y i := by
  subst y
  obtain ⟨k,hk,rest⟩ := thin x a (fun e => h (by rw [e]))
  by_cases same : i = k
  · exact same.symm ▸ (show s.Only x (s.step a x) k from ⟨hk,rest⟩)
  exact False.elim (h (rest _ same))

/-- Necessity uses no sparseness of the elementary actions. -/
theorem exposure (full : s.Full) : s.Exposed := by
  intro x i
  let v := fun j => if j = i then !s.code x j else s.code x j
  obtain ⟨y,eq⟩ := full v
  have ne : s.code x i ≠ s.code y i := by simp [eq,v]
  obtain ⟨a,h⟩ := s.descent x y (fun e => ne (by rw [e]))
  obtain ⟨j,diff,cross⟩ := s.split a h
  by_cases e : j = i
  · exact ⟨a,e ▸ cross⟩
  exact False.elim (diff (by simp [eq,v,e]))

theorem fill (thin : s.Thin) (ex : s.Exposed) : s.Full := by
  intro v
  have partialFill (l : List s.Port) : ∃ x, ∀ i ∈ l, s.code x i = v i := by
    induction l with
    | nil => exact ⟨s.base,fun _ h => by cases h⟩
    | cons i l ih =>
      obtain ⟨x,h⟩ := ih
      by_cases ok : s.code x i = v i
      · exact ⟨x,fun j hj => by rcases List.mem_cons.mp hj with rfl|mem; exact ok; exact h _ mem⟩
      obtain ⟨a,change⟩ := ex x i
      have one := s.isolated thin change (a := a) rfl
      have yes : s.code (s.step a x) i = v i := by
        revert ok change
        cases s.code x i <;> cases s.code (s.step a x) i <;> cases v i <;> decide
      refine ⟨s.step a x,fun j hj => ?_⟩
      by_cases eq : j = i
      · exact eq.symm ▸ yes
      exact (one.2 j eq).symm.trans (h _ ((List.mem_cons.mp hj).resolve_left eq))
  obtain ⟨x,h⟩ := partialFill s.ports
  exact ⟨x,funext fun i => h i (List.mem_attach _ _)⟩

theorem independent (thin : s.Thin) : s.Full ↔ s.Exposed :=
  ⟨s.exposure,s.fill thin⟩

theorem edge (thin : s.Thin) (x y : X) :
    (x ≠ y ∧ ∃ a, s.step a x = y) ↔ ∃ i, s.Only x y i := by
  constructor
  · rintro ⟨ne,a,rfl⟩
    exact thin _ _ (Ne.symm ne)
  rintro ⟨i,h,others⟩
  have ne : x ≠ y := fun eq => h (by rw [eq])
  obtain ⟨a,lt⟩ := s.descent _ _ ne
  obtain ⟨j,diff,cross⟩ := s.split _ lt
  have target : j = i := by
    by_cases e : j = i
    · exact e
    exact False.elim (diff (others _ e))
  subst j
  have one := s.isolated thin cross (a := a) rfl
  refine ⟨ne,a,s.faithful (funext fun k => ?_)⟩
  by_cases e : k = i
  · subst k
    revert cross h
    cases s.code x i <;> cases s.code (s.step a x) i <;> cases s.code y i <;> decide
  exact (one.2 k e).symm.trans (others k e)

def readBack (v : s.Port → Bool) :=
  s.points.find? fun x => s.ports.all fun i => s.code x i == v i

theorem exact_read (v : s.Port → Bool) (x : X) :
    s.readBack v = some x ↔ s.code x = v := by
  have hit (y : X) (h : s.readBack v = some y) : s.code y = v := by
    unfold readBack at h
    have ok : (s.ports.all fun i => s.code y i == v i) = true := List.find?_some (p := fun z => s.ports.all fun i => s.code z i == v i) h
    exact funext fun i => eq_of_beq ((List.all_eq_true.mp ok) i (List.mem_attach _ _))
  refine ⟨hit x,fun eq => ?_⟩
  cases e : s.readBack v with
  | none =>
    have miss := List.find?_eq_none.mp e x (s.allPoints x)
    exact False.elim (miss (by simp [eq]))
  | some y => exact congrArg some (s.faithful ((hit y e).trans eq.symm))

#print axioms unique
#print axioms faithful
#print axioms independent
#print axioms edge
#print axioms exact_read
end Survey
end OperationalNetwork.Inquiry.Cuts

import ActicaRequestCost
import ActicaArrowCut
set_option autoImplicit false

/-! Which histories can the present itself distinguish?
The extra Boolean is a specification on paths, never a field of X.
No assumption on the availability of alternative input streams. -/
namespace UHM.Stored
open OperationalNetwork.Inquiry.Waiting (Path)
open ArrowCut Readiness Pending RequestCost
variable {X O : Type} (G : X → Bool → X → Prop) (z : X) (o : X → O)

inductive Past : X → Bool → Prop
  | empty : Past z false
  | extend {x y : X} {p b : Bool} : Past x p → G x b y → Past y (p || b)

def Access (x y : X) := (∃ p, Past G z x p) ∧ ∃ b, G x b y
def Stored (P : O → Prop) := ∀ x b, Past G z x b → (P (o x) ↔ b = true)
def Apart := ∀ x y, Past G z x false → Past G z y true → o x ≠ o y

/-- For any admissible histories, including those generated internally,
this is a necessary and sufficient test of storage in the present. -/
theorem criterion : (∃ P, Stored G z o P) ↔ Apart G z o := by
  constructor
  · rintro ⟨P,h⟩ x y before after eq
    have yes := (h _ _ after).mpr rfl
    rw [← eq] at yes
    exact Bool.false_ne_true ((h _ _ before).mp yes)
  intro sep
  refine ⟨fun u => ∃ y, Past G z y true ∧ u = o y,?_⟩
  intro x b h
  constructor
  · rintro ⟨y,after,eq⟩
    cases b with
    | false => exact False.elim (sep x y h after eq)
    | true => rfl
  rintro rfl
  exact ⟨x,h,rfl⟩

/-- State assignment and update consistency are equivalent. This
requires only the edges that are actually reachable before service. -/
theorem localLaw (P : O → Prop) : Stored G z o P ↔
    ¬ P (o z) ∧ ∀ x y b, (∃ p, Past G z x p) → G x b y →
      (P (o y) ↔ P (o x) ∨ b = true) := by
  constructor
  · intro h
    refine ⟨fun on => Bool.false_ne_true ((h z false .empty).mp on),?_⟩
    rintro x y b ⟨p,w⟩ e
    rw [h _ _ (w.extend e),h _ _ w,Bool.or_eq_true_iff]
  rintro ⟨blank,law⟩ x b w
  induction w with
  | empty => exact iff_of_false blank Bool.false_ne_true
  | extend prior e ih => rw [law _ _ _ ⟨_,prior⟩ e,ih,Bool.or_eq_true_iff]

theorem arrow (sep : Apart G z o) {x y : X} (a : Past G z x false) (b : Past G z y true) :
    ¬ Path (Image (Access G z) o) (o y) (o x) := by
  obtain ⟨P,h⟩ := (criterion G z o).mpr sep
  apply visible.mp
  refine ⟨P,?_,fun on => Bool.false_ne_true ((h _ _ a).mp on),(h _ _ b).mpr rfl⟩
  rintro u v ⟨pre,i,e⟩ on
  exact (((localLaw G z o P).mp h).2 _ _ _ pre e).mpr (.inl on)

def input (M : Gate X) (x : X) (b : Bool) (y : X) := M.next x b = y

theorem required (M : Gate X) (s : M.Sound) (l : M.Reliable) :
    Stored (input M) M.start id (Due M) := by
  apply (localLaw _ _ _ _).mpr
  refine ⟨initial M s,?_⟩
  rintro x y b ⟨p,w⟩ e
  have hx : Reached M x := by
    clear e
    induction w with
    | empty => exact ⟨fun _ => false,0,rfl⟩
    | extend _ step prev =>
      unfold input at step
      rw [← step]
      exact follows M prev _
  unfold input at e
  subst y
  exact factor M s l hx b

/-- The source dynamics itself need not be altered to refine its
state. The projection preserves every step in both directions. -/
def record (x : X × Bool) (b : Bool) (y : X × Bool) :=
  G x.1 b y.1 ∧ y.2 = (x.2 || b)

theorem faithful (x : X × Bool) (b : Bool) (y : X) :
    (∃ c, record G x b (y,c)) ↔ G x.1 b y :=
  ⟨fun ⟨_,e,_⟩ => e,fun e => ⟨_,e,rfl⟩⟩

theorem enough : Stored (record G) (z,false) Prod.snd (· = true) := by
  apply (localLaw _ _ _ _).mpr
  refine ⟨Bool.false_ne_true,?_⟩
  rintro x y b _ ⟨_,eq⟩
  rw [eq,Bool.or_eq_true_iff]

theorem minimum {A : Type} {x : X} (H : X × A → Bool → X × A → Prop)
    (a : A) (covers : ∀ y p, Past G z y p → ∃ c, Past H (z,a) (y,c) p)
    (remembers : Apart H (z,a) id) (pre : Past G z x false) (post : Past G z x true) :
    ∃ c d : A, c ≠ d := by
  obtain ⟨c,left⟩ := covers x false pre
  obtain ⟨d,right⟩ := covers x true post
  exact ⟨c,d,fun eq => remembers _ _ left right (congrArg (Prod.mk x) eq)⟩

/-- Coalescence cannot be repaired by reading the same state differently. -/
theorem split {x : X} (a : Past G z x false) (b : Past G z x true) :
    ¬ ∃ P, Stored G z o P :=
  fun h => (criterion G z o).mp h x x a b rfl

end UHM.Stored

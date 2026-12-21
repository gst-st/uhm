import ActicaArrowAssembly
set_option autoImplicit false

/-! Three individually valid records, each sharing two encounters
with each other record. They orient consistently and cannot be played. -/
namespace UHM.ArrowObstruction
open ArrowAssembly ArrowTransport EventOrder

inductive Point | a | b | c
open Point

def next : Point → Point
  | a => b
  | b => c
  | c => a

def line (i : Point) (x y : Option Point) : Prop :=
  (x = none ∧ (y = some i ∨ y = some (next i))) ∨ (x = some i ∧ y = some (next i))

private theorem apart (i : Point) : i ≠ next i ∧ i ≠ next (next i) := by
  cases i <;> constructor <;> intro h <;> contradiction

theorem individual (i : Point) : Strict (line i) := by
  have ne : some i ≠ some (next i) := fun h => (apart i).1 (Option.some.inj h)
  constructor
  · rintro x (⟨rfl,h⟩|⟨rfl,h⟩)
    · simp at h
    exact ne h
  intro x y z left right
  rcases left with ⟨rfl,h⟩ | ⟨rfl,rfl⟩
  · rcases right with ⟨rfl,_⟩ | ⟨_,rfl⟩
    · simp at h
    exact .inl ⟨rfl,.inr rfl⟩
  rcases right with ⟨h,_⟩ | ⟨h,_⟩
  · contradiction
  exact False.elim (ne h.symm)

theorem flat : Fits (overlap line) (fun _ => false) := by
  rintro i j s ⟨x,y,_,r,q⟩
  cases s with
  | false => rfl
  | true =>
    change line j y x at q
    rcases r with ⟨rfl,h⟩ | ⟨rfl,rfl⟩
    · simp [line] at q
    rcases q with ⟨u,_⟩|⟨u,v⟩
    · contradiction
    have e := Option.some.inj u
    subst j
    exact False.elim ((apart i).2 (Option.some.inj v))

theorem connected (i : Point) : ArrowTransport.Walk (overlap line) a i false := by
  cases i with
  | a => exact .nil
  | b => exact .edge ⟨none,some b,by simp,.inl ⟨rfl,.inr rfl⟩,.inl ⟨rfl,.inl rfl⟩⟩
  | c => exact .edge ⟨none,some a,by simp,.inl ⟨rfl,.inl rfl⟩,.inl ⟨rfl,.inr rfl⟩⟩

theorem impossible : NoOdd (overlap line) ∧ ¬ ∃ p, Valid line p := by
  refine ⟨flat.noOdd,?_⟩
  intro h
  have ok := ((criterion line (p := fun _ => false) connected).mp h).2
  have step (x : Point) :
      Before (link line (fun _ => false)) (some x) (some (next x)) :=
    .edge ⟨x,.inr ⟨rfl,rfl⟩⟩
  exact ok (some a) ((step a).trans ((step b).trans (step c)))

end UHM.ArrowObstruction

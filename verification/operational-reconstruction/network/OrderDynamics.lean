import OrderReach
import OrderQuotient
set_option autoImplicit false

/-! First impose interchange in every primitive context. Then identify
classes which coincide after enough complete rounds. Neither the reading
nor the feedback policy enters the construction. -/
namespace UHM.OrderDynamics
open OperationalNetwork.Bell OrderFeedback OrderQuotient
variable {X Y O : Type} (f : Bool → X → X)

def turn := step f true ∘ step f false
abbrev Space := ScaleTail.Core (fun (_ : Unit) => turn f)
def mark := ScaleTail.label (fun (_ : Unit) => turn f)
def law := mark f ∘ label f

theorem together (x y : Core f) :
    mark f x = mark f y ↔ ∃ n, orbit (turn f) n x = orbit (turn f) n y := by
  rw [mark,ScaleTail.label_eq]
  exact ⟨fun ⟨n,h⟩ => ⟨n,(single _ n x y).mp h⟩,fun ⟨n,h⟩ => ⟨n,(single _ n x y).mpr h⟩⟩

theorem slide (b : Bool) (n : Nat) (x : Core f) :
    orbit (turn f) n (step f b x) = step f b (orbit (turn f) n x) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [orbit,ih,orbit]
    unfold turn
    simp only [Function.comp_apply]
    rw [commute false b,commute true b]

theorem descends (b : Bool) (x y : Core f) (h : mark f x = mark f y) :
    mark f (step f b x) = mark f (step f b y) := by
  obtain ⟨n,e⟩ := (together f _ _).mp h
  exact (together f _ _).mpr ⟨n,by rw [slide,slide,e]⟩

def move (b : Bool) : Space f → Space f :=
  Quotient.lift (fun x => mark f (step f b x))
    (fun x y h => descends f b x y (ScaleTail.label_eq.mpr h))

theorem moves (a b : Bool) (z : Space f) :
    move f a (move f b z) = move f b (move f a z) := by
  induction z using Quotient.ind with
  | _ x => exact congrArg (mark f) (commute a b x)

theorem project : Projects (order (f false) (f true)) (law f) (move f true ∘ move f false) := by
  refine two (q := law f) (A := f false) (B := f true) (a := move f false) (b := move f true)
    (fun _ => rfl) (fun _ => rfl) (moves f false true) ?_
  intro i j
  induction i using Quotient.ind with
  | _ x =>
    induction j using Quotient.ind with
    | _ y =>
      intro e
      obtain ⟨n,h⟩ := (together f (turn f x) (turn f y)).mp e
      exact (together f x y).mpr ⟨n+1,by rw [← shift,← shift _ n y,h]⟩

theorem onto (z : Space f) : ∃ x, law f x = z := by
  induction z using Quotient.ind with
  | _ i =>
    induction i using Quotient.ind with
    | _ x => exact ⟨x,rfl⟩

/-- Any representation with commuting commands and injective round
factors uniquely, including the individual commands. -/
theorem finest (g : Bool → Y → Y) (r : X → Y)
    (square : ∀ b x, r (f b x) = g b (r x))
    (comm : ∀ a b z, g a (g b z) = g b (g a z))
    (inj : Function.Injective (g true ∘ g false)) :
    ∃ h : Space f → Y, (∀ x, h (law f x) = r x) ∧
      (∀ b z, h (move f b z) = g b (h z)) ∧
      ∀ k, (∀ x, k (law f x) = r x) → k = h := by
  obtain ⟨p,hp,e,_⟩ := OrderQuotient.universal g r square comm
  have round : ∀ (_ : Unit) x, p (turn f x) = (g true ∘ g false) (p x) := by
    intro _ x
    simp only [turn,Function.comp_apply,e]
  obtain ⟨h,hh,_⟩ := ScaleTail.universal (f := fun (_ : Unit) => turn f)
    (fun (_ : Unit) => g true ∘ g false) p round (fun _ => inj) ()
  have agree (x : X) : h (law f x) = r x := (hh _).trans (hp x)
  refine ⟨h,agree,?_,?_⟩
  · intro b z
    obtain ⟨x,rfl⟩ := onto f z
    change h (law f (f b x)) = _
    rw [agree,agree,square]
  · intro k hk
    funext z
    obtain ⟨x,rfl⟩ := onto f z
    rw [hk,agree]

/-- A way of identifying the universal law in examples without
choosing representatives or deciding equality of the two quotients. -/
theorem recognize (g : Bool → Y → Y) (r : X → Y)
    (square : ∀ b x, r (f b x) = g b (r x))
    (comm : ∀ a b z, g a (g b z) = g b (g a z))
    (inj : Function.Injective (g true ∘ g false))
    (read : X → O) (choose : O → Bool) {n : Nat}
    (ok : Exact (loop (order (f false) (f true)) read choose) r n) (x y : X) :
    law f x = law f y ↔ r x = r y := by
  obtain ⟨h,hx,_⟩ := finest f g r square comm inj
  exact ⟨fun e => (hx x).symm.trans ((congrArg h e).trans (hx y)),
    fun e => ((project f).sameClass read choose n x y).mp (congrArg (law f) ((ok x y).mpr e))⟩

theorem criterion [DecidableEq X] [DecidableEq O] (xs : List X) (full : ∀ x, x ∈ xs)
    (read : X → O) :
    (∃ choose n, Exact (loop (order (f false) (f true)) read choose) (law f) n) ↔
    ∃ L : Bands (law f) (xs.length-1), L.Feasible (order (f false) (f true)) read := by
  rw [← synthesis xs full (project f)]
  exact ⟨fun ⟨c,h⟩ => ⟨c,(horizon xs full (project f) read c).mp h⟩,
    fun ⟨c,h⟩ => ⟨c,_,h⟩⟩

variable {act : Bool → X → X} {q : X → Y} {T : Y → Y}

/-- If the raw branches preserve distinctions, some transient distinction
has to be available to the controller unless the final law is lossless. -/
theorem blind (P : Projects act q T) (inj : ∀ b, Function.Injective (act b))
    (read : X → O) (same : ∀ x y, q x = q y → read x = read y)
    (choose : O → Bool) {n : Nat} (ok : Exact (loop act read choose) q n) :
    Function.Injective q := by
  have keep : Function.Injective (loop act read choose) := by
    intro x y h
    have e := same x y ((P.sameClass read choose 1 x y).mp (congrArg q h))
    unfold loop at h
    rw [e] at h
    exact inj _ h
  intro x y e
  exact ScaleTail.persistent (f := fun (_ : Unit) => loop act read choose) () keep
    ⟨n,(single _ n x y).mpr ((ok x y).mpr e)⟩

def record (act : Bool → X → X) (read : X → O) (choose : O → Bool) :
    Nat → X → List Bool
  | 0, _ => []
  | n+1, x => choose (read x) :: record act read choose n (loop act read choose x)

theorem execute (read : X → O) (choose : O → Bool) (n : Nat) (x : X) :
    ScaleTail.run act (record act read choose n x) x = orbit (loop act read choose) n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [← shift]
    exact ih _

theorem openLoop (inj : ∀ b, Function.Injective (act b)) (w : List Bool) :
    Function.Injective (ScaleTail.run act w) := by
  induction w with
  | nil => exact fun _ _ h => h
  | cons b _ ih => exact fun _ _ h => inj b (ih h)

/-- Keeping the order record restores injectivity, even when the
controlled plant alone has lost all of its transient coordinates. -/
theorem retained (inj : ∀ b, Function.Injective (act b)) (read : X → O)
    (choose : O → Bool) (n : Nat) :
    Function.Injective (fun x => (orbit (loop act read choose) n x,record act read choose n x)) := by
  intro x y e
  obtain ⟨h,w⟩ := Prod.mk.inj e
  rw [← execute,← execute _ _ _ y,w] at h
  exact openLoop inj _ h

end UHM.OrderDynamics

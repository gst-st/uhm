import InquirySymmetry
set_option autoImplicit false

/-! A recorded answer, a hidden preparation and a command have different
types. Safety must hold for every possible report and every possible
response of the plant. No probability law, oracle or global choice. -/
namespace OperationalNetwork.Inquiry.ExperienceControl
open Symmetry

variable {S O A G I R U : Type}

/-- Include any available memory in the state and in the reading supplied
to the controller. A missing response can have its own observation. -/
structure Plant (S O A : Type) where
  live : S → Prop
  read : S → O → Prop
  step : S → A → S → Prop
  ready : ∀ s, live s → ∃ o, read s o

namespace Plant
variable (p : Plant S O A)

def Safe (s : S) (u : A) :=
  (∃ t, p.step s u t) ∧ ∀ t, p.step s u t → p.live t

def Common (o : O) (u : A) :=
  ∀ s, p.live s → p.read s o → p.Safe s u

def Feedback (k : O → A) :=
  ∀ s, p.live s → ∀ o, p.read s o → p.Safe s (k o)

theorem common_iff (k : O → A) : p.Feedback k ↔ ∀ o, p.Common o (k o) :=
  ⟨fun h o s hs ho => h s hs o ho, fun h s hs o ho => h o s hs ho⟩

def Closed (k : O → A) (s t : S) :=
  ∃ o, p.read s o ∧ p.step s (k o) t

/-- Every finite run stays live and admits a further step. No fairness,
convergence or choice of an infinite path is assumed. -/
inductive Run (k : O → A) (s : S) : S → Prop
  | start : Run k s s
  | next {t v} : Run k s t → p.Closed k t v → Run k s v

theorem invariance {k : O → A} (ok : p.Feedback k) {s t : S}
    (start : p.live s) (path : p.Run k s t) : p.live t ∧ ∃ v, p.Closed k t v := by
  have stay : p.live t := by
    induction path with
    | start => exact start
    | next _ h ih =>
      obtain ⟨o,r,m⟩ := h
      exact (ok _ ih o r).2 _ m
  obtain ⟨o,r⟩ := p.ready t stay
  obtain ⟨v,m⟩ := (ok t stay o r).1
  exact ⟨stay,v,o,r,m⟩

theorem collision {x y : S} {o : O} (hx : p.live x) (hy : p.live y)
    (rx : p.read x o) (ry : p.read y o)
    (bad : ∀ u, p.Safe x u → p.Safe y u → False) : ¬ ∃ k, p.Feedback k := by
  rintro ⟨k,ok⟩
  exact bad _ (ok x hx o rx) (ok y hy o ry)

/-- A report may have several possible registered forms. A controller on
the registration can reuse any supplied realization of that channel. -/
def register (channel : O → R → Prop) (total : ∀ o, ∃ r, channel o r) : Plant S R A where
  live := p.live
  step := p.step
  read s r := ∃ o, p.read s o ∧ channel o r
  ready s hs := by
    obtain ⟨o,h⟩ := p.ready s hs
    obtain ⟨r,e⟩ := total o
    exact ⟨r,o,h,e⟩

theorem relay (channel : O → R → Prop) (f : O → R) (hf : ∀ o, channel o (f o))
    {k : R → A} (h : (p.register channel (fun o => ⟨f o,hf o⟩)).Feedback k) :
    p.Feedback (k ∘ f) :=
  fun s hs o ho => h s hs (f o) ⟨o,ho,hf o⟩

variable (a : Action G O A)

/-- Check coverage of the whole renamed fibre, including states with
several readings. A forward image of only part of a fibre is insufficient. -/
structure Transport where
  move : G → S → S
  onto : ∀ g t, ∃ s, move g s = t
  live : ∀ g s, p.live (move g s) ↔ p.live s
  read : ∀ g s o, p.read (move g s) (a.onX g o) ↔ p.read s o
  step : ∀ g s u t, p.step (move g s) (a.onY g u) (move g t) ↔ p.step s u t

theorem transported (h : p.Transport a) : Good a p.Common := by
  intro g o u ok x hx rx
  obtain ⟨s,rfl⟩ := h.onto g x
  obtain ⟨⟨t,m⟩,stay⟩ := ok s ((h.live g s).mp hx) ((h.read g s o).mp rx)
  refine ⟨⟨h.move g t,(h.step g s u t).mpr m⟩,?_⟩
  intro y hy
  obtain ⟨v,rfl⟩ := h.onto g y
  exact (h.live g v).mpr (stay v ((h.step g s u v).mp hy))

/-- Total controller on the declared alphabet. To require rules only
where a reading can occur, take O to be that support. -/
theorem feedback_iff (chart : Chart a I) (h : p.Transport a) :
    (∃ k, Commutes a k ∧ p.Feedback k) ↔
      ∃ r : I → A, ∀ i, p.Common (chart.rep i) (r i) ∧ Fixed a (chart.rep i) (r i) := by
  rw [← selection a chart p.Common (p.transported a h)]
  exact exists_congr fun k => and_congr_right fun _ => p.common_iff k

end Plant

/-! Adaptive questions about the original preparation. A continuation
may depend on every previous answer by branching to a new subtree. -/
namespace Access

inductive Plan (O U A : Type)
  | decide : (O → A) → Plan O U A
  | ask : (O → U) → (O → Plan O U A) → Plan O U A

variable (see : S → O) (probe : U → S → S)

def answer : Plan O U A → S → A
  | .decide f,s => f (see s)
  | .ask u next,s => answer (next (see s)) (probe (u (see s)) s)

def run : List U → S → S
  | [],s => s
  | u :: us,s => run us (probe u s)

def Blind (x y : S) := ∀ us, see (run probe us x) = see (run probe us y)

theorem adaptive {x y : S} (same : Blind see probe x y) (test : Plan O U A) :
    answer see probe test x = answer see probe test y := by
  induction test generalizing x y with
  | decide f => exact congrArg f (same [])
  | ask u next ih =>
    have eq : see x = see y := same []
    rw [answer,answer,eq]
    exact ih (see y) fun us => same (u (see y) :: us)

def fixedPlan : List U → Plan O U O
  | [] => .decide id
  | u :: us => .ask (fun _ => u) (fun _ => fixedPlan us)

theorem blind_iff (x y : S) :
    Blind see probe x y ↔
      ∀ test : Plan O U O, answer see probe test x = answer see probe test y := by
  refine ⟨fun h => adaptive see probe h,?_⟩
  intro h us
  have eval (s : S) : answer see probe (fixedPlan us) s = see (run probe us s) := by
    induction us generalizing s with
    | nil => rfl
    | cons u us ih => exact ih (probe u s)
  rw [← eval,← eval,h]

theorem adaptive_block {x y : S} (same : Blind see probe x y)
    (need : S → A → Prop) (conflict : ∀ u, need x u → need y u → False) :
    ¬ ∃ test : Plan O U A, ∀ s, need s (answer see probe test s) := by
  rintro ⟨test,ok⟩
  have e := adaptive see probe same test
  exact conflict _ (ok x) (e.symm ▸ ok y)

end Access

namespace Examples

/-- Three possible preparations, each forbidding just its own command.
Each pair has a common command. A single lamp loses the distinction. -/
def three : Plant (Fin 3) Unit (Fin 3) where
  live _ := True
  read _ _ := True
  ready _ _ := ⟨(),trivial⟩
  step s u t := u ≠ s ∧ t = s

theorem pairs_insufficient :
    (∀ x y, ∃ u, three.Safe x u ∧ three.Safe y u) ∧ ¬ ∃ k, three.Feedback k := by
  have legal (s u : Fin 3) (h : u ≠ s) : three.Safe s u :=
    ⟨⟨s,h,rfl⟩,fun _ _ => trivial⟩
  have pair : ∀ x y : Fin 3, ∃ u : Fin 3, u ≠ x ∧ u ≠ y := by decide
  constructor
  · intro x y
    obtain ⟨u,hx,hy⟩ := pair x y
    exact ⟨u,legal x u hx,legal y u hy⟩
  rintro ⟨k,h⟩
  obtain ⟨_,ne,_⟩ := (h (k ()) trivial () trivial).1
  exact ne rfl

/-- Swapping two legal commands fixes the only observation. -/
def swap : Action Bool Unit Bool where
  onX _ := id
  onY g u := g ^^ u
  mul g h := g ^^ h
  inv := id
  compX _ _ _ := rfl
  compY g h u := by cases g <;> cases h <;> cases u <;> rfl
  undoX _ _ := rfl
  redoX _ _ := rfl
  undoY g u := by cases g <;> cases u <;> rfl
  redoY g u := by cases g <;> cases u <;> rfl

def free : Plant Unit Unit Bool where
  live _ := True
  read _ _ := True
  ready _ _ := ⟨(),trivial⟩
  step _ _ _ := True

theorem symmetry_obstruction :
    (∀ k, free.Feedback k) ∧ ¬ ∃ k, Commutes swap k ∧ free.Feedback k := by
  refine ⟨fun _ _ _ _ _ => ⟨⟨(),trivial⟩,fun _ _ => trivial⟩,?_⟩
  rintro ⟨k,e,_⟩
  have flip : (true ^^ k ()) = k () := isotropy swap e () true rfl
  cases h : k () <;> rw [h] at flip <;> contradiction

end Examples

#print axioms Plant.feedback_iff
#print axioms Plant.invariance
#print axioms Plant.collision
#print axioms Plant.relay
#print axioms Access.blind_iff
#print axioms Access.adaptive_block
#print axioms Examples.pairs_insufficient
#print axioms Examples.symmetry_obstruction
end OperationalNetwork.Inquiry.ExperienceControl

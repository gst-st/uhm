import ActicaFeedback
set_option autoImplicit false

/-! For an arbitrary readout, compare all binary expressions with
one free variable (possibly repeated) against a finite list of
experiments using only left actions and one self-application. -/
namespace OperationalNetwork.Actica
namespace Trial
variable {A B : Type} {G : Arena A} {r : A → B} {x y : A}
local infixl:70 " ◇ " => G.mul

inductive Program (A : Type) where
  | input
  | fixed (a : A)
  | act (p q : Program A)

def eval (G : Arena A) (x : A) : Program A → A
  | .input => x
  | .fixed a => a
  | .act p q => G.mul (eval G x p) (eval G x q)

def Future (G : Arena A) (r : A → B) (x y : A) :=
  ∀ a, r (G.mul a x) = r (G.mul a y)

theorem eqv : Equivalence (Future G r) :=
  ⟨fun _ _ => rfl,fun h a => (h a).symm,fun h k a => (h a).trans (k a)⟩

theorem shift (a x y : A) (h : Future G r x y) : Future G r (a ◇ x) (a ◇ y) := by
  intro b
  rw [← G.assoc,← G.assoc]
  exact h _

theorem now (h : Future G r x y) : r x = r y := by
  have j := h G.e
  rwa [G.left,G.left] at j

theorem complete : Feedback G (Future G r) x y ↔
    ∀ p, r (eval G x p) = r (eval G y p) := by
  constructor
  · intro h p
    suffices k : Feedback G (Future G r) (eval G x p) (eval G y p) from now (Feedback.forget k)
    induction p with
    | input => exact h
    | fixed => exact (Feedback.equivalence eqv).refl _
    | act _ _ a b => exact Feedback.compose eqv shift a b
  intro all t a
  exact all (.act (.fixed a) (.act .input (.fixed t)))

/-- The first coordinate is the final command. When a prefix is
present, first apply it and feed its output back into both slots. -/
def run (G : Arena A) (x : A) : A × Option A → A
  | (b,none) => G.mul b x
  | (b,some a) =>
    let u := G.mul a x
    G.mul b (G.mul u u)

theorem bounded : (∀ w, r (run G x w) = r (run G y w)) ↔
    ∀ p, r (eval G x p) = r (eval G y p) := by
  rw [← complete,Feedback.test eqv shift]
  refine ⟨fun h => ⟨fun b => h (b,none),fun a b => h (b,some a)⟩,?_⟩
  rintro ⟨f,k⟩ ⟨b,_|a⟩
  · exact f b
  · exact k a b

theorem stableBound (s : Stable G r) :
    (r x = r y ∧ ∀ a, r ((a ◇ x) ◇ (a ◇ x)) = r ((a ◇ y) ◇ (a ◇ y))) ↔
    ∀ p, r (eval G x p) = r (eval G y p) := by
  rw [← bounded]
  constructor
  · rintro ⟨h,k⟩ ⟨b,_|a⟩
    · exact s b _ _ h
    · exact s b _ _ (k a)
  intro h
  exact ⟨now (G := G) (fun b => h (b,none)),fun a => now (G := G) (fun b => h (b,some a))⟩

/-- A record can detect order at any preparation. Its instantaneous
value need not determine the state. -/
def Detects (G : Arena A) (r : A → B) := ∃ a b z,
  r (G.mul a (G.mul b z)) ≠ r (G.mul b (G.mul a z))

/-- Conversely, a composable loss itself supplies a sensor whose
answers remain identical throughout all the trials. -/
theorem recoverIff :
    ClosedFragile G ↔ ∀ {D : Type} (f : A → D) (u v : A), u ≠ v →
      (∀ w, f (run G u w) = f (run G v w)) →
        ∀ a b z, f (a ◇ (b ◇ z)) = f (b ◇ (a ◇ z)) := by
  constructor
  · intro closed D f u v ne tied a b z
    have l : Loss G (Feedback G (Future G f)) :=
      ⟨Feedback.equivalence eqv,fun c _ _ => Feedback.left shift c,
        u,v,ne,complete.mpr (bounded.mp tied)⟩
    rw [← G.assoc,← G.assoc]
    exact now (closed _ l Feedback.right a b z)
  intro recover P l right a b
  let f := fun u => P u
  have same {u v} (p : P u v) : f u = f v :=
    funext fun _ => propext ⟨l.trans (l.symm p),l.trans p⟩
  obtain ⟨u,v,ne,k⟩ := l.merges
  have equal := recover f u v ne (bounded.mpr (complete.mp fun z t =>
    same (l.step t _ _ (right z _ _ k)))) a b G.e
  rw [G.right,G.right] at equal
  exact Eq.mpr (congrFun equal (b ◇ a)) (l.refl _)

theorem reconstruct [DecidableEq A] (closed : ClosedFragile G) (seen : Detects G r)
    (h : ∀ w, r (run G x w) = r (run G y w)) : x = y := by
  apply Decidable.byContradiction
  intro ne
  obtain ⟨a,b,z,apart⟩ := seen
  exact apart (recoverIff.mp closed r x y ne h a b z)

/-- An observed effect of order precludes a stable one-bit record. -/
theorem bitChanges {bit : A → Bool} (seen : Detects G bit) : ¬ Stable G bit := by
  intro stable
  obtain ⟨a,b,z,apart⟩ := seen
  have q : G.Question (fun x => bit (x ◇ z)) := by
    intro c u v tied
    dsimp only
    rw [G.assoc,G.assoc]
    exact stable _ _ _ tied
  apply apart
  rw [← G.assoc,← G.assoc]
  exact q.commute a b

def menu (G : Arena A) :=
  G.names.map (fun b => (b,none)) ++
    G.names.flatMap fun a => G.names.map fun b => (b,some a)

theorem full (w : A × Option A) : w ∈ menu G := by
  rcases w with ⟨b,_|a⟩
  · exact List.mem_append_left _ (List.mem_map.mpr ⟨b,G.full _,rfl⟩)
  exact List.mem_append_right _ (List.mem_flatMap.mpr ⟨a,G.full _,
      List.mem_map.mpr ⟨b,G.full _,rfl⟩⟩)

variable [DecidableEq B]
def separate (G : Arena A) (r : A → B) (x y : A) :=
  (menu G).find? fun w => decide (r (run G x w) ≠ r (run G y w))

theorem sound {w : A × Option A} (hit : separate G r x y = some w) :
    r (run G x w) ≠ r (run G y w) := by
  have h := List.find?_some hit
  exact of_decide_eq_true h

theorem noneIff : separate G r x y = none ↔ ∀ p, r (eval G x p) = r (eval G y p) := by
  rw [← bounded,separate,List.find?_eq_none]
  constructor
  · intro h w
    exact Decidable.byContradiction fun ne => h w (full w) (decide_eq_true ne)
  intro h w _ hit
  exact of_decide_eq_true hit (h w)

theorem noMiss [DecidableEq A] (closed : ClosedFragile G) (seen : Detects G r) :
    separate G r x y = none ↔ x = y := by
  rw [noneIff,← bounded]
  exact ⟨reconstruct closed seen,fun e _ => by rw [e]⟩

#print axioms noMiss
#print axioms bounded
#print axioms stableBound
#print axioms recoverIff
#print axioms noneIff
end Trial
end OperationalNetwork.Actica

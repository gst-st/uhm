import ActicaArena
import EchoGroup
set_option autoImplicit false

/-!
Two actions on the same eight labels. Both induce exactly the same
port changes on every history. One carries the central sign of the
quaternion multiplication table. The other adds the sign independently.
-/
namespace OperationalNetwork.Actica.Witness
open EchoGroup (A one minus ix labels)

def j : A := minus

def G : Arena A where
  names := labels
  full := EchoGroup.full
  e := one
  mul := EchoGroup.link
  left a := (EchoGroup.group a).2.1
  right a := (EchoGroup.group a).1
  assoc := EchoGroup.assoc
  access a := ⟨EchoGroup.back a,(EchoGroup.group a).2.2.2⟩

def xor (a b : A) : A := (a.1 ^^ b.1,a.2 ^^^ b.2)

def H : Arena A where
  names := labels
  full := EchoGroup.full
  e := one
  mul := xor
  left := by rintro ⟨b,i⟩; revert b i; decide
  right := by rintro ⟨b,i⟩; revert b i; decide
  assoc := by
    rintro ⟨p,i⟩ ⟨q,k⟩ ⟨r,l⟩
    exact Prod.ext (Bool.xor_assoc _ _ _) ((show ∀ i k l : Fin 4,
      (i ^^^ k) ^^^ l = i ^^^ (k ^^^ l) by decide) i k l)
  access := by
    rintro ⟨b,i⟩
    refine ⟨(b,i),?_⟩
    revert b i
    decide

private def ports (K : Arena A) (start : K.e = one)
    (visible : ∀ a x, (K.mul a x).2 = a.2 ^^^ x.2) : View K (Fin 4) where
  atPort x := x.2
  onto i := ⟨(false,i),rfl⟩
  stable a x y eq := by rw [visible,visible,eq]
  twice a x := by
    rw [visible,visible]
    exact (show ∀ i k : Fin 4, i ^^^ (i ^^^ k) = k by decide) _ _
  hidden := ⟨j,by rw [start]; decide,by rw [start]; rfl⟩
  visible := ⟨ix,by rw [start]; decide⟩

def V := ports G rfl (fun _ _ => rfl)
def U := ports H rfl (fun _ _ => rfl)

theorem sameStep (a x : A) : V.atPort (G.mul a x) = U.atPort (H.mul a x) := rfl

def execute (K : Arena A) : List A → A → A
  | [],x => x
  | a::w,x => execute K w (K.mul a x)

theorem sameFuture (w : List A) (x y : A) (eq : V.atPort x = U.atPort y) :
    V.atPort (execute G w x) = U.atPort (execute H w y) := by
  induction w generalizing x y with
  | nil => exact eq
  | cons a w ih => exact ih _ _ (congrArg (fun i : Fin 4 => a.2 ^^^ i) eq)

theorem fibre :
    Inside G V j ∧ j ≠ G.e ∧ ∀ k, Inside G V k → k = G.e ∨ k = j := by
  refine ⟨rfl,by decide,?_⟩
  rintro ⟨b,i⟩ h
  change i = 0 at h
  subst i
  cases b
  · exact .inl rfl
  exact .inr rfl

theorem flatFibre :
    Inside H U j ∧ j ≠ H.e ∧ ∀ k, Inside H U k → k = H.e ∨ k = j := fibre

theorem squared :
    ∀ a, ¬ Inside G V a → ∀ k, Inside G V k → k ≠ G.e → G.mul a a = k := by
  rintro ⟨b,i⟩ out k inside ne
  rw [(fibre.2.2 k inside).resolve_left ne]
  change i ≠ 0 at out
  change EchoGroup.link (b,i) (b,i) = minus
  revert b i
  decide

theorem notSquared :
    ¬ (∀ a, ¬ Inside H U a → ∀ k, Inside H U k → k ≠ H.e → H.mul a a = k) := by
  intro h
  have wrong := h ix (by exact (by decide : (1 : Fin 4) ≠ 0)) j flatFibre.1 flatFibre.2.1
  exact (by decide : H.mul ix ix ≠ j) wrong

/-- The same two commands recover the port in both experiments and
flip the hidden bit only in the first one. -/
theorem different : G.mul ix ix = j ∧ H.mul ix ix = H.e ∧ G.mul ix ix ≠ H.mul ix ix :=
  ⟨rfl,rfl,by decide⟩

def sameBit (x y : A) := x.1 = y.1

theorem bitLoss : Loss H sameBit where
  refl _ := rfl
  symm h := Eq.symm h
  trans h k := Eq.trans h k
  step a _ _ h := congrArg (fun p : Bool => a.1 ^^ p) h
  merges := ⟨one,ix,by decide,rfl⟩

theorem notFinest : ¬ Finest H U := by
  intro h
  have e : true = false := h sameBit bitLoss j H.e flatFibre.1
  contradiction

/-- Every stable loss in the first experiment identifies the hidden
signs. Only left stability of the loss is used. -/
theorem finest : Finest G V := by
  intro R loss u v same
  have collapse : R G.e j := by
    obtain ⟨x,y,diff,eq⟩ := loss.merges
    let t := G.mul (G.rev x) y
    have h : R G.e t := by
      have e := loss.step (G.rev x) x y eq
      rw [G.undo] at e
      exact e
    have ne : t ≠ G.e := fun e => diff (G.sameLeft ((G.undo x).trans e.symm))
    by_cases zero : V.atPort t = V.atPort G.e
    · exact ((fibre.2.2 t zero).resolve_left ne) ▸ h
    have next := loss.step t G.e t h
    rw [G.right,squared t zero j fibre.1 fibre.2.1] at next
    exact loss.trans h next
  have equal := V.stable (G.rev u) u v same
  rw [G.undo] at equal
  have first : R G.e (G.mul (G.rev u) v) := by
    rcases fibre.2.2 _ equal.symm with e|e
    · rw [e]
      exact loss.refl _
    rw [e]
    exact collapse
  have last := loss.step u _ _ first
  rwa [G.right,G.restore] at last

#print axioms sameFuture
#print axioms fibre
#print axioms flatFibre
#print axioms squared
#print axioms notSquared
#print axioms different
#print axioms finest
#print axioms notFinest
end OperationalNetwork.Actica.Witness

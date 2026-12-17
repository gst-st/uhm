import ActicaQuestions
import ActicaFusion
set_option autoImplicit false

/-! The generalized quaternion group of order sixteen. Every nontrivial
left-stable loss erases the same pair. The combined answers to all stable
binary questions erase a strictly larger set of distinctions. -/
namespace OperationalNetwork.Actica.Refinement

/-- The pair (p,i) stands for a^i b^p, where b² = a⁴ and b a = a⁻¹ b. -/
abbrev A := Bool × Fin 8

def product (x y : A) : A :=
  (x.1 ^^ y.1, if x.1 then x.2 - y.2 + (if y.1 then 4 else 0) else x.2 + y.2)

theorem assoc (x y z : A) :
    product (product x y) z = product x (product y z) := by
  obtain ⟨p,i⟩ := x
  obtain ⟨q,k⟩ := y
  obtain ⟨r,l⟩ := z
  apply Prod.ext (Bool.xor_assoc p q r)
  apply Fin.ext
  cases p <;> cases q <;> cases r <;>
    simp [product,Fin.val_add,Fin.val_sub] <;> omega

def a : A := (false,1)
def b : A := (true,0)
def j : A := (false,4)

def inverse (x : A) : A :=
  (x.1, if x.1 then x.2 + 4 else 0 - x.2)

def G : Arena A where
  names := [false,true].flatMap fun p => (List.finRange 8).map (fun i => (p,i))
  full := by
    rintro ⟨p,i⟩
    exact List.mem_flatMap.mpr ⟨p,by cases p <;> decide,
      List.mem_map.mpr ⟨i,List.mem_finRange i,rfl⟩⟩
  e := (false,0)
  mul := product
  left := by rintro ⟨p,i⟩; revert p i; decide
  right := by rintro ⟨p,i⟩; revert p i; decide
  assoc := assoc
  access := by
    rintro ⟨p,i⟩
    refine ⟨inverse (p,i),?_⟩
    revert p i
    decide

theorem sixteen : G.names.length = 16 ∧ G.names.Nodup := by decide

theorem noncommuting : ∃ x y, G.mul x y ≠ G.mul y x := ⟨a,b,by decide⟩

theorem reaches (x : A) (ne : x ≠ G.e) :
    x = j ∨ G.mul x x = j ∨ G.mul (G.mul x x) (G.mul x x) = j := by
  obtain ⟨p,i⟩ := x
  revert p i
  decide

/-- Move a collision to the start and propagate it to the common involution. -/
theorem shared {R : A → A → Prop} (loss : Loss G R) : R G.e j := by
  have double {x : A} (h : R G.e x) : R G.e (G.mul x x) := by
    have t := loss.step x _ _ h
    rw [G.right] at t
    exact loss.trans h t
  obtain ⟨x,ne,h⟩ := loss.atStart
  rcases reaches x ne with e | e | e
  · exact e ▸ h
  · exact e ▸ double h
  · exact e ▸ double (double h)

theorem missing : Missing G :=
  fun _ _ r s => ⟨G.e,j,by decide,shared r,shared s⟩

theorem bit : G.Question Prod.fst := by
  intro x y z eq
  exact congrArg (fun v => x.1 ^^ v) eq

theorem visible : ∃ x, G.point x ≠ G.point G.e :=
  G.visibleOfQuestion bit (x := b) (by decide)

def V : View G G.Port := G.view (G.hiddenOfNoncommuting noncommuting) visible

theorem blindSquare (x : A) : G.point (G.mul x x) = G.point G.e := by
  apply (G.pointEq _ _).mpr
  intro f h
  have t := h.twice x G.e
  rwa [G.right] at t

/-- Forgetting only the common involution is stable. Every binary test
also forgets a², which this incomplete record still distinguishes. -/
theorem strictRefinement :
    Loss G (Blend G j) ∧
    (∀ x y, Blend G j x y → V.atPort x = V.atPort y) ∧
    V.atPort (G.mul a a) = V.atPort G.e ∧ ¬ Blend G j (G.mul a a) G.e := by
  refine ⟨blendLoss (by decide) (by decide), ?_, blindSquare a, ?_⟩
  · rintro x y (rfl | rfl)
    · rfl
    have h : V.atPort j = V.atPort G.e := blindSquare b
    have t := V.stable y _ _ h
    rwa [G.right] at t
  unfold Blend
  decide

theorem notFinest : ¬ Finest G V := by
  intro h
  obtain ⟨loss,_,same,apart⟩ := strictRefinement
  exact apart (h _ loss _ _ same)

theorem notMaximal : ¬ Maximal G V :=
  fun h => notFinest ((fusionIff G V).mpr ⟨missing,h⟩)

theorem obstruction :
    (∃ x y, G.mul x y ≠ G.mul y x) ∧ Missing G ∧ ¬ Maximal G V ∧ ¬ Finest G V :=
  ⟨noncommuting,missing,notMaximal,notFinest⟩

#print axioms G
#print axioms sixteen
#print axioms V
#print axioms missing
#print axioms strictRefinement
#print axioms notFinest
#print axioms notMaximal
#print axioms obstruction
end OperationalNetwork.Actica.Refinement

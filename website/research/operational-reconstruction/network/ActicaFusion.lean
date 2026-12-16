import ActicaLocal
set_option autoImplicit false

/-! Test the obstruction without a presumed signal scale. Can any two
incomplete deterministic records jointly identify every preparation?
The choice of admissible records is essential: they must update under
left actions on the raw space. -/
namespace OperationalNetwork.Actica
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul

def Missing (G : Arena A) :=
  ∀ R S, Loss G R → Loss G S → ∃ x y, x ≠ y ∧ R x y ∧ S x y

def Maximal (G : Arena A) (V : View G I) :=
  ∀ R, Loss G R → (∀ x y, R x y → V.atPort x = V.atPort y) →
    ∀ x y, V.atPort x = V.atPort y → R x y

theorem Finest.shared (h : Finest G V) : Missing G := by
  intro R S r s
  obtain ⟨k,ne,eq⟩ := V.hidden
  exact ⟨k,G.e,ne,h R r _ _ eq,h S s _ _ eq⟩

/-- No assumption about groups, numbers of fibres or sizes of
observations is needed for the intersection argument. -/
theorem fusionIff (G : Arena A) (V : View G I) :
    Finest G V ↔ Missing G ∧ Maximal G V := by
  constructor
  · exact fun h => ⟨h.shared,fun R r _ => h R r⟩
  rintro ⟨missing,best⟩ R r
  let T := fun x y => R x y ∧ V.atPort x = V.atPort y
  have t : Loss G T := {
    refl := fun x => ⟨r.refl x,rfl⟩
    symm := fun p => ⟨r.symm p.1,p.2.symm⟩
    trans := fun p q => ⟨r.trans p.1 q.1,p.2.trans q.2⟩
    step := fun a x y p => ⟨r.step a x y p.1,V.stable a x y p.2⟩
    merges := missing _ _ r V.eqv
  }
  exact fun x y eq => (best T t (fun _ _ e => e.2) x y eq).1

variable [DecidableEq A]

theorem Pairing.maximal (P : Pairing V) : Maximal G V := by
  intro R r refines x y same
  obtain ⟨k,diff,e⟩ := r.atStart
  have eq := (P.only k (refines _ _ e).symm).resolve_left diff
  rcases (P.fibre _ _).mp same with rfl|rfl
  · exact r.refl _
  have h := r.step x _ _ e
  rwa [G.right,eq] at h

theorem Pairing.twoRecords (P : Pairing V) : Finest G V ↔ Missing G :=
  ⟨Finest.shared,fun h => (fusionIff G V).mpr ⟨h,P.maximal⟩⟩

theorem Pairing.indivisible [DecidableEq I] (P : Pairing V) (F : Pairing.Frame V) :
    (P.menu F).Local ↔ Missing G :=
  (P.localIff F).trans P.twoRecords

omit [DecidableEq A] in
/-- A failed square test on a moving command constructs a second
record. It erases the order within pairs related by the command on
the right. It keeps exactly the distinction needed to repair the
original loss, even without a two-point bound on the fibres. -/
theorem repair {a : A} (out : ¬ Inside G V a) (short : a ◇ a = G.e) :
    Loss G (Blend G a) ∧ ∀ x y, V.atPort x = V.atPort y → Blend G a x y → x = y := by
  have ne : a ≠ G.e := fun eq => out (by rw [eq]; rfl)
  refine ⟨blendLoss ne short,?_⟩
  intro x y eq b
  rcases b with done|e
  · exact done
  obtain ⟨z,h⟩ := G.access y
  have t := V.stable z _ _ eq
  rw [e,← G.assoc,h,G.left] at t
  exact False.elim (out t)

variable [DecidableEq I]

/-- A counter-test is computable directly on raw preparations, even
when no experiment has yet been run with signed counts. -/
def splitTest (G : Arena A) (V : View G I) :=
  G.names.find? fun a => decide (V.atPort a ≠ V.atPort G.e ∧ G.mul a a = G.e)

theorem splitSound {a : A} (t : splitTest G V = some a) :
    Loss G (Blend G a) ∧ ∀ x y, V.atPort x = V.atPort y → Blend G a x y → x = y := by
  unfold splitTest at t
  have pass := List.find?_some t
  have p : V.atPort a ≠ V.atPort G.e ∧ a ◇ a = G.e :=
    of_decide_eq_true pass
  exact repair p.1 p.2

theorem Pairing.splitIff (P : Pairing V) (F : Pairing.Frame V) :
    splitTest G V = none ↔ (P.menu F).Local := by
  simp only [P.localIff,splitTest,List.find?_eq_none,decide_eq_true_eq]
  constructor
  · intro clear
    apply Square.finest
    intro a out k h d
    rcases P.only _ (V.square a) with short|long
    · have bad := clear _ (G.full a)
      exact False.elim (bad ⟨out,short⟩)
    exact long.trans ((P.only k h).resolve_left d).symm
  intro best a _
  exact fun p => best.long p.1 p.2

#print axioms fusionIff
#print axioms Pairing.indivisible
#print axioms splitSound
#print axioms Pairing.splitIff
end OperationalNetwork.Actica

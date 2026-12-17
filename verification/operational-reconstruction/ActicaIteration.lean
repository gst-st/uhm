import ActicaSupport
import ActicaCountermodels
import InquiryCompression
set_option autoImplicit false

namespace UHM.ActicaIteration
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open ActicaSupport

variable {S : Actica13Sig} {A : S.EndCat.Obj} {e : S.C.Obj}
    {F : Strict2FunctorP S.EndCat S.C}

abbrev code (F : Strict2FunctorP S.EndCat S.C) (A : S.EndCat.Obj) (e : S.C.Obj) (i : Nat) :=
  F.obj (S.ρ (stages S A e i))

/-- A-7 and A-8 have separate existential quantifiers. The fields refer
to the SAME selected operation. Only its stages need faithful encoding. -/
structure Link (S : Actica13Sig) (F : Strict2FunctorP S.EndCat S.C)
    (A : S.EndCat.Obj) (e : S.C.Obj) : Prop where
  realize : SatA4 S
  aligned : ∀ x, ObjEquiv S.C ((S.eval (S.ρ (F.obj A))).obj (F.obj (S.ρ x)))
    (F.obj (S.ρ ((S.eval A).obj x)))
  skeletal : ∀ x y, ObjEquiv S.C x y → x = y
  stages_ok : Cofinal.Chain (Arrow S) (stages S A e)
  reflect : ∀ i j, code (S := S) F A e i = code (S := S) F A e j →
    Arrow S (stages S A e i) (stages S A e j)

local notation "c" => code (S := S) F A e

theorem advances (h : Link S F A e) (i : Nat) : S.act (F.obj A) (c i) = c (i+1) := by
  rw [h.realize]
  exact h.skeletal _ _ (h.aligned _)

theorem apart (h : Link S F A e) (i j : Nat) (lt : i < j) : c i ≠ c j :=
  fun eq => no_reverse h.stages_ok lt (h.reflect i j eq)

/-- If the activation visits its own name even once, the name cannot
be a fixed point. No composition assumption is used here. -/
theorem encounter (h : Link S F A e) {i : Nat} (meet : F.obj A = c i) :
    S.act (F.obj A) (F.obj A) ≠ F.obj A := by
  intro fix
  exact apart h i (i+1) (Nat.lt_succ_self i)
    (meet.symm.trans (fix.symm.trans ((congrArg (S.act (F.obj A)) meet).trans (advances h i))))

theorem single_test (h : Link S F A e) (localLaw :
    S.act (S.act (F.obj A) (F.obj A)) (c 0) = S.act (F.obj A) (S.act (F.obj A) (c 0))) :
    S.act (F.obj A) (F.obj A) ≠ F.obj A :=
  Iteration.first _ _ _ (advances h) (apart h 1 2 (by decide)) localLaw

theorem unbounded (h : Link S F A e) (sq : Iteration.Square S.act (F.obj A) c)
    {i j : Nat} (lt : i < j) :
    let d := Iteration.name S.act (F.obj A)
    d i ≠ d j ∧ S.act (d i) (c 0) ≠ S.act (d j) (c 0) :=
  ⟨Iteration.moving _ _ _ (advances h) sq (apart h) lt,
   Iteration.distinguished _ _ _ (advances h) sq (apart h) lt⟩

section Witness
open ActicaCountermodels
def unitTable : Table Unit := ⟨(),fun _ x => x,fun _ => rfl⟩
abbrev M := source unitTable
abbrev base : Nat × Unit := (0,())
abbrev inc : Nat × Unit := (1,())
abbrev emb := idStrict2Functor (level Unit)

theorem linked : Link M emb inc base := by
  refine ⟨articulation unitTable,fun _ => objEquiv_refl _ _,fun x y => (equivalentLevel x y).mp,
    ?_,fun _ _ eq => ⟨⟨.inr eq⟩⟩⟩
  refine ⟨fun x => ⟨M.C.id1 x⟩,?_,fun n => ⟨coOrbitStep M inc base
    ⟨.inl (Nat.lt_succ_self 0)⟩ n⟩,?_⟩
  · rintro x y z ⟨f⟩ ⟨g⟩
    exact ⟨M.C.comp1 f g⟩
  rintro ⟨u,rep⟩
  obtain ⟨h⟩ := (rep (u.1+1,())).mp ⟨u.1+1,⟨⟨.inr (orbit unitTable _)⟩⟩⟩
  rcases h.down with lt|eq
  · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
  · exact (Nat.ne_of_lt (Nat.lt_succ_self u.1)) (congrArg Prod.fst eq)

theorem additive : ∀ b x, M.act (M.act b b) x = M.act b (M.act b x) := by
  intro b x
  exact Prod.ext (Nat.add_assoc x.1 b.1 b.1).symm rfl

theorem witness : SatAll13Act M ∧ M.act base base = base ∧
    ∀ i j, i < j → Iteration.name M.act inc i ≠ Iteration.name M.act inc j :=
  ⟨allThirteen unitTable,rfl,fun _ _ lt => (unbounded linked (fun _ _ => additive _ _) lt).1⟩

end Witness
end UHM.ActicaIteration

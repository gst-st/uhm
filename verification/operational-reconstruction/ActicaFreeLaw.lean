import ActicaRealization
set_option autoImplicit false

/-! Equations between programs made only from the supplied inputs and
the actual binary action. The hypotheses are equations at the same
tuple, not universally quantified identities of the whole source.
No observation map, choice of representatives or decidability is used. -/
namespace UHM.FreeLaw

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Metatheory.Diakrisis13
open UHM.ActicaCountermodels

inductive Tree (I : Type)
  | var (i : I)
  | app (s t : Tree I)

variable {I X : Type}

def eval (act : X → X → X) (p : I → X) : Tree I → X
  | .var i => p i
  | .app s t => act (eval act p s) (eval act p t)

structure Congruence (C : Tree I → Tree I → Prop) : Prop where
  equiv : Equivalence C
  app : ∀ {s s' t t'}, C s s' → C t t' → C (.app s t) (.app s' t')

theorem kernel (act : X → X → X) (p : I → X) :
    Congruence (fun s t => eval act p s = eval act p t) := by
  refine ⟨⟨fun _ => rfl, Eq.symm, Eq.trans⟩,?_⟩
  intro _ _ _ _ h k
  rw [eval,eval,h,k]

/-- One and the same realized activation witnesses A-6, A-7 and A-8. -/
def Common (S : Actica13Sig) (A : S.EndCat.Obj) :=
  S.IsA A ∧
  (∃ x, ¬ ObjEquiv S.EndCat (S.ρ ((S.eval A).obj x)) (S.ρ x)) ∧
  (∃ ι, S.ι_cand = some ι ∧ ∀ x, ObjEquiv S.C
     ((S.eval (S.ρ (ι.obj A))).obj (ι.obj (S.ρ x)))
     (ι.obj (S.ρ ((S.eval A).obj x)))) ∧
  (∃ a, S.IsAnchor a ∧ ∃ f : S.C.Hom1 ((S.eval A).obj a) a,
    ∀ u, CoOrbitRepEquiv S A a f u → False)

def Joint (S : Actica13Sig) :=
  SatAll13Act S ∧ SatA5_inj S ∧ ∃ A, Common S A

theorem vertical (T : Table X) : Common (source T) (1,T.idle) := by
  let a := (0,T.idle)
  let d := (1,T.idle)
  have active : (source T).IsA d := fun h => Nat.one_ne_zero (congrArg Prod.fst h)
  have action : ((source T).eval d).obj a = d := Prod.ext rfl (T.rest _)
  refine ⟨active,⟨a,fun h => active (action.symm.trans ((equivalentLevel _ _).mp h))⟩,
    ⟨idStrict2Functor _,rfl,fun _ => objEquiv_refl _ _⟩,
    ⟨a,rfl,⟨.inl (Nat.lt_succ_self 0)⟩,?_⟩⟩
  intro u r
  let b := (u.1+1,T.idle)
  have atB : CoOrbitColimObj (source T) d a b := ⟨u.1+1,⟨.inr (orbit T _)⟩⟩
  have bad : desc u b := (r.toRep b atB).down
  rcases bad with lt|eq
  · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
  · exact (Nat.ne_of_lt (Nat.lt_succ_self u.1)) (congrArg Prod.fst eq)

abbrev lift (act : X → X → X) := source (ActicaRealization.table act)

def embed (x : X) : Nat × Option X := (0,some x)

theorem liftJoint (act : X → X → X) : Joint (lift act) :=
  ⟨allThirteen _,injective _,_,vertical _⟩

/-- The embedding respects nested applications in either slot. -/
theorem liftEval (act : X → X → X) (p : I → X) (t : Tree I) :
    eval (lift act).act (embed ∘ p) t = embed (eval act p t) := by
  induction t with
  | var => rfl
  | app a b l r =>
    rw [eval,l,r]
    rfl

variable {C : Tree I → Tree I → Prop}

def Congruence.relation (h : Congruence C) : Setoid (Tree I) := ⟨C,h.equiv⟩

def Congruence.op (h : Congruence C) :
    Quotient h.relation → Quotient h.relation → Quotient h.relation :=
  fun a b => Quotient.liftOn₂ a b (fun s t => Quotient.mk h.relation (.app s t))
    (fun _ _ _ _ e f => Quotient.sound (h.app e f))

def Congruence.input (h : Congruence C) (i : I) : Quotient h.relation :=
  Quotient.mk h.relation (.var i)

theorem Congruence.factor (h : Congruence C) (t : Tree I) :
    eval h.op h.input t = Quotient.mk h.relation t := by
  induction t with
  | var => rfl
  | app a b l r =>
    rw [eval,l,r]
    rfl

theorem Congruence.exactly (h : Congruence C) (s t : Tree I) :
    Quotient.mk h.relation s = Quotient.mk h.relation t ↔ C s t :=
  ⟨Quotient.exact,fun e => Quotient.sound (show h.relation.r s t from e)⟩

/-- All trees denote admissible activations, and the original
congruence is recovered both as equality and as object equivalence.
The vertical activation never identifies distinct classes. -/
theorem realization (h : Congruence C) :
    ∃ S : Actica13Sig, Joint S ∧ ∃ p : I → S.C.Obj,
      (∀ s, S.IsA (S.ρ (eval S.act p s))) ∧
      (∀ s t, eval S.act p s = eval S.act p t ↔ C s t) ∧
      ∃ A, Common S A ∧ ∀ s t m n,
        ObjEquiv S.C (iterA S A m (eval S.act p s)) (iterA S A n (eval S.act p t)) ↔
          m = n ∧ C s t := by
  let T := ActicaRealization.table h.op
  let S := source T
  let d := (1,T.idle)
  let tag (n : Nat) (s : Tree I) := (n, some (Quotient.mk h.relation s))
  let p := embed ∘ h.input
  have actual (s : Tree I) : eval S.act p s = tag 0 s :=
    (liftEval h.op h.input s).trans (congrArg embed (h.factor s))
  have advance (s : Tree I) (n : Nat) : iterA S d n (eval S.act p s) = tag n s := by
    induction n with
    | zero => exact actual s
    | succ n ih => rw [iterA,ih]; rfl
  refine ⟨S,liftJoint h.op,p,?_,?_,d,vertical T,?_⟩
  · intro s
    rw [actual]
    exact (ActicaRealization.realized h.op).2.2.1 _
  · intro s t
    rw [actual,actual]
    exact ⟨fun e => (h.exactly _ _).mp (Option.some.inj (congrArg Prod.snd e)),
      fun e => Prod.ext rfl (congrArg some ((h.exactly _ _).mpr e))⟩
  · intro s t m n
    rw [advance,advance,equivalentLevel]
    simp only [tag,Prod.mk.injEq,Option.some.injEq,h.exactly]

theorem profile :
    Congruence C ↔ ∃ S : Actica13Sig, Joint S ∧ ∃ p : I → S.C.Obj,
      ∀ s t, eval S.act p s = eval S.act p t ↔ C s t := by
  constructor
  · intro h
    obtain ⟨S,ok,p,_,eq,_⟩ := realization h
    exact ⟨S,ok,p,eq⟩
  rintro ⟨S,_,p,eq⟩
  have same : (fun a b => eval S.act p a = eval S.act p b) = C :=
    funext fun a => funext fun b => propext (eq a b)
  exact same ▸ kernel S.act p

/-- Finite derivations from a possibly infinite set of ground equations. -/
inductive Generated (E : Tree I → Tree I → Prop) : Tree I → Tree I → Prop
  | given {s t} : E s t → Generated E s t
  | refl (s) : Generated E s s
  | symm {s t} : Generated E s t → Generated E t s
  | trans {s t u} : Generated E s t → Generated E t u → Generated E s u
  | app {s s' t t'} : Generated E s s' → Generated E t t' →
      Generated E (.app s t) (.app s' t')

variable {E : Tree I → Tree I → Prop} {s t : Tree I}

theorem generated : Congruence (Generated E) :=
  ⟨⟨Generated.refl,Generated.symm,Generated.trans⟩,Generated.app⟩

theorem least (h : Congruence C) (inc : ∀ a b, E a b → C a b)
    (d : Generated E s t) : C s t := by
  induction d with
  | given e => exact inc _ _ e
  | refl => exact h.equiv.refl _
  | symm _ ih => exact h.equiv.symm ih
  | trans _ _ l r => exact h.equiv.trans l r
  | app _ _ l r => exact h.app l r

theorem consequences :
    (∀ S : Actica13Sig, Joint S → ∀ p : I → S.C.Obj,
      (∀ a b, E a b → eval S.act p a = eval S.act p b) →
      eval S.act p s = eval S.act p t) ↔ Generated E s t := by
  constructor
  · intro law
    obtain ⟨S,h,p,_,eq,_⟩ := realization (generated (E := E))
    exact (eq _ _).mp (law S h p (fun a b e => (eq a b).mpr (.given e)))
  intro deriv S _ p premise
  exact least (kernel S.act p) premise deriv

theorem unconditional :
    (∀ S : Actica13Sig, Joint S → ∀ p : I → S.C.Obj,
      eval S.act p s = eval S.act p t) ↔ s = t := by
  constructor
  · intro law
    have free : Congruence (@Eq (Tree I)) :=
      ⟨⟨fun _ => rfl, Eq.symm, Eq.trans⟩, fun h k => congr (congrArg Tree.app h) k⟩
    obtain ⟨S,h,p,_,eq,_⟩ := realization free
    exact (eq _ _).mp (law S h p)
  exact fun eq _ _ _ => congrArg _ eq

open Lean Elab Command in
run_cmd
  for decl in [``kernel, ``vertical, ``liftJoint, ``liftEval, ``Congruence.factor,
      ``Congruence.exactly, ``realization, ``profile, ``generated, ``least,
      ``consequences, ``unconditional] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.FreeLaw

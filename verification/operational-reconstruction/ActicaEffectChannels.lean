import MathFoundations.Autogeny.Autopoiema
set_option autoImplicit false

/-! Change state, description and resource in that order between two
certified calls. A comparison of organizations requires two permitted
calls with valid outputs. Only the endpoints come with this guarantee. -/
namespace UHM.EffectChannels
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema

structure Input (M : AutRealObj) where
  state : M.S
  program : M.P
  resource : M.R

variable {M : AutRealObj}

def Input.admitted (u : Input M) :=
  M.Admissible u.state u.program u.resource

def Input.output (u : Input M) :=
  M.prod u.state u.program u.resource

def Input.success (u : Input M) :=
  ∃ t, u.output = some t ∧ M.Valid t

def Input.effect (u : Input M) := u.output.map M.sem

structure Ready (u : Input M) : Prop where
  admitted : u.admitted
  success : u.success

structure Changes (u v : Input M) : Prop where
  left : Ready u
  right : Ready v
  different : u.effect ≠ v.effect

theorem Changes.witness {u v : Input M} (h : Changes u v) :
    ∃ a b, u.output = some a ∧ v.output = some b ∧
      M.Valid a ∧ M.Valid b ∧ M.sem a ≠ M.sem b := by
  obtain ⟨a,ha,va⟩ := h.left.success
  obtain ⟨b,hb,vb⟩ := h.right.success
  refine ⟨a,b,ha,hb,va,vb,fun same => h.different ?_⟩
  rw [Input.effect,Input.effect,ha,hb,Option.map_some,Option.map_some,same]

variable (C : SelfReproCert M)

def own (x : M.S) : Input M := ⟨x,M.desc x,C.witnessRes x⟩
def byState (x y : M.S) : Input M := ⟨y,M.desc x,C.witnessRes x⟩
def byDesc (x y : M.S) : Input M := ⟨y,M.desc y,C.witnessRes x⟩

structure Mixed (x y : M.S) : Prop where
  state : Ready (byState C x y)
  description : Ready (byDesc C x y)

variable {x y : M.S}

theorem certified (hx : M.Valid x) :
    Ready (own C x) ∧ (own C x).effect = some (M.sem x) := by
  obtain ⟨t,run,valid,same⟩ := C.defined_next x hx
  refine ⟨⟨C.admissible x hx,t,run,valid⟩,?_⟩
  change (M.prod x (M.desc x) (C.witnessRes x)).map M.sem = _
  rw [run,Option.map_some,same]

/-- Decidability is needed only on the scale of a separating test. The
three alternatives refer to this particular order of substitutions. -/
theorem locate (hx : M.Valid x) (hy : M.Valid y) (mix : Mixed C x y)
    {Z : Type} [DecidableEq Z] (q : M.O → Z) (apart : q (M.sem x) ≠ q (M.sem y)) :
    Changes (own C x) (byState C x y) ∨
    Changes (byState C x y) (byDesc C x y) ∨
    Changes (byDesc C x y) (own C y) := by
  obtain ⟨left,start⟩ := certified C hx
  obtain ⟨right,finish⟩ := certified C hy
  let test := Option.map q
  by_cases a : test (own C x).effect = test (byState C x y).effect
  · by_cases b : test (byState C x y).effect = test (byDesc C x y).effect
    · refine .inr (.inr ⟨mix.description,right,fun e => apart ?_⟩)
      have h := (a.trans b).trans (congrArg test e)
      rw [start,finish] at h
      exact Option.some.inj h
    · exact .inr (.inl ⟨mix.state,mix.description,fun e => b (congrArg test e)⟩)
  · exact .inl ⟨left,mix.state,fun e => a (congrArg test e)⟩

/-- If the two outer substitutions are neutral, the description must
matter at fixed state y and fixed resource supplied for x. -/
theorem description (hx : M.Valid x) (hy : M.Valid y) (mix : Mixed C x y)
    (apart : M.sem x ≠ M.sem y)
    (state : (own C x).effect = (byState C x y).effect)
    (resource : (byDesc C x y).effect = (own C y).effect) :
    Changes (byState C x y) (byDesc C x y) := by
  refine ⟨mix.state,mix.description,fun e => apart (Option.some.inj ?_)⟩
  rw [← (certified C hx).2,← (certified C hy).2]
  exact (state.trans e).trans resource

/-- A proposed erasure must work under substitution at a common state
and resource. Its law is tested on successful permitted calls, including
calls outside the certified diagonal. -/
def ProgramView (M : AutRealObj) {Z : Type} (view : M.P → Z) : Prop :=
  ∀ (s : M.S) (p q : M.P) (r : M.R), view p = view q →
    Ready (M := M) ⟨s,p,r⟩ → Ready (M := M) ⟨s,q,r⟩ →
    Input.effect (M := M) ⟨s,p,r⟩ = Input.effect (M := M) ⟨s,q,r⟩

theorem ProgramView.separates {Z : Type} {view : M.P → Z} (h : ProgramView M view)
    (change : Changes (byState C x y) (byDesc C x y)) :
    view (M.desc x) ≠ view (M.desc y) :=
  fun e => change.different (h y _ _ (C.witnessRes x) e change.left change.right)

/-- The same valid seed tests both descriptions. Agreement of the test
on each organization is an independent calibration of this evaluator. -/
def Calibrated (M : AutRealObj) (seed : M.S) (q : M.O → M.Obs) : Prop :=
  M.Valid seed ∧ ∀ x, M.Valid x → ∃ t,
    M.ev (M.desc x) seed = some t ∧ M.Valid t ∧ M.obs t = q (M.sem x)

theorem Calibrated.apart {seed a b : M.S} {q : M.O → M.Obs}
    (h : Calibrated M seed q) (hx : M.Valid x) (hy : M.Valid y)
    (first : M.ev (M.desc x) seed = some a) (second : M.ev (M.desc y) seed = some b)
    (ne : M.obs a ≠ M.obs b) : q (M.sem x) ≠ q (M.sem y) := by
  obtain ⟨u,hu,_,eu⟩ := h.2 x hx
  obtain ⟨v,hv,_,ev⟩ := h.2 y hy
  rw [Option.some.inj (hu.symm.trans first)] at eu
  rw [Option.some.inj (hv.symm.trans second)] at ev
  exact fun e => ne ((eu.trans e).trans ev.symm)

namespace Controls

inductive Wire where
  | state | program | resource

def bit : Wire → Bool → Bool → Bool → Bool
  | .state, s, _, _ => s
  | .program, _, p, _ => p
  | .resource, _, _, r => r

/-- The visible phase flips on every production. The first bit denotes
organization. The program can announce it even when production ignores
the program. All three realizations charge the same positive tariffs. -/
abbrev model (w : Wire) (announce : Bool) : AutRealObj where
  S := Bool × Bool
  P := Bool
  R := Bool
  O := Bool
  ev p _ := some (false,p)
  prod s p r := some (bit w s.1 p r,!s.2)
  desc s := match w with
    | .program => s.1
    | .state | .resource => announce && s.1
  sem := Prod.fst
  Valid _ := True
  Goal s := s.1 = true
  Admissible _ _ _ := True
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Bool
  obs := Prod.snd
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

def cert (w : Wire) (announce : Bool) : SelfReproCert (model w announce) where
  witnessRes s := match w with
    | .resource => s.1
    | .state | .program => false
  admissible _ _ := trivial
  defined_next s _ := by
    cases w <;> exact ⟨(s.1,!s.2),rfl,trivial,rfl⟩

abbrev lo := (false,false)
abbrev hi := (true,false)

private theorem ready (w : Wire) (b : Bool) (i : Input (model w b)) : Ready i :=
  ⟨trivial,_,rfl,trivial⟩

theorem crossed (w : Wire) (b : Bool) : Mixed (cert w b) lo hi :=
  ⟨ready _ _ _,ready _ _ _⟩

/-- All three routes admit exactly the same separating probe. The phase
display agrees both before and after their respective certified calls. -/
theorem sameReadings (w : Wire) :
    let A := model w true
    Calibrated A lo id ∧
    A.ev (A.desc lo) lo = some lo ∧ A.ev (A.desc hi) lo = some (false,true) ∧
    ObsEquiv A lo hi ∧
    (own (cert w true) lo).output = some (false,true) ∧
    (own (cert w true) hi).output = some (true,true) ∧
    ObsEquiv A (false,true) (true,true) := by
  cases w <;> exact ⟨⟨trivial,fun s _ => ⟨(false,s.1),rfl,trivial,rfl⟩⟩,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem stateOnly (b : Bool) :
    let B := cert .state b
    Changes (own B lo) (byState B lo hi) ∧
    (byState B lo hi).output = (byDesc B lo hi).output ∧
    (byDesc B lo hi).output = (own B hi).output :=
  ⟨⟨ready _ _ _,ready _ _ _,fun e => Bool.noConfusion (Option.some.inj e)⟩,rfl,rfl⟩

theorem resourceOnly (b : Bool) :
    let B := cert .resource b
    (own B lo).output = (byState B lo hi).output ∧
    (byState B lo hi).output = (byDesc B lo hi).output ∧
    Changes (byDesc B lo hi) (own B hi) :=
  ⟨rfl,rfl,⟨ready _ _ _,ready _ _ _,fun e => Bool.noConfusion (Option.some.inj e)⟩⟩

theorem programOnly :
    let B := cert .program true
    (own B lo).output = (byState B lo hi).output ∧
    Changes (byState B lo hi) (byDesc B lo hi) ∧
    (byDesc B lo hi).output = (own B hi).output :=
  ⟨rfl,description _ trivial trivial (crossed _ _) (fun e => Bool.noConfusion e) rfl rfl,rfl⟩

/-- Both side channels still operate if the supplied programs coincide. -/
theorem silent :
    (model .state false).desc lo = (model .state false).desc hi ∧
    (model .resource false).desc lo = (model .resource false).desc hi ∧
    (cert .state false).witnessRes lo = (cert .state false).witnessRes hi ∧
    (cert .resource false).witnessRes lo ≠ (cert .resource false).witnessRes hi :=
  ⟨rfl,rfl,rfl,fun e => Bool.noConfusion e⟩

/-- A mismatched program may be prohibited despite a defined output,
or permissible despite lack of an output. The diagonal is unchanged. -/
abbrev guarded (permit : Bool) : AutRealObj :=
  { model .program true with
    Admissible s p _ := permit = true ∨ p = s.1
    prod s p _ := if permit = true ∧ p ≠ s.1 then none else some (p,!s.2) }

def guardedCert (permit : Bool) : SelfReproCert (guarded permit) where
  witnessRes _ := false
  admissible _ _ := .inr rfl
  defined_next s _ := by
    refine ⟨(s.1,!s.2),?_,trivial,rfl⟩
    exact ite_eq_right (fun h => h.2 rfl)

theorem prohibited :
    let B := guardedCert false
    ¬ (byState B lo hi).admitted ∧ (byState B lo hi).success ∧ ¬ Mixed B lo hi := by
  intro B
  have no : ¬ (byState B lo hi).admitted := by
    rintro (e|e) <;> exact Bool.noConfusion e
  exact ⟨no,⟨_,rfl,trivial⟩,fun h => no h.state.admitted⟩

theorem refused :
    let B := guardedCert true
    let u := byState B lo hi
    u.admitted ∧ u.output = none ∧ (own B lo).effect ≠ u.effect ∧
      ¬ Changes (own B lo) u := by
  intro B u
  have fail : u.output = none := rfl
  refine ⟨.inl rfl,fail,?_,fun h => ?_⟩
  · rw [(certified B (x := lo) trivial).2,Input.effect,fail]
    exact fun e => nomatch e
  obtain ⟨_,eq,_⟩ := h.right.success
  exact nomatch fail.symm.trans eq

/-- Erasing the visible bit completely is compatible with preserving
a nonconstant organization. -/
abbrev reset : AutRealObj :=
  { model .state false with prod s _ _ := some (s.1,false) }

def resetCert : SelfReproCert reset where
  witnessRes _ := false
  admissible _ _ := trivial
  defined_next s _ := ⟨(s.1,false),rfl,trivial,rfl⟩

theorem erased :
    reset.sem lo ≠ reset.sem hi ∧ reset.obs lo ≠ reset.obs (false,true) ∧
    reset.sem lo = reset.sem (false,true) ∧
    (own resetCert lo).output = (own resetCert (false,true)).output :=
  ⟨fun e => Bool.noConfusion e,fun e => Bool.noConfusion e,rfl,rfl⟩

end Controls
end UHM.EffectChannels

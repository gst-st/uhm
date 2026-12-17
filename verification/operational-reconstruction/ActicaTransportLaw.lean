import ActicaSelfTrace
import InquirySymmetry
set_option autoImplicit false

/-! The typed Autogeny transport maps a *set* of feasible successors.
When does it map the successor chosen by the source? -/
namespace UHM.TransportLaw
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry.Symmetry
open SelfTrace
variable {M N : AutRealObj}

def move (F : AutRealHom1 M N) (x : State M) : State N :=
  ⟨F.fS x.val,F.presValid _ x.property⟩

def Realizes (x y : State M) (r : M.R) :=
  M.Admissible x.val (M.desc x.val) r ∧
  M.prod x.val (M.desc x.val) r = some y.val ∧ org y = org x

def Possible (x y : State M) := ∃ r, Realizes x y r

theorem maps (F : AutRealHom1 M N) {x y : State M} {r : M.R}
    (ok : Realizes x y r) : Realizes (move F x) (move F y) (F.fR r) := by
  obtain ⟨adm,exec,same⟩ := ok
  have input := F.presAdm _ _ _ adm
  have output := F.commProd _ _ _ _ exec
  rw [F.commDesc] at input output
  exact ⟨input,output,(F.commSem y.val).symm.trans
    ((congrArg F.fO same).trans (F.commSem x.val))⟩

theorem possible (C : SelfReproCert M) (x : State M) : Possible x (update C x) :=
  ⟨_,executes C x⟩

/-- Equality of resource tokens is sufficient but too strong. Exact
agreement asks only that the target's chosen input and the translated
input give the same production result. -/
theorem exact (F : AutRealHom1 M N) (C : SelfReproCert M)
    (B : SelfReproCert N) (x : State M) :
    move F (update C x) = update B (move F x) ↔
      N.prod (F.fS x.val) (N.desc (F.fS x.val)) (F.fR (C.witnessRes x.val)) =
        call B (move F x) := by
  have ok := maps F (x := x) (y := update C x) (r := C.witnessRes x.val) (executes C x)
  rw [(executes B _).2.1]
  change _ ↔ N.prod (move F x).val (N.desc (move F x).val) _ = _
  rw [ok.2.1]
  exact ⟨fun e => congrArg some (congrArg Subtype.val e),
    fun e => Subtype.ext (Option.some.inj e)⟩

theorem forced (F : AutRealHom1 M N) (C : SelfReproCert M)
    (B : SelfReproCert N) (x : State M)
    (uniq : ∀ y z, Possible (move F x) y → Possible (move F x) z → y = z) :
    move F (update C x) = update B (move F x) :=
  uniq _ _ ⟨_,maps F (x := x) (y := update C x) (r := C.witnessRes x.val)
    (executes C x)⟩ (possible B _)

theorem eval (F : AutRealHom1 M N) {x y : M.S} {z : N.S}
    (src : M.ev (M.desc x) x = some y)
    (dst : N.ev (N.desc (F.fS x)) (F.fS x) = some z) : F.fS y = z := by
  have h := F.commEv _ _ _ src
  rw [F.commDesc,dst] at h
  exact (Option.some.inj h).symm

section Selection
variable {G I : Type} (a : Action G (State M) (State M))
    (chart : Chart a I) (moveX : G → AutRealHom1 M M)
    (act : ∀ g x, a.onX g x = move (moveX g) x)
    (actY : ∀ g x, a.onY g x = move (moveX g) x)

include moveX act actY

theorem compatible : Good a Possible := by
  rintro g x y ⟨r,h⟩
  rw [act,actY]
  exact ⟨_,maps (moveX g) h⟩

/-- The left-hand side includes an executable resource function. A
resolver, not a choice over existence proofs, supplies actual inputs. -/
theorem implement
    (resolve : ∀ x y : State M, Possible x y → {r : M.R // Realizes x y r}) :
    (∃ f : State M → State M, Commutes a f ∧
      ∃ w : State M → M.R, ∀ x, Realizes x (f x) (w x)) ↔
    ∃ out : I → State M, ∀ i,
      Possible (chart.rep i) (out i) ∧ Fixed a (chart.rep i) (out i) := by
  rw [← selection a chart _ (compatible a moveX act actY)]
  constructor
  · rintro ⟨f,comm,w,ok⟩
    exact ⟨f,comm,fun x => ⟨_,ok x⟩⟩
  rintro ⟨f,comm,ok⟩
  exact ⟨f,comm,fun x => (resolve _ _ (ok x)).val,fun x => (resolve _ _ (ok x)).property⟩
end Selection

section Fork
/-- Two resources, one organization bit. The same swap exchanges either
two different outputs or just the two tokens for a common output. -/
abbrev X := Bool × Option Bool
def mirror (x : X) : X := (x.1,x.2.map Bool.not)
def output (branch : Bool) (x : X) (r : Bool) : X :=
  (x.1, if branch then some r else none)

abbrev machine (branch : Bool) : AutRealObj where
  S := X
  P := X
  R := Bool
  O := Bool
  ev p _ := some p
  prod x _ r := some (output branch x r)
  desc := id
  sem := Prod.fst
  Valid _ := True
  Goal x := x.1 = true
  Admissible _ _ _ := True
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := X
  obs := id
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

def cert (b r : Bool) : SelfReproCert (machine b) where
  witnessRes _ := r
  admissible _ _ := trivial
  defined_next x _ := ⟨output b x r,rfl,trivial,rfl⟩

def swap (b : Bool) : AutRealHom1 (machine b) (machine b) where
  fS := mirror
  fP := mirror
  fR := Bool.not
  fO := id
  presValid _ _ := trivial
  presAdm _ _ _ _ := trivial
  commDesc _ := rfl
  commSem _ := rfl
  commEv p _ y eq := congrArg some (congrArg mirror (Option.some.inj eq))
  commProd x _ r y eq := by
    have out : output b x r = y := Option.some.inj eq
    rw [← out]
    cases b <;> rfl
  profile := ResourceProfile3.id
  kappaBound _ _ _ _ := Nat.le_refl _
  tauBound _ _ _ _ := Nat.le_refl _
  presGrade _ h := h
  baseTierLe := (AutRealHom1.id (machine b)).baseTierLe
  driftPos := 0
  driftNeg := 0
  adequacyGuard _ := ⟨fun _ => Iff.rfl,fun _ h => h⟩

theorem twice (b : Bool) (x : State (machine b)) : move (swap b) (move (swap b) x) = x := by
  apply Subtype.ext
  change mirror (mirror x.val) = x.val
  obtain ⟨⟨u,_|v⟩,_⟩ := x
  · rfl
  cases v <;> rfl

abbrev neutral (b u : Bool) : State (machine b) := ⟨(u,none),trivial⟩

theorem broken (u : Bool) (C : SelfReproCert (machine true)) :
    move (swap true) (update C (neutral true u)) ≠
      update C (move (swap true) (neutral true u)) := by
  have fixed : move (swap true) (neutral true u) = neutral true u := rfl
  rw [fixed]
  intro e
  have out := (executes C (neutral true u)).2.1
  have eq : (u,some (C.witnessRes (u,none))) = (update C (neutral true u)).val :=
    Option.some.inj out
  have bad : mirror (update C (neutral true u)).val = (update C (neutral true u)).val :=
    congrArg Subtype.val e
  rw [← eq] at bad
  have neq (r : Bool) : mirror (u,some r) ≠ (u,some r) := by
    cases r <;> simp [mirror]
  exact neq _ bad

theorem redundant (r : Bool) (x : State (machine false)) :
    move (swap false) (update (cert false r) x) =
      update (cert false r) (move (swap false) x) ∧
    (swap false).fR ((cert false r).witnessRes x.val) ≠
      (cert false r).witnessRes (move (swap false) x).val := by
  refine ⟨(exact _ _ _ _).mpr rfl,?_⟩
  change (!r) ≠ r
  cases r <;> decide

end Fork
end UHM.TransportLaw

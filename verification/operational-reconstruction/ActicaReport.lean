import ActicaPossibility
import ActicaRooted
set_option autoImplicit false

/-! An executable self-application on Boolean reports, with no
preferred order for resolving a clash. The certified organization
retains all alternatives supported in both phases. -/
namespace UHM.Occasion
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

variable {E : Type} (S : Site E) [DecidableRel S.before] [DecidableRel S.clash]
    (xs : List E) (full : ∀ x, x ∈ xs)
abbrev Mask (E : Type) := E → Bool
def read (u : Mask E) (e : E) := u e = true

def ban (e f : E) : Bool :=
  xs.any fun p => xs.any fun q =>
    decide (S.before p e ∧ S.before q f ∧ S.clash p q)

def probe (u : Mask E) (e : E) : Bool :=
  !ban S xs e e && !(xs.any fun f => !ban S xs f f && u f && ban S xs e f)

def common (u : Mask E) : Mask E :=
  fun e => probe S xs u e && probe S xs (probe S xs u) e

private theorem ext (u w : Mask E) (h : read u = read w) : u = w := by
  funext e
  exact Bool.eq_iff_iff.mpr (Iff.of_eq (congrFun h e))

include full in
theorem conflict_test (e f : E) : ban S xs e f = true ↔ Conflict S e f := by
  simp only [ban,List.any_eq_true,decide_eq_true_eq]
  exact ⟨fun ⟨p,_,q,_,h⟩ => ⟨p,q,h⟩,fun ⟨p,q,h⟩ => ⟨p,full p,q,full q,h⟩⟩

include full in
theorem computes (u : Mask E) :
    read (probe S xs u) = polar S (read u) := by
  funext e
  apply propext
  have quiet (i j : E) : ban S xs i j = false ↔ ¬ Conflict S i j := by
    rw [← conflict_test S xs full]
    cases ban S xs i j <;> decide
  simp only [read,probe,Bool.and_eq_true,Bool.not_eq_true',quiet]
  constructor
  · rintro ⟨p,none⟩
    refine ⟨p,?_⟩
    intro f ok yes bad
    change u f = true at yes
    have hit := (conflict_test S xs full e f).mpr bad
    have mem : (xs.any fun z => !ban S xs z z && u z && ban S xs e z) = true :=
      List.any_eq_true.mpr ⟨f,full _,by simp only [(quiet f f).mpr ok,yes,hit]; rfl⟩
    exact Bool.false_ne_true (none.symm.trans mem)
  rintro ⟨p,h⟩
  refine ⟨p,?_⟩
  cases result : xs.any (fun z => !ban S xs z z && u z && ban S xs e z) with
  | false => rfl
  | true =>
    obtain ⟨f,_,hit⟩ := List.any_eq_true.mp result
    simp only [Bool.and_eq_true,Bool.not_eq_true',quiet,conflict_test S xs full] at hit
    exact False.elim (h f hit.1.1 hit.1.2 hit.2)

include full in
theorem recurrent (u : Mask E) :
    probe S xs (probe S xs (probe S xs u)) = probe S xs u := by
  apply ext
  simp only [computes S xs full,triple]

include full in
theorem organization (u : Mask E) : common S xs (probe S xs u) = common S xs u := by
  funext e
  rw [common,common,recurrent S xs full,Bool.and_comm]

include full in
theorem realized (u : Mask E) : probe S xs u = u ↔ Maximal S (read u) := by
  rw [← fixed_iff,← computes S xs full]
  exact ⟨fun h => congrArg read h,ext _ _⟩

include full in
theorem detects (e : E) :
    probe S xs (probe S xs (fun _ => false)) e = true ↔
      ∀ H, Maximal S H → H e := by
  change read _ e ↔ _
  rw [computes S xs full,computes S xs full]
  have no : read (fun _ : E => false) = fun _ => False := by
    funext x
    exact propext ⟨fun h => Bool.false_ne_true h,False.elim⟩
  rw [no,lower xs full]

/-- Construct equality on masks by scanning the inventory. -/
def compareMasks (ys : List E) (cover : ∀ x, x ∈ ys) : DecidableEq (Mask E) :=
  fun u w =>
    if h : ∀ e ∈ ys, u e = w e then isTrue (funext fun e => h e (cover _))
    else isFalse fun eq => h fun e _ => congrFun eq e

include full in
theorem self_call (s u : Mask E) :
    letI := compareMasks xs full
    let F := probe S xs
    let R := Rooted.rooted F s
    let M := Rooted.realization F (common S xs)
    let c := Rooted.certificate F (common S xs) (organization S xs full)
    SatAll13Act R ∧ SatA5_inj R ∧
    R.act (Loom.loc u) (Loom.loc u) = Loom.loc (F u) ∧
    M.prod u (M.desc u) 0 = none ∧
    M.prod u (M.desc u) (c.witnessRes u) = some (F u) ∧
    ((update c (⟨u,trivial⟩ : State M)).val = u ↔ Maximal S (read u)) := by
  letI := compareMasks xs full
  let F := probe S xs
  have step := Rooted.same F u (common S xs) (organization S xs full) 1
  exact ⟨(Rooted.axioms F s).1,(Rooted.axioms F s).2.1,Rooted.closed F s u,
    rfl,congrArg some (Start.direct_step F u),
    Iff.trans (Iff.of_eq (congrArg (fun y => y = u) step.1)) (realized S xs full u)⟩

end UHM.Occasion

import ActicaRenewalExamples
set_option autoImplicit false

/-! Two live registers, one use of each command. Both products must survive,
but the permutation of the outputs can depend arbitrarily on the inputs. -/
namespace UHM.Source.Feedback
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ActicaSupport SelfTrace

variable {m u v : Table} {a b : Bool}

/-- Each Boolean chooses a target (false = first, true = second). -/
def ClosedRoute (m u v : Table) (a b : Bool) :=
  ∀ i j, let l := m i (if a then j else i)
         let r := m j (if b then j else i)
         (u i j = l ∧ v i j = r) ∨ (u i j = r ∧ v i j = l)

def Autonomous (v : Table) := ∀ i k j, v i j = v k j
def Influence (u : Table) := ∃ i j k, u i j ≠ u i k

theorem ClosedRoute.clock (route : ClosedRoute m u v a b)
    (auto : Autonomous v) (i j : Nat) : v i j = m j j := by
  rw [auto i j j]
  rcases route j j with h|h <;> simpa using h.2

private theorem pinned {p q s t : Nat}
    (h : (p = s ∧ q = t) ∨ (p = t ∧ q = s))
    (e : q = s) : p = t := by
  rcases h with ⟨h,k⟩|⟨h,_⟩
  · exact h.trans (e.symm.trans k)
  exact h

/-- The first target cannot be the first register. If the two targets
are crossed, exchanging the inputs preserves the unordered pair of
products. Autonomy would then force two independent diagonal steps. -/
theorem ClosedRoute.forced (route : ClosedRoute m u v a b)
    (sync : Synchronous m) (auto : Autonomous v) (effect : Influence u) :
    a = true ∧ b = true ∧ u = m ∧ ∀ i j, v i j = j+1 := by
  have tick (i j : Nat) := (route.clock auto i j).trans (sync j)
  have constant (same : ∀ i j, u i j = i+1) : False := by
    obtain ⟨i,j,k,ne⟩ := effect
    exact ne ((same i j).trans (same i k).symm)
  have diag (i : Nat) : u i i = i+1 := by
    rcases route i i with e|e <;> simpa [sync i] using e.1
  cases a with
  | false =>
    apply False.elim
    apply constant
    intro i j
    by_cases eq : i = j
    · subst j;exact diag i
    rcases route i j with e|e
    · exact e.1.trans (sync i)
    exact False.elim (eq (Nat.succ.inj (((e.2.trans (sync i)).symm).trans (tick i j))))
  | true =>
    cases b with
    | false =>
      apply False.elim
      apply constant
      intro i j
      by_cases eq : i = j
      · subst j;exact diag i
      have x := route i j
      have y := route j i
      simp only [ite_true,Bool.false_eq_true,ite_false,tick] at x y
      rcases x with ⟨p,q⟩|⟨p,q⟩ <;> rcases y with ⟨_,r⟩|⟨_,r⟩
      · exact p.trans r.symm
      · exact False.elim (eq (Nat.succ.inj (r.trans q.symm)))
      · exact False.elim (eq (Nat.succ.inj (r.trans q.symm)))
      exact p.trans r.symm
    | true =>
      refine ⟨rfl,rfl,funext fun i => funext fun j => ?_,tick⟩
      have e := route i j
      simp only [ite_true] at e
      exact pinned (Or.symm e) (route.clock auto i j)

def runRoute (u v : Table) (i j : Nat) : Nat → Nat × Nat
  | 0 => (i,j)
  | t+1 =>
    let r := runRoute u v i j t
    (u r.1 r.2, v r.1 r.2)

theorem ClosedRoute.run (route : ClosedRoute m u v a b)
    (sync : Synchronous m) (auto : Autonomous v) (effect : Influence u)
    (i j t : Nat) :
    runRoute u v i j t = (play m i j t,j+t) := by
  obtain ⟨_,_,rfl,tick⟩ := route.forced sync auto effect
  induction t with
  | zero => rfl
  | succ t ih => rw [runRoute,ih,play];exact congrArg (Prod.mk _) (tick _ _)

/-- A local check at fixed signals detects every possible rollback. -/
def KeepsStep (m : Table) :=
  ∀ i j, m i j = j → m i (m j j) ≠ m i j

theorem keeps_iff (sync : Synchronous m)
    (signal : ∀ i, ∀ {j k}, j ≤ k → m i j ≤ m i k) :
    KeepsStep m ↔ Forward m := by
  constructor
  · intro keep i j
    induction j with
    | zero => exact Nat.zero_le _
    | succ j ih =>
      have le : m i j ≤ m i (j+1) := signal i (Nat.le_succ j)
      by_cases eq : m i j = j
      · have ne := keep i j eq
        rw [sync] at ne
        omega
      omega
  intro fw i j e
  rw [sync,e]
  exact Nat.ne_of_gt (fw i (j+1))

/- Order on programs is only tested through the signals in the ray.
Identity comparability need only be checked for its founder. -/
variable {M : AutRealObj} {S : Actica13Sig} {c : Nat → S.C.Obj}
  {C : SelfReproCert M} {x : State M} {place : State M → S.C.Obj}

def ProgramLE (S : Actica13Sig) (p q : S.EndCat.Obj) := Nonempty (S.EndCat.Hom1 p q)

theorem fromPrograms (link : Link S c C x m place) (ord : OrderedRay S c)
    (a2 : SatA2 S) (a4 : SatA4 S)
    (names : ∀ i k, Arrow S (c k) (c i) → ProgramLE S (S.ρ (c k)) (S.ρ (c i)))
    (acts : ∀ p q, ProgramLE S p q → ∀ j,
      Arrow S ((S.eval p).obj (c j)) ((S.eval q).obj (c j)))
    (cmp : ProgramLE S S.idEnd (S.ρ (c 0)) ∨ ProgramLE S (S.ρ (c 0)) S.idEnd) :
    Local m := by
  have edge : ProgramLE S (S.ρ (c 0)) S.idEnd := by
    rcases cmp with rev|ok
    · have h := acts _ _ rev 0
      rw [a2.1,← a4,link.closed,link.sync ord,ord] at h
      exact False.elim (Nat.not_succ_le_self _ h)
    exact ok
  apply localDynamics link ord a4
  · intro i j
    obtain ⟨f⟩ := names 0 i ((ord i 0).mpr (Nat.zero_le _))
    obtain ⟨g⟩ := edge
    have e := acts (S.ρ (c i)) S.idEnd ⟨S.EndCat.comp1 f g⟩ j
    rwa [← a4,a2.1] at e
  intro i k j h
  rw [a4,a4]
  exact acts _ _ (names i k h) j

def callAt (C : SelfReproCert M) (x : State M) (i j : Nat) :=
  let y := (history C x j).val
  M.prod y (M.desc (history C x i).val) (C.witnessRes y)

theorem call_eq (fuel : Cross C x m) (i j : Nat) :
    callAt C x i j = some (history C x (m i j)).val :=
  (fuel i j _ (provision C x j)).2

theorem ages (link : Link S c C x m place) (ord : OrderedRay S c) (i j : Nat) :
    (history C x i).val = (history C x j).val ↔ i = j := by
  refine ⟨fun eq => ?_,fun eq => congrArg (fun t => (history C x t).val) eq⟩
  have e := congrArg place (Subtype.ext eq : history C x i = history C x j)
  rw [link.atStage,link.atStage] at e
  exact Nat.le_antisymm ((ord j i).mp (by rw [e]; exact ⟨S.C.id1 _⟩))
    ((ord i j).mp (by rw [e]; exact ⟨S.C.id1 _⟩))

def Signal (m : Table) := ∀ i, ∀ {j k}, j ≤ k → m i j ≤ m i k

theorem onSignals (link : Link S c C x m place) (ord : OrderedRay S c)
    (a4 : SatA4 S) : Signal m := by
  intro i j k le
  obtain ⟨f⟩ := (ord k j).mpr le
  apply (ord _ _).mp
  rw [← link.closed,← link.closed,a4,a4]
  exact ⟨(S.eval (S.ρ (c i))).map1 f⟩

theorem retention_test (link : Link S c C x m place) (ord : OrderedRay S c)
    (a4 : SatA4 S) (fuel : Cross C x m) :
    Forward m ↔ ∀ i j, callAt C x i j = some (history C x j).val →
      callAt C x i (j+1) ≠ callAt C x i j := by
  rw [← keeps_iff (link.sync ord) (onSignals link ord a4)]
  simp only [KeepsStep,show ∀ j, m j j = j+1 from link.sync ord,call_eq fuel,ne_eq,Option.some.injEq,ages link ord]

theorem execution (link : Link S c C x m place) (ord : OrderedRay S c)
    (fuel : Cross C x m) (route : ClosedRoute m u v a b)
    (auto : Autonomous v) (effect : Influence u) (i j t : Nat) :
    bench C x i j t = some (history C x (runRoute u v i j t).1).val := by
  rw [route.run (link.sync ord) auto effect,bench_run fuel]

end UHM.Source.Feedback

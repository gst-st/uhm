import ExposureBound
set_option autoImplicit false

/-! A private, reversible orbit test. The controller branches solely on
the outside indicator after a command. Neither the unknown input nor a
success flag is an argument of the controller. -/
namespace UHM.RestoredProbe
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.InvariantLayer UHM.SuccessfulMemory UHM.SafeLearning UHM.ExposureBound

variable {X : Type} {m : X → X → X} {l : List X} {u b x : X}

def finish (m : X → X → X) (f : X → Bool) : Plan X → X → X
  | .ready _, x => x
  | .probe u next, x => finish m f (next (f (m u x))) (m u x)

def test (m : X → X → X) (b u : X) (hit miss : Plan X) : Plan X :=
  let v := m u b
  .probe u fun first =>
    if first then
      .probe v fun second =>
        .probe v fun _ => if second then .probe u fun _ => miss else hit
    else .probe u fun _ => hit

variable [DecidableEq X] (c : Census X) (law : Laws m) (st : Stage m l)
    (old : b ∈ l) (ou : u ∉ l) (ox : x ∉ l)
include c law st old ou ox

/-- The second command never refuses. Its report diagnoses the first
refusal on an arbitrary outside preparation, including a different orbit. -/
theorem diagnostic :
    m u b ≠ m u x ∧ (m (m u b) (m u x) ∈ l ↔ u = x) := by
  obtain ⟨d,h,a⟩ := derive c law
  have bx : b ≠ x := fun e => ox (e ▸ old)
  have ub : u ≠ b := fun e => ou (e ▸ old)
  constructor
  · intro eq
    have bad := congrArg (m u) eq
    rw [reflect c law,reflect c law] at bad
    exact bx bad
  by_cases same : u = x
  · subst x
    rw [law.self,commute c law _ u,reflect c law]
    exact iff_of_true old rfl
  have par := parallel c d h a ub same bx
  rw [raw c d h law.self] at par
  rw [par,commute c law b x]
  exact iff_of_false (outsideProduct c law st ox old).1 same

def Result (m : X → X → X) (l : List X) (plan : Plan X) (x : X) (cost : Nat) :=
  Accept m (indicator l) plan x ∧ finish m (indicator l) plan x = x ∧
    refusals m (indicator l) plan x = cost

theorem onSelf (hit miss : Plan X) {n : Nat} (ok : Result m l hit x n) (e : u = x) :
    Result m l (test m b u hit miss) x (1 + n) := by
  obtain ⟨v,yes⟩ := diagnostic c law st old ou ox
  have no : indicator l (m u x) = true := by simp [indicator,← e,law.self,ou]
  have read : indicator l (m (m u b) (m u x)) = false := by simp [indicator,yes.mpr e]
  have back : m u b ≠ m (m u b) (m u x) := by
    intro stop
    exact v (by rw [← reflect c law (m u b) (m u x),← stop,law.self])
  have fix : m u x = x := by rw [e,law.self]
  simp only [Result,test,Accept,finish,refusals,no,read,Bool.false_eq_true,↓reduceIte,v,back,reflect c law,
    Nat.zero_add]
  simp only [fix,ite_eq_left e,ok.1,ok.2.1,ok.2.2,and_self]

omit old ox in
theorem onHit (hit miss : Plan X) (b : X) {n : Nat} (ok : Result m l hit x n)
    (diff : u ≠ x) (same : Orbit m l u x) :
    Result m l (test m b u hit miss) x n := by
  have inside := ((orbit c law st _ _).mp same).resolve_left diff
  have read : indicator l (m u x) = false := by simp [indicator,inside]
  have back : u ≠ m u x := fun stop => ou (stop ▸ inside)
  simpa only [Result,test,Accept,finish,refusals,read,Bool.false_eq_true,↓reduceIte,diff,back,reflect c law,
    Nat.zero_add] using ok

theorem onMiss (hit miss : Plan X) {n : Nat} (ok : Result m l miss x n)
    (apart : ¬ Orbit m l u x) :
    Result m l (test m b u hit miss) x n := by
  obtain ⟨v,yes⟩ := diagnostic c law st old ou ox
  have diff : u ≠ x := fun e => apart ((orbit c law st _ _).mpr (.inl e))
  have outside : m u x ∉ l := fun a => apart ((orbit c law st _ _).mpr (.inr a))
  have first : indicator l (m u x) = true := decide_eq_true outside
  have second : indicator l (m (m u b) (m u x)) = true := decide_eq_true (mt yes.mp diff)
  have back : m u b ≠ m (m u b) (m u x) := by
    intro stop
    exact v (by rw [← reflect c law (m u b) (m u x),← stop,law.self])
  have undo : u ≠ m u x := fun stop => diff (by rw [← reflect c law u x,← stop,law.self])
  simpa only [Result,test,Accept,finish,refusals,first,second,↓reduceIte,diff,v,back,undo,
    reflect c law,Nat.zero_add] using ok

/-- Test all listed orbits, leaving one as the default. The same
command never needs to be reissued after its own refusal. -/
def search (c : Census X) (m : X → X → X) (l : List X) (b r : X) : List X → Plan X
  | [] => ready c m l r
  | u :: w => test m b u (ready c m l u) (search c m l b r w)

omit old ou ox in
theorem leaf {r : X} (same : Orbit m l x r) : Result m l (ready c m l r) x 0 := by
  have yes := terminal c law st same
  rw [ready,Wins] at yes
  exact ⟨yes,rfl,rfl⟩

omit ou in
theorem correct (w : List X) (r : X)
    (far : ∀ z ∈ w, z ∉ l) (apart : w.Pairwise fun i j => ¬ Orbit m l i j)
    (last : (∀ z ∈ w, ¬ Orbit m l x z) → Orbit m l x r) :
    Result m l (search c m l b r w) x (if x ∈ w then 1 else 0) := by
  obtain ⟨d,h,a⟩ := derive c law
  have rel := OrbitCount.equivalence c d h a st
  induction w with
  | nil => exact leaf c law st (last (by simp))
  | cons u w ih =>
    have ou := far u List.mem_cons_self
    obtain ⟨first,tail⟩ := List.pairwise_cons.mp apart
    rw [search]
    by_cases eq : u = x
    · subst u
      rw [ite_eq_left List.mem_cons_self]
      exact onSelf c law st old ou ox _ _ (leaf c law st (rel.refl x)) rfl
    by_cases hit : u = x ∨ m u x ∈ l
    · have same := (orbit c law st _ _).mpr hit
      have absent : x ∉ u :: w := fun h' =>
        first x ((List.mem_cons.mp h').resolve_left (Ne.symm eq)) same
      rw [ite_eq_right absent]
      exact onHit c law st ou _ _ b (leaf c law st (rel.symm same)) eq same
    have miss := mt (orbit c law st u x).mp hit
    simp only [List.mem_cons,Ne.symm eq,false_or]
    apply onMiss c law st old ou ox _ _ _ miss
    refine ih (fun i hi => far i (List.mem_cons_of_mem _ hi)) tail ?_
    intro none
    apply last
    intro z hz
    rcases List.mem_cons.mp hz with rfl|later
    · exact fun e => miss (rel.symm e)
    exact none z later

open Lean Elab Command in
run_cmd
  for decl in [``diagnostic, ``onSelf, ``onHit, ``onMiss, ``leaf, ``correct] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms diagnostic
#print axioms onSelf
#print axioms onHit
#print axioms onMiss
#print axioms leaf
#print axioms correct
end UHM.RestoredProbe

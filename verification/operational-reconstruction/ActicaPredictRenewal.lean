import ActicaPredictClosure
import ActicaAccessDecision
import ActicaLateService
set_option autoImplicit false

/-! One word drives every starting class into a recoverable regime.
The destinations may differ. Arrival requires executing the word.
All recovery paths use the original repertoire of actions. -/
namespace UHM.PredictRenewal
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open OperationalNetwork.Inquiry.Waiting (Path)
variable {X A I Y : Type} (S : System X A I Y)

theorem join {x y z : X} (p : ReachReturn.Reach S x y) (q : ReachReturn.Reach S y z) :
    ReachReturn.Reach S x z := by
  obtain ⟨w,rfl⟩ := q
  exact p.follow w

theorem flatten (x y : X) :
    Path (ReachReturn.Reach S) x y ↔ ReachReturn.Reach S x y := by
  refine ⟨?_,fun e => .single e⟩
  intro p
  induction p with
  | nil => exact .refl _ _
  | cons e _ ih => exact join S e ih

/-- The same set of possible predictions remains available after
any disturbance iff the preparation itself can be recovered. -/
theorem retains (x : X) : ReachReturn.Returns S x ↔
    ∀ y, ReachReturn.Reach S x y → ∀ z, ReachReturn.Reach S x z → ReachReturn.Reach S y z :=
  ⟨fun back y r _ p => join S (back y r) p,fun h y r => h y r x (.refl _ _)⟩

theorem persistent {x y : X} (back : ReachReturn.Returns S x) (p : ReachReturn.Reach S x y) :
    ReachReturn.Returns S y :=
  fun _ q => (retains S x).mp back _ (join S p q) y p

variable (xs : List X) (all : ∀ x, x ∈ xs)

include all in
theorem arrive [DecidableRel (ReachReturn.Reach S)] (x : X) :
    ∃ w : List A, w.length < xs.length ∧ ReachReturn.Returns S (run S w x) := by
  letI : DecidableRel (Path (ReachReturn.Reach S)) :=
    fun u v => decidable_of_iff _ (flatten S u v).symm
  obtain ⟨z,p,t⟩ := Continuation.terminalReachable (G:=ReachReturn.Reach S) xs
    (fun u _ => ⟨u,all u,.nil⟩) (Path.nil (x:=x))
  obtain ⟨w,b,e⟩ := ReachReturn.shortPath xs (fun u _ => all u)
    (ReachReturn.Reach.refl S x) ((flatten S x z).mp p)
  refine ⟨w,b,?_⟩
  rw [e]
  exact fun y r => (flatten S y z).mp (t y (.single r))

include all in
theorem steer [DecidableRel (ReachReturn.Reach S)] :
    ∃ w : List A, w.length ≤ xs.length * (xs.length-1) ∧
      ∀ x, ReachReturn.Returns S (run S w x) := by
  have batch (ys : List X) : ∃ w : List A, w.length ≤ ys.length * (xs.length-1) ∧
      ∀ x ∈ ys, ReachReturn.Returns S (run S w x) := by
    induction ys with
    | nil => exact ⟨[],Nat.zero_le _,fun _ m => by contradiction⟩
    | cons y ys ih =>
      obtain ⟨w,l,r⟩ := ih
      obtain ⟨v,b,t⟩ := arrive S xs all (run S w y)
      refine ⟨w++v,?_,?_⟩
      · rw [List.length_append,List.length_cons,Nat.succ_mul]
        exact Nat.add_le_add l (Nat.le_sub_one_of_lt b)
      intro x m
      rw [append]
      rcases List.mem_cons.mp m with rfl|m
      · exact t
      exact persistent S (r x m) ⟨v,rfl⟩
  obtain ⟨w,l,h⟩ := batch xs
  exact ⟨w,l,fun x => h x (all x)⟩

def LoopsRecover := ∀ x (w : List A), 0 < w.length → run S w x = x → ReachReturn.Returns S x

def Forced (n : Nat) := ∀ x (w : List A), n ≤ w.length → ReachReturn.Returns S (run S w x)

theorem necessary {n} (force : Forced S n) : LoopsRecover S := by
  intro x w pos loop
  have laps (k : Nat) : ∃ p : List A, k ≤ p.length ∧ run S p x = x := by
    induction k with
    | zero => exact ⟨[],Nat.zero_le _,rfl⟩
    | succ k ih =>
      obtain ⟨p,b,e⟩ := ih
      exact ⟨p++w,by rw [List.length_append]; exact Nat.add_le_add b pos,
        by rw [append,e,loop]⟩
  obtain ⟨p,b,e⟩ := laps n
  have h := force x p b
  rwa [e] at h

include all in
/-- If a bad cycle exists, arbitrary waiting is possible. Without such a
cycle, every word of length at least the cover size has already entered. -/
theorem inevitable : (∃ n, Forced S n) ↔ LoopsRecover S := by
  refine ⟨fun ⟨_,h⟩ => necessary S h,fun loops => ⟨xs.length,?_⟩⟩
  intro x w b
  obtain ⟨u,v,t,rfl,pos,_,e⟩ := AccessProfile.cut (fun p => run S p x) xs (fun _ => all _) w b
  rw [append] at e
  rw [append,append]
  exact persistent S (loops _ v pos e.symm) ⟨v++t,append S v t _⟩

def Changes (x : X) := ∃ a, S.step a x ≠ x

/-- A route into a dead end also satisfies return. To exclude all
singleton destinations it is necessary to test for fixed classes. -/
theorem living [DecidableEq X] (w : List A) : (∀ x, Changes S (run S w x)) ↔ ∀ x, Changes S x := by
  refine ⟨?_,fun h _ => h _⟩
  intro h x
  have prior (p : List A) : Changes S (run S p x) → Changes S x := by
    induction p with
    | nil => exact id
    | cons a p ih =>
      intro t
      by_cases eq : S.step a x = x
      · rw [run,eq] at t
        exact ih t
      exact ⟨a,eq⟩
  exact prior w (h x)

theorem forcedIff (o : X) (slots : List (Reach S o)) (cover : AccessProfile.Covers S o slots) :
    (∃ n, Forced (ReachReturn.classes S o) n) ↔
    LoopsRecover (ReachReturn.classes S o) :=
  inevitable _ slots (fun x => Quotient.inductionOn x cover)

variable (o : X) (slots : List (Reach S o)) (cover : AccessProfile.Covers S o slots)
    (cs : List A) (menu : ∀ a, a ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) [DecidableEq Y]

include cover menu tests in
theorem uniform : ∃ w : List A, w.length ≤ slots.length * (slots.length-1) ∧
    ∀ p r : List A, ∃ t : List A, t.length < slots.length ∧
      atWord S o (((p++w)++r)++t) = atWord S o (p++w) := by
  let T := ReachReturn.classes S o
  letI := AccessDecision.equality S o slots cover cs menu is tests
  have listed (x : Reach S o) : x ∈ slots := Quotient.inductionOn x cover
  have short (x : Reach S o) (_ : ReachReturn.Reach T (atWord S o []) x) := listed x
  have moves : ReachReturn.Moves T (atWord S o []) cs := fun _ _ a => ⟨a,menu a,rfl⟩
  have reach (x : Reach S o) : ReachReturn.Reach T (atWord S o []) x :=
    Quotient.inductionOn x fun p => ⟨p,ReachReturn.classRun _ _ [] p⟩
  letI : DecidableRel (ReachReturn.Reach T) := fun x y =>
    decidable_of_iff _ (ReachReturn.routeExact (y:=y) slots short moves (reach x))
  obtain ⟨w,n,back⟩ := steer T slots listed
  refine ⟨w,n,fun p r => ?_⟩
  have b := back (atWord S o p)
  unfold T at b
  rw [ReachReturn.classRun] at b
  have path := b _ ⟨r,ReachReturn.classRun _ _ (p++w) r⟩
  obtain ⟨t,h,e⟩ := ReachReturn.shortPath slots short (reach _) path
  exact ⟨t,h,(ReachReturn.classRun _ _ _ _).symm.trans e⟩

end UHM.PredictRenewal

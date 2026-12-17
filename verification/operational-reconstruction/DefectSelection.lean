import RefusalObservation
set_option autoImplicit false

/-!
Order effects of *total* commands, with the state unchanged on refusal.
Only their observable supports enter the criterion; neither a basis of
exchanges nor a known number of states is assumed.
-/
namespace UHM.DefectSelection
open OperationalNetwork.Refusal
open MathFoundations.Autogeny.ActionObservation
open UHM.RefusalObservation (sensor)

variable {I X : Type} [DecidableEq X] {C : I → Exchange X} {i j k l : I}

def df (C : I → Exchange X) (i j : I) (x : X) :=
  (C i).go ((C j).go x) ≠ (C j).go ((C i).go x)

/-- The order effects vary, but no two of their supports are disjoint. -/
def Criterion (C : I → Exchange X) :=
  (∃ i j k l x, i ≠ j ∧ k ≠ l ∧ df C i j x ∧ ¬ df C k l x) ∧
  (∀ i j k l, i ≠ j → k ≠ l → ∃ x, df C i j x ∧ df C k l x)

/-- A single pair suffices: the orders agree somewhere and disagree
on a common input with each other pair (which may depend on that pair). -/
def Central (C : I → Exchange X) :=
  ∃ i j, i ≠ j ∧ (∃ x, ¬ df C i j x) ∧
    ∀ k l, k ≠ l → ∃ x, df C i j x ∧ df C k l x

theorem defect (p : Pair (C i) (C j)) (x : X) :
    df C i j x ↔ Risk (C i) (C j) x := by
  have c : (C j).go (C i).stop ≠ (C j).stop := (C j).avoids p.different
  have d : (C j).go (C i).stop ≠ (C i).stop :=
    fun e => p.different (((C j).fixed _).mp e)
  have back : (C i).go ((C j).go (C i).stop) = (C j).stop := by
    rw [← p.middle, Exchange.undo]
  constructor
  · intro bad
    by_cases inSet : x ∈ broken (C i) (C j)
    · exact p.risk.mpr inSet
    exact False.elim (bad (p.commutes (fun r => inSet (p.risk.mp r))))
  · intro r
    have hit := p.risk.mp r
    simp only [broken, List.mem_cons, List.not_mem_nil, or_false] at hit
    unfold df
    rcases hit with rfl | rfl | rfl
    · rw [back, Exchange.atStop]
      exact c.symm
    · rw [Exchange.atStop, p.middle, Exchange.undo]
      exact d
    · rw [Exchange.undo, Exchange.atStop, back, Exchange.atStop]
      exact p.different

omit [DecidableEq X] in
theorem centralOfCriterion (obs : Criterion C) : Central C := by
  obtain ⟨⟨i,j,k,l,x,_,kl,_,outside⟩,common⟩ := obs
  exact ⟨k,l,kl,⟨x,outside⟩,fun a b => common k l a b kl⟩

omit [DecidableEq X] in
private theorem freshTriad (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (ij : i ≠ j) (safe : ¬ Risk (C i) (C j) (C k).stop) :
    Triad (C i) (C j) (C k) :=
  ⟨pairs i j ij, pairs i k (fun e => safe (by rw [← e]; exact .left)),
    pairs j k (fun e => safe (by rw [← e]; exact .right)), safe⟩

/-- An outside stop always goes to safety from the whole defect support.
This implication uses only the dynamics, with no size assumption. -/
private theorem leaves (h : Triad (C i) (C j) (C k)) {x : X}
    (hit : Risk (C i) (C j) x) : ¬ Risk (C i) (C j) ((C k).go x) := by
  have r := h.fg.risk.mp hit
  simp only [broken, List.mem_cons, List.not_mem_nil, or_false] at r
  rcases r with rfl | rfl | rfl
  · rw [← h.ft.middle]
    exact safeLeft h.fresh
  · rw [← h.gt.middle]
    exact safeRight h.fresh
  · rw [h.last]
    exact safeLeft (safeRight h.fresh)

/-- For a second safe point x, the defect of the exchanges stopped
at the first and at x must meet the central defect at the image of x. -/
theorem fromCentral (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (obs : Central C) :
    ∃ i j k, Triad (C i) (C j) (C k) ∧ Count X 7 := by
  obtain ⟨i,j,ij,⟨a,missing⟩,meet⟩ := obs
  obtain ⟨k,rfl⟩ := cover a
  have h := freshTriad pairs ij (fun r => missing ((defect (pairs i j ij) _).mpr r))
  refine ⟨i,j,k,h,h.criterion.mp ?_⟩
  intro x ne
  constructor
  · exact fun r hit => leaves h hit r
  · intro safe
    obtain ⟨l,rfl⟩ := cover x
    have kl : k ≠ l := fun e => ne (by rw [e])
    obtain ⟨y,left,right⟩ := meet k l kl
    have hit := (defect h.fg y).mp left
    have p := pairs k l kl
    have r := p.risk.mp ((defect p y).mp right)
    simp only [broken, List.mem_cons, List.not_mem_nil, or_false] at r
    rcases r with rfl | rfl | rfl
    · exact False.elim (h.fresh hit)
    · exact False.elim (safe hit)
    · rwa [p.middle]

/-- The converse holds for *any* pair and does not need coverage. -/
theorem meeting (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (count : Count X 7) (ij : i ≠ j) (kl : k ≠ l) :
    ∃ x, df C i j x ∧ df C k l x := by
  have p := pairs i j ij
  have q := pairs k l kl
  by_cases first : (C k).stop ∈ broken (C i) (C j)
  · exact ⟨_,(defect p _).mpr (p.risk.mpr first),(defect q _).mpr .left⟩
  by_cases second : (C l).stop ∈ broken (C i) (C j)
  · exact ⟨_,(defect p _).mpr (p.risk.mpr second),(defect q _).mpr .right⟩
  have h := freshTriad pairs ij (k := k) (fun r => first (p.risk.mp r))
  have flip := h.criterion.mpr count
  refine ⟨_,(defect p _).mpr ((flip _ q.different.symm).mpr
    (fun r => second (p.risk.mp r))),(defect q _).mpr ?_⟩
  exact .first ((C k).avoids q.different.symm) (by rw [Exchange.undo]; exact .right)

omit [DecidableEq X] in
private theorem two (count : Count X 7) : ∃ x y : X, x ≠ y := by
  obtain ⟨l,distinct,len,_⟩ := count
  rcases l with _ | ⟨x,_ | ⟨y,tail⟩⟩
  · cases len
  · cases len
  exact ⟨x,y,fun e => (List.nodup_cons.mp distinct).1 (List.mem_cons.mpr (.inl e))⟩

theorem ofCount (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (count : Count X 7) : Criterion C := by
  refine ⟨?_,fun _ _ _ _ ij kl => meeting pairs count ij kl⟩
  obtain ⟨x,y,ne⟩ := two count
  obtain ⟨i,rfl⟩ := cover x
  obtain ⟨j,rfl⟩ := cover y
  have ij : i ≠ j := fun e => ne (by rw [e])
  have p := pairs i j ij
  obtain ⟨z,safe⟩ := (p.minimum.mpr count).1
  obtain ⟨k,rfl⟩ := cover z
  have ik : i ≠ k := fun e => safe (by rw [← e]; exact .left)
  exact ⟨i,k,i,j,_,ik,ij,(defect (pairs i k ik) _).mpr .right,
    fun hit => safe ((defect p _).mp hit)⟩

theorem selected (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (obs : Criterion C) :
    ∃ i j k, Triad (C i) (C j) (C k) ∧ Count X 7 :=
  fromCentral pairs cover (centralOfCriterion obs)

theorem centralCriterion (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) : Central C ↔ Count X 7 := by
  constructor
  · intro obs
    obtain ⟨_,_,_,_,count⟩ := fromCentral pairs cover obs
    exact count
  · exact fun count => centralOfCriterion (ofCount pairs cover count)

theorem criterion (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) : Criterion C ↔ Count X 7 :=
  ⟨fun obs => (centralCriterion pairs cover).mp (centralOfCriterion obs),
   ofCount pairs cover⟩

/-- The resulting triad suffices to distinguish every state through
its refusal observations and every change through simultaneous motion. -/
theorem reconstruction (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (obs : Central C) :
    Count X 7 ∧ ∃ i j k, let F := C i; let G := C j; let T := C k
      Triad F G T ∧ Flips F G T ∧
      (∀ x y, Equivalent (sensor F G T) x y ↔ x = y) ∧
      (∀ x y u v, SameChange F G T x y u v ↔
        read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v) ∧
      (∀ d e : BitVec 3, ∃ x y z, read F G T x ^^^ read F G T y = d ∧
        read F G T y ^^^ read F G T z = e ∧ read F G T x ^^^ read F G T z = d ^^^ e) := by
  obtain ⟨i,j,k,h,count⟩ := fromCentral pairs cover obs
  have flip := h.criterion.mpr count
  refine ⟨count,i,j,k,h,flip,fun x y => ?_,fun _ _ _ _ => h.orbits count,h.chain⟩
  rw [← (RefusalObservation.faithful h).mpr flip]
  exact ⟨(h.exact.mpr count) x y,congrArg _⟩

open Lean Elab Command in
run_cmd
  for decl in [``defect, ``centralOfCriterion, ``freshTriad, ``leaves, ``fromCentral,
      ``meeting, ``two, ``ofCount, ``selected, ``centralCriterion, ``criterion, ``reconstruction] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms criterion
#print axioms centralCriterion
#print axioms reconstruction
end UHM.DefectSelection

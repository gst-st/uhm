import ActicaRepertoireCost

/-! Existence for every pair of nominal and effective widths. Negative
controls separate the two tests and individual from joint contrasts. -/
set_option autoImplicit false
namespace UHM.ActicaRepertoire.Examples
open ActicaCarrier ActicaEffectPair
variable {k d : Nat}

structure Linear (i j : Nat) where
  map : BitVec i → BitVec j
  zero : map 0 = 0
  add : ∀ x y, map (x ^^^ y) = map x ^^^ map y

def resize (i j : Nat) : Linear i j :=
  ⟨fun x => x.setWidth j,BitVec.setWidth_zero _ _,fun _ _ => BitVec.setWidth_xor⟩

def pull (A : Law d) (p : Linear k d) : Law k where
  f i x := A.f (p.map i) (p.map x)
  rest _ := by rw [p.zero,A.rest]
  seed _ := by rw [p.zero,A.seed]

/-- Any ambiguity upstairs maps to a single command downstairs. -/
theorem collapse {A : Law d} (ok : A.apparatus.Recover)
    (p : Linear k d) (s : Linear d k) : Closed (pull A p) (s.map ∘ p.map) := by
  apply (criterion _ _).mpr
  rintro i j ⟨a,b,clash⟩
  apply congrArg s.map
  by_cases e : p.map i = p.map j
  · exact e
  have bad := (PairAmbiguity.phase_conflict _ i j clash.1).mp ⟨a,b,clash⟩
  obtain ⟨x,eq⟩ := bad
  have test := A.apparatus.criterion.mp ok (p.map i) (p.map j) (p.map x) e
  rw [Law.measured,← p.add,← p.add] at test
  rw [Law.measured] at eq
  exact False.elim (test eq)

theorem realize {A : Law d} (ok : A.apparatus.Recover)
    (p : Linear k d) (s : Linear d k) (sectionLaw : ∀ i, p.map (s.map i) = i) :
    Coherent (pull A p) (s.map ∘ p.map) ∧ Nonempty (Sector (pull A p) (s.map ∘ p.map) d) := by
  refine ⟨⟨collapse ok p s,⟨?_,?_⟩⟩,⟨⟨s.map,?_,?_,s.zero,s.add⟩⟩⟩
  · exact fun i j => (congrArg s.map (p.add i j)).trans (s.add _ _)
  · intro i j
    change A.f (p.map i) (p.map j) =
      A.f (p.map (s.map (p.map i))) (p.map (s.map (p.map j)))
    rw [sectionLaw,sectionLaw]
  · intro i j e
    exact (sectionLaw i).symm.trans ((congrArg p.map e).trans (sectionLaw j))
  · intro y
    constructor
    · rintro ⟨x,rfl⟩
      exact ⟨p.map x,rfl⟩
    · rintro ⟨i,rfl⟩
      exact ⟨s.map i,congrArg s.map (sectionLaw i)⟩

theorem retract (le : d ≤ k) (x : BitVec d) :
    (resize k d).map ((resize d k).map x) = x :=
  (BitVec.setWidth_setWidth_of_le x le).trans (BitVec.setWidth_eq x)

theorem restrict {A : Law k} (ok : A.apparatus.Recover) (le : d ≤ k) :
    (pull A (resize d k)).apparatus.Recover := by
  apply (pull A (resize d k)).apparatus.criterion.mpr
  intro i j x ne
  let p := resize d k
  have inj : Function.Injective p.map :=
    fun {u v} e => (retract le u).symm.trans ((congrArg (resize k d).map e).trans (retract le v))
  have test := A.apparatus.criterion.mp ok (p.map i) (p.map j) (p.map x)
    (fun e => ne (inj e))
  rw [Law.measured,← p.add,← p.add] at test
  rw [Law.measured]
  exact test

theorem spectrum :
    (∃ (L : Law k) (F : BitVec k → BitVec k), Coherent L F ∧ Nonempty (Sector L F d))
      ↔ d ≤ k ∧ d ≤ 3 := by
  constructor
  · rintro ⟨L,F,h,⟨E⟩⟩
    exact ⟨h.width_le E,h.rank E⟩
  · rintro ⟨le,small⟩
    have ok := restrict (recovers (false,false,false,false)) small
    exact ⟨_,_,realize ok (resize k d) (resize d k) (retract le)⟩

/-- Both basis probes flip the organizational bit. Their sum does not.
This device transports paid interactions and satisfies the unordered test. -/
def parity : Linear 2 1 :=
  ⟨fun i => BitVec.ofBool (i.getLsbD 0 ^^ i.getLsbD 1),rfl,by decide⟩

def one : Law 1 := ⟨fun i x => i.getLsbD 0 && x.getLsbD 0,by decide,by decide⟩
def two := pull one parity
def project := (resize 1 2).map ∘ parity.map

theorem partialLoss :
    Coherent two project ∧ two.f 1 1 = true ∧ two.f 2 2 = true ∧
    two.f (1 ^^^ 2) (1 ^^^ 2) = false ∧ project 1 = project 2 ∧
    project 1 ≠ project 0 ∧ ¬ Function.Surjective project := by
  have ok : one.apparatus.Recover := by
    apply one.apparatus.criterion.mpr
    rw [Law.measured]
    decide
  have h : Coherent two project := (realize ok parity (resize 1 2) (by decide)).1
  exact ⟨h,rfl,rfl,rfl,rfl,by decide,fun sur => (by decide : (1:BitVec 2) ≠ 2)
    (finite.mp sur rfl)⟩

theorem independent :
    (Closed one (fun _ => 0) ∧ ¬ ActicaRenewalLift.Test one (fun _ => 0)) ∧
    (ActicaRenewalLift.Test (plain 1) id ∧ ¬ Closed (plain 1) id) := by
  refine ⟨⟨reset _ _,fun h => ?_⟩,⟨(ActicaRenewalLift.tested ..).mpr
    ⟨fun _ _ => rfl,fun _ _ => rfl⟩,fun h => ?_⟩⟩
  · exact Bool.noConfusion (((ActicaRenewalLift.tested ..).mp h).phase 1 1)
  · exact (by decide : (0:BitVec 1) ≠ 1) ((ActicaEffectPair.unsigned _).mp h 0 1)

end UHM.ActicaRepertoire.Examples

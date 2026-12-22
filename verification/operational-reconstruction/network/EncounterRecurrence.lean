import ActicaRecall
import EncounterMemory
import OpenContact
set_option autoImplicit false

/-! Which switches preserve the recurrent part of the source?
No decoder, pair invariant or common return time is assumed. -/
namespace UHM.EncounterRecurrence
open OperationalNetwork.Actica Autonomy
open EncounterMemory OpenContact

variable {X : Type} {G H : X → X}

def Returns (F : X → X) (x : X) := ∃ n, run F (n+1) x = x

def Cyclic (F : X → X) := ∀ x, Returns F x

theorem disjoint {F : X → X} {x y : X} (a : Returns F x) (b : Returns F y)
    (same : F x = F y) : x = y := by
  obtain ⟨i,hi⟩ := a
  obtain ⟨j,hj⟩ := b
  have xToY : run F (i+1) y = x := by rw [run,same.symm]; exact hi
  have yToX : run F (j+1) x = y := by rw [run,same]; exact hj
  have left : run F (i+1+(j+1)) x = y := by rw [append,hi,yToX]
  have right : run F (i+1+(j+1)) y = x := by rw [Nat.add_comm,append,hj,xToY]
  have eq : run F (i+1+(j+1)) x = run F (i+1+(j+1)) y := by
    rw [show i+1+(j+1)=i+j+1+1 by omega]
    exact congrArg (run F (i+j+1)) same
  exact (right.symm.trans eq.symm).trans left

theorem invertible {F : X → X} (h : Cyclic F) : Permutes F := by
  constructor
  · exact fun x y => disjoint (h x) (h y)
  · intro y
    obtain ⟨n,ret⟩ := h y
    rw [append] at ret
    exact ⟨_,ret⟩

theorem periodic (xs : List X) (cover : ∀ x, x ∈ xs) {F : X → X}
    (inj : Function.Injective F) : Cyclic F := by
  have mono (n : Nat) : Function.Injective (run F n) := by
    induction n with
    | zero => exact fun _ _ e => e
    | succ n ih => exact fun _ _ e => inj (ih e)
  obtain ⟨p,pos,r⟩ := Recall.commonPeriod xs cover F
  intro x
  refine ⟨p-1,mono (Recall.horizon xs) ?_⟩
  rw [Nat.sub_add_cancel pos,← append,Nat.add_comm]
  exact r x _ (Nat.le_refl _)

def mixed (G H : X → X) (u : X → Bool) (x : X) := if u x then H x else G x

theorem sameGate {u : X → Bool} (p : Permutes (mixed G H u))
    (g : Function.Injective G) (h : Function.Injective H) {x y : X}
    (eq : H x = G y) : u x = u y := by
  cases a : u x <;> cases b : u y
  · rfl
  · obtain ⟨z,hit⟩ := p.2 (G y)
    unfold mixed at hit
    split at hit
    · have e := h (hit.trans eq.symm)
      subst z
      rename_i atrue
      rw [a] at atrue
      contradiction
    · have e := g hit
      subst z
      contradiction
  · have e : mixed G H u x = mixed G H u y := by simp only [mixed,a,b,eq,ite_true,Bool.false_eq_true,ite_false]
    rw [p.1 e,b] at a
    contradiction
  · rfl

theorem characterize (xs : List X) (cover : ∀ x, x ∈ xs)
    (g : Permutes G) (h : Permutes H) (u : X → Bool) :
    Cyclic (mixed G H u) ↔ ∀ x y, H x = G y → u x = u y := by
  constructor
  · exact fun p _ _ e => sameGate (invertible p) g.1 h.1 e
  · intro ok
    apply periodic xs cover
    intro x y e
    unfold mixed at e
    split at e <;> split at e
    · exact h.1 e
    · rename_i a b
      exact False.elim (b ((ok x y e).symm.trans a))
    · rename_i a b
      exact False.elim (a ((ok y x e.symm).symm.trans b))
    · exact g.1 e

variable {I : Type} (u : I → X → Bool)

def Robust (G H : X → X) := ∀ i, Cyclic (mixed G H (u i))

def Distinguishes := ∀ x y, (∀ i, u i x = u i y) → x = y

theorem required (g : Permutes G) (h : Permutes H)
    (sep : Distinguishes u) (robust : Robust u G H) : H = G := by
  funext x
  obtain ⟨y,e⟩ := g.2 (H x)
  exact e.symm.trans (congrArg G (sep x y
    (fun i => sameGate (invertible (robust i)) g.1 h.1 e.symm)).symm)

/-- A condition on repeated evolution, with no access to the old
input. A finite gate family need not include any singleton switch. -/
theorem exactDrift (xs : List X) (cover : ∀ x, x ∈ xs)
    (g : Inverse G) (h : Permutes H) :
    Robust u G H ↔ ∀ i x, u i (drift g H x) = u i x := by
  have pg : Permutes G := ⟨Function.LeftInverse.injective g.undo,
                           fun y => ⟨_,g.cover y⟩⟩
  constructor
  · intro rob i x
    exact (sameGate (invertible (rob i)) pg.1 h.1 (g.cover (H x)).symm).symm
  · intro fixed i
    apply (characterize xs cover pg h _).mpr
    intro x y e
    have d : drift g H x = y := (congrArg g.back e).trans (g.undo y)
    exact (fixed i x).symm.trans (congrArg (u i) d)

theorem duality (xs : List X) (cover : ∀ x, x ∈ xs)
    (g : Inverse G) (h : Permutes H) :
    Robust u G H ↔ ∀ i, Survives G H (fun _ => True) (u i) := by
  rw [exactDrift u xs cover g h]
  simp only [exactReadout g,forall_const]

private def exchange [DecidableEq X] (x y z : X) : X :=
  if z = x then y else if z = y then x else z

/-- Necessity of separation for *universal* rigidity, witnessed
by transposing just two indistinguishable inputs. -/
theorem sharp [DecidableEq X] (xs : List X) (cover : ∀ x, x ∈ xs) :
    Distinguishes u ↔ ∀ F K : X → X, Permutes F → Permutes K → Robust u F K → K = F := by
  refine ⟨fun sep _ _ g h r => required u g h sep r,?_⟩
  intro rigid x y same
  by_cases eq : x = y
  · exact eq
  let k := exchange x y
  have flip : k x = y := by simp only [k,exchange,ite_true]
  have flip' : k y = x := by simp [k,exchange,Ne.symm eq]
  have pair (z : X) : k (k z) = z ∧ ∀ i, u i z = u i (k z) := by
    by_cases a : z = x
    · subst z
      rw [flip,flip']
      exact ⟨rfl,same⟩
    by_cases b : z = y
    · subst z
      rw [flip',flip]
      exact ⟨rfl,fun i => (same i).symm⟩
    have fixed : k z = z := by simp [k,exchange,a,b]
    rw [fixed,fixed]
    exact ⟨rfl,fun _ => rfl⟩
  have g : Permutes (id : X → X) := ⟨fun _ _ e => e,fun z => ⟨z,rfl⟩⟩
  have h : Permutes k := ⟨Function.LeftInverse.injective (g := k) (fun z => (pair z).1),
                           fun z => ⟨_,(pair z).1⟩⟩
  have ok : Robust u id k := by
    intro i
    apply (characterize xs cover g h _).mpr
    intro z w e
    exact ((pair z).2 i).trans (congrArg (u i) e)
  exact (congrFun (rigid id k g h ok) x).symm.trans flip

end UHM.EncounterRecurrence

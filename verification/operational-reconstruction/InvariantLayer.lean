import SymmetryAction
set_option autoImplicit false

/-! A whole next layer can be fixed although no member is fixed.
A third outcome of the same success test detects a second independent
input without first constructing a basis of the ambient sector. -/
namespace UHM.InvariantLayer
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure
open UHM.DualNovelty UHM.SymmetryAction
open OperationalNetwork.Refusal OperationalNetwork.ChangeSpectrum

variable {X : Type} [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {l : List X} {x y : X}

local infixl:70 " ⋆ " => act c m

def Stable (c : Census X) (m : X → X → X) (l : List X) (x : X) :=
  ∀ g, Renaming (act c m) g → Fixes l g →
    ∀ z ∈ advance c m l x, g z ∈ advance c m l x

def Second (c : Census X) (m : X → X → X) (l : List X) (x : X) :=
  ∃ y, y ≠ x ∧ y ∉ l ∧ act c m x y ∉ l

def indicator (l : List X) (z : X) := decide (z ∉ l)

include d h live
theorem layer (st : Stage m l) (a : x ∉ l) (z : X) :
    z ∈ advance c m l x ↔ z ∈ l ∨ Orbit m l x z := by
  rw [adjacent c x z a,(classify c d h live st x z).2]
  refine or_congr Iff.rfl ?_
  constructor
  · rintro (e | ⟨u,old,rfl⟩)
    · exact .inl e.symm
    exact .inr (by rw [cancel c d h];exact old)
  rintro (e|hit)
  · exact .inl e.symm
  exact .inr ⟨_,hit,(cancel c d h x z).symm⟩

theorem allIffSize (st : Stage m l) (a : x ∉ l) :
    (∀ z, z ∈ advance c m l x) ↔ Count X (2 * l.length + 1) := by
  have st' := next c d h live st x
  have len := GeneratedClosure.length c (m := m) l x
  rw [ite_eq_right a] at len
  constructor
  · exact fun full => ⟨_,st'.once,len,full⟩
  rintro ⟨k,_,size,all⟩ z
  apply Decidable.byContradiction
  intro miss
  have nd := List.nodup_cons.mpr ⟨miss,st'.once⟩
  have b := Gap.subsetLength nd (show z :: advance c m l x ⊆ k from fun {_} _ => all _)
  rw [List.length_cons,len,size] at b
  exact Nat.not_succ_le_self _ b

theorem fixed (st : Stage m l) (a : x ∉ l) :
    Stable c m l x ↔ Count X (2 * l.length + 1) := by
  rw [← allIffSize c d h live st a]
  refine ⟨?_,fun full _ _ _ z _ => full _⟩
  intro stable z
  by_cases hit : z ∈ l
  · exact (grows c l x).1 hit
  obtain ⟨g,ren,fix,send⟩ := transit c d h live st a hit
  exact send ▸ stable g ren fix x (grows c l x).2

theorem another (st : Stage m l) (a : x ∉ l) (z : X) :
    z ∉ advance c m l x ↔ z ≠ x ∧ z ∉ l ∧ x ⋆ z ∉ l := by
  simp only [layer c d h live st a z,(classify c d h live st x z).2,
    not_or,ne_eq]
  exact ⟨fun k => ⟨Ne.symm k.2.1,k.1,k.2.2⟩,fun k => ⟨k.2.1,Ne.symm k.1,k.2.2⟩⟩

theorem nextRank (st : Stage m l) (a : x ∉ l) :
    Second c m l x ↔ ∃ y, (advance c m (advance c m l x) y).length = 4 * l.length + 3 := by
  have len := GeneratedClosure.length c (m := m) l x
  rw [ite_eq_right a] at len
  apply exists_congr
  intro z
  rw [← another c d h live st a,GeneratedClosure.length,len]
  by_cases hit : z ∈ advance c m l x
  · rw [ite_eq_left hit]
    exact ⟨fun no => False.elim (no hit),fun _ => by omega⟩
  rw [ite_eq_right hit]
  exact ⟨fun _ => by omega,fun _ => hit⟩

theorem sizeIff (st : Stage m l) (a : x ∉ l) :
    ¬ Second c m l x ↔ Count X (2 * l.length + 1) := by
  rw [← allIffSize c d h live st a]
  refine ⟨fun no z => Decidable.byContradiction (fun e =>
    no ⟨z,(another c d h live st a z).mp e⟩),?_⟩
  rintro full ⟨z,hit⟩
  exact (another c d h live st a z).mpr hit (full z)

/-- On a single layer every nonzero relative bit is the test of
membership outside the old stage. -/
theorem uniqueSignal (st : Stage m l) (ct : Count X (2 * l.length + 1))
    {f : X → Bool} (add : Additive c m f) (vanish : ∀ z ∈ l, f z = false)
    (on : f x = true) : indicator l = f := by
  have a : x ∉ l := fun e => Bool.false_ne_true ((vanish _ e).symm.trans on)
  have full := (allIffSize c d h live st a).mpr ct
  funext z
  by_cases old : z ∈ l
  · simp [indicator,old,vanish z old]
  have same := (orbitInvariant c d h live add l).mp vanish x z
    (((layer c d h live st a z).mp (full z)).resolve_left old)
  simp [indicator,old,← same,on]

/-- With a witness outside, additivity of the test detects exactly
one new layer. -/
theorem bit (st : Stage m l) (a : x ∉ l) :
    Additive c m (indicator l) ↔ Count X (2 * l.length + 1) := by
  constructor
  · intro add
    apply (sizeIff c d h live st a).mp
    rintro ⟨z,ne,b,ab⟩
    have eq := add _ _ (Ne.symm ne)
    simp [indicator,a,b,ab] at eq
  intro ct
  obtain ⟨f,add,vanish,on⟩ := (separation c d h live st x).mp a
  rwa [uniqueSignal c d h live st ct add vanish on]
open Lean Elab Command in
run_cmd
  for decl in [``layer, ``allIffSize, ``fixed, ``another, ``nextRank, ``sizeIff, ``uniqueSignal, ``bit] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms layer
#print axioms allIffSize
#print axioms fixed
#print axioms another
#print axioms nextRank
#print axioms sizeIff
#print axioms bit
end UHM.InvariantLayer

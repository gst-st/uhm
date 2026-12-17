import DualNovelty

/-! Symmetries of the observed action algebra, with both argument slots
renamed together. No coordinates, background ordering or preferred basis. -/
set_option autoImplicit false
namespace UHM.SymmetryAction
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure UHM.DualNovelty
open OperationalNetwork.Refusal

variable {X : Type}

structure Renaming (op : X → X → X) (g : X → X) : Prop where
  injective : ∀ a b, g a = g b → a = b
  onto : ∀ b, ∃ a, g a = b
  law : ∀ a b, g (op a b) = op (g a) (g b)

def Fixes (w : List X) (g : X → X) := ∀ a ∈ w, g a = a

def Rigid (op : X → X → X) (w : List X) (x : X) :=
  ∀ g, Renaming op g → Fixes w g → g x = x

variable [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {l w : List X} {s x y : X} {f : X → Bool}

local infixl:70 " ⋆ " => act c m

def shear (c : Census X) (m : X → X → X) (f : X → Bool) (s x : X) :=
  if f x then act c m s x else x

include d h in
theorem unchanged (lin : Additive c m f) (zero : f s = false) (a : X) :
    f (s ⋆ a) = f a := by
  by_cases e : s = a
  · rw [e,diagonal c d h]
  rw [lin _ _ e,zero,Bool.false_xor]

include d h live
theorem automorphism (lin : Additive c m f) (zero : f s = false) :
    Renaming (act c m) (shear c m f s) := by
  have inv (a : X) : shear c m f s (shear c m f s a) = a := by
    by_cases e : f a = true
    · simp only [shear,e,ite_true,unchanged c d h lin zero,cancel c d h]
    simp [shear,e]
  have neq {a : X} (on : f a = true) : s ≠ a := by
    intro eq
    rw [← eq,zero] at on
    contradiction
  have mixed {a b : X} (off : f a = false) (on : f b = true) (ne : a ≠ b) :
      shear c m f s (a ⋆ b) = shear c m f s a ⋆ shear c m f s b := by
    have bit : f (a ⋆ b) = true := by rw [lin _ _ ne,off,on]; rfl
    simp only [shear,bit,off,on,ite_true,Bool.false_eq_true,ite_false]
    exact (interchange c d h live (neq on) (neq bit) ne).symm
  refine ⟨fun a b e => (inv a).symm.trans ((congrArg _ e).trans (inv b)),
    fun b => ⟨_,inv b⟩,?_⟩
  intro a b
  by_cases ne : a = b
  · rw [ne,diagonal c d h,diagonal c d h]
  cases ea : f a <;> cases eb : f b
  · simp [shear,lin a b ne,ea,eb]
  · exact mixed ea eb ne
  · rw [GeneratedClosure.sym c d h live a b,GeneratedClosure.sym c d h live (shear c m f s a)]
    exact mixed eb ea (Ne.symm ne)
  · simp [shear,lin a b ne,ea,eb,parallel c d h live (neq ea) (neq eb) ne]

/-- Fixing the old stage never distinguishes two outsiders. Add their
difference to the zero set before constructing the separating bit. -/
theorem transit (st : Stage m l) (a : x ∉ l) (b : y ∉ l) :
    ∃ g, Renaming (act c m) g ∧ Fixes l g ∧ g x = y := by
  by_cases e : x = y
  · exact ⟨id,⟨fun _ _ k => k,fun z => ⟨z,rfl⟩,fun _ _ => rfl⟩,fun _ _ => rfl,e⟩
  let t := x ⋆ y
  have send : t ⋆ x = y :=
    (GeneratedClosure.sym c d h live t x).trans (cancel c d h x y)
  have out : x ∉ advance c m l t := by
    by_cases k : t ∈ l
    · simpa [advance,k] using a
    intro hit
    rcases (adjacent c t x k).mp hit with old | eq | ⟨z,hz,eq⟩
    · exact a old
    · exact e (by rw [eq] at send ⊢; rwa [diagonal c d h] at send)
    · rw [eq,cancel c d h] at send
      exact b (send ▸ hz)
  obtain ⟨f,lin,off,on⟩ := (separation c d h live (next c d h live st t) x).mp out
  have all := grows c (m := m) l t
  refine ⟨_,automorphism c d h live lin (off t all.2),?_,?_⟩
  · exact fun z hz => by simp [shear,off z (all.1 hz)]
  · simp only [shear,on,ite_true,send]

theorem fixGenerated {g : X → X} (ren : Renaming (act c m) g) (fix : Fixes w g) :
    Fixes (history c m w) g := by
  apply (generated c d h live w).2.2 (fun a => g a = a) _ fix
  exact (closedIff c d h).mpr fun a b ha hb => (ren.law a b).trans (by rw [ha,hb])

theorem displaced (st : Stage m l) (nonempty : ∃ z, z ∈ l) (out : x ∉ l) :
    ∃ g, Renaming (act c m) g ∧ Fixes l g ∧ g x ≠ x := by
  obtain ⟨z,hz⟩ := nonempty
  have pair := fresh c d h live st.closed out hz
  obtain ⟨g,ren,fix,send⟩ := transit c d h live st out pair.1
  exact ⟨g,ren,fix, fun e => pair.2 (send.symm.trans e)⟩

theorem rigidIff (seed : ∃ z, z ∈ w) (u : X) :
    Rigid (act c m) w u ↔ u ∈ history c m w := by
  have G := generated c d h live w
  constructor
  · intro rig
    apply Decidable.byContradiction
    intro out
    obtain ⟨z,hz⟩ := seed
    obtain ⟨g,ren,fix,moved⟩ := displaced c d h live G.1 ⟨_,G.2.1 hz⟩ out
    exact moved (rig g ren (fun _ h => fix _ (G.2.1 h)))
  exact fun hit g ren fix => fixGenerated c d h live ren fix u hit
open Lean Elab Command in
run_cmd
  for decl in [``automorphism, ``transit, ``displaced, ``rigidIff] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms automorphism
#print axioms transit
#print axioms displaced
#print axioms rigidIff
end UHM.SymmetryAction

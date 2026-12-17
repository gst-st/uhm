import ActionAtoms

/-! The local repertoire is inherited without adding or deleting any
internal command. Use the refusal as a derived address of the command.
These addresses need not equal the original names in the ambient sector. -/
set_option autoImplicit false
namespace UHM.LocalChanges
open UHM.EndogenousActions UHM.ActionAtoms UHM.ActicaSelection UHM.ContrastSelection
open OperationalNetwork.Refusal
open MathFoundations.Metatheory.DualActica13

variable {X : Type} [DecidableEq X] {m : X → X → X} {V : X → Prop}
    (c : Census X) (d : Direct m) (h : Checks m) (cl : Closed m V)

def restrict (p x : Subtype V) : Subtype V :=
  ⟨m (idle c m p.val) x.val, cl _ ⟨_,p.property,rests c d h p.val⟩ _ x.property⟩

include d h in
theorem internal (p : X) : Internal m V p ↔ ∃ u : Subtype V, idle c m u.val = p := by
  constructor
  · rintro ⟨x,hx,f⟩
    exact ⟨⟨x,hx⟩,onlyIdle c d h (rests c d h x) f⟩
  · rintro ⟨u,rfl⟩
    exact ⟨_,u.property,rests c d h _⟩

include d h in
theorem injective (live : Active m) {p q : Subtype V}
    (same : idle c m p.val = idle c m q.val) : p = q := by
  have f := rests c d h p.val
  rw [same] at f
  exact Subtype.ext (uniqueStop c d h live f (rests c d h q.val))

/-- The internal command that takes x to y is addressed by moving
x with the command stopped at y. This position is still in V. -/
theorem moves (live : Active m) : Direct (restrict c d h cl) := by
  intro x y ne
  have dif : x.val ≠ y.val := fun eq => ne (Subtype.ext eq)
  obtain ⟨p,px⟩ := d x.val y.val dif
  obtain ⟨z,f⟩ := stopExists c d h live p
  have xz : x.val ≠ z := fun eq => dif (by rw [← px,eq,f])
  obtain ⟨q,qx⟩ := d x.val z xz
  have qy := transport d h (show Edge m p x.val y.val from ⟨px,dif⟩)
    (show Edge m q x.val z from ⟨qx,xz⟩) f
  have vz : V z := qx ▸ cl q ⟨_,y.property,qy⟩ _ x.property
  have addr := onlyIdle c d h (rests c d h z) f
  refine ⟨⟨z,vz⟩,Subtype.ext ?_⟩
  change m (idle c m z) x.val = y.val
  rw [addr,px]

theorem liftEdge {p x y : Subtype V} (e : Edge (restrict c d h cl) p x y) :
    Edge m (idle c m p.val) x.val y.val :=
  ⟨congrArg Subtype.val e.to,fun eq => e.moves (Subtype.ext eq)⟩

theorem circuits (live : Active m) : Checks (restrict c d h cl) where
  two a b := injective c d h live (h.two (liftEdge c d h cl a) (liftEdge c d h cl b))
  four a b r t := injective c d h live (h.four (liftEdge c d h cl a)
    (liftEdge c d h cl b) (liftEdge c d h cl r) (liftEdge c d h cl t))

private theorem unmapped {A B : Type} (f : A → B) {l : List A} (nd : (l.map f).Nodup) :
    l.Nodup := by
  induction l with
  | nil => exact .nil
  | cons x xs ih =>
    have g := List.nodup_cons.mp nd
    exact List.nodup_cons.mpr ⟨fun hit => g.1 (List.mem_map_of_mem hit),ih g.2⟩

theorem attachedCount {A : Type} {n : Nat} {l : List A} (nd : l.Nodup) (len : l.length = n) :
    Count {x // x ∈ l} n := by
  refine ⟨l.attach,unmapped Subtype.val ?_,List.length_attach.trans len,List.mem_attach l⟩
  simpa using nd

/-- All eight differences are orbits of actual simultaneous local walks
and all their products have composable witnesses in the subexperiment. -/
def Eight {Y : Type} (q : Y → Y → Y) :=
  ∃ r : Y → BitVec 3,
    (∀ x y, r x = r y → x = y) ∧
    (∀ x y u v, AllActions.Together q x y u v ↔ r x ^^^ r y = r u ^^^ r v) ∧
    (∀ a b : BitVec 3, ∃ x y z, r x ^^^ r y = a ∧ r y ^^^ r z = b ∧ r x ^^^ r z = a ^^^ b)

theorem eight (live : Active m) (ct : Count (Subtype V) 7) :
    Atom (restrict c d h cl) ∧ Eight (restrict c d h cl) := by
  have dir := moves c d h cl live
  have test := circuits c d h cl live
  obtain ⟨l,nd,len,all⟩ := ct
  let localC : Census (Subtype V) := ⟨l,nd,all⟩
  have size : Count (Subtype V) 7 := ⟨l,nd,len,all⟩
  have focus := (seven localC dir test).mpr size
  have activeLocal := activeOfFocus focus
  let C := exchange localC dir test activeLocal
  obtain ⟨i,j,k,t,count⟩ := DefectSelection.fromCentral (pairs localC dir test activeLocal)
    (cover localC dir test activeLocal) focus
  exact ⟨(minimal localC dir test).mpr size,read (C i) (C j) (C k),t.exact.mpr count,
    fun _ _ _ _ => AllActions.allOrbits dir test (C := C) (fun _ => rfl) t count,t.chain⟩

theorem localLaw {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X) (sat : SatAll13Act S) (conn : Accessible B) (req : Requests B)
    (sep : Resolves B.op) (closed : Closed B.op V) (varies : Varies B.op V) :
    ∃ (W : X → Prop) (cw : Closed B.op W), (∀ x, W x → V x) ∧ Varies B.op W ∧
      Count (Subtype W) 7 ∧
      let q := restrict c (direct B sat conn req) (checks sep) cw
      Atom q ∧ Eight q := by
  have dir := direct B sat conn req
  have test := checks sep
  obtain ⟨l,nd,len,sub,cl,w⟩ := extract c dir test closed varies
  have count := attachedCount nd len
  exact ⟨(· ∈ l),cl,sub,w,count,eight c dir test cl (active c dir test varies) count⟩

open Lean Elab Command in
run_cmd
  for decl in [``internal, ``injective, ``moves, ``liftEdge, ``circuits, ``eight, ``localLaw] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms localLaw
end UHM.LocalChanges

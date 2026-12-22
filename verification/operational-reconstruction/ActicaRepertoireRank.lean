import ActicaRepertoire
set_option autoImplicit false

/-! The reachable sector and its actual width. No prior segmentation of
addresses into retained and lost bits. The construction scans the image. -/
namespace UHM.ActicaRepertoire
open ActicaCarrier ActicaEffectPair ActicaRenewalLift
variable {k : Nat} {L : Law k} {F : BitVec k → BitVec k}

abbrev Reached (F : BitVec k → BitVec k) := { y // ∃ x, F x = y }

def enter (F : BitVec k → BitVec k) (x : BitVec k) : Reached F := ⟨F x,x,rfl⟩

def outputs (F : BitVec k → BitVec k) := (ports k).map (enter F)

theorem covers (x : Reached F) : x ∈ outputs F := by
  obtain ⟨y,i,rfl⟩ := x
  exact List.mem_map.mpr ⟨i,cover i,rfl⟩

/-- The switch table restricted to an actual chart in the image. -/
structure Sector (L : Law k) (F : BitVec k → BitVec k) (w : Nat) where
  port : BitVec w → BitVec k
  inj : Function.Injective port
  all : ∀ y, (∃ i, F i = y) ↔ ∃ x, port x = y
  zero : port 0 = 0
  add : ∀ i x, port (i ^^^ x) = port i ^^^ port x

namespace Sector
variable {w : Nat} (E : Sector L F w)

def table : Law w where
  f i x := L.f (E.port i) (E.port x)
  rest _ := by rw [E.zero,L.rest]
  seed _ := by rw [E.zero,L.seed]

theorem reached (x : BitVec w) : ∃ i, F i = E.port x :=
  (E.all _).mpr ⟨x,rfl⟩

end Sector

namespace Coherent
variable (h : Coherent L F)
include h

theorem stable {x y : BitVec k} (hx : ∃ i, F i = x) (hy : ∃ j, F j = y)
    (eq : F x = F y) : x = y := by
  obtain ⟨i,rfl⟩ := hx
  obtain ⟨j,rfl⟩ := hy
  exact (h.forever 1 i j).mp eq

theorem returns (x : BitVec k) : ∃ u, (∃ a, F a = u) ∧ F u = F x := by
  have perm : Function.Surjective (fun y : Reached F => enter F y.val) := by
    apply onto (outputs F) covers
    exact fun {u v} e => Subtype.ext (h.stable u.property v.property (congrArg Subtype.val e))
  obtain ⟨u,e⟩ := perm (enter F x)
  exact ⟨u.val,u.property,congrArg Subtype.val e⟩

theorem chart : ∃ d, Nonempty (Sector L F d) := by
  let z : Reached F := ⟨0,0,h.square.zero⟩
  have closed (x y : Reached F) : ∃ i, F i = x.val ^^^ y.val := by
    obtain ⟨i,hi⟩ := x.property
    obtain ⟨j,hj⟩ := y.property
    exact ⟨i ^^^ j,by rw [h.square.add,hi,hj]⟩
  let S := fun x y : Reached F => (⟨x.val ^^^ y.val,closed x y⟩ : Reached F)
  have start (x : Reached F) : S x z = x := Subtype.ext BitVec.xor_zero
  have idle (x : Reached F) : S z x = x := Subtype.ext BitVec.zero_xor
  have four (x y a : Reached F) : S x (S y (S x (S y a))) = a := by
    apply Subtype.ext
    change x.val ^^^ (y.val ^^^ (x.val ^^^ (y.val ^^^ a.val))) = a.val
    rw [← BitVec.xor_assoc,← BitVec.xor_assoc,← BitVec.xor_assoc,
      show x.val ^^^ y.val ^^^ x.val = y.val by
        rw [BitVec.xor_comm x.val y.val,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero],
      BitVec.xor_self,BitVec.zero_xor]
  obtain ⟨d,e,inj,sur,unit,tensor⟩ := PortChart.binaryChart start idle four (outputs F) covers
  refine ⟨d,⟨⟨fun i => (e i).val,fun _ _ eq => inj (Subtype.ext eq),?_,
    congrArg Subtype.val unit,fun i j => congrArg Subtype.val (tensor i j)⟩⟩⟩
  intro y
  constructor
  · intro yes
    obtain ⟨x,eq⟩ := sur ⟨y,yes⟩
    exact ⟨x,congrArg Subtype.val eq⟩
  · rintro ⟨x,rfl⟩
    exact (e x).property

theorem reduced {d : Nat} (E : Sector L F d) : E.table.apparatus.Recover := by
  apply E.table.apparatus.criterion.mpr
  intro i j x ne hit
  have apart : E.port i ≠ E.port j := fun eq => ne (E.inj eq)
  apply apart
  apply h.stable (E.reached i) (E.reached j)
  apply (criterion L F).mp h.complete
  apply (PairAmbiguity.phase_conflict _ _ _ apart).mpr
  refine ⟨E.port x,?_⟩
  rw [Law.measured,← E.add,← E.add]
  rw [Law.measured] at hit
  exact hit

theorem rank {d : Nat} (E : Sector L F d) : d ≤ 3 :=
  CarrierWidth.upper E.table.apparatus (h.reduced E)

end Coherent
end UHM.ActicaRepertoire

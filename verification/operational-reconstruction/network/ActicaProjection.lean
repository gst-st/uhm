import ActicaFactor
import ActicaCharacters
set_option autoImplicit false

/-! Split an arbitrary finite source satisfying the undirected
transport law. The choice of central calibration is kept explicit. -/
namespace OperationalNetwork.Actica
variable {A : Type} {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul
local infixl:70 " ⋆ " => Witness.G.mul

structure Reading (G : Arena A) (f : A → Bool) : Prop where
  zero : f G.e = false
  add : ∀ x y, Quiet G x → Quiet G y → f (G.mul x y) = (f x ^^ f y)

theorem combine {x y z w : A} (h : Quiet G z) :
    (x ◇ z) ◇ (y ◇ w) = (x ◇ y) ◇ (z ◇ w) := by
  rw [G.assoc,← G.assoc z,h y,G.assoc y,G.assoc]

variable [DecidableEq A] {C : Chart G a b}
structure Split (C : Chart G a b) where
  read : A → EchoGroup.A
  keep : ∀ u, read (C.map u) = u
  link : ∀ x y, read (G.mul x y) = Witness.G.mul (read x) (read y)
  rest : ∀ x, Quiet G (G.mul (G.rev (C.map (read x))) x)

namespace Split
variable (D : Split C)

def drift (D : Split C) (x : A) := G.rev (C.map (D.read x)) ◇ x

theorem recover (x : A) : C.map (D.read x) ◇ D.drift x = x :=
  G.restore _ _

theorem one : D.read G.e = Witness.G.e := C.one ▸ D.keep Witness.G.e

theorem unit : D.drift G.e = G.e := by
  have t := D.recover G.e
  rwa [D.one,C.one,G.left] at t

theorem remove (x : A) : D.read (D.drift x) = Witness.G.e := by
  apply Witness.G.sameLeft (a := D.read x)
  have t := congrArg D.read (D.recover x)
  rw [D.link,D.keep] at t
  exact t.trans (Witness.G.right _).symm

theorem product (x y : A) : D.drift (x ◇ y) = D.drift x ◇ D.drift y := by
  apply G.sameLeft (a := C.map (D.read (x ◇ y)))
  rw [D.recover,D.link,C.link,← combine (show Quiet G (D.drift x) from D.rest x),
    D.recover,D.recover]

/-- Both directions of the direct product, including uniqueness of
the central factor and reachability of every pair of coordinates. -/
theorem inverse (u : EchoGroup.A) (z : A) (hz : D.read z = Witness.G.e) :
    D.read (C.map u ◇ z) = u ∧ D.drift (C.map u ◇ z) = z := by
  have k : D.read (C.map u ◇ z) = u := by rw [D.link,D.keep,hz,Witness.G.right]
  exact ⟨k,by rw [drift,k,G.cancel]⟩

theorem offChart (x : A) : D.drift x = G.e ↔ ∃ u, C.map u = x := by
  constructor
  · intro zero
    have t := D.recover x
    rw [zero,G.right] at t
    exact ⟨_,t⟩
  rintro ⟨u,rfl⟩
  rw [drift,D.keep,G.undo]
end Split

namespace Track
variable (law : Track G) (ne : G.mul a b ≠ G.mul b a)
include law ne

theorem sensor {z : A} (hz : Quiet G z) (nz : z ≠ G.e) :
    ∃ f, Reading G f ∧ f z = true := by
  letI : DecidablePred (Quiet G) := fun x =>
    decidable_of_iff (x ◇ x = G.e) (law.quietIff ne x).symm
  obtain ⟨f,zero,pos,add⟩ := character (S := Quiet G) (quietUnit G)
    (fun _ _ p q => p.product q) (fun _ y p _ => p y)
    (fun x => (law.quietIff ne x).mp) z hz nz
  exact ⟨f,⟨zero,add⟩,pos⟩

/-- A central meter reading one on the common exchange supplies a
homomorphic projection. Fixing the pair alone does not choose the meter. -/
theorem project (C : Chart G a b) {f : A → Bool} (meter : Reading G f)
    (live : f (a ◇ a) = true) :
    ∃ D : Split C, ∀ z, Quiet G z → (D.read z = Witness.G.e ↔ f z = false) := by
  have jQuiet := law.fixed _ (law.fourth ne)
  let fits (x : A) (u : EchoGroup.A) :=
    let z := G.rev (C.map u) ◇ x
    z ◇ z = G.e ∧ f z = false
  have fit (u : EchoGroup.A) (z : A) (h : Quiet G z) (e : f z = false) :
      fits (C.map u ◇ z) u := by
    simp only [fits,G.cancel]
    exact ⟨(law.quietIff ne _).mp h,e⟩
  have existsAt (x : A) : ∃ u, fits x u := by
    obtain ⟨u,z,h,rfl⟩ := law.cover ne C x
    cases e : f z with
    | false => exact ⟨u,fit u z h e⟩
    | true =>
      refine ⟨u ⋆ Witness.j,?_⟩
      have t := fit (u ⋆ Witness.j) ((a ◇ a) ◇ z) (jQuiet.product h)
        (by rw [meter.add _ _ jQuiet h,live,e]; rfl)
      rwa [C.link,C.square,G.assoc,← G.assoc (a ◇ a),law.fourth ne,G.left] at t
  letI : ∀ x, DecidablePred (fits x) := fun x u => by unfold fits; infer_instance
  let r (x : A) := (pick Witness.G (fits x) (existsAt x)).val
  let d (x : A) := G.rev (C.map (r x)) ◇ x
  have dec (x : A) : C.map (r x) ◇ d x = x := G.restore _ _
  have pair (x : A) : Quiet G (d x) ∧ f (d x) = false := by
    have h : fits x (r x) := (pick Witness.G (fits x) (existsAt x)).property
    exact ⟨(law.quietIff ne _).mpr h.1,h.2⟩
  have unique (x : A) (u : EchoGroup.A) (z : A) (quiet : Quiet G z) (zero : f z = false)
      (eq : x = C.map u ◇ z) : r x = u := by
    obtain ⟨qx,fx⟩ := pair x
    have t : C.map (Witness.G.rev (r x) ⋆ u) = d x ◇ z := by
      rw [C.link,C.reverse]
      have w : d x = G.rev (C.map (r x)) ◇ (C.map u ◇ z) :=
        congrArg (G.mul (G.rev (C.map (r x)))) eq
      rw [w,← G.assoc (G.rev _),G.assoc _ z,(law.quietIff ne z).mp quiet,G.right]
    rcases C.atCentre _ (t.symm ▸ qx.product quiet) with id|flip
    · apply Witness.G.sameLeft (a := Witness.G.rev (r x))
      rw [id,Witness.G.undo]
    rw [flip,C.square] at t
    have bad := congrArg f t
    rw [meter.add _ _ qx quiet,fx,zero,live] at bad
    contradiction
  have onMap (u) : r (C.map u) = u :=
    unique _ _ G.e (quietUnit G) meter.zero (G.right _).symm
  have links (x y) : r (x ◇ y) = r x ⋆ r y := by
    apply unique _ _ (d x ◇ d y) ((pair x).1.product (pair y).1)
    · rw [meter.add _ _ (pair x).1 (pair y).1,(pair x).2,(pair y).2]; rfl
    rw [C.link,← combine (pair x).1,dec,dec]
  refine ⟨⟨r,onMap,links,fun x => (pair x).1⟩,?_⟩
  intro z h
  change r z = Witness.G.e ↔ _
  refine ⟨fun id => ?_,fun zero => unique z _ z h zero (by rw [C.one,G.left])⟩
  have w := dec z
  rw [id,C.one,G.left] at w
  exact (congrArg f w.symm).trans (pair z).2

theorem split (C : Chart G a b) : Nonempty (Split C) := by
  obtain ⟨_,meter,live⟩ := law.sensor ne (law.fixed _ (law.fourth ne)) (law.active ne)
  obtain ⟨D,_⟩ := law.project ne C meter live
  exact ⟨D⟩
end Track

#print axioms Track.project
#print axioms Track.split
#print axioms Split.inverse
#print axioms Split.product
end OperationalNetwork.Actica

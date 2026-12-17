import ActicaProjection
import ActicaReorder
set_option autoImplicit false

/-! The two raw tests exactly characterize the finest incomplete
binary view. The interaction is already present before checking for
additional modes. The second test determines whether extending the
calibration of that interaction to all commands is unambiguous. -/
namespace OperationalNetwork.Actica
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

def Determined {G : Arena A} {a b : A} (C : Chart G a b) :=
  ∀ D E : Split C, ∀ x, D.read x = E.read x

namespace Track
variable (law : Track G) (ne : G.mul a b ≠ G.mul b a)
include law ne

/-- Pull back a separating bit on the quiet residue. This proves
that an extra quiet switch is not hidden by *all* stable questions. -/
theorem detected (C : Chart G a b) (D : Split C) (x : A)
    (off : D.drift x ≠ G.e) : G.point x ≠ G.point G.e := by
  obtain ⟨f,m,live⟩ := law.sensor ne (z := D.drift x) (D.rest x) off
  have test : G.Question (fun t => f (D.drift t)) := by
    intro c y z h
    change f (D.drift y) = f (D.drift z) at h
    change f (D.drift (c ◇ y)) = f (D.drift (c ◇ z))
    rw [D.product,D.product,m.add (D.drift c) (D.drift y) (D.rest c) (D.rest y),
        m.add (D.drift c) (D.drift z) (D.rest c) (D.rest z),h]
  intro same
  have p : f (D.drift x) = f (D.drift G.e) := (G.pointEq _ _).mp same _ test
  rw [D.unit,m.zero,live] at p
  contradiction

def partners (law : Track G) (ne : G.mul a b ≠ G.mul b a) :
    Pairing (G.visible ⟨a,b,ne⟩ (law.signal ne)) := by
  let C := law.embed ne
  let V := G.visible ⟨a,b,ne⟩ (law.signal ne)
  refine ⟨a ◇ a,V.square a,law.active ne,?_⟩
  intro x inside
  obtain ⟨D⟩ := law.split ne C
  have zero : D.drift x = G.e := Decidable.byContradiction
    (fun h => law.detected ne C D x h inside)
  obtain ⟨u,rfl⟩ := (D.offChart x).mp zero
  rcases C.atCentre u (law.silent _ inside) with rfl|rfl
  · exact .inl C.one
  exact .inr C.square

theorem maximal : Maximal G (G.visible ⟨a,b,ne⟩ (law.signal ne)) :=
  (law.partners ne).maximal

/-- Every extra self-restoring switch admits two distinct extensions
of the *same* calibration of the original chart. -/
theorem twoLifts (C : Chart G a b) {z : A}
    (quiet : Quiet G z) (nonzero : z ≠ G.e) (extra : z ≠ a ◇ a) :
    ∃ D E : Split C, D.read z = Witness.G.e ∧ E.read z = Witness.j := by
  letI : DecidablePred (Quiet G) := fun x =>
    decidable_of_iff (x ◇ x = G.e) (law.quietIff ne x).symm
  have jq := law.fixed _ (law.fourth ne)
  have extend (w : A) (qw : Quiet G w) (d : w ≠ a ◇ a) :
      ∃ D : Split C, D.read w = Witness.G.e := by
    obtain ⟨f,zero,pos,zeroW,add⟩ := characterPair (S := Quiet G) (quietUnit G)
      (fun _ _ p q => p.product q) (fun _ y p _ => p y)
      (fun x => (law.quietIff ne x).mp) _ w jq qw (law.active ne) (Ne.symm d)
    obtain ⟨D,k⟩ := law.project ne C (f := f) ⟨zero,add⟩ pos
    exact ⟨D,(k _ qw).mpr zeroW⟩
  obtain ⟨D,h⟩ := extend z quiet extra
  obtain ⟨E,t⟩ := extend (z ◇ (a ◇ a)) (quiet.product jq)
    (fun e => nonzero (G.sameRight (e.trans (G.left _).symm)))
  rw [E.link,← C.square,E.keep] at t
  exact ⟨D,E,h,Witness.G.sameRight (t.trans Witness.good.returns.symm)⟩

theorem uniqueProjection (C : Chart G a b) : Determined C ↔ OnlySquare G a := by
  constructor
  · intro h z sq
    by_cases unit : z = G.e
    · exact .inl unit
    right
    apply Decidable.byContradiction
    intro extra
    obtain ⟨D,E,p,q⟩ := law.twoLifts ne C (law.fixed z sq) unit extra
    exact Witness.fibre.2.1 (q.symm.trans ((h D E z).symm.trans p))
  intro ok D E x
  obtain ⟨u,rfl⟩ := (law.ontoIff ne C).mpr ok x
  rw [D.keep,E.keep]

theorem localIff (F : Pairing.Frame (G.visible ⟨a,b,ne⟩ (law.signal ne))) :
    ((law.partners ne).menu F).Local ↔ FromOrder G :=
  ((law.partners ne).indivisible F).trans
    ((law.uniqueIff ne).symm.trans (law.fromOrderIff ne).symm)

theorem orderTest (C : Chart G a b) :
    (FromOrder G ↔ Determined C) ∧ (Determined C ↔ Missing G) ∧
    (Missing G ↔ ∀ x, ∃ u, C.map u = x) :=
  ⟨(law.fromOrderIff ne).trans (law.uniqueProjection ne C).symm,
   (law.uniqueProjection ne C).trans (law.uniqueIff ne),
   (law.uniqueIff ne).symm.trans (law.ontoIff ne C).symm⟩

end Track

/-- No prior promise that even one nonconstant stable bit exists. -/
theorem intrinsic (ne : a ◇ b ≠ b ◇ a) :
    (∃ vis, Finest G (G.visible ⟨a,b,ne⟩ vis)) ↔ Transport G ∧ FromOrder G := by
  constructor
  · rintro ⟨v,h⟩
    exact ⟨h.transport,((trackIff.mp h.transport).fromOrderIff ne).mpr (h.uniqueReturn ne)⟩
  rintro ⟨t,h⟩
  have law := trackIff.mp t
  exact ⟨law.signal ne,law.fine ne _ ((law.fromOrderIff ne).mp h)⟩

theorem certificate (ne : a ◇ b ≠ b ◇ a) :
    probe G a = true ↔ ∃ vis, Finest G (G.visible ⟨a,b,ne⟩ vis) := by
  rw [probeIff]
  constructor
  · rintro ⟨t,h⟩
    exact ⟨(trackIff.mp t).signal ne,(trackIff.mp t).fine ne _ h⟩
  rintro ⟨v,h⟩
  exact (selectIff ne v).mp h

#print axioms Track.partners
#print axioms Track.maximal
#print axioms Track.twoLifts
#print axioms Track.localIff
#print axioms Track.orderTest
#print axioms intrinsic
#print axioms certificate
end OperationalNetwork.Actica

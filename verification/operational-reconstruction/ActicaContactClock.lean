import ContactPhase
import ActicaOrbit
set_option autoImplicit false

/-! A common three-step clock survives every choice of actor. All
responses come from the two seeds and all complete contacts commute,
yet the transported seed has four neighbours at each vertex. -/
namespace UHM.ActicaContactClock
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.Autopoiema
open ActicaContactFormation ActicaOrbit ContactTransport ContactTransport.Limits
open ContactScale OrbitImage OrbitSupport Three

abbrev Point := Three × Three
def a : Point := (red,red)
def b : Point := (blue,blue)

def next : Three → Three
  | red => blue
  | blue => amber
  | amber => red

def prev (t : Three) := next (next t)

private theorem cycle (t : Three) : next (next (next t)) = t := by cases t <;> rfl

/-- With red, blue and amber numbered 0, 1 and 2 this is
(x,s) ▷ (y,t) = (2x-y,t+1) modulo three. -/
def L (p q : Point) : Point := (reflect p.1 q.1,next q.2)

theorem law : Law L := by
  refine ⟨fun s y => ⟨(reflect s.1 y.1,prev y.2),Prod.ext (twice _ _) (cycle _)⟩,
    ?_,(overlap _).mpr ?_⟩
  · intro s x y e
    exact Prod.ext (positive.cancel s.1 (congrArg Prod.fst e))
      (Function.LeftInverse.injective (f := next) (g := prev) cycle (congrArg Prod.snd e))
  · intro s t x
    exact Prod.ext (positive.moves s.1 t.1 x.1) rfl

theorem active : Active L := by
  have reach (x y t : Three) : L (reflect x y,red) (x,t) = (y,next t) := by
    cases x <;> cases y <;> rfl
  rintro ⟨x,s⟩ ⟨y,t⟩
  have step {u v : Three} (z : Three) (w : Walk L (x,s) (u,v)) :
      Walk L (x,s) (z,next v) := by
    rw [← reach u z v]
    exact .act _ w
  have hit : t = next s ∨ t = next (next s) ∨ t = next (next (next s)) := by
    cases s <;> cases t <;> decide
  rcases hit with rfl|rfl|rfl
  · exact step y .start
  · exact step y (step x .start)
  · exact step y (step x (step x .start))

theorem clash : OrderEffect L := by
  refine ⟨a,b,fun eq => ?_⟩
  have bad := congrFun eq a
  contradiction

theorem origin : Origin L a b := by
  rintro ⟨x,t⟩
  cases x
  · exact ⟨.leaf false,rfl⟩
  · exact ⟨.leaf true,rfl⟩
  · exact ⟨.join (.leaf false) (.leaf true),rfl⟩

theorem swap : Swap L (a,a) (a,b) := by
  rintro ⟨x,t⟩
  cases x <;> rfl

theorem orders : Erasable L := (allOrders law active origin).mp swap

theorem separated : ¬ Align L := by
  intro sync
  have bad : red = blue := constant sync Three Prod.snd prev (fun _ x => cycle x.2) a b
  contradiction

/- Three identical stimuli leave the clock unchanged and perform one
reflection. Two leave the first coordinate unchanged and advance the clock. -/
private theorem turn {x y : Three} (s : Three) (e : Bond L a b (x,red) (y,blue)) :
    Bond L a b (reflect s x,red) (reflect s y,blue) := by
  have h := ((e.move (s,red)).move (s,red)).move (s,red)
  change Bond L a b (reflect s (reflect s (reflect s x)),red)
    (reflect s (reflect s (reflect s y)),blue) at h
  rwa [twice,twice] at h

private theorem advance {x y s t : Three} (e : Bond L a b (x,s) (y,t)) :
    Bond L a b (x,prev s) (y,prev t) := by
  have h := (e.move a).move a
  change Bond L a b (reflect red (reflect red x),prev s) (reflect red (reflect red y),prev t) at h
  rwa [twice,twice] at h

private theorem forward {x y : Three} (d : x ≠ y) (s : Three) :
    Bond L a b (x,s) (y,next s) := by
  have start : Bond L a b (x,red) (y,blue) := by
    cases x <;> cases y
    · contradiction
    · exact .seed
    · exact turn red .seed
    · exact turn amber .seed
    · contradiction
    · exact turn blue (turn amber .seed)
    · exact turn red (turn amber .seed)
    · exact turn blue .seed
    · contradiction
  cases s
  · exact start
  · exact advance (advance start)
  · exact advance start

theorem edge (p q : Point) : Bond L a b p q ↔ p.1 ≠ q.1 ∧ p.2 ≠ q.2 := by
  constructor
  · intro e
    induction e with
    | seed => exact ⟨by decide,by decide⟩
    | flip _ ih => exact ⟨Ne.symm ih.1,Ne.symm ih.2⟩
    | move z _ ih =>
      exact ⟨fun eq => ih.1 (positive.cancel z.1 eq),
        fun eq => ih.2 (Function.LeftInverse.injective (f := next) (g := prev) cycle eq)⟩
  · rcases p with ⟨x,s⟩
    rcases q with ⟨y,t⟩
    rintro ⟨xy,st⟩
    have phases : t = next s ∨ s = next t := by
      change s ≠ t at st
      cases s <;> cases t <;> revert st <;> decide
    rcases phases with rfl|rfl
    · exact forward xy s
    · exact .flip (forward (Ne.symm xy) t)

theorem connected : Connected (Bond L a b) := by
  have other (x y : Three) : ∃ z, x ≠ z ∧ y ≠ z := by
    refine ⟨if x = y then next x else reflect x y,?_⟩
    cases x <;> cases y <;> decide
  intro p q
  obtain ⟨x,u,v⟩ := other p.1 q.1
  obtain ⟨t,i,j⟩ := other p.2 q.2
  exact .add (.add .start ((edge p (x,t)).mpr ⟨u,i⟩)) (.flip ((edge q (x,t)).mpr ⟨v,j⟩))

theorem four (p : Point) :
    ∃ u v w z, u ≠ v ∧ u ≠ w ∧ u ≠ z ∧ v ≠ w ∧ v ≠ z ∧ w ≠ z ∧
      ∀ q, Bond L a b p q ↔ q = u ∨ q = v ∨ q = w ∨ q = z := by
  have two (x : Three) : next x ≠ prev x ∧ ∀ y, x ≠ y ↔ y = next x ∨ y = prev x := by
    constructor
    · cases x <;> decide
    · intro y
      cases x <;> cases y <;> decide
  rcases p with ⟨x,s⟩
  obtain ⟨dx,hx⟩ := two x
  obtain ⟨ds,hs⟩ := two s
  refine ⟨(next x,next s),(next x,prev s),(prev x,next s),(prev x,prev s),
    ?_,?_,?_,?_,?_,?_,?_⟩
  · exact fun h => ds (congrArg Prod.snd h)
  · exact fun h => dx (congrArg Prod.fst h)
  · exact fun h => dx (congrArg Prod.fst h)
  · exact fun h => dx (congrArg Prod.fst h)
  · exact fun h => dx (congrArg Prod.fst h)
  · exact fun h => ds (congrArg Prod.snd h)
  · rintro ⟨y,t⟩
    simp only [edge,hx,hs,Prod.mk.injEq]
    constructor
    · rintro ⟨rfl|rfl,rfl|rfl⟩ <;> simp
    · rintro (⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩) <;> simp

theorem wide : ¬ Thin (Bond L a b) := by
  intro thin
  obtain ⟨u,v,w,_,uv,uw,_,vw,_,_,h⟩ := four a
  rcases thin a u v w ((h u).mpr (.inl rfl)) ((h v).mpr (.inr (.inl rfl)))
    ((h w).mpr (.inr (.inr (.inl rfl)))) with e|e|e
  · exact uv e
  · exact uw e
  · exact vw e

/-- The obstruction persists with both reproduction certificates and
positive returns of every joint state. -/
theorem control :
    SatAll13Act (source L) ∧ SatA5_inj (source L) ∧ Active L ∧ OrderEffect L ∧
    Nonempty (SelfReproCert (record L)) ∧ Nonempty (SelfReproCert (plant L)) ∧
    Repeats L ∧ a ≠ b ∧ Origin L a b ∧ Swap L (a,a) (a,b) ∧ Erasable L ∧
    ¬ Align L ∧ Connected (Bond L a b) ∧ ¬ Thin (Bond L a b) ∧ ¬ Generates L a b := by
  have full := pairsFull [red,blue,amber] (by intro x; cases x <;> simp)
  have ret := returns _ full law
  refine ⟨(base L).1,(base L).2.1,active,clash,(exactRecord _ full active).mpr (output ret),
    ⟨certify L law.consistency⟩,ret,by decide,origin,swap,orders,separated,connected,wide,?_⟩
  rintro ⟨e,_⟩
  have bad := e.twiceA a
  contradiction

end UHM.ActicaContactClock

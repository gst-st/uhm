import OrbitReach
import OrbitConverse
import OrbitReturn
set_option autoImplicit false

/-! The observable entrance test does not prescribe a pair of
involutions, a cycle length, a transport equation or a return. -/
namespace UHM.OrbitSupport
open ContactTransport OrbitImage

variable {X : Type} {L : X → X → X} {a b : X}

def Generates (L : X → X → X) (a b : X) :=
  ∃ e : Encounter L a b, e.frame.Spans a

theorem activeOfSpan (e : Encounter L a b) (span : e.frame.Spans a) : Active L := by
  have back (x : X) : Walk L x a := by
    suffices ∀ y, Walk L y x → Walk L y a from this x .start
    induction span x with
    | start => exact fun _ w => w
    | @left u _ ih =>
      intro y w
      have v : Walk L y (L a (L a u)) := .act a w
      rw [e.twiceA] at v
      exact ih y v
    | @right u _ ih =>
      intro y w
      have v : Walk L y (L b (L b u)) := .act b w
      rw [e.twiceB] at v
      exact ih y v
  intro x y
  induction span y with
  | start => exact back x
  | left _ ih => exact .act a ih
  | right _ ih => exact .act b ih

theorem commuteImpossible (e : Encounter L a b) (faith : Function.Injective L)
    (ne : a ≠ b) (span : e.frame.Spans a) : L b ∘ L a ≠ L a ∘ L b := by
  intro eq
  have fa : L a a = a := e.honest faith a
  have fb := faith ((e.same b a).mpr eq)
  have stable (x : X) : e.frame.Reaches a x → x = a := by
    intro path
    induction path with
    | start => rfl
    | left _ ih => rw [ih]; exact fa
    | right _ ih => rw [ih]; exact fb
  exact ne (stable b (span b)).symm

variable [DecidableEq X]

/- All points of a connected bond have at least two incident
edges once the action is transitive, the steps are injective and
there is a third point. Carry a fork to an arbitrary position. -/
theorem minimum (rev : Rows L) (mov : Active L)
    (conn : Connected (Bond L a b)) (ne : a ≠ b)
    {c : X} (ca : c ≠ a) (cb : c ≠ b) (x : X) :
    ∃ y z, Bond L a b x y ∧ Bond L a b x z ∧ y ≠ z := by
  let fork := ∃ u y z, Bond L a b u y ∧ Bond L a b u z ∧ y ≠ z
  have start (w : X) : w = a ∨ w = b ∨ fork := by
    induction conn a w with
    | start => exact .inl rfl
    | @add s t _ edge ih =>
      by_cases ta : t = a
      · exact .inl ta
      by_cases tb : t = b
      · exact .inr (.inl tb)
      refine .inr (.inr ?_)
      rcases ih with rfl|rfl|h
      · exact ⟨_,_,_,edge,.seed,tb⟩
      · exact ⟨_,_,_,edge,.flip .seed,ta⟩
      · exact h
  obtain ⟨u,y,z,p,q,d⟩ := ((start c).resolve_left ca).resolve_left cb
  induction mov u x with
  | start => exact ⟨y,z,p,q,d⟩
  | act s _ ih =>
    obtain ⟨w,t,e,f,v⟩ := ih
    exact ⟨_,_,e.move s,f.move s,fun h => v ((rev s).1 h)⟩

variable (xs : List X) (full : ∀ z, z ∈ xs)
include xs full

theorem criterion (faith : Function.Injective L) (ne : a ≠ b) :
    Generates L a b ↔
      Active L ∧ OrderEffect L ∧ Closed L ∧ Connected (Bond L a b) ∧ Thin (Bond L a b) := by
  constructor
  · rintro ⟨e,span⟩
    exact ⟨activeOfSpan e span,⟨a,b,commuteImpossible e faith ne span⟩,
      output (returns xs full e.toLaw),converse e faith span⟩
  · rintro ⟨mov,order,closed,conn,thin⟩
    have h : Chain L a b :=
      ⟨transport closed (rows closed xs full mov) mov order,faith,ne,conn,thin⟩
    exact ⟨⟨h.law,h.twice a,h.twice b⟩,h.spans xs full⟩

theorem fixedPair (law : Law L) (faith : Function.Injective L) (ne : a ≠ b) :
    Generates L a b ↔ Connected (Bond L a b) ∧ Thin (Bond L a b) := by
  constructor
  · rintro ⟨e,s⟩
    exact converse e faith s
  · rintro ⟨conn,thin⟩
    have h : Chain L a b := ⟨law,faith,ne,conn,thin⟩
    exact ⟨⟨law,h.twice a,h.twice b⟩,h.spans xs full⟩

end UHM.OrbitSupport

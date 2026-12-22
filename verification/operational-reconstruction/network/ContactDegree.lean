import ContactPhase
set_option autoImplicit false

/-! No graph data in the entrance conditions. Every physical
hypothesis has a converse on the finite contact domain. -/
namespace UHM.ContactScale
open ContactTransport Recipe OrbitImage OrbitSupport EncounterRecurrence
open OperationalNetwork.Actica.Autonomy

variable {X : Type} {L : X → X → X} {a b : X}

def TwoAt (R : X → X → Prop) (x : X) :=
  ∃ y z, y ≠ z ∧ ∀ w, R x w ↔ w = y ∨ w = z

def Ring (L : X → X → X) (a b : X) :=
  Connected (Bond L a b) ∧ ∀ x, TwoAt (Bond L a b) x

theorem twoOfThin (law : Law L) (faith : Function.Injective L) (ne : a ≠ b)
    (conn : Connected (Bond L a b)) (thin : Thin (Bond L a b)) [DecidableEq X] :
    Ring L a b := by
  have h : Chain L a b := ⟨law,faith,ne,conn,thin⟩
  refine ⟨conn,fun x => ?_⟩
  obtain ⟨y,e⟩ := h.neighbor x
  have k : Bond L a b x (L x y) := by
    have p := e.move x
    rwa [h.center x] at p
  refine ⟨y,L x y,Ne.symm (h.swaps e),fun w => ⟨fun t => ?_,?_⟩⟩
  · exact (thin _ _ _ _ t e k).imp_right (fun p => p.resolve_right (Ne.symm (h.swaps e)))
  · rintro (rfl|rfl)
    · exact e
    · exact k

theorem thinOfTwo {R : X → X → Prop} (two : ∀ x, TwoAt R x) : Thin R := by
  intro x u v w hu hv hw
  obtain ⟨p,q,_,star⟩ := two x
  rcases (star _).mp hu with rfl|rfl <;> rcases (star _).mp hv with rfl|rfl <;>
    rcases (star _).mp hw with rfl|rfl <;> simp

theorem recover (faith : Function.Injective L) (gen : Generates L a b) :
    Origin L a b ∧ Align L ∧ Swap L (a,a) (a,b) := by
  obtain ⟨e,span⟩ := gen
  refine ⟨?_,alignOfCenter (activeOfSpan e span) (e.honest faith),?_⟩
  · intro s
    suffices Available L (pair a b) s by
      obtain ⟨t,rfl⟩ := this
      exact ⟨t,rfl⟩
    induction span s with
    | start => exact ⟨.leaf false,rfl⟩
    | left _ ih =>
      obtain ⟨t,rfl⟩ := ih
      exact ⟨.join (.leaf false) t,rfl⟩
    | right _ ih =>
      obtain ⟨t,rfl⟩ := ih
      exact ⟨.join (.leaf true) t,rfl⟩
  · intro x
    change L a (L a (L b (L a x))) = L b (L a (L a (L a x)))
    rw [e.twiceA,e.twiceA]

variable [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
include xs full

omit [DecidableEq X] in
theorem accessible (rev : Rows L) (sync : Align L) : Active L := by
  intro x y
  induction sync x y with
  | now => exact .start
  | @before x y s t _ ih =>
    have fromStart (z : X) (w : Walk L (L s x) z) : Walk L x z := by
      induction w with
      | start => exact .act s .start
      | act i _ p => exact .act i p
    have finish (n : Nat) : Walk L x (run (L t) n (L t y)) := by
      induction n with
      | zero => exact fromStart _ ih
      | succ n p => rw [append]; exact .act t p
    obtain ⟨n,r⟩ := periodic xs full (rev t).1 y
    exact Eq.mp (congrArg (Walk L x) r) (finish n)

theorem derived (law : Law L) (origin : Origin L a b) (sync : Align L)
    (test : Swap L (a,a) (a,b)) : Function.Injective L ∧ Generates L a b := by
  have mov := accessible xs full (fun s => ⟨law.cancel s,law.onto s⟩) sync
  have un := uniform law mov origin test
  obtain ⟨M,h⟩ := frame xs full law
  have span := h.spans origin un sync
  have inj := distinctOfCenter (h.mirrors un b) (h.base a) span
  have faith : Function.Injective L := fun x y e => inj ((h.same x y).mpr e)
  have eq : M = L := by
    funext s x
    exact faith (h.row s x)
  rw [← eq]
  exact ⟨inj,h.mirrors un b,span⟩

theorem characterize (law : Law L) (mov : Active L) (order : OrderEffect L) (ne : a ≠ b) :
    Ring L a b ↔ Origin L a b ∧ Align L ∧ Swap L (a,a) (a,b) := by
  constructor
  · rintro ⟨conn,two⟩
    have thin := thinOfTwo two
    have inj := emergent xs full law mov order ne conn thin
    exact recover inj ((fixedPair xs full law inj ne).mpr ⟨conn,thin⟩)
  · rintro ⟨origin,sync,test⟩
    obtain ⟨inj,gen⟩ := derived xs full law origin sync test
    obtain ⟨conn,thin⟩ := (fixedPair xs full law inj ne).mp gen
    exact twoOfThin law inj ne conn thin

end UHM.ContactScale

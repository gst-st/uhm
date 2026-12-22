import ContactScale
set_option autoImplicit false

/-! A phase is a physical reading advanced in exactly the same way
by every action. No phase length or alphabet is fixed. -/
namespace UHM.ContactScale
open ContactTransport OrbitImage
variable {X : Type} {L : X → X → X} {a b : X}

/-- Start two runs independently and read them after the same number
of steps. The choice of actor on either run is unrestricted. -/
inductive Meet (L : X → X → X) : X → X → Prop
  | now (x) : Meet L x x
  | before {x y} (s t : X) : Meet L (L s x) (L t y) → Meet L x y

def Align (L : X → X → X) := ∀ x y, Meet L x y

/-- Any reading with a deterministic predecessor independent of the
actor must be constant. On a finite permutation table predecessor
and forward descriptions differ only by reversing the clock. -/
def NoClock (L : X → X → X) :=
  ∀ (Y : Type) (read : X → Y) (tick : Y → Y),
    (∀ s x, tick (read (L s x)) = read x) →
    ∀ x y, read x = read y

theorem constant (sync : Align L) : NoClock L := by
  intro Y read tick step x y
  induction sync x y with
  | now => rfl
  | before s t _ ih => exact (step s _).symm.trans ((congrArg tick ih).trans (step t _))

theorem alignOfCenter (mov : Active L) (center : ∀ s, L s s = s) : Align L := by
  have pull {x y z : X} (w : Walk L x y) (hit : Meet L y z) : Meet L x z := by
    induction w with
    | start => exact hit
    | act s _ ih => exact ih (.before s z (by rwa [center]))
  exact fun x y => pull (mov x y) (.now y)

/-- The intrinsic drift D(x) = L_x(x) is invertible already under
transport, regardless of whether two complete contacts commute. -/
theorem permutesD (law : Law L) : OpenContact.Permutes (D L) := by
  constructor
  · intro x y e
    have q : L x = L y := (law.stable x).symm.trans ((congrArg L e).trans (law.stable y))
    apply law.cancel y
    exact (congrFun q x).symm.trans e
  · intro x
    obtain ⟨y,p⟩ := law.onto x x
    have e : L y = L x := by
      funext z
      apply law.cancel x
      rw [← law.moves,p]
    exact ⟨y,(congrFun e y).trans p⟩

structure Frame (L : X → X → X) (M : X → X → X) : Prop where
  law : Law L
  source : ∀ t x, D L (M t x) = L t x

variable {M : X → X → X}

/-- The correcting map is computed by a finite lookup. No section or
inverse is supplied as physical data. -/
theorem frame [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs) (law : Law L) :
    ∃ M, Frame L M := by
  let find := fun x => xs.find? (fun y => decide (D L y = x))
  refine ⟨fun t x => (find (L t x)).getD x,law,?_⟩
  intro t x
  cases h : find (L t x) with
  | some y =>
    have test : decide (D L y = L t x) = true :=
      List.find?_some (p := fun z => decide (D L z = L t x)) h
    exact of_decide_eq_true test
  | none =>
    obtain ⟨z,e⟩ := (permutesD law).2 (L t x)
    exact False.elim (List.find?_eq_none.mp h z (full z) (decide_eq_true e))

namespace Frame
variable (h : Frame L M)
include h

theorem base (x : X) : M x x = x := (permutesD h.law).1 (h.source x x)

theorem row (s x : X) : L (M s x) = L (L s x) :=
  (h.law.stable _).symm.trans (congrArg L (h.source s x))

theorem same (x y : X) : M x = M y ↔ L x = L y := by
  constructor
  · intro e
    funext t
    rw [← h.source,← h.source y,e]
  · intro e
    funext t
    apply (permutesD h.law).1
    rw [h.source,h.source,e]

theorem twice (un : Uniform L a) (s x : X) : M s (M s x) = x := by
  apply (permutesD h.law).1
  apply (permutesD h.law).1
  rw [h.source,h.law.carried,h.source,un,drift h.law un]

theorem normalized (un : Uniform L a) : Law M := by
  refine ⟨fun s y => ⟨_,h.twice un s y⟩,
    fun s => Function.LeftInverse.injective (g := M s) (h.twice un s),
    (overlap M).mpr ?_⟩
  intro s t x
  apply (permutesD h.law).1
  apply (permutesD h.law).1
  rw [h.source,h.source,h.law.carried,h.law.carried,h.source,h.source,
      h.row,h.law.moves]

theorem mirrors (un : Uniform L a) (b : X) : Encounter M a b :=
  ⟨h.normalized un,h.twice un a,h.twice un b⟩

theorem generated (origin : Origin L a b) (un : Uniform L a) (z : X) :
    ∀ x, (h.mirrors un b).frame.Reaches a x →
      (h.mirrors un b).frame.Reaches a (M z x) := by
  let P := (h.mirrors un b).frame.Reaches a
  let Q := fun f : X → X => ∀ x, P x → P (f x)
  have lift (s : X) : ∃ u, L s = L u ∧ Q (M u) := by
    refine onRows origin (fun f => ∃ u, f = L u ∧ Q (M u))
      ⟨a,rfl,fun _ p => .left p⟩ ⟨b,rfl,fun _ p => .right p⟩ ?_ s
    rintro u v ⟨i,ui,pi⟩ ⟨j,vj,pj⟩
    refine ⟨M i j,?_,?_⟩
    · rw [h.row]
      symm
      apply (h.law.unique u v _).mp
      intro x
      rw [ui,vj,h.law.moves]
    · intro x px
      have e := (h.normalized un).moves i j (M i x)
      rw [h.twice un] at e
      rw [e]
      exact pi _ (pj _ (pi x px))
  obtain ⟨u,eq,p⟩ := lift z
  rw [(h.same z u).mpr eq]
  exact p

theorem commutes (s x : X) : D L (M s x) = M s (D L x) := by
  apply (permutesD h.law).1
  rw [h.source,h.source,h.law.carried]

theorem rewind (x y : X) (w : Walk M (D L x) (D L y)) : Walk M x y := by
  suffices ∀ z, Walk M (D L x) z → ∀ t, z = D L t → Walk M x t from this _ w y rfl
  intro z p
  induction p with
  | start =>
    intro t e
    rw [← (permutesD h.law).1 e]
    exact .start
  | @act s v _ ih =>
    intro t e
    obtain ⟨q,rfl⟩ := (permutesD h.law).2 v
    rw [← h.commutes] at e
    rw [← (permutesD h.law).1 e]
    exact .act s (ih q rfl)

theorem through (un : Uniform L a) {x y : X} (p : Meet L x y) : Walk M x y := by
  induction p with
  | now => exact .start
  | @before x y s t _ ih =>
    rw [← h.source,← h.source t] at ih
    have w := h.rewind _ _ ih
    have go (u : X) (p : Walk M (M s x) u) : Walk M x u := by
      induction p with
      | start => exact .act s .start
      | act i _ k => exact .act i k
    have endAt := Walk.act t (go _ w)
    rwa [h.twice un] at endAt

theorem spans (origin : Origin L a b) (un : Uniform L a) (sync : Align L) :
    (h.mirrors un b).frame.Spans a := by
  intro x
  induction h.through un (sync a x) with
  | start => exact .start
  | act s _ p => exact h.generated origin un s _ p

end Frame
/-- Two different histories can be advanced arbitrarily on either
side and still have a chance to meet. Undo the two extra steps by
a common positive period of the product on a finite set. -/
theorem advance [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
    (rev : Rows L) {x y : X} (m : Meet L x y) (s t : X) :
    Meet L (L s x) (L t y) := by
  let F := fun p : X × X => (L s p.1,L t p.2)
  have inj : Function.Injective F := fun u v e =>
    Prod.ext ((rev s).1 (congrArg Prod.fst e)) ((rev t).1 (congrArg Prod.snd e))
  obtain ⟨n,p⟩ := EncounterRecurrence.periodic (pairs xs) (pairsFull xs full) inj (x,y)
  let ok := fun v : X × X => Meet L v.1 v.2
  have back (k : Nat) (v : X × X) :
      ok (OperationalNetwork.Actica.Autonomy.run F k v) → ok v := by
    induction k generalizing v with
    | zero => exact fun e => e
    | succ k ih => exact fun e => .before s t (ih (F v) e)
  exact back n (F (x,y)) (show ok (OperationalNetwork.Actica.Autonomy.run F (n+1) (x,y))
    by rw [p]; exact m)

/-- The complete phase diagnostic is the set of other inputs that
can be brought to coincidence. A previous reading is recovered by
precomposing this set with any fixed reference action. -/
theorem clockTest [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
    (rev : Rows L) : NoClock L ↔ Align L := by
  refine ⟨fun clean => ?_,constant⟩
  intro x y
  let prev := fun q : X → Prop => fun z => q (L y z)
  have ticks (s v : X) : prev (Meet L (L s v)) = Meet L v := by
    funext z
    exact propext ⟨Meet.before s y,fun p => advance xs full rev p s y⟩
  rw [clean _ (Meet L) prev ticks x y]
  exact .now _

end UHM.ContactScale

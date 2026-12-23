import OrbitConverse
import ContactFormation
set_option autoImplicit false

/-! A pair passes another through four adjacent renewals. There is
no address or test of contents. What survives the exchange is derived
at the level of actions. A physical slot is still needed for each pair. -/
namespace UHM.Accumulation
open ContactTransport OrbitSupport
variable {X : Type} {L : X → X → X} {a b : X}

def Flat (L : X → X → X) :=
  ∀ p q : X × X, ∀ t, effect L p (effect L q t) = effect L q (effect L p t)

theorem flat (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) : Flat L := by
  rintro ⟨u,v⟩ ⟨w,z⟩ t
  have all := covers e (e.honest faith a) span
  obtain ⟨i,rfl⟩ := all u
  obtain ⟨j,rfl⟩ := all v
  obtain ⟨k,rfl⟩ := all w
  obtain ⟨l,rfl⟩ := all z
  obtain ⟨n,rfl⟩ := all t
  simp only [effect,Function.comp_apply,reflectPoint e (e.honest faith a)]
  exact congrArg (point e) (by omega)

def cross (L : X → X → X) (p q : X × X) :=
  let m := renew L (p.2,q.1)
  let l := renew L (p.1,m.1)
  let r := renew L (m.2,q.2)
  let k := renew L (l.2,r.1)
  ((l.1,k.1),(k.2,r.2))

theorem carriers (p q : X × X) :
    cross L p q = (q,effect L q p.1,effect L q p.2) := rfl

/-- There is a real obstruction outside the commuting sector. -/
theorem intact (law : Law L) (p q : X × X) :
    effect L (cross L p q).2 = effect L p ↔
    ∀ t, effect L p (effect L q t) = effect L q (effect L p t) := by
  have moved (t : X) : effect L (cross L p q).2 (effect L q t) = effect L q (effect L p t) := by
    simp only [carriers,effect,Function.comp_apply,law.moves]
  constructor
  · intro keep t
    rw [← moved,keep]
  intro h
  funext y
  obtain ⟨s,rfl⟩ := law.onto q.2 y
  obtain ⟨t,rfl⟩ := law.onto q.1 s
  exact (moved t).trans (h t).symm

def thread (L : X → X → X) (p : X × X) : List (X × X) → List (X × X)
  | [] => [p]
  | q::qs => (cross L p q).1 :: thread L (cross L p q).2 qs

def roll (L : X → X → X) : List (X × X) → List (X × X)
  | [] => []
  | p::ps => thread L p ps

theorem through (law : Law L) (h : Flat L) (p : X × X) (ps : List (X × X)) :
    (thread L p ps).map (effect L) = ps.map (effect L) ++ [effect L p] := by
  induction ps generalizing p with
  | nil => rfl
  | cons q qs ih =>
    rw [thread,List.map_cons,ih,(intact law p q).mpr (h p q)]
    rfl

def advance (L : X → X → X) : Nat → List (X × X) → List (X × X)
  | 0, ps => ps
  | n+1, ps => advance L n (roll L ps)

/-- After the first n exchanges the next slot is at the front. -/
theorem circuit (law : Law L) (h : Flat L) (ps : List (X × X))
    (before after : List (X → X)) (eq : ps.map (effect L) = before ++ after) :
    (advance L before.length ps).map (effect L) = after ++ before := by
  induction before generalizing ps after with
  | nil => simpa [advance] using eq
  | cons f fs ih =>
    cases ps with
    | nil => simp at eq
    | cons p qs =>
      simp only [List.map_cons,List.cons_append,List.cons.injEq] at eq
      rw [List.length_cons,advance,roll,ih _ (after ++ [f])]
      · simp
      rw [through law h,eq.1,eq.2,List.append_assoc]

theorem lap (law : Law L) (h : Flat L) (ps : List (X × X)) :
    (advance L ps.length ps).map (effect L) = ps.map (effect L) := by
  simpa using circuit law h ps (ps.map (effect L)) [] (by simp)

end UHM.Accumulation

import InquiryWaiting
set_option autoImplicit false

/-! G contains all permitted physical steps. A task may have several witnesses.
The request can be made after any finite delay along W. Its fulfillment is
existential, with no fairness, deadline or control of the next step assumed. -/
namespace UHM.Continuation
open OperationalNetwork.Inquiry.Waiting (Path)

variable {X A : Type} {G W : X → X → Prop} {task : A → X → Prop} {x y : X} {a : A}

def Possible (G : X → X → Prop) (task : A → X → Prop) (x : X) (a : A) :=
  ∃ z, Path G x z ∧ task a z

def Retains (G : X → X → Prop) (task : A → X → Prop) (x y : X) :=
  ∀ a, Possible G task x a → Possible G task y a

/-- Composition alone gives the opposite inclusion to preservation.
An action newly enabled now was already possible via this prefix. -/
theorem shrink (p : Path G x y) : Retains G task y x := by
  rintro i ⟨z,q,h⟩
  exact ⟨z,p.cat q,h⟩

theorem lossBlocks (before : Possible G task x a) (gone : ¬ Possible G task y a) :
    ¬ Path G y x :=
  fun back => gone (shrink back a before)

theorem allTargets : Retains G Eq x y ↔ Path G y x := by
  refine ⟨fun keep => ?_,shrink⟩
  obtain ⟨_,p,rfl⟩ := keep x ⟨x,.nil,rfl⟩
  exact p

/-- The missing target can always be chosen to be the source itself.
The right hand side is the full-state criterion of ArrowCut.full. -/
theorem lostTarget : (∃ i, Possible G Eq x i ∧ ¬ Possible G Eq y i) ↔ ¬ Path G y x := by
  refine ⟨fun ⟨_,p,h⟩ => lossBlocks p h,fun blocked => ⟨x,⟨x,.nil,rfl⟩,?_⟩⟩
  rintro ⟨_,p,rfl⟩
  exact blocked p

def Late (G W : X → X → Prop) (task : A → X → Prop) (x : X) :=
  ∀ a, Possible G task x a → ∀ y, Path W x y → Possible G task y a

/-- A delay may compress several physical steps. Only edges at reachable
states are constrained, including those taken before the request is known. -/
theorem localLaw (physical : ∀ u v, W u v → Path G u v) :
    Late G W task x ↔
    ∀ u, Path W x u → ∀ v, W u v → Retains G task u v := by
  constructor
  · intro late u p v e i h
    exact late i (shrink (p.expand physical) i h) v (p.cat (.single e))
  intro law i h v p
  induction p with
  | nil => exact h
  | cons e _ ih =>
    exact ih (fun _ q => law _ (.cons e q)) (law _ .nil _ e i h)

/-- Largest admissible waiting relation when any starting point is allowed.
It may have no outgoing edge. It does not select a history. -/
def Safe (G : X → X → Prop) (task : A → X → Prop) (u v : X) :=
  G u v ∧ Retains G task u v

theorem largest :
    ((∀ u v, W u v → G u v) ∧ ∀ x, Late G W task x) ↔
    ∀ u v, W u v → Safe G task u v := by
  constructor
  · rintro ⟨sub,late⟩ u v e
    exact ⟨sub _ _ e,fun i h => late u i h v (.single e)⟩
  intro safe
  refine ⟨fun _ _ e => (safe _ _ e).1,fun _ => ?_⟩
  apply (localLaw (fun _ _ e => .single (safe _ _ e).1)).mpr
  exact fun _ _ _ e => (safe _ _ e).2

theorem universal :
    (∀ x, Late G G Eq x) ↔ ∀ u v, G u v → Path G v u := by
  constructor
  · exact fun late u v e => allTargets.mp (fun i h => late u i h v (.single e))
  intro back x
  apply (localLaw (fun _ _ e => .single e)).mpr
  exact fun _ _ _ e => shrink (back _ _ e)

/-- If no witness of the first request admits a continuation to a
witness of the second, resolving the first necessarily loses the second. -/
theorem incompatible {b : A} (first : Possible G task x a) (second : Possible G task x b)
    (apart : ∀ u v, task a u → task b v → ¬ Path G u v) :
    ¬ Late G G task x := by
  intro late
  obtain ⟨u,p,h⟩ := first
  obtain ⟨v,q,k⟩ := late b second u p
  exact apart u v h k q

section Actions

/-- Mark the actual edges that count as execution of each action. -/
def Enabled (G : X → X → Prop) (act : A → X → X → Prop) (i : A) (u : X) :=
  ∃ v, G u v ∧ act i u v

/-- Every requested action consumes a distinct physical step, including
when the same request occurs twice. Preparation paths may be empty. -/
def Serve (G : X → X → Prop) (act : A → X → X → Prop) : X → List A → Prop
  | _, [] => True
  | u, i :: rest => ∃ v w, Path G u v ∧ G v w ∧ act i v w ∧ Serve G act w rest

variable {act : A → X → X → Prop}

/-- Requesting a specific source and destination demands an actual step.
On the traversed edge the return criterion still holds. -/
theorem exactActions (e : G x y) :
    Retains G (Enabled G (fun i u v => i = (u,v))) x y ↔ Path G y x := by
  refine ⟨fun keep => ?_,shrink⟩
  obtain ⟨u,p,v,_,eq⟩ := keep (x,y) ⟨x,.nil,y,e,rfl⟩
  exact (Prod.mk.inj eq).1.symm ▸ p

/-- The quantifier over delays includes paths through earlier executions.
Thus even one late request is equivalent to arbitrary finite ordered
service, with each request individually possible at the outset. -/
theorem repeated :
    Late G G (Enabled G act) x ↔
    ∀ y, Path G x y → ∀ requests : List A,
      (∀ i ∈ requests, Possible G (Enabled G act) x i) → Serve G act y requests := by
  constructor
  · intro late y p requests
    induction requests generalizing y with
    | nil => exact fun _ => trivial
    | cons i rest ih =>
      intro possible
      obtain ⟨v,q,w,e,h⟩ := late i (possible i (.head _)) y p
      exact ⟨v,w,q,e,h,ih w ((p.cat q).cat (.single e)) (fun j m => possible j (.tail _ m))⟩
  intro serve i h y p
  obtain ⟨v,w,q,e,hit,_⟩ := serve y p [i] (by
    intro j m
    rw [List.mem_singleton.mp m]
    exact h)
  exact ⟨v,q,w,e,hit⟩

end Actions

section Components

/-- Membership in a component with no outgoing edge to another component.
This includes a dead end and allows internal cycles. -/
def Terminal (G : X → X → Prop) (u : X) :=
  ∀ v, Path G u v → Path G v u

/-- Scan representatives once. A reachable pivot becomes the new starting
point. A skipped pivot remains unreachable by composition. -/
private theorem scan [DecidableRel (Path G)] (pivots : List X) (u : X) :
    ∃ v, Path G u v ∧ ∀ w ∈ pivots, Path G v w → Path G w v := by
  induction pivots generalizing u with
  | nil => exact ⟨u,.nil,fun _ m => False.elim (List.not_mem_nil m)⟩
  | cons a rest ih =>
    by_cases h : Path G u a
    · obtain ⟨v,p,checked⟩ := ih a
      refine ⟨v,h.cat p,?_⟩
      intro w m q
      rcases List.mem_cons.mp m with rfl | mem
      · exact p
      exact checked w mem q
    obtain ⟨v,p,checked⟩ := ih u
    refine ⟨v,p,?_⟩
    intro w m q
    rcases List.mem_cons.mp m with rfl | mem
    · exact False.elim (h (p.cat q))
    exact checked w mem q

/-- Every descendant need only be able to reach some member of a finite list.
For a finite graph one may simply list every state.
Decidable reachability can be supplied by ArrowCut.closureExact. -/
theorem terminalReachable [DecidableRel (Path G)] (pivots : List X)
    (cover : ∀ z, Path G x z → ∃ w ∈ pivots, Path G z w)
    (p : Path G x y) : ∃ v, Path G y v ∧ Terminal G v := by
  obtain ⟨v,q,checked⟩ := scan (G := G) pivots y
  refine ⟨v,q,?_⟩
  intro z r
  obtain ⟨w,m,s⟩ := cover z ((p.cat q).cat r)
  exact s.cat (checked w m (r.cat s))

/-- The witness may vary across terminal components. Only an available
continuation to a terminal component is used. No run has to settle. -/
theorem terminalTest
    (exits : ∀ u, Path G x u → ∃ v, Path G u v ∧ Terminal G v) :
    Late G G task x ↔
    ∀ v, Path G x v → Terminal G v → ∀ i, Possible G task x i →
      ∃ z, Path G v z ∧ Path G z v ∧ task i z := by
  constructor
  · intro late v p stop i h
    obtain ⟨z,q,hit⟩ := late i h v p
    exact ⟨z,q,stop _ q,hit⟩
  intro test i h u p
  obtain ⟨v,q,stop⟩ := exits u p
  obtain ⟨z,r,_,hit⟩ := test v (p.cat q) stop i h
  exact ⟨z,q.cat r,hit⟩

end Components

namespace Fork

/-- After the first choice the selected action can repeat indefinitely.
The two labels distinguish the two physical loops. -/
def edge (u v : Option Bool) := ∃ b, (u = none ∨ u = some b) ∧ v = some b
def perform (b : Bool) (u v : Option Bool) := u = some b ∧ v = some b

private theorem stays {b : Bool} {u v : Option Bool} (p : Path edge u v)
    (start : u = some b) : v = some b := by
  induction p with
  | nil => exact start
  | cons e _ ih =>
    obtain ⟨_,h,rfl⟩ := e
    rw [start] at h
    rcases h with bad | eq
    · contradiction
    exact ih eq.symm

/-- Both actions are initially possible. Every first step loses one,
but an unspecified action remains executable after every finite delay. -/
theorem selective :
    (∀ b, Possible edge (Enabled edge perform) none b) ∧
    (∀ v, edge none v → ¬ Safe edge (Enabled edge perform) none v) ∧
    Late edge edge (Enabled edge (fun (_ : Unit) u v => ∃ b, perform b u v)) none := by
  have loop (b : Bool) : edge (some b) (some b) := ⟨b,.inr rfl,rfl⟩
  have choose (b : Bool) : edge none (some b) := ⟨b,.inl rfl,rfl⟩
  have both (b : Bool) : Possible edge (Enabled edge perform) none b :=
    ⟨some b,.single (choose b),some b,loop b,rfl,rfl⟩
  refine ⟨both,?_,?_⟩
  · rintro _ ⟨b,_,rfl⟩ safe
    obtain ⟨u,p,_,_,eq,_⟩ := safe.2 (!b) (both (!b))
    have bad := Option.some.inj ((stays p rfl).symm.trans eq)
    cases b <;> contradiction
  rintro _ h (_|b) _
  · exact h
  exact ⟨some b,.nil,some b,loop b,b,rfl,rfl⟩

end Fork
end UHM.Continuation

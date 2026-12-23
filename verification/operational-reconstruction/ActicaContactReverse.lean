import ActicaContactRack
set_option autoImplicit false

/-! Reversibility of every constituent row is inherited during actual
construction. The initial references are the only global seeds needed.
The trace is immaterial to the two retained taps. -/
namespace UHM.ContactTrace.Panel
open ContactTransport ActicaContactFormation
variable {X : Type} {L : X → X → X} {a b : X}

def Mirror (L : X → X → X) (u : X) := ∀ z, L u (L u z) = z

def Reversible (L : X → X → X) (p : X × X) := Mirror L p.1 ∧ Mirror L p.2

def Ready (L : X → X → X) (s : Device X) := Reversible L s.drive ∧ Reversible L s.head

theorem Reversible.undo {p : X × X} (h : Reversible L p) (z : X) :
    effect L p (effect L p.swap z) = z := by
  change L p.2 (L p.1 (L p.1 (L p.2 z))) = z
  rw [h.1,h.2]

/-- A reverse route may be written to a scratch pair by supplying the
two successive descriptions of p in reverse arrival order. -/
theorem Reversible.write {p : X × X} (h : Reversible L p) (q : X × X) :
    imprint L q (renew L p).2 p.2 = p.swap :=
  Prod.ext rfl (h.2 _)

variable (law : Law L)
include law

theorem Mirror.moved {x : X} (h : Mirror L x) (v : X) : Mirror L (L v x) := by
  intro z
  obtain ⟨y,rfl⟩ := law.onto v z
  rw [law.moves,law.moves,h]

theorem Reversible.contact {p : X × X} (h : Reversible L p)
    {x : X} (hx : Mirror L x) : Reversible L (applyPair L x p) :=
  ⟨hx,h.1.moved law x⟩

theorem Reversible.waits {p : X × X} (h : Reversible L p) (n : Nat) :
    Reversible L (wait L p n) := by
  induction n with
  | zero => exact h
  | succ n ih => exact ih.contact law ih.2

theorem Ready.durable {s : Device X} (h : Ready L s) (d : Pause) : Ready L (idle L s d) :=
  ⟨h.1.waits law _,h.2.waits law _⟩

theorem Ready.advances {s : Device X} (h : Ready L s)
    (lamp : X → Bool) (a : X) (d : Pause) : Ready L (round L lamp a s d) := by
  have r := h.durable law d
  unfold round
  dsimp only
  split
  · exact r
  · exact ⟨r.1,r.2.contact law ((r.2.2.moved law _).moved law _)⟩

theorem Ready.emissions {s : Device X} (h : Ready L s)
    (lamp : X → Bool) (a : X) (want : Bool) (ts : List (Device X × Pause)) :
    ∀ t ∈ store L lamp a want s ts, Ready L t := by
  induction ts generalizing s with
  | nil => intro t e; cases e
  | cons td ts ih =>
    obtain ⟨u,d⟩ := td
    rw [store]
    split
    · intro t e; cases e
    · have keep : Ready L (idle L (emit L s u) d) := (h.durable law pairTime).durable law d
      dsimp only
      split
      · intro t m
        exact (List.mem_singleton.mp m).symm ▸ keep
      · intro t m
        rcases List.mem_cons.mp m with rfl|e
        · exact keep
        · exact ih ((h.durable law pairTime).advances law lamp a d) t e

theorem allReady (ha : Mirror L a) (hb : Mirror L b) (lamp : X → Bool)
    (s : Device X) (want : Bool) (ts : List (Device X × Pause)) :
    ∀ t ∈ prepare L lamp a b s want ts, Ready L t := by
  have h : Ready L (start L a b b s) := ⟨⟨hb,ha.moved law b⟩,⟨ha,ha.moved law a⟩⟩
  exact h.emissions law lamp a want ts

end UHM.ContactTrace.Panel

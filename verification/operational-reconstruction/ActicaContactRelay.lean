import ActicaContactTour
set_option autoImplicit false

/-! A separate working reader emits addresses to storage. Two successive
descriptions suffice to reproduce a pair's response on an arbitrary
recipient. The donor advances as it sends. Neither an inverse nor a
direct read of the donor's first component is required. -/
namespace UHM.ContactTrace.Panel
open ContactTransport ActicaContactFormation
variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)

def send (p q : X × X) := imprint L q p.2 (renew L p).2

def emit (s t : Device X) : Device X :=
  ⟨send L s.drive t.drive,send L s.head t.head,send L s.trace t.trace⟩

def pairTime : Pause := ⟨2,2,2⟩

theorem sent (p q : X × X) : send L p q = wait L p 2 := rfl

theorem emitted (s t : Device X) : emit L s t = idle L s pairTime := rfl

def pilot (s : Device X) := ports L lamp s (effect L s.trace a)

/-- Set demandLight to require a positive report even on the last
singleton. A slot is a recipient with its own subsequent waiting times.
The working reader is separate. It advances through ordinary renewal
twice while sending, then takes one actual feedback round on a miss. -/
def store (demandLight : Bool) (s : Device X) : List (Device X × Pause) → List (Device X)
  | [] => []
  | (t,d)::ts =>
    if (pilot L lamp a s).1 && !demandLight then []
    else
      let route := idle L (emit L s t) d
      if hit L lamp a s then [route]
      else route :: store demandLight (round L lamp a (idle L s pairTime) d) ts

variable {L lamp a} {P : X → X} {s : Device X} {j : Nat}

theorem signalAt (h : Frame L P (Nat.repeat P j) P s) :
    pilot L lamp a s =
      (lamp (Nat.repeat P (j+1) a),lamp (Nat.repeat P (j+2) a)) := by
  unfold pilot ports
  rw [h.head,h.drive,h.trace]
  have eq : Nat.repeat P j (P a) = Nat.repeat P (j+1) a := join P j 1 a
  rw [eq]
  rfl

theorem missed (law : Law L) (h : Frame L P (Nat.repeat P j) P s)
    (no : hit L lamp a s = false) (d : Pause) :
    Frame L P (Nat.repeat P (j+2)) P (round L lamp a (idle L s pairTime) d) := by
  have m : fires lamp P (Nat.repeat P j) P a = false := (h.signal lamp).symm.trans no
  have step := (h.durable law pairTime).step (a := a) lamp law d
  rw [m,ite_eq_right (by decide : ¬ false = true)] at step
  exact step

/-- The panel reads adjacent positions on the actual drive, on *all*
probes. The induction predicate contains no stored indices. -/
def Block (L : X → X → X) (P : X → X) (j : Nat) : List (Device X) → Prop
  | [] => True
  | u::us => Frame L P (Nat.repeat P j) P u ∧ Block L P (j+2) us

theorem block (law : Law L) (h : Frame L P (Nat.repeat P j) P s)
    (want : Bool) (ts : List (Device X × Pause)) :
    Block L P j (store L lamp a want s ts) := by
  induction ts generalizing j s with
  | nil => trivial
  | cons td ts ih =>
    obtain ⟨t,d⟩ := td
    rw [store]
    split
    · trivial
    · have kept := (h.durable law pairTime).durable law d
      dsimp only
      cases e : hit L lamp a s with
      | true => exact ⟨kept,trivial⟩
      | false => exact ⟨kept,ih (missed law h e d)⟩

variable {p : List (Device X)}

theorem Block.range (h : Block L P j p) (lamp : X → Bool) (x : X) :
    visible L lamp p x = true ↔
      ∃ i, j ≤ i ∧ i < j + 2*p.length ∧ lamp (Nat.repeat P i x) = true := by
  induction p generalizing j with
  | nil =>
    constructor
    · intro e; cases e
    · rintro ⟨i,l,r,_⟩; rw [List.length_nil] at r; omega
  | cons t ts ih =>
    rw [Block] at h
    have which : ports L lamp t x =
        (lamp (Nat.repeat P j x),lamp (Nat.repeat P (j+1) x)) := by
      unfold ports
      rw [h.1.head,h.1.drive]
      rfl
    change ((ports L lamp t x).1 || (ports L lamp t x).2 || visible L lamp ts x) = true ↔ _
    rw [which,Bool.or_eq_true,Bool.or_eq_true,ih h.2,List.length_cons]
    constructor
    · rintro ((u|v)|⟨i,l,r,e⟩)
      · exact ⟨j,by omega,by omega,u⟩
      · exact ⟨j+1,by omega,by omega,v⟩
      · exact ⟨i,by omega,by omega,e⟩
    · rintro ⟨i,l,r,e⟩
      by_cases u : i = j
      · exact .inl (.inl (u ▸ e))
      by_cases v : i = j+1
      · exact .inl (.inr (v ▸ e))
      exact .inr ⟨i,by omega,by omega,e⟩

end UHM.ContactTrace.Panel

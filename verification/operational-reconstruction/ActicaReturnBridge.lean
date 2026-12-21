import ActicaReturnWindow
import ActicaIssuedContact
set_option autoImplicit false

/-! The queue itself supplies the enable bit. Permission to update
is distinct from the physical storage consumed by a longer queue.
All observations below count completed contacts only. -/
namespace UHM.ReturnBridge
open ReturnQueue ReturnTest ReachableMemory IssuedContact
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace

variable {X : Type} (l r : X → X) (s : X)
def ready (w : List X) : Nat := if w.isEmpty then 0 else 1

theorem renewed (w : List X) : ready (step l r w) = ready w := by
  cases w <;> simp [ready,step]

variable [DecidableEq X]
def attempt (grant : List X → Nat) (w : List X) :=
  (reply (step l r) ready w (grant w)).getD w

theorem actual (n : Nat) :
    let R := Rooted.rooted (step l r) [s]
    let M := Rooted.realization (step l r) ready
    let C := Rooted.certificate (step l r) ready (renewed l r)
    let w := Nat.repeat (attempt l r ready) n [s]
    SatAll13Act R ∧ SatA5_inj R ∧ (∀ a, R.IsAnchor a ↔ a = Loom.loc [s]) ∧
    (Nat.repeat (update C) n (⟨[s],trivial⟩ : State M)).val = w ∧
    Nat.repeat (fun a => R.act a a) n (Loom.loc [s]) = Loom.loc w ∧
    w = state l r s n ∧ w.length = n+1 ∧ ready w = 1 ∧ w.headD s = q l r s n := by
  have go : Nat.repeat (attempt l r ready) n [s] = state l r s n := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change attempt l r ready _ = _
      rw [ih,attempt,responds]
      obtain ⟨xs,_,eq⟩ := state_split l r s n
      rw [state,eq]
      rfl
  have enabled : ready (state l r s n) = 1 := by
    obtain ⟨xs,_,eq⟩ := state_split l r s n
    rw [eq]; rfl
  have laws := Rooted.axioms (step l r) [s]
  have link := Rooted.same (step l r) [s] ready (renewed l r) n
  dsimp only at link ⊢
  rw [counted] at link
  rw [go]
  exact ⟨laws.1,laws.2.1,laws.2.2,link.1,link.2.trans (congrArg Loom.loc link.1),
    rfl,state_length l r s n,enabled,rfl⟩

/-- The grant depends only on the current queue. A withheld update
cannot be rescued by a later external change of schedule. -/
def progress (grant : List X → Nat) : Nat → Nat
  | 0 => 0
  | t+1 =>
    let n := progress grant t
    if grant (state l r s n) = 0 then n else n+1

theorem execute (g : List X → Nat) (t : Nat) :
    Nat.repeat (attempt l r g) t [s] = state l r s (progress l r s g t) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    change attempt l r g _ = _
    rw [ih,attempt,responds,progress]
    dsimp only
    split <;> rfl

def Continues (g : List X → Nat) :=
  ∀ t, ∃ u > t, ∃ f, Reach (plant l r s) (progress l r s g u) f ∧
    ¬ Reach (plant l r s) (progress l r s g t) f

omit [DecidableEq X] in
theorem stall (g : List X → Nat) (n : Nat) (stop : g (state l r s n) = 0) (t : Nat) :
    progress l r s g t ≤ n := by
  induction t with
  | zero => exact Nat.zero_le _
  | succ t ih =>
    rw [progress]
    rcases Nat.eq_or_lt_of_le ih with e|lt
    · rw [e,ite_eq_left stop]; exact Nat.le_refl _
    split <;> omega

omit [DecidableEq X] in
theorem cofinal (g : List X → Nat) (more : Continues l r s g) (n : Nat) :
    ∃ t, n ≤ progress l r s g t := by
  induction n with
  | zero => exact ⟨0,Nat.zero_le _⟩
  | succ n ih =>
    obtain ⟨t,le⟩ := ih
    obtain ⟨u,_,f,hit,new⟩ := more t
    exact ⟨u,Nat.lt_of_le_of_lt le (Nat.lt_of_not_ge fun h => new (hit.mono h))⟩

theorem criterion (xs : List X) (full : ∀ x, x ∈ xs) (g : List X → Nat) :
    Continues l r s g ↔ closes l r s xs = false ∧ ∀ n, g (state l r s n) ≠ 0 := by
  constructor
  · intro more
    constructor
    · cases h : closes l r s xs with
      | false => rfl
      | true =>
        obtain ⟨_,_,states,realized,all⟩ := (decision l r s xs full).mp h
        obtain ⟨t,le⟩ := cofinal l r s g more (states.length-1)
        obtain ⟨u,_,f,⟨w,_,rfl⟩,new⟩ := more t
        exact False.elim (new ((plateau_iff.mp (realized.plateau states all) w).mono le))
    intro n stop
    obtain ⟨t,le⟩ := cofinal l r s g more (n+1)
    exact Nat.not_lt_of_ge (stall l r s g n stop t) le
  rintro ⟨never,enabled⟩ t
  refine ⟨t+1,Nat.lt_succ_self _,?_⟩
  rw [progress,ite_eq_right (enabled _)]
  exact (grows l r s xs full).mp never _ _ (Nat.lt_succ_self _)

theorem self_supply (xs : List X) (full : ∀ x, x ∈ xs) :
    Continues l r s ready ↔ closes l r s xs = false := by
  rw [criterion l r s xs full]
  refine ⟨And.left,fun h => ⟨h,fun n => ?_⟩⟩
  obtain ⟨xs,_,eq⟩ := state_split l r s n
  rw [eq]; exact Nat.one_ne_zero

def room (cap : Nat) (w : List X) := if w.length < cap then ready w else 0

omit [DecidableEq X] in
theorem limited (cap : Nat) : ¬ Continues l r s (room cap) := by
  intro h
  obtain ⟨t,le⟩ := cofinal l r s _ h (cap+1)
  have stop : room cap (state l r s cap) = 0 := by
    rw [room,state_length,ite_eq_right (by omega)]
  exact Nat.not_lt_of_ge (stall l r s _ cap stop t) le

end UHM.ReturnBridge

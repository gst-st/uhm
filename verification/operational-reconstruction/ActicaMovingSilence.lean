import ActicaIssuedContact
import ActicaCrossing
set_option autoImplicit false

/-! A moving, reversible source with a faithful readout, two-sided
causal influence under independent preparation and an unlimited issue
of grants. Each side visits readiness infinitely often. A phase offset
alone decides whether a contact is ever manifested. -/
namespace UHM.MovingSilence
open ContactTest IssuedContact SelfTrace InquirySource
open MathFoundations.Metatheory.DualActica13

abbrev Port := Bool × Bool
abbrev Pair := Port × Port

def localTick (a : Port) : Port := (!a.1,a.2)
def write (a : Port) (pulse : Bool) : Port := (!a.1,a.2 ^^ pulse)
def tick (p : Pair) : Pair :=
  let hit := p.1.1 && p.2.1
  (write p.1 hit,write p.2 hit)
def back (p : Pair) : Pair :=
  let hit := !p.1.1 && !p.2.1
  (write p.1 hit,write p.2 hit)
def mark (p : Pair) := p.1.2 ^^ p.2.2
abbrev openTick := free localTick localTick
abbrev issue (_ : Nat) := 1

theorem reversible : (∀ p, back (tick p) = p) ∧ (∀ p, tick (back p) = p) := by
  constructor <;> rintro ⟨⟨_|_,_|_⟩,⟨_|_,_|_⟩⟩ <;> decide
theorem preserved : ∀ p, mark (tick p) = mark p := by
  rintro ⟨⟨_|_,_|_⟩,⟨_|_,_|_⟩⟩ <;> decide
theorem moves : ∀ p, (tick p).1 ≠ p.1 ∧ (tick p).2 ≠ p.2 := by
  rintro ⟨⟨_|_,_|_⟩,⟨_|_,_|_⟩⟩ <;> decide
theorem calibrated : ∀ p, tick p ≠ openTick p ↔ p.1.1 = true ∧ p.2.1 = true := by
  rintro ⟨⟨_|_,_|_⟩,⟨_|_,_|_⟩⟩ <;> decide

/-- The two witnesses keep the measured component fixed. Both
projections change under an intervention on the opposite component. -/
theorem bilateral :
    ¬ Crossing.Quiet tick id 1 ∧
    (∀ b : Port, b.1 = true → (tick ((false,false),b)).2 ≠ (tick ((true,false),b)).2) := by
  refine ⟨fun q => ?_,by rintro ⟨_|_,_|_⟩ <;> decide⟩
  have e := q 1 (Nat.le_refl _) (true,false) (false,false) (true,false)
  exact (show (false,false) ≠ ((false,true) : Port) by decide) e

theorem all_paid (n : Nat) : paid issue n = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [paid,issue] at ih ⊢; exact ih

theorem implemented (p : Pair) (n : Nat) :
    let R := Rooted.rooted tick p
    let M := Rooted.realization tick mark
    let C := Rooted.certificate tick mark preserved
    let state := run tick p n
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc p) ∧
    (Nat.repeat (update C) n (⟨p,trivial⟩ : State M)).val = state ∧
    Nat.repeat (fun a => R.act a a) n (Loom.loc p) = Loom.loc state ∧
    M.obs state = state ∧ mark state = mark p ∧
    reply tick mark state 1 = some (tick state) ∧
    (tick state).1 ≠ state.1 ∧ (tick state).2 ≠ state.2 := by
  have live := bridge tick mark p issue preserved n
  rw [count,all_paid] at live
  obtain ⟨sat,inj,anchor,prod,act,sem⟩ := live
  exact ⟨sat,inj,anchor,prod,act,rfl,sem,(responds _ _ _ _).trans rfl,moves _⟩

theorem readiness (p : Pair) (n : Nat) :
    ∃ i ≥ n, ∃ j ≥ n, (run tick p i).1.1 = true ∧ (run tick p j).2.1 = true := by
  have step : ∀ x : Pair, (x.1.1 = true ∨ (tick x).1.1 = true) ∧
      (x.2.1 = true ∨ (tick x).2.1 = true) := by
    rintro ⟨⟨_|_,_|_⟩,⟨_|_,_|_⟩⟩ <;> decide
  obtain ⟨l,r⟩ := step (run tick p n)
  rcases l with l|l <;> rcases r with r|r
  · exact ⟨n,Nat.le_refl _,n,Nat.le_refl _,l,r⟩
  · exact ⟨n,Nat.le_refl _,n+1,Nat.le_succ _,l,r⟩
  · exact ⟨n+1,Nat.le_succ _,n,Nat.le_refl _,l,r⟩
  exact ⟨n+1,Nat.le_succ _,n+1,Nat.le_succ _,l,r⟩

theorem together (p : Pair) (same : p.1.1 = p.2.1) :
    First (apart tick openTick p) (if p.1.1 then 0 else 1) := by
  rw [first]
  rcases p with ⟨⟨x,a⟩,⟨y,b⟩⟩
  change x = y at same
  subst y
  cases x with
  | true => exact ⟨(calibrated _).mpr ⟨rfl,rfl⟩,fun k lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | false =>
    refine ⟨(calibrated _).mpr ⟨rfl,rfl⟩,?_⟩
    intro k lt h
    have eq : k = 0 := Nat.eq_zero_of_le_zero (Nat.le_of_lt_succ lt)
    subst k
    exact Bool.false_ne_true ((calibrated _).mp h).1

theorem offset (p : Pair) (different : p.1.1 ≠ p.2.1) (n : Nat) :
    run tick p n = run openTick p n ∧
    (run tick p n).1.1 ≠ (run tick p n).2.1 := by
  induction n with
  | zero => exact ⟨rfl,different⟩
  | succ n ih =>
    have row : tick (run tick p n) = openTick (run tick p n) :=
      Decidable.byContradiction fun ne =>
        let h := (calibrated _).mp ne
        ih.2 (h.1.trans h.2.symm)
    exact ⟨row.trans (congrArg openTick ih.1),fun eq => ih.2 ((show ∀ a b : Bool, (!a) = (!b) → a = b by decide) _ _ eq)⟩

theorem classification (p : Pair) :
    (∃ t, trace tick mark p issue t ≠ trace openTick mark p issue t) ↔ p.1.1 = p.2.1 := by
  constructor
  · rintro ⟨t,hit⟩
    rw [count,count] at hit
    exact Decidable.byContradiction fun ne => hit (offset p ne _).1
  intro same
  have firstHit := (together p same).1
  refine ⟨(if p.1.1 then 0 else 1)+1,?_⟩
  rw [count,count,all_paid]
  exact firstHit

end UHM.MovingSilence

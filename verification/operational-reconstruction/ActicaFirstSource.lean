import ActicaFirstHistory
import ActicaRooted
set_option autoImplicit false

/-! Apply the first-boundary test to complete source descriptions.
A merging pair is tested before any initial state or meter is chosen. -/
namespace UHM.Work.Origin
variable {X : Type} {F : X → X} {x y : X} {xs : List X}

theorem match_cycle (rx : returns F x) (ry : returns F y) (eq : F x = F y) : x = y := by
  have meet (i : Nat) : Nat.repeat F (i+1) x = Nat.repeat F (i+1) y := by
    induction i with
    | zero => exact eq
    | succ i ih => exact congrArg F ih
  have add (z : X) (i j : Nat) :
      Nat.repeat F (i+j) z = Nat.repeat F j (Nat.repeat F i z) := by
    induction j with
    | zero => rfl
    | succ j ih => exact congrArg F ih
  obtain ⟨i,a⟩ := rx
  obtain ⟨j,b⟩ := ry
  have cross := meet (i+1+j)
  rw [Nat.add_assoc (i+1) j 1,add x, a, Nat.add_comm (i+1) (j+1),add y,b] at cross
  exact a.symm.trans ((meet i).trans (cross.symm.trans ((meet j).trans b)))

variable [DecidableEq X]

theorem cut (full : ∀ z, z ∈ xs) (same : F x = F y) (diff : x ≠ y) :
    (¬ returns F x) ∨ (¬ returns F y) := by
  rcases Decidable.em (xs.any (fun z => Nat.repeat F xs.length z == x) = true) with yes|no
  · obtain ⟨z,_,e⟩ := List.any_eq_true.mp yes
    have r := (boundary (F := F) (x := x) full).mp ⟨z,eq_of_beq e⟩
    exact .inr (fun s => diff (match_cycle r s same))
  exact .inl fun r => by
    obtain ⟨z,h⟩ := rewind (forever r) xs.length
    exact no (List.any_eq_true.mpr ⟨z,full _,beq_iff_eq.mpr h⟩)

/-- A missing predecessor is also sufficient to infer a merger.
Follow the first transient branch to its first recurrent state. -/
theorem collide (full : ∀ z, z ∈ xs) (h : ¬ returns F x) :
    ∃ a b, a ≠ b ∧ F a = F b := by
  have step (k : Nat) : ∀ u, ¬ returns F u → height F xs u ≤ k →
      ∃ a b, a ≠ b ∧ F a = F b := by
    induction k with
    | zero =>
      intro u hu low
      exact False.elim (Nat.not_lt_of_ge low ((fresh full).mpr hu))
    | succ k ih =>
      intro u hu le
      rcases Decidable.em (xs.any (fun z => Nat.repeat F xs.length z == F u) = true) with hit|miss
      · obtain ⟨z,_,eq⟩ := List.any_eq_true.mp hit
        obtain ⟨j,r⟩ := (boundary (F := F) (x := F u) full).mp ⟨z,eq_of_beq eq⟩
        refine ⟨u,Nat.repeat F j (F u),fun e => hu ⟨j,?_⟩,r.symm⟩
        exact (commute F u j).symm.trans e.symm
      have nextFree : ¬ returns F (F u) := by
        intro r
        obtain ⟨z,hz⟩ := rewind (forever r) xs.length
        exact miss (List.any_eq_true.mpr ⟨z,full _,beq_iff_eq.mpr hz⟩)
      have := countdown full hu
      exact ih _ nextFree (by omega)
  exact step _ _ h (Nat.le_refl _)

theorem source (full : ∀ z, z ∈ xs) :
    (∃ a b, a ≠ b ∧ F a = F b) ↔ ∃ u, first F u ∧ F u ≠ u := by
  constructor
  · have get {z} (h : ¬ returns F z) : ∃ u, first F u ∧ F u ≠ u := by
      obtain ⟨u,_,base,diff,_⟩ := root full h
      exact ⟨u,base,diff⟩
    rintro ⟨a,b,diff,same⟩
    exact (cut full same diff).elim get get
  rintro ⟨u,base,_⟩
  apply collide (x := u) full
  rintro ⟨i,r⟩
  exact base (Nat.repeat F i u) r

/-- A surjective autonomous update has no first-boundary factor
when the observation covers all states and commutes at every step. -/
theorem factor {Y : Type} {G : Y → Y} {q : Y → X}
    (full : ∀ z, z ∈ xs) (onto : ∀ b, ∃ a, G a = b)
    (cover : ∀ z, ∃ a, q a = z) (agree : ∀ a, q (G a) = F (q a))
    {p : X → Nat} (safe : passive (book F p)) (z : X) : reserve F p xs z = 0 := by
  rcases Nat.eq_zero_or_pos (reserve F p xs z) with h|h
  · exact h
  obtain ⟨_,_,_,x,_,base,_⟩ := witness full safe h
  obtain ⟨b,hb⟩ := cover x
  obtain ⟨a,rfl⟩ := onto b
  exact False.elim (base _ ((agree a).symm.trans hb))

open MathFoundations.Metatheory.DualActica13
open UHM.SelfTrace

/-- On the invariant subspace of located states these are the
actual self-calls in all thirteen clauses, and the certified updates
given the witness resources. No signal is drawn from the tariff. -/
theorem rooted_run (F : X → X) (s : X) (n : Nat) :
    let S := Rooted.rooted F s
    let a := InquirySource.Loom.loc s
    let R := Rooted.realization F (fun _ => ())
    let cert := Rooted.certificate F (fun _ => ()) (fun _ => rfl)
    SatAll13Act S ∧ SatA5_inj S ∧
    (∀ u, S.IsAnchor u ↔ u = a) ∧
    (Nat.repeat (update cert) n (⟨s,trivial⟩ : State R)).val = Nat.repeat F n s ∧
    Nat.repeat (fun u => S.act u u) n a = InquirySource.Loom.loc (Nat.repeat F n s) :=
  ⟨(Rooted.axioms F s).1,(Rooted.axioms F s).2.1,(Rooted.axioms F s).2.2,
    (Rooted.same F s (fun _ => ()) (fun _ => rfl) n).1,Rooted.iterate F s n⟩

/- Same complete table, same meter and same present state, with
arbitrarily different initial stocks. The earlier load was not
retained in the present state. Both starting states have no parent. -/
namespace Fork

inductive Site where
  | a | b | now | done
  deriving DecidableEq

open Site
def all := [a,b,now,done]
def advance : Site → Site
  | a | b => now
  | now | done => done
def out (k : Nat) : Site → Nat
  | b => k
  | now => 1
  | _ => 0

theorem ambiguity (k : Nat) :
    first advance a ∧ first advance b ∧
    (∀ n, Nat.repeat advance (n+1) a = Nat.repeat advance (n+1) b) ∧
    passive (book advance (out k)) ∧
    reserve advance (out k) all now = 1 ∧
    reserve advance (out k) all a = 1 ∧
    reserve advance (out k) all b = k+1 := by
  have room : ∀ z, z ∈ all := by intro z; cases z <;> decide
  let bank : Site → Nat := fun z => match z with
    | a | now => 1
    | b => k+1
    | done => 0
  have safe : passive (book advance (out k)) := by
    apply no_gain (E := bank)
    intro z e he
    have eq : e = ⟨advance z,out k z,0⟩ := List.mem_singleton.mp he
    subst e
    cases z <;> simp [advance,out,bank]
  have last : reserve advance (out k) all done = 0 :=
    dry safe (x := done) ⟨0,rfl⟩ _
  have here := balance room safe now
  change reserve advance (out k) all now = 1 + reserve advance (out k) all done at here
  rw [last] at here
  refine ⟨fun z => ?_,fun z => ?_,?_,safe,here,?_,?_⟩
  · cases z <;> decide
  · cases z <;> decide
  · intro n
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg advance ih
  · rw [balance room safe]
    change 0 + reserve advance (out k) all now = 1
    rw [here]
  rw [balance room safe]
  change k + reserve advance (out k) all now = k+1
  rw [here]
end Fork

end UHM.Work.Origin

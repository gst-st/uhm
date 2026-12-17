import ActicaBoard
set_option autoImplicit false

/-! Selecting an effective coupling without feedback about delivery.
Only the coupling sees availability. A missed event leaves the entire
experiment unchanged. The selector advances even when a command fires. -/
namespace UHM.ActicaBoard.Routes
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels OperationalNetwork.Actica
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine
open Autonomy
variable {A B P : Type} [DecidableEq B] (D : Circuit A B)
  (turn : P → P) (gate : P → Active D → Bool)

abbrev Site := P × Active D

def contact (a b : Site (P := P) D) : Site (P := P) D :=
  (turn a.1, if gate a.1 b.2 then couple D a.2 b.2 else b.2)

def hop (s : Site (P := P) D) := contact D turn gate s s

def emit (s : Site (P := P) D) :=
  if gate s.1 s.2 then output D s.2.val else none

local notation "H" => hop D turn gate
local notation "E" => emit D gate

def Cover (r : Nat) := ∀ p z, ∃ j < r, gate (run turn j p) z = true

theorem route (s : Site (P := P) D) (i : Nat) :
    (run H i s).1 = run turn i s.1 := by
  induction i generalizing s with
  | zero => rfl
  | succ i ih => exact ih (H s)

theorem waiting (r : Nat) (p : P) (z : Active D)
    (hit : ∃ j < r, gate (run turn j p) z = true) :
    ∃ j < r, (run H j (p,z)).2 = z ∧ gate (run H j (p,z)).1 z = true := by
  induction r generalizing p with
  | zero => obtain ⟨_,lt,_⟩ := hit; exact False.elim (Nat.not_lt_zero _ lt)
  | succ r ih =>
    cases g : gate p z with
    | true => exact ⟨0,Nat.zero_lt_succ _,rfl,g⟩
    | false =>
      obtain ⟨j,lt,eq⟩ := hit
      cases j with
      | zero => exact Bool.noConfusion (g.symm.trans eq)
      | succ i =>
        obtain ⟨k,lt,h⟩ := ih (turn p) ⟨i,Nat.lt_of_succ_lt_succ lt,eq⟩
        have stuck : H (p,z) = (turn p,z) := by simp [hop,contact,g]
        refine ⟨k+1,Nat.succ_lt_succ lt,?_⟩
        rw [run,stuck]
        exact h

/-- A guarantee of delivery implies coverage even without a promise
that no previous deliveries have happened. On a missing orbit the
experiment is frozen, so there can be no first delivery. -/
theorem criterion (r : Nat) :
    Cover D turn gate r ↔ ∀ s, ∃ j < r, let y := run H j s; gate y.1 y.2 = true := by
  constructor
  · rintro cover ⟨p,z⟩
    obtain ⟨j,lt,a,b⟩ := waiting D turn gate r p z (cover p z)
    exact ⟨j,lt,by dsimp only; rw [a]; exact b⟩
  intro progress p z
  obtain ⟨j,lt,hit⟩ := progress (p,z)
  dsimp only at hit
  have aux (k : Nat) : (run H k (p,z)).2 = z ∨ ∃ i < k, gate (run turn i p) z = true := by
    induction k with
    | zero => exact .inl rfl
    | succ k ih =>
      rcases ih with still|⟨i,h,e⟩
      · rw [append]
        cases e : gate (run turn k p) z with
        | true => exact .inr ⟨k,Nat.lt_succ_self _,e⟩
        | false =>
          left
          change (H (run H k (p,z))).2 = z
          simp [hop,contact,route,still,e]
      · exact .inr ⟨i,Nat.lt_succ_of_lt h,e⟩
  rcases aux j with still|⟨i,h,e⟩
  · exact ⟨j,lt,by rw [still,route] at hit; exact hit⟩
  · exact ⟨i,Nat.lt_trans h lt,e⟩

theorem shadow (s : Site (P := P) D) (k : Nat) :
    ∃ j, (run H k s).2.val = run (tick D) j s.2.val := by
  induction k with
  | zero => exact ⟨0,rfl⟩
  | succ k ih =>
    obtain ⟨j,eq⟩ := ih
    rw [append]
    generalize run H k s = y at *
    change ∃ i, (H y).2.val = _
    cases a : gate y.1 y.2 with
    | false => exact ⟨j,by simp [hop,contact,a,eq]⟩
    | true =>
      refine ⟨j+1,?_⟩
      rw [append,← eq]
      simp only [hop,contact,a,↓reduceIte]
      rfl

variable {r : Nat} (cover : Cover D turn gate r)
include cover

theorem catchUp (s : Site (P := P) D) (n : Nat) :
    ∃ i ≤ n*r, (run H i s).2.val = run (tick D) n s.2.val := by
  induction n with
  | zero => exact ⟨0,Nat.zero_le _,rfl⟩
  | succ n ih =>
    obtain ⟨i,le,eq⟩ := ih
    let y := run H i s
    obtain ⟨j,lt,a,b⟩ := waiting D turn gate r y.1 y.2 (cover y.1 y.2)
    refine ⟨i+(j+1),by rw [Nat.succ_mul]; omega,?_⟩
    rw [append,append,append,← eq]
    change (H (run H j y)).2.val = tick D y.2.val
    change (run H j y).2 = y.2 at a
    change gate (run H j y).1 y.2 = true at b
    generalize run H j y = v at *
    simp only [hop,contact,a,b,↓reduceIte]
    rfl

def Live (n r : Nat) (s : Site (P := P) D) (x : A) :=
  SingleRun.Inquiry.Same D.G D.read s.2.val.bank x ∧
  (∀ v, E s = some v → v = SingleRun.answer D.G D.read D.plan x) ∧
  ∃ j < limit D n * r, E (run H j s) = some (SingleRun.answer D.G D.read D.plan x)
    ∧ SingleRun.Inquiry.Same D.G D.read (run H j s).2.val.subject x

theorem delivery {n : Nat} {x : A} (s : Site (P := P) D) (ok : Steady D n s.2.val x) :
    Live D turn gate n r s x := by
  obtain ⟨stored,correct,d,lt,report,back⟩ := ok
  refine ⟨stored,fun v h => ?_,?_⟩
  · unfold emit at h
    split at h
    · exact correct _ h
    · contradiction
  obtain ⟨i,le,eq⟩ := catchUp D turn gate cover s d
  let y := run H i s
  obtain ⟨j,wait,a,b⟩ := waiting D turn gate r y.1 y.2 (cover y.1 y.2)
  have bound := Nat.mul_le_mul_right r (show d+1 ≤ limit D n from lt)
  rw [Nat.succ_mul] at bound
  refine ⟨i+j,by omega,?_⟩
  rw [append]
  change E (run H j y) = _ ∧ SingleRun.Inquiry.Same _ _ (run H j y).2.val.subject _
  change y.2.val = _ at eq
  unfold emit
  change (run H j y).2 = y.2 at a
  change gate (run H j y).1 y.2 = true at b
  simp only [a,b,↓reduceIte,eq]
  exact ⟨report,back⟩

theorem reliableStream {n : Nat} (ok : Correct D n) (s : Site (P := P) D) :
    ∃ x i, i ≤ limit D n * r ∧ (run H i s).2.val.subject = x ∧
    ∀ j ≥ (limit D n + limit D n)*r, Live D turn gate n r (run H j s) x := by
  obtain ⟨k,t,x,_,kb,_,tb,start,steady⟩ :=
    selfStart D ok s.2.val (sized D ok s.2.property)
  obtain ⟨i,bound,atK⟩ := catchUp D turn gate cover s k
  refine ⟨x,i,Nat.le_trans bound (Nat.mul_le_mul_right r kb),by rw [atK,start],?_⟩
  intro j late
  obtain ⟨v,le,atT⟩ := catchUp D turn gate cover s t
  have lt := Nat.le_trans le (Nat.le_trans (Nat.mul_le_mul_right r
    (show t ≤ limit D n + limit D n by omega)) late)
  obtain ⟨d,eq⟩ := shadow D turn gate (run H v s) (j-v)
  rw [← append,Nat.add_sub_of_le lt,atT,← append] at eq
  apply delivery D turn gate cover
  rw [eq]
  exact steady _ (Nat.le_add_right ..)

def board : Table (Option (Site (P := P) D)) where
  idle := none
  apply
    | none,x => x
    | some _,none => none
    | some a,some z => some (contact D turn gate a z)
  rest _ := rfl

local notation "M" => source (board D turn gate)
def fire (s : Nat × Option (Site (P := P) D)) := ((M).eval ((M).ρ s)).obj s

omit cover in
theorem explains (s : Site (P := P) D) (i j : Nat) :
    (run (fire D turn gate) j (i,some s)).2 = some (run H j s) := by
  induction j generalizing s i with
  | zero => rfl
  | succ j ih => exact ih (H s) (i+i)

theorem realized {n : Nat} (ok : Correct D n) :
    SatAll13Act M ∧ SatA5_inj M ∧
    ∀ i (s : Site (P := P) D), ∃ x k, k ≤ limit D n * r ∧
      (∃ z : Site (P := P) D, (run (fire D turn gate) k (i,some s)).2 = some z ∧
        z.2.val.subject = x) ∧
      ∀ j ≥ (limit D n + limit D n)*r, ∃ z,
        (run (fire D turn gate) j (i,some s)).2 = some z ∧ Live D turn gate n r z x := by
  refine ⟨allThirteen _,injective _,?_⟩
  intro i s
  obtain ⟨x,k,le,eq,stable⟩ := reliableStream D turn gate cover ok s
  exact ⟨x,k,le,⟨_,explains D turn gate s i k,eq⟩,fun j late =>
    ⟨_,explains D turn gate s i j,stable j late⟩⟩

omit cover

/-- A two-way interface. The channel for read-back is distinct from
the one for preparation and probing. Neither alone can run a cycle. -/
def pair (p : Bool) (z : Active D) : Bool :=
  match z.val.phase with
  | .inspect _ => p
  | _ => !p

theorem splitRoutes : Cover D Bool.not (pair D) 2 ∧ ¬ ∃ p, ∀ z, pair D p z = true := by
  constructor
  · intro p z
    have alt : pair D p z = true ∨ pair D (!p) z = true := by
      unfold pair
      cases z.val.phase <;> cases p <;> simp
    rcases alt with a|b
    · exact ⟨0,by decide,a⟩
    · exact ⟨1,by decide,b⟩
  rintro ⟨p,h⟩
  let e := D.G.e
  cases p
  · exact Bool.noConfusion (show false = true from
      h ⟨⟨.inspect D.plan,e,e,e⟩,entry D _⟩)
  · exact Bool.noConfusion (show false = true from
      h ⟨⟨.ask D.plan,e,e,e⟩,entry D _⟩)

#print axioms splitRoutes
#print axioms criterion
#print axioms realized
end UHM.ActicaBoard.Routes

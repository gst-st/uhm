import EffectRetention
set_option autoImplicit false

/-! A receiver stores the surviving message. It sees only new messages
until the first return. Its input state is the physical successor, never
the old state. No record of the age or period is supplied. -/
namespace UHM.EffectRetention
open OperationalNetwork.Bell

variable {X B : Type} {D : X → X} {R : X → X → Prop} {q : X → B}

/-- The message can itself be read during reproduction. -/
def Visible (R : X → X → Prop) (q : X → B) : Prop :=
  ∀ x y, R x y → q x = q y

/-- Search one deterministic path. Fuel counts comparisons, starting
with the message of the successor. On failure there is no substitute. -/
def wait [DecidableEq B] (D : X → X) (q : X → B) (b : B) : Nat → X → Option X
  | 0, _ => none
  | n+1, z => if q z = b then some z else wait D q b n (D z)

theorem wait_trace [DecidableEq B] (b : B) (fuel : Nat) (z y : X) :
    wait D q b fuel z = some y ↔
      ∃ i < fuel, y = orbit D i z ∧ q y = b ∧ ∀ j < i, q (orbit D j z) ≠ b := by
  induction fuel generalizing z with
  | zero => simp [wait]
  | succ n ih =>
    rw [wait]
    have shift (i : Nat) : orbit D i (D z) = orbit D (i+1) z :=
      (plus D 1 i z).trans (congrArg (fun k => orbit D k z) (Nat.add_comm 1 i))
    split
    · rename_i hit
      constructor
      · intro e
        cases e
        exact ⟨0,Nat.zero_lt_succ _,rfl,hit,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
      · rintro ⟨_|i,_,ey,_,first⟩
        · exact congrArg some ey.symm
        · exact False.elim (first 0 (Nat.zero_lt_succ _) hit)
    · rename_i miss
      rw [ih]
      constructor
      · rintro ⟨i,hi,rfl,e,first⟩
        refine ⟨i+1,Nat.succ_lt_succ hi,shift i,e,?_⟩
        rintro (_|j) hj
        · exact miss
        · rw [← shift]
          exact first j (Nat.lt_of_succ_lt_succ hj)
      · rintro ⟨_|i,hi,rfl,e,first⟩
        · exact False.elim (miss e)
        · refine ⟨i,Nat.lt_of_succ_lt_succ hi,(shift i).symm,e,?_⟩
          intro j hj
          rw [shift]
          exact first _ (Nat.succ_lt_succ hj)

theorem found [DecidableEq B] (b : B) (fuel : Nat) (z : X)
    (seen : ∃ i < fuel, q (orbit D i z) = b) : ∃ y, wait D q b fuel z = some y := by
  induction fuel generalizing z with
  | zero =>
    obtain ⟨i,hi,_⟩ := seen
    exact False.elim (Nat.not_lt_zero _ hi)
  | succ n ih =>
    rw [wait]
    split
    · exact ⟨_,rfl⟩
    · rename_i miss
      apply ih
      obtain ⟨_|i,hi,e⟩ := seen
      · exact False.elim (miss e)
      · refine ⟨i,Nat.lt_of_succ_lt_succ hi,?_⟩
        have shift := plus D 1 i z
        rw [Nat.add_comm] at shift
        exact (congrArg q shift).trans e

namespace Transfer
variable (h : Transfer D R q)
include h

/-- A return is safe exactly because we start on a recurrent phase.
The actual termination step need not equal a previously known period. -/
theorem safe [DecidableEq B] {x y : X} (back : Returns D R x) {fuel : Nat}
    (hit : wait D q (q x) fuel (D x) = some y) : R y x := by
  obtain ⟨i,_,rfl,e,_⟩ := (wait_trace ..).mp hit
  obtain ⟨m,ret⟩ := back
  have again : Returns D R (orbit D i (D x)) := by
    refine ⟨m,?_⟩
    have r := h.forward (h.stable _ _ ret) i
    have shift : D (orbit D (m+1) x) = orbit D (m+1) (D x) := by
      have p := plus D 1 (m+1) x
      rw [Nat.add_comm 1 (m+1)] at p
      exact p.symm
    rw [shift,plus] at r
    rw [plus,Nat.add_comm]
    exact r
  exact (h.minimal again ⟨m,ret⟩).mpr (h.complete _ _ e)

/-- A clock-free test. Any observed period gives an upper bound,
even if the receiver does not know where that period began. -/
theorem replay [DecidableEq B] (visible : Visible R q) {x : X} {fuel : Nat}
    (back : ∃ d < fuel, R (orbit D (d+1) x) x) :
    ∃ y, wait D q (q x) fuel (D x) = some y ∧ R y x := by
  obtain ⟨d,lt,r⟩ := back
  have shift : orbit D d (D x) = orbit D (d+1) x := by
    have p := plus D 1 d x
    rw [Nat.add_comm] at p
    exact p
  obtain ⟨y,e⟩ := found (D := D) (q := q) (q x) fuel (D x)
    ⟨d,lt,(congrArg q shift).trans (visible _ _ r)⟩
  exact ⟨y,e,h.safe ⟨d,r⟩ e⟩

theorem bounded [DecidableEq B] (visible : Visible R q)
    (ports : List B) (cover : ∀ b, b ∈ ports)
    (x : X) (n : Nat) (late : ports.length ≤ n) :
    let z := orbit D n x
    ∃ y, wait D q (q z) ports.length (D z) = some y ∧ R y z := by
  obtain ⟨i,j,lt,le,e⟩ := repeatAt ports cover D q x _ (Nat.le_refl _)
  apply h.replay visible
  have t := h.after lt (by omega : i < n) e
  exact ⟨j-i-1,by omega,by rw [show j-i-1+1 = j-i by omega]; exact t⟩

end Transfer
/-- A reversible wheel with m+1 messages. From zero, the successor is
m, and each further call decrements until zero appears again. -/
def wheel (m : Nat) (p : Fin (m+1)) : Fin (m+1) :=
  if p.val = 0 then Fin.last m else ⟨p.val-1,by omega⟩

theorem distance (m i : Nat) (le : i ≤ m) :
    (orbit (wheel m) i (wheel m 0)).val = m-i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [orbit,wheel]
    have prev := ih (by omega)
    simp only [prev,ite_eq_right (by omega : ¬ m-i = 0)]
    omega

/-- Sharp for actually reaching an equivalent state by further
applications of D. A model-based prediction is a different task. -/
theorem wheelCost (m : Nat) :
    Transfer (wheel m) Eq id ∧ Returns (wheel m) Eq 0 ∧
    wait (wheel m) id 0 m (wheel m 0) = none ∧
    wait (wheel m) id 0 (m+1) (wheel m 0) = some 0 := by
  have endOf : orbit (wheel m) m (wheel m 0) = 0 :=
    Fin.ext ((distance m m (Nat.le_refl _)).trans (Nat.sub_self _))
  have misses (j : Nat) (lt : j < m) : id (orbit (wheel m) j (wheel m 0)) ≠ 0 := by
    intro eq
    have e : (orbit (wheel m) j (wheel m 0)).val = 0 := congrArg Fin.val eq
    rw [distance m j (Nat.le_of_lt lt)] at e
    omega
  refine ⟨⟨⟨fun _ => rfl,Eq.symm,Eq.trans⟩,fun _ _ e => congrArg _ e,
    fun _ _ e => congrArg _ e⟩,⟨m,?_⟩,?_,(wait_trace ..).mpr
      ⟨m,Nat.lt_succ_self _,endOf.symm,rfl,misses⟩⟩
  · have s := plus (wheel m) 1 m 0
    exact (congrArg (fun t => orbit (wheel m) t 0) (Nat.add_comm m 1)).trans
      (s.symm.trans endOf)
  · cases e : wait (wheel m) id 0 m (wheel m 0) with
    | none => rfl
    | some y =>
      obtain ⟨i,lt,rfl,hit,_⟩ := (wait_trace ..).mp e
      exact False.elim (misses i lt hit)

end UHM.EffectRetention

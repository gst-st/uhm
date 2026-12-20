import Std
set_option autoImplicit false

/-! Cost of exact uniformity conditional on the entire observed past.
Each list entry has weight one. Repeated states are allowed and encode
integer weights. No independence, dynamics or source of randomness is
assumed in the counting identities. -/
namespace UHM.RecordBudget

variable {X : Type} {d n : Nat} {xs : List X} {F : X → Nat → Fin d}

-- Use decidable equality directly. The Std order package for Fin
-- otherwise imports choice even into the definition of a count.
local instance (priority := high) (m : Nat) : BEq (Fin m) := instBEqOfDecidableEq
local instance (priority := high) (m : Nat) : LawfulBEq (Fin m) where
  eq_of_beq := of_decide_eq_true
  rfl := decide_eq_true rfl

/-- The latest symbol goes first, so extending the record is cons. -/
def record (F : X → Nat → Fin d) (x : X) : Nat → List (Fin d)
  | 0 => []
  | k+1 => F x k :: record F x k

def mult (xs : List X) (F : X → Nat → Fin d) (w : List (Fin d)) :=
  (xs.map fun x => record F x w.length).count w

/-- At an impossible history every child count vanishes. At every
possible history this is the exact conditional uniform law. -/
def Fresh (xs : List X) (F : X → Nat → Fin d) (n : Nat) :=
  ∀ w : List (Fin d), w.length < n → ∀ a b, mult xs F (a :: w) = mult xs F (b :: w)

private theorem sumAdd (f g : Fin d → Nat) (l : List (Fin d)) :
    (l.map fun a => f a + g a).sum = (l.map f).sum + (l.map g).sum := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    simp only [List.map_cons,List.sum_cons,ih]
    omega

private theorem single (a : Fin d) (r : Nat) :
    ((List.finRange d).map fun b => if a = b then r else 0).sum = r := by
  have h (l : List (Fin d)) :
      (l.map fun b => if a = b then r else 0).sum = l.count a * r := by
    induction l with
    | nil => simp
    | cons b l ih =>
      simp only [List.map_cons,List.sum_cons,ih,List.count_cons,beq_iff_eq]
      by_cases e : a = b
      · simp [e,Nat.succ_mul,Nat.add_comm]
      simp [e,Ne.symm e]
  rw [h,(List.nodup_finRange d).count,ite_eq_left (List.mem_finRange a),Nat.one_mul]

/-- Partition the actual initial ensemble by its next deterministic reading. -/
theorem partition (xs : List X) (F : X → Nat → Fin d) (w : List (Fin d)) :
    mult xs F w = ((List.finRange d).map fun a => mult xs F (a :: w)).sum := by
  induction xs with
  | nil =>
    change 0 = ((List.finRange d).map (Function.const _ 0)).sum
    rw [List.map_const,List.sum_replicate_nat,Nat.mul_zero]
  | cons x xs ih =>
    simp only [mult,List.map_cons,List.count_cons,beq_iff_eq,List.length_cons,
      record,List.cons.injEq] at ih ⊢
    by_cases e : record F x w.length = w
    · simp only [e,ite_true,and_true,sumAdd,single,ih]
    simp only [e,ite_false,and_false,Nat.add_zero,ih]

theorem emptyRecord (xs : List X) (F : X → Nat → Fin d) :
    mult xs F [] = xs.length := by
  change (xs.map (Function.const X ([] : List (Fin d)))).count [] = _
  rw [List.map_const,List.count_replicate_self]

theorem childCount (h : Fresh xs F n) (w : List (Fin d)) (short : w.length < n)
    (a : Fin d) : mult xs F w = d * mult xs F (a :: w) := by
  rw [partition xs F w]
  have eq : ((List.finRange d).map fun b => mult xs F (b :: w)) =
      (List.finRange d).map (Function.const _ (mult xs F (a :: w))) :=
    List.map_congr_left (fun b _ => h w short b a)
  rw [eq,List.map_const,List.sum_replicate_nat,List.length_finRange]

theorem prefixBudget (h : Fresh xs F n) (w : List (Fin d)) (le : w.length ≤ n) :
    xs.length = d ^ w.length * mult xs F w := by
  induction w with
  | nil => simp [emptyRecord]
  | cons a w ih =>
    rw [List.length_cons,Nat.pow_succ,Nat.mul_assoc,← childCount h w le a]
    exact ih (Nat.le_of_lt le)

/-- Complete words can be counted directly, without conditioning on
any selected trajectory. The empty ensemble yields r = 0. -/
theorem freshIffFlat (pos : 0 < d) :
    Fresh xs F n ↔ ∃ r, ∀ w : List (Fin d), w.length = n → mult xs F w = r := by
  constructor
  · intro h
    let v := List.replicate n (⟨0,pos⟩ : Fin d)
    refine ⟨mult xs F v,?_⟩
    intro w len
    have a := prefixBudget h w (Nat.le_of_eq len)
    have b := prefixBudget h v (Nat.le_of_eq List.length_replicate)
    rw [len] at a
    rw [show v.length = n from List.length_replicate] at b
    exact Nat.mul_left_cancel (Nat.pow_pos pos) (a.symm.trans b)
  · induction n with
    | zero => exact fun _ _ lt => False.elim (Nat.not_lt_zero _ lt)
    | succ n ih =>
      rintro ⟨r,flat⟩
      have prev : Fresh xs F n := by
        apply ih
        refine ⟨d*r,?_⟩
        intro w len
        rw [partition xs F w]
        have eq : ((List.finRange d).map fun b => mult xs F (b :: w)) =
            (List.finRange d).map (Function.const _ r) :=
          List.map_congr_left (fun b _ => flat (b :: w) (congrArg Nat.succ len))
        rw [eq,List.map_const,List.sum_replicate_nat,List.length_finRange]
      intro w lt a b
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with short | last
      · exact prev w short a b
      exact (flat (a :: w) (congrArg Nat.succ last)).trans
        (flat (b :: w) (congrArg Nat.succ last)).symm

theorem exactBudget (pos : 0 < d) :
    Fresh xs F n ↔ ∃ r, xs.length = d ^ n * r ∧
      ∀ w : List (Fin d), w.length = n → mult xs F w = r := by
  constructor
  · intro h
    obtain ⟨r,flat⟩ := (freshIffFlat pos).mp h
    let w := List.replicate n (⟨0,pos⟩ : Fin d)
    have len : w.length = n := List.length_replicate
    have eq := prefixBudget h w (Nat.le_of_eq len)
    rw [flat w len,len] at eq
    exact ⟨r,eq,flat⟩
  rintro ⟨r,_,flat⟩
  exact (freshIffFlat pos).mpr ⟨r,flat⟩

theorem divisibility (pos : 0 < d) (h : Fresh xs F n) : d ^ n ∣ xs.length := by
  obtain ⟨r,size,_⟩ := (exactBudget pos).mp h
  exact ⟨r,size⟩

theorem capacity (pos : 0 < d) (live : 0 < xs.length) (h : Fresh xs F n) :
    d ^ n ≤ xs.length := Nat.le_of_dvd live (divisibility pos h)

theorem finiteLimit (two : 2 ≤ d) (live : 0 < xs.length) :
    ¬ Fresh xs F xs.length := by
  intro h
  have bound := capacity (by omega) live h
  exact Nat.not_le_of_gt Nat.lt_two_pow_self (Nat.le_trans (Nat.pow_le_pow_left two _) bound)

section Rotation

/-- Enumerate the entire length-n register, with no reserved start
phase, extra clock or unobserved seed. -/
def tapes (d : Nat) : Nat → List (List (Fin d))
  | 0 => [[]]
  | k+1 => (List.finRange d).flatMap fun a => (tapes d k).map (a :: ·)

theorem memTapes (w : List (Fin d)) : w ∈ tapes d n ↔ w.length = n := by
  induction n generalizing w with
  | zero => simp [tapes]
  | succ n ih =>
    rw [tapes,List.mem_flatMap]
    constructor
    · rintro ⟨a,_,mem⟩
      obtain ⟨v,h,rfl⟩ := List.mem_map.mp mem
      exact congrArg Nat.succ ((ih v).mp h)
    intro len
    cases w with
    | nil => exact False.elim (Nat.succ_ne_zero n len.symm)
    | cons a v =>
      exact ⟨a,List.mem_finRange a,List.mem_map.mpr ⟨v,(ih v).mpr (Nat.succ.inj len),rfl⟩⟩

theorem tapesNodup (d n : Nat) : (tapes d n).Nodup := by
  induction n with
  | zero => simp [tapes]
  | succ n ih =>
    have rows (letters : List (Fin d)) (nd : letters.Nodup) :
        (letters.flatMap fun a => (tapes d n).map (a :: ·)).Nodup := by
      induction letters with
      | nil => simp
      | cons a l rest =>
        obtain ⟨out,uniq⟩ := List.nodup_cons.mp nd
        rw [List.flatMap_cons,List.nodup_append]
        refine ⟨List.Pairwise.map _ (fun _ _ ne e => ne (List.cons.inj e).2) ih,rest uniq,?_⟩
        intro v hv w hw eq
        obtain ⟨u,_,rfl⟩ := List.mem_map.mp hv
        obtain ⟨b,inl,hb⟩ := List.mem_flatMap.mp hw
        obtain ⟨z,_,rfl⟩ := List.mem_map.mp hb
        exact out ((List.cons.inj eq).1.symm ▸ inl)
    exact rows _ (List.nodup_finRange d)

def spin (w : List (Fin d)) :=
  match w.getLast? with
  | none => []
  | some a => a :: w.dropLast

def undo : List (Fin d) → List (Fin d)
  | [] => []
  | a :: w => w ++ [a]

private theorem turn (w : List (Fin d)) (a : Fin d) :
    spin (w ++ [a]) = a :: w := by simp [spin]

/-- The two maps restrict to mutual inverses on the same finite set. -/
theorem reversible (w : List (Fin d)) :
    undo (spin w) = w ∧ spin (undo w) = w ∧
    (spin w ∈ tapes d n ↔ w ∈ tapes d n) ∧
    (undo w ∈ tapes d n ↔ w ∈ tapes d n) := by
  have left : undo (spin w) = w := by
    rcases List.eq_nil_or_concat w with rfl | ⟨v,a,rfl⟩
    · rfl
    rw [List.concat_eq_append,turn,undo]
  have right : spin (undo w) = w := by
    cases w with
    | nil => rfl
    | cons a v => exact turn _ _
  have len (z : List (Fin d)) : (undo z).length = z.length := by
    cases z <;> simp [undo]
  have same := len (spin w)
  rw [left] at same
  refine ⟨left,right,?_,?_⟩
  · rw [memTapes,memTapes,same]
  rw [memTapes,memTapes,len]

/-- Read the last symbol before each rotation. The supplied value
only defines a total readout on the empty register. -/
def tap (a : Fin d) (w : List (Fin d)) (k : Nat) :=
  (Nat.repeat spin k w).getLast?.getD a

theorem scan (a : Fin d) (w z : List (Fin d)) :
    Nat.repeat spin w.length (z ++ w) = w ++ z ∧
    record (tap a) (z ++ w) w.length = w := by
  induction w generalizing z with
  | nil => simp [Nat.repeat,record]
  | cons b w ih =>
    obtain ⟨move,seen⟩ := ih (z ++ [b])
    rw [List.append_assoc,List.singleton_append] at move seen
    rw [List.length_cons,record]
    change spin (Nat.repeat spin w.length (z ++ b :: w)) = _ ∧ _
    rw [seen,tap,move,← List.append_assoc,turn,List.getLast?_concat]
    exact ⟨rfl,rfl⟩

theorem fullScan (a : Fin d) {w : List (Fin d)} (mem : w ∈ tapes d n) :
    Nat.repeat spin n w = w ∧ record (tap a) w n = w := by
  simpa only [List.nil_append,List.append_nil,(memTapes w).mp mem] using scan a w []

theorem oneEach (a : Fin d) {w : List (Fin d)} (len : w.length = n) :
    mult (tapes d n) (tap a) w = 1 := by
  have eq : ((tapes d n).map fun v => record (tap a) v n) = (tapes d n).map id :=
    List.map_congr_left (fun _ h => (fullScan a h).2)
  rw [mult,len,eq,List.map_id,(tapesNodup d n).count,ite_eq_left ((memTapes w).mpr len)]

/-- Sharp at every horizon. The whole record is the initial register.
The same closed reversible motion then repeats that record. -/
theorem sharp (two : 2 ≤ d) (a : Fin d) (n : Nat) :
    (tapes d n).length = d ^ n ∧ Fresh (tapes d n) (tap a) n ∧
    ¬ Fresh (tapes d n) (tap a) (n+1) := by
  have pos : 0 < d := by omega
  have fresh : Fresh (tapes d n) (tap a) n :=
    (freshIffFlat pos).mpr ⟨1,fun _ len => oneEach a len⟩
  let w := List.replicate n a
  have len : w.length = n := List.length_replicate
  have size := prefixBudget fresh w (Nat.le_of_eq len)
  rw [oneEach a len,len,Nat.mul_one] at size
  refine ⟨size,fresh,?_⟩
  intro more
  have live : 0 < (tapes d n).length := size.symm ▸ Nat.pow_pos pos
  have cost := capacity pos live more
  rw [size] at cost
  exact Nat.not_le_of_gt (Nat.pow_lt_pow_succ two) cost

/-- On exactly the same ensemble, hold the register fixed instead.
Every single-time marginal is uniform. Even the second reading is
fully determined by the first. Divisibility alone cannot suffice. -/
theorem frozen (two : 2 ≤ d) (a : Fin d) (n : Nat) :
    let F := fun (w : List (Fin d)) (_ : Nat) => tap a w 0
    let l := tapes d (n+2)
    l.length = d ^ (n+2) ∧
    (∀ k : Nat, ∀ b c : Fin d, (l.map (fun w => F w k)).count b =
      (l.map (fun w => F w k)).count c) ∧ ¬ Fresh l F 2 := by
  intro F l
  obtain ⟨size,fresh,_⟩ := sharp two a (n+2)
  refine ⟨size,?_,?_⟩
  · intro k b c
    have same (b : Fin d) : (l.map (fun w => F w k)).count b =
        mult l (tap a) [b] := by
      generalize l = vs
      induction vs with
      | nil => rfl
      | cons v vs ih =>
        simp only [mult,List.map_cons,List.count_cons,beq_iff_eq,List.length_cons,
          List.length_nil,record,List.cons.injEq,and_true] at ih ⊢
        rw [ih]
    rw [same,same]
    exact fresh [] (Nat.zero_lt_succ _) b c
  intro h
  let b : Fin d := ⟨0,by omega⟩
  let c : Fin d := ⟨1,two⟩
  have miss : mult l F [b,c] = 0 := by
    apply List.count_eq_zero_of_not_mem
    intro hit
    obtain ⟨w,_,eq⟩ := List.mem_map.mp hit
    change [tap a w 0,tap a w 0] = [b,c] at eq
    have diff := (List.cons.inj eq).1.symm.trans (List.cons.inj (List.cons.inj eq).2).1
    exact Nat.zero_ne_one (congrArg Fin.val diff)
  have cost := prefixBudget h [b,c] (Nat.le_refl _)
  rw [miss,Nat.mul_zero] at cost
  have live : 0 < l.length := size.symm ▸ Nat.pow_pos (by omega)
  exact Nat.ne_of_gt live cost

end Rotation

end UHM.RecordBudget

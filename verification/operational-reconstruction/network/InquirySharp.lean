import InquiryTransport
set_option autoImplicit false

/-! Sharpness with actual finite records. When the counter reaches zero
it either stays or restarts. Every edge has just one possible reply. -/
namespace OperationalNetwork.Inquiry.Timer
open Refinement
variable {n : Nat}

def top (n : Nat) : Fin (n+1) := ⟨n,Nat.lt_succ_self _⟩
def tick (loop : Bool) (x : Fin (n+1)) : Fin (n+1) :=
  if loop && decide (x.val = 0) then top n else ⟨x.val-1,by omega⟩

def timer (n : Nat) (loop : Bool) : Arena (Fin (n+1)) Unit where
  modes := List.finRange _
  full := List.mem_finRange
  menu _ := [()]
  replies x _ := [tick loop x]
  keeps _ _ _ := true
  splits x _ _ := if loop then decide (x.val = 0) else x.val != 0

theorem size (loop : Bool) : (timer n loop).size = n+1 := List.length_finRange

def meter (n : Nat) (loop : Bool) : Arena.Instrument (timer n loop) Nat Nat Nat where
  start _ := 0
  step d x a y := if (timer n loop).splits x a y then d+1 else d
  read d w := min d w
  valid _ _ := True
  begins _ := trivial
  finite _ d _ := ⟨List.range (d+1),fun w => List.mem_range.mpr (Nat.lt_succ_of_le (Nat.min_le_left d w))⟩
  reflect x d _ a _ y _ := by
    refine ⟨trivial,⟨fun _ u v eq => ?_,fun _ => rfl⟩,?_⟩
    · dsimp at eq ⊢; split at eq <;> omega
    split
    · next h => exact ⟨fun _ => ⟨d,d+1,by dsimp; omega,by dsimp; omega⟩,fun _ => h⟩
    next h => exact ⟨fun yes => False.elim (h yes),fun ⟨_,_,e,u⟩ => False.elim (u e)⟩

def only (n : Nat) : Controller (Fin (n+1)) Unit := ⟨Unit,(),fun _ _ => (),fun _ _ _ _ => ()⟩
variable {p : Controller (Fin (n+1)) Unit} {loop : Bool}

theorem safe (t : (timer n loop).Play p (top n)) : t.Intact := by
  intro i
  exact ⟨⟨List.mem_singleton.mpr rfl,List.cons_ne_nil _ _⟩,rfl⟩

theorem move (t : (timer n loop).Play p (top n)) (i : Nat) :
    t.mode (i+1) = tick loop (t.mode i) := by
  simpa only [timer,List.mem_singleton,List.cons_ne_nil,false_and,or_false] using t.follow i

theorem spent (t : (timer n false).Play p (top n)) (i : Nat) :
    (t.mode i).val = n-i ∧ t.hits i = min i n := by
  induction i with
  | zero => rw [t.entry]; exact ⟨rfl,by simp [Arena.Play.hits]⟩
  | succ i ih =>
    rw [move,Arena.Play.hits]
    change (t.mode i).val-1 = _ ∧ t.hits i + ((t.mode i).val != 0).toNat = _
    rw [ih.1,ih.2]
    by_cases h : n-i = 0
    · rw [h]; constructor <;> simp <;> omega
    rw [show (n-i != 0) = true by simp [h]]
    constructor
    · omega
    simp; omega

theorem threshold (n : Nat) :
    (timer n false).Test (top n) n ∧ (timer n false).selected (top n) = false := by
  refine ⟨⟨only n,fun t => ⟨n,fun i _ => safe t i,by rw [(spent t n).2,Nat.min_self]; exact Nat.le_refl _⟩⟩,?_⟩
  apply Bool.eq_false_iff.mpr
  intro win
  obtain ⟨p,ok⟩ := ((timer n false).cutoff _).mp win
  let t := (timer n false).challenge p (top n)
  obtain ⟨i,_,full⟩ := ok t
  rw [size,(spent t i).2] at full
  omega

theorem balance (t : (timer n true).Play p (top n)) (i : Nat) :
    t.hits i * (n+1) + n = i + (t.mode i).val := by
  induction i with
  | zero => rw [t.entry]; simp [Arena.Play.hits,top]
  | succ i ih =>
    rw [move,Arena.Play.hits]
    change (t.hits i + (decide ((t.mode i).val = 0)).toNat)*(n+1)+n = _
    rcases Nat.eq_zero_or_pos (t.mode i).val with h|pos
    · rw [show (decide ((t.mode i).val = 0)) = true by simp [h]]
      rw [h] at ih
      simp [tick,h,top,Nat.succ_mul]
      exact Nat.add_assoc _ n 1 |>.symm.trans (congrArg (· + 1) ih)
    have h := Nat.ne_of_gt pos
    rw [show (decide ((t.mode i).val = 0)) = false by simp [h]]
    simp [tick,h]
    exact ih.trans (by omega)

theorem horizon (n : Nat) :
    (timer n true).selected (top n) = true ∧
    ∀ p : Controller (Fin (n+1)) Unit, ∀ t : (timer n true).Play p (top n),
      ∀ i, n+1 ≤ t.hits i ↔ (n+1)*(n+1) ≤ i := by
  have exactTime (p) (t : (timer n true).Play p (top n)) (i) :
      n+1 ≤ t.hits i ↔ (n+1)*(n+1) ≤ i := by
    have b := balance t i
    have lim := (t.mode i).isLt
    constructor
    · intro h
      have := Nat.mul_le_mul_right (n+1) h
      omega
    intro h
    apply Nat.le_of_not_lt
    intro low
    have le := Nat.mul_le_mul_right (n+1) (Nat.le_of_lt_succ low)
    rw [Nat.succ_mul] at h
    omega
  refine ⟨((timer n true).finiteTest _).mpr ⟨only n,fun t => ?_⟩,exactTime⟩
  rw [size]
  exact ⟨fun i _ => safe t i,(exactTime _ t _).mpr (Nat.le_refl _)⟩

#print axioms balance
#print axioms spent
#print axioms threshold
#print axioms horizon
#print axioms meter
end OperationalNetwork.Inquiry.Timer

namespace OperationalNetwork.Inquiry.Passive.Hidden
open Examples
variable (n : Nat)

/-- M = n+1 hidden phases. One driver saturates and one wraps.
The only public mode has a quiet and a splitting edge. -/
def index (wrap : Bool) (i : Nat) : Fin (n+1) :=
  if wrap then ⟨i%(n+1),Nat.mod_lt _ (Nat.succ_pos _)⟩
  else ⟨min i n,Nat.lt_succ_of_le (Nat.min_le_right _ _)⟩

def mark (wrap : Bool) (x : Fin (n+1)) :=
  decide (x.val+1 = n) || (wrap && decide (n = 0))

def path (wrap : Bool) : Run parallel where
  mode _ := ()
  edge i := mark n wrap (index n wrap i)
  enabled i := by
    change mark n wrap (index n wrap i) ∈ [false,true]
    cases mark n wrap (index n wrap i) <;> decide
  step _ := rfl

theorem driver (wrap : Bool) : Drives (index n wrap) (path n wrap) := by
  intro i j eq
  refine ⟨congrArg (fun x => ((),mark n wrap x)) eq,?_⟩
  have h := congrArg Fin.val eq
  apply Fin.ext
  cases wrap <;> simp only [index,Bool.false_eq_true,↓reduceIte] at h ⊢
  · omega
  rw [Nat.add_mod, Nat.add_mod j,h]

theorem initial (i : Nat) (short : i < n+n) :
    (path n true).edge i = (path n false).edge i := by
  have pos : n ≠ 0 := by omega
  change mark _ _ _ = mark _ _ _
  simp only [mark,index,Bool.false_eq_true,↓reduceIte,decide_eq_false pos,
    Bool.and_false,Bool.or_false]
  by_cases small : i < n+1
  · rw [Nat.mod_eq_of_lt small,Nat.min_eq_left (by omega : i ≤ n)]
  have decomp : i % (n+1) = i-(n+1) := by
    have a := Nat.add_mod_left (n+1) (i-(n+1))
    rw [Nat.add_sub_of_le (by omega : n+1 ≤ i),Nat.mod_eq_of_lt (a := i-(n+1)) (by omega : i-(n+1) < n+1)] at a
    exact a
  rw [decomp]
  have a : i-(n+1)+1 ≠ n := by omega
  have b : min i n+1 ≠ n := by omega
  rw [decide_eq_false a,decide_eq_false b]

theorem divergent : Sustained (path n true) ∧ ¬ Sustained (path n false) := by
  constructor
  · refine ⟨fun _ => rfl,fun i => ?_⟩
    let j := n-1 + i*(n+1)
    refine ⟨j,by unfold j; rw [Nat.mul_succ]; omega,?_⟩
    change mark n true (index n true j) = true
    have m : j%(n+1) = n-1 := by
      unfold j
      rw [Nat.add_mul_mod_self_right,Nat.mod_eq_of_lt (by omega)]
    simp [mark,index,m]
    rcases Nat.eq_zero_or_pos n with zero|pos
    · exact Or.inr zero
    exact Or.inl (by omega)
  intro ok
  obtain ⟨i,late,yes⟩ := ok.2 n
  change mark n false (index n false i) = true at yes
  have bad : min i n+1 ≠ n := by omega
  simp only [mark,index,Bool.false_eq_true,↓reduceIte,decide_eq_false bad,Bool.false_and,
    Bool.or_false] at yes

#print axioms driver
#print axioms initial
#print axioms divergent
end OperationalNetwork.Inquiry.Passive.Hidden

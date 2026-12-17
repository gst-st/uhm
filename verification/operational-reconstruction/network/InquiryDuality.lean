import InquiryInheritance
set_option autoImplicit false

/-! An operational converse. Without specifying an application, the
family of all two-contact challenges recovers precisely the order of
distinctions. In each challenge both groups start with four founders. -/
namespace OperationalNetwork.Inquiry.Brood.Contact
open Refinement
variable {W R : Type} [DecidableEq R]

def rule (v : R) (a b : Bool) (z : R) := if z = v then a else b

/-- Every combination is present upstream of the census. On equal
inputs, the unused bit only doubles the founder multiplicity. -/
def stock (v : R) := [rule v false false,rule v false true,rule v true false,rule v true true]

def census (r : W → R) (x y : W) := pair.total (display r x y) (stock (r x))

theorem supports (r : W → R) (x y : W) :
    pair.Covers (display r x y) (stock (r x)) := by
  intro p
  refine ⟨rule (r x) (p (r x)) (p (r y)),?_,?_⟩
  · cases p (r x) <;> cases p (r y) <;> simp [stock]
  intro w _
  cases w
  · simp [rule,display]
  by_cases e : r y = r x <;> simp [rule,display,e]

theorem numbers (r : W → R) (x y : W) (n : Nat) :
    census r x y (n+1) = if r x = r y then 4 else 2^(n+1)+2 := by
  unfold census stock
  simp only [Bed.cons]
  by_cases e : r x = r y
  · simp [blind r x y e,e,Bed.total]
  have v (a b : Bool) :
      pair.count (display r x y) (rule (r x) a b) =
        (if a then 0 else 1) + (if b then 1 else 0) := by
    cases a <;> cases b <;> simp [Bed.count,Bed.children,display,rule,pair,Ne.symm e]
  rw [ite_eq_right e,v,v,v,v]
  simp [Bed.total]
  omega

theorem signal (r s : W → R) (x y : W) :
    Prevails (census s x y) (census r x y) ↔ r x = r y ∧ s x ≠ s y := by
  by_cases e : r x = r y
  · exact (conflict e (supports r x y) (supports s x y)).trans
      ⟨fun h => ⟨e,h⟩,fun h => h.2⟩
  constructor
  · intro win
    obtain ⟨t,h⟩ := win 1
    have le := h (t+1) (Nat.le_succ _)
    rw [Nat.one_mul,numbers,numbers,ite_eq_right e] at le
    have p := Nat.pow_le_pow_right (n := 2) (by decide) (by omega : 1 ≤ t+1)
    rw [Nat.pow_one] at p
    split at le <;> exact False.elim (by omega)
  exact fun h => False.elim (e h.1)

/-- No contact challenge favors the old record in the limit exactly
when the newer one preserves all old distinctions. -/
theorem duality (r s : W → R) :
    (Retains r s ↔ ∀ x y, ¬ Prevails (census r x y) (census s x y)) ∧
    (Splits r s ↔ ∃ x y, Prevails (census s x y) (census r x y)) := by
  simp only [signal]
  refine ⟨⟨fun keep x y h => h.2 (keep x y h.1),?_⟩,Iff.rfl⟩
  exact fun h x y eq => Decidable.byContradiction fun diff => h x y ⟨eq,diff⟩

/-- The experimental time i advances the instrument. The independent
index in Prevails counts generations with those two frozen reports. -/
theorem continuing {X A H : Type} [DecidableEq X] {g : Arena X A}
    (m : g.Instrument H W R) {start : X} {a : A}
    (win : g.selected start = true) (t : g.Play (g.direct a) start) (i : Nat) :
    (∀ j ≥ i, ∀ x y, ¬ Prevails (census (m.view t i) x y) (census (m.view t j) x y)) ∧
    ∃ x y, ∀ j ≥ i+g.size, Prevails (census (m.view t j) x y) (census (m.view t i) x y) := by
  obtain ⟨old,x,y,miss,get⟩ := block m win t i
  refine ⟨fun j h => (duality _ _).1.mp ((tests _ _).1.mpr (old j h)),x,y,fun j h => ?_⟩
  apply (signal _ _ _ _).mpr
  exact ⟨Decidable.byContradiction (fun e => miss ((bothIff _ _ _).mpr e)),
    (bothIff _ _ _).mp (get j h)⟩

/-! At a common census time let a,b be the two actuator counts on
the first contact, c,d on the second. Every rule is inherited intact.
The apparatus does not test whether the observation is informative. -/
namespace Two
def bed (a b c d : Nat) : Bed Bool Bool Nat where
  sites := [false,true]
  slots x u := List.range (if x then (if u then d else c) else (if u then b else a))

def coarse (a b c d : Nat) := (bed a b c d).total (fun _ => false) (stock false)
def fine (a b c d : Nat) := (bed a b c d).total id (stock false)

variable (a b c d : Nat)

theorem counts (n : Nat) :
    coarse a b c d n = (a+c)^n + ((a+c)^n + ((b+d)^n + (b+d)^n)) ∧
    fine a b c d n = (a+c)^n + ((a+d)^n + ((b+c)^n + (b+d)^n)) := by
  unfold coarse fine stock
  simp only [Bed.cons]
  simp [Bed.total,Bed.count,Bed.children,bed,rule]

theorem first : coarse a b c d 1 = fine a b c d 1 := by
  rw [(counts a b c d 1).1,(counts a b c d 1).2]
  simp only [Nat.pow_one]
  omega

/-- The crossed products measure opposing action preferences. The
identity remains exact at zero. It does not require dividing by counts. -/
theorem second :
    fine a b c d 2 + 2*(a*c + b*d) = coarse a b c d 2 + 2*(a*d + b*c) := by
  rw [(counts a b c d 2).1,(counts a b c d 2).2]
  simp only [Nat.pow_two,Nat.add_mul,Nat.mul_add,Nat.mul_comm]
  omega

theorem advantage :
    coarse a b c d 2 < fine a b c d 2 ↔ a*c + b*d < a*d + b*c := by
  have h := second a b c d
  exact ⟨fun _ => by omega, fun _ => by omega⟩

def Opposed := (b < a ∧ c < d) ∨ (a < b ∧ d < c)

private theorem positive (x y : Nat) : 0 < x*y ↔ 0 < x ∧ 0 < y := by
  cases x <;> cases y <;> simp

private theorem sign (x y u v : Nat) (le : y ≤ x) (uv : u ≤ v) :
    x*v + y*u = x*u + y*v + (x-y)*(v-u) := by
  obtain ⟨p,rfl⟩ := Nat.exists_eq_add_of_le le
  obtain ⟨q,rfl⟩ := Nat.exists_eq_add_of_le uv
  simp only [Nat.add_sub_cancel_left,Nat.add_mul,Nat.mul_add]
  omega

theorem opposite : coarse a b c d 2 < fine a b c d 2 ↔ Opposed a b c d := by
  rw [advantage]
  unfold Opposed
  rcases Nat.le_total b a with h|h <;> rcases Nat.le_total c d with k|k
  · rw [sign a b c d h k,Nat.lt_add_right_iff_pos,positive]
    exact ⟨fun v => Or.inl ⟨by omega,by omega⟩,fun _ => ⟨by omega,by omega⟩⟩
  · have v := sign a b d c h k
    exact ⟨fun _ => False.elim (by omega),fun _ => by omega⟩
  · have v := sign b a c d h k
    rw [Nat.add_comm (b*d),Nat.add_comm (b*c)] at v
    exact ⟨fun _ => False.elim (by omega),fun _ => by omega⟩
  have v := sign b a d c h k
  rw [Nat.add_comm (b*c),Nat.add_comm (b*d)] at v
  rw [v,Nat.lt_add_right_iff_pos,positive]
  exact ⟨fun v => Or.inr ⟨by omega,by omega⟩,fun _ => ⟨by omega,by omega⟩⟩

theorem lasting : Prevails (fine a b c d) (coarse a b c d) ↔ Opposed a b c d := by
  have c0 : display id false false = fun _ => false := by funext x; cases x <;> rfl
  have c1 : display id false true = id := by funext x; cases x <;> rfl
  have hx : (bed a b c d).Covers (fun _ => false) (stock false) := by
    have g := supports id false false
    rw [c0] at g
    exact g
  have hy : (bed a b c d).Covers id (stock false) := by
    have g := supports id false true
    rw [c1] at g
    exact g
  have h := selection (bed a b c d) (fun _ => false) id false
    (fun _ _ _ _ _ => rfl) hx hy
  rw [fine,coarse,h]
  have eq : (bed a b c d).Compatible (fun _ => false) id ↔
      (b ≤ a ∧ d ≤ c) ∨ (a ≤ b ∧ c ≤ d) := by
    simp [Bed.Compatible,Bed.Maximizes,Bed.localCount,bed,Bool.exists_bool,Bool.forall_bool]
  rw [eq]
  unfold Opposed
  constructor
  · intro no
    rcases Nat.lt_or_ge a b with h|h
    · exact Or.inr ⟨h,Nat.lt_of_not_ge (fun e => no (.inr ⟨Nat.le_of_lt h,e⟩))⟩
    have up := Nat.lt_of_not_ge (fun e => no (.inl ⟨h,e⟩))
    exact Or.inl ⟨Nat.lt_of_not_ge (fun e => no (.inr ⟨e,Nat.le_of_lt up⟩)),up⟩
  intro yes no
  rcases yes with h|h <;> rcases no with k|k <;> omega

theorem forecast : Prevails (fine a b c d) (coarse a b c d) ↔
    coarse a b c d 2 < fine a b c d 2 :=
  (lasting a b c d).trans (opposite a b c d).symm

#print axioms opposite
#print axioms lasting
#print axioms forecast
#print axioms first
#print axioms second
#print axioms advantage
end Two

/-! A third command breaks the two-generation forecast, even when every
command produces a positive number on each site. -/
namespace Three
inductive Turn where
  | alpha | beta | gamma
open Turn

def slots (a : Nat) : Bool → Turn → Nat
  | false, alpha | true, beta => a+1
  | false, beta | true, alpha => a
  | _, gamma => 1

def bed (a : Nat) : Bed Bool Turn Nat where
  sites := [false,true]
  slots x u := List.range (slots a x u)

def respond (a b : Turn) (x : Bool) := if x then b else a
def founders := [alpha,beta,gamma].flatMap fun a =>
  [alpha,beta,gamma].map (respond a)
def merged (a : Nat) := (bed a).total (fun _ => false) founders
def split (a : Nat) := (bed a).total id founders

theorem lasting (a : Nat) (pos : 0 < a) : Prevails (split a) (merged a) := by
  have c : respond alpha alpha ∈ founders := List.mem_cons_self
  have f : respond alpha beta ∈ founders := List.mem_cons_of_mem _ List.mem_cons_self
  have left (p : Bool → Turn) (_ : p ∈ founders) :
      (bed a).count (fun _ => false) p ≤ (bed a).count (fun _ => false) (respond alpha alpha) := by
    simp only [Bed.tally,bed,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,List.length_range]
    cases p false <;> simp only [slots,respond,Bool.false_eq_true,↓reduceIte] <;> omega
  have right (p : Bool → Turn) (_ : p ∈ founders) :
      (bed a).count id p ≤ (bed a).count id (respond alpha beta) := by
    simp only [Bed.tally,bed,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,List.length_range,id_eq]
    cases p false <;> cases p true <;> simp only [slots,respond,Bool.false_eq_true,↓reduceIte] <;> omega
  apply (criterion _ _ _ _ _ _ c f left right).mpr
  simp [Bed.tally,bed,respond,slots]

theorem counts (a n : Nat) :
    merged a n = 6*(a+a+1)^n + 3*2^n ∧
    split a n = 2*(a+a+1)^n + (a+a+2)^n + (a+a)^n +
      2*(a+2)^n + 2*(a+1)^n + 2^n := by
  have add1 : a+1+a = a+a+1 := by omega
  have add2 : a+1+(a+1) = a+a+2 := by omega
  simp only [merged,split,founders,List.flatMap_cons,List.flatMap_nil,List.map_cons,
    List.map_nil,List.cons_append,List.nil_append,Bed.cons,Bed.tally,bed,List.sum_cons,List.sum_nil,
    List.length_range,respond,slots,Bool.false_eq_true,↓reduceIte,id_eq]
  simp only [Bed.total,List.map_nil,List.sum_nil,Nat.add_zero,add1,add2,
    show a+(a+1) = a+a+1 by omega,show a+1+1 = a+2 by omega,show 1+1 = 2 from rfl,
    show 1+a = a+1 by omega,show 1+(a+1) = a+2 by omega]
  constructor <;> omega

theorem reversal :
    merged 5 0 = 9 ∧ split 5 0 = 9 ∧ merged 5 1 = split 5 1 ∧
    merged 5 2 = 738 ∧ split 5 2 = 660 ∧ Prevails (split 5) (merged 5) := by
  rw [(counts 5 0).1,(counts 5 0).2,(counts 5 1).1,(counts 5 1).2,(counts 5 2).1,(counts 5 2).2]
  exact ⟨by decide,by decide,by decide,by decide,by decide,lasting _ (by decide)⟩

private theorem gap (b k : Nat) :
    (b+1)^(k+1) ≤ b^(k+1) + (k+1)*(b+1)^k := by
  induction k with
  | zero => simp
  | succ k ih =>
    have e := Nat.mul_le_mul_right (b+1) ih
    rw [← Nat.pow_succ,Nat.add_mul,Nat.mul_succ (b^(k+1)) b,
      ← Nat.pow_succ b,Nat.mul_assoc,← Nat.pow_succ] at e
    simp only [Nat.succ_eq_add_one] at e
    have z : b^(k+1) ≤ (b+1)^(k+1) := Nat.pow_le_pow_left (Nat.le_succ b) (k+1)
    rw [Nat.succ_mul (k+1)]
    omega

private theorem near (b k : Nat) (wide : 30*(k+1) < b+1) :
    29*(b+1)^(k+1) < 30*b^(k+1) := by
  have h := Nat.mul_lt_mul_of_pos_right wide (Nat.pow_pos (by omega : 0 < b+1) (n := k))
  rw [Nat.mul_assoc,← Nat.pow_succ'] at h
  simp only [Nat.succ_eq_add_one] at h
  have := gap b k
  omega

private theorem low (u v : Nat) (h : 5*u ≤ 3*v) (n : Nat) (long : 2 ≤ n) :
    25*u^n ≤ 9*v^n := by
  induction long with
  | refl =>
    have z := Nat.pow_le_pow_left h 2
    rw [Nat.mul_pow,Nat.mul_pow] at z
    exact z
  | step n ih =>
    rw [Nat.pow_succ,Nat.pow_succ,← Nat.mul_assoc,← Nat.mul_assoc]
    exact Nat.mul_le_mul ih (by omega)

/-- No universal reading of the sign from the first K successive
rankings, even for a fixed number of contexts, commands and founders.
All individual counts on a single contact are strictly positive. -/
theorem delay (K : Nat) :
    ∃ a ≥ 4, Prevails (split a) (merged a) ∧ split a 1 = merged a 1 ∧
      ∀ n, 2 ≤ n → n ≤ K → split a n < merged a n := by
  let a := 15*K+4
  have pos : 4 ≤ a := by unfold a; omega
  refine ⟨a,pos,lasting _ (by omega),?_,?_⟩
  · rw [(counts a 1).1,(counts a 1).2]
    simp only [Nat.pow_one]
    omega
  intro n long short
  rw [(counts a n).1,(counts a n).2]
  have large : 29*(a+a+2)^n < 30*(a+a+1)^n := by
    cases n with
    | zero => exact False.elim (by omega)
    | succ k => exact near (a+a+1) k (by unfold a at *; omega)
  have small := low (a+2) (a+a+2) (by omega) n long
  have h := Nat.pow_le_pow_left (by omega : a+a ≤ a+a+2) n
  have i := Nat.pow_le_pow_left (by omega : a+1 ≤ a+2) n
  have j := Nat.pow_le_pow_left (by omega : 2 ≤ a+2) n
  have l := Nat.pow_le_pow_left (by omega : a+a+1 ≤ a+a+2) n
  omega

#print axioms delay
#print axioms reversal
end Three

#print axioms numbers
#print axioms duality
#print axioms continuing
end OperationalNetwork.Inquiry.Brood.Contact

import InquiryTurnover
set_option autoImplicit false

/-! A finite census with no sampling assumption. Count ordered settings
of both two-switch banks, including disagreements, once each. A whole
board needs one phase shared across all links. -/
namespace OperationalNetwork.Inquiry.Scarcity
open Turnover
abbrev Setting := List Cell
def cells : List Cell :=
  let b := [false,true]
  b.flatMap fun a => b.flatMap fun c => b.flatMap fun d => b.map fun e => ((a,c),d,e)

def extend (cs : List Cell) (ws : List Setting) :=
  cs.flatMap fun a => ws.map (a :: ·)

def settings : Nat → List Setting
  | 0 => [[]]
  | n+1 => extend cells (settings n)

theorem occurs (n : Nat) (xs : Setting) : xs ∈ settings n ↔ xs.length = n := by
  induction n generalizing xs with
  | zero => simp [settings]
  | succ n ih =>
    cases xs with
    | nil =>
      refine ⟨fun h => ?_,fun h => by cases h⟩
      obtain ⟨_,_,h⟩ := List.mem_flatMap.mp h
      obtain ⟨_,_,e⟩ := List.mem_map.mp h
      cases e
    | cons a xs =>
      have mem : a ∈ cells := by
        rcases a with ⟨⟨b,c⟩,d,e⟩
        cases b <;> cases c <;> cases d <;> cases e <;> decide
      constructor
      · intro h
        obtain ⟨_,_,h⟩ := List.mem_flatMap.mp h
        obtain ⟨_,hm,eq⟩ := List.mem_map.mp h
        cases eq
        exact congrArg Nat.succ (ih _ |>.mp hm)
      intro h
      exact List.mem_flatMap.mpr ⟨a,mem,List.mem_map.mpr
        ⟨xs,(ih _).mpr (Nat.succ.inj h),rfl⟩⟩

theorem unique (n : Nat) : (settings n).Nodup := by
  induction n with
  | zero => simp [settings]
  | succ n ih =>
    apply List.pairwise_flatMap.mpr
    constructor
    · intro i _
      exact List.pairwise_map.mpr (List.Pairwise.imp
        (fun ne eq => ne (List.cons.inj eq).2) ih)
    refine List.Pairwise.imp ?_ (show cells.Nodup by decide)
    intro a b ne x hx y hy eq
    obtain ⟨_,_,rfl⟩ := List.mem_map.mp hx
    obtain ⟨_,_,rfl⟩ := List.mem_map.mp hy
    exact ne (List.cons.inj eq).1

def count {D : Type} (l : List D) (p : D → Bool) := (l.filter p).length

private theorem reject {D : Type} {l : List D} {p : D → Bool} (h : ∀ x, p x = false) :
    l.filter p = [] := by
  induction l with
  | nil => rfl
  | cons x _ ih => rw [List.filter_cons_of_neg (by simp [h x]),ih]

private theorem expand (p : Cell → Bool) (ws : List Setting) (cs : List Cell) :
    count (extend cs ws) (fun z => z.all p) = count cs p * count ws (fun z => z.all p) := by
  induction cs with
  | nil => simp [extend,count]
  | cons a cs ih =>
    rw [show extend (a::cs) ws = ws.map (a :: ·) ++ extend cs ws by simp [extend]]
    unfold count at *
    rw [List.filter_append,List.length_append,List.filter_map,List.length_map,ih]
    cases h : p a with
    | false =>
      rw [List.filter_cons_of_neg (by simp [h])]
      have eq : ws.filter ((fun z : Setting => z.all p) ∘ (a :: ·)) = [] :=
        reject fun x => by simp [h]
      rw [eq,List.length_nil,Nat.zero_add]
    | true =>
      rw [List.filter_cons_of_pos h,List.length_cons,Nat.succ_mul,Nat.add_comm]
      simp only [Function.comp_def,List.all_cons,h,Bool.true_and]

theorem power (n : Nat) (p : Cell → Bool) :
    count (settings n) (fun z => z.all p) = (count cells p)^n := by
  induction n with
  | zero => rw [Nat.pow_zero]; rfl
  | succ n ih => rw [settings,expand,ih,Nat.pow_succ,Nat.mul_comm]

theorem size (n : Nat) : (settings n).length = 16^n := by
  have h := power n fun _ => true
  unfold count at h
  rw [List.filter_eq_self.mpr (by intro a _; simp [List.all_eq_true])] at h
  exact h

def phase (k : Nat) (xs : Setting) := xs.all (clears k)
def both (i j : Nat) (xs : Setting) := phase i xs && phase j xs
def possible (xs : Setting) := phase 0 xs || phase 1 xs || phase 2 xs ||
  phase 3 xs || phase 4 xs || phase 5 xs

theorem possible_iff (xs : Setting) :
    possible xs = true ↔ ∃ k : Fin 6, ∀ z ∈ xs, clears k.val z = true := by
  simp only [possible,Bool.or_eq_true,phase,List.all_eq_true]
  constructor
  · rintro (((((h|h)|h)|h)|h)|h)
    · exact ⟨0,h⟩
    · exact ⟨1,h⟩
    · exact ⟨2,h⟩
    · exact ⟨3,h⟩
    · exact ⟨4,h⟩
    exact ⟨5,h⟩
  rintro ⟨⟨k,hk⟩,h⟩
  have small : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 := by omega
  rcases small with rfl|rfl|rfl|rfl|rfl|rfl <;> simp only at h <;>
    first | exact .inr h | exact .inl (.inr h) | exact .inl (.inl (.inr h)) |
      exact .inl (.inl (.inl (.inr h))) | exact .inl (.inl (.inl (.inl (.inr h)))) |
      exact .inl (.inl (.inl (.inl (.inl h))))

abbrev Grid := Bool × Bool × Bool × Bool × Bool × Bool
def mask (xs : Setting) : Grid :=
  (phase 0 xs,phase 1 xs,phase 2 xs,phase 3 xs,phase 4 xs,phase 5 xs)
def rect (a b c d e : Bool) : Grid := (a&&c,b&&d,a&&e,b&&c,a&&d,b&&e)

def aligned (x y z : Bool) :=
  (!(x && y || y && z || x && z)) || (x && y && z)

private theorem meet : ∀ c d e i j k : Bool,
    aligned c d e = true → aligned i j k = true → aligned (c&&i) (d&&j) (e&&k) = true :=
  by decide

private theorem singleton (z : Cell) :
    ∃ a b c d e, aligned c d e = true ∧ mask [z] = rect a b c d e := by
  let f := fun k => clears k z
  refine ⟨f 0||f 2||f 4,f 1||f 3||f 5,f 0||f 3,f 1||f 4,f 2||f 5,?_⟩
  unfold f
  rcases z with ⟨⟨a,b⟩,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> exact ⟨rfl,rfl⟩

theorem rectangle (xs : Setting) :
    ∃ a b c d e, aligned c d e = true ∧ mask xs = rect a b c d e := by
  induction xs with
  | nil => exact ⟨true,true,true,true,true,rfl,rfl⟩
  | cons z xs ih =>
    obtain ⟨a,b,c,d,e,al,h⟩ := ih
    obtain ⟨i,j,k,l,t,bl,g⟩ := singleton z
    refine ⟨i&&a,j&&b,k&&c,l&&d,t&&e,meet _ _ _ _ _ _ bl al,?_⟩
    simp [mask,rect,Prod.mk.injEq,phase] at h g
    obtain ⟨u,v,w,x,y,r⟩ := h
    obtain ⟨p,q,s,f,o,n⟩ := g
    simp [mask,rect,phase,u,v,w,x,y,r,p,q,s,f,o,n,
      Bool.and_comm,Bool.and_left_comm]

private theorem entry (xs : Setting) :
    (possible xs).toNat + 2*((both 0 2 xs).toNat + (both 1 3 xs).toNat) +
      ((both 0 3 xs).toNat + (both 1 4 xs).toNat + (both 2 5 xs).toNat) =
    (phase 0 xs).toNat + (phase 1 xs).toNat + (phase 2 xs).toNat + (phase 3 xs).toNat +
      (phase 4 xs).toNat + (phase 5 xs).toNat + 2*(both 0 1 xs).toNat := by
  obtain ⟨a,b,c,d,e,al,h⟩ := rectangle xs
  simp only [mask,rect,Prod.mk.injEq] at h
  obtain ⟨u,v,w,x,y,r⟩ := h
  simp only [possible,both,u,v,w,x,y,r]
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> first | rfl | contradiction

private theorem plus {D : Type} (x : D) (xs : List D) (p : D → Bool) :
    count (x::xs) p = (p x).toNat + count xs p := by
  cases h : p x <;> simp [count,h,Nat.add_comm]

theorem balance (l : List Setting) :
    count l possible + 2*(count l (both 0 2) + count l (both 1 3)) +
      (count l (both 0 3) + count l (both 1 4) + count l (both 2 5)) =
    count l (phase 0) + count l (phase 1) + count l (phase 2) + count l (phase 3) +
      count l (phase 4) + count l (phase 5) + 2*count l (both 0 1) := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [plus]
    have h := entry x
    omega

private theorem pair (i j n : Nat) :
    count (settings n) (both i j) = (count cells (fun z => clears i z && clears j z))^n := by
  rw [← power]
  have h : both i j = fun xs : Setting => xs.all (fun z => clears i z && clears j z) := by
    funext xs
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      simp only [both,phase,List.all_cons] at *
      rw [← ih]
      simp only [Bool.and_assoc,Bool.and_left_comm,Bool.and_comm]
  rw [h]

theorem census (n : Nat) :
    count (settings n) possible + 4*3^n + 3*2^n = 6*4^n + 2 := by
  have h := balance (settings n)
  have each (i : Nat) : count (settings n) (phase i) = (count cells (clears i))^n :=
    power n (clears i)
  simp only [pair,each] at h
  change count (settings n) possible + 2*(3^n+3^n) + (2^n+2^n+2^n) =
    4^n+4^n+4^n+4^n+4^n+4^n+2*1^n at h
  rw [Nat.one_pow] at h
  omega

theorem bound (n : Nat) :
    count (settings n) possible * 4^n ≤ 6 * (settings n).length := by
  have cap : count (settings n) possible ≤ 6*4^n := by
    have h := census n
    have pos := Nat.pow_pos (n := n) (show 0 < 3 by decide)
    omega
  rw [size,show 16 = 4*4 from rfl,Nat.mul_pow,← Nat.mul_assoc]
  exact Nat.mul_le_mul_right _ cap

/-- Exclude both possible ways to have a blank already at time zero.
The second bank is the first one offset by minus one modulo six. -/
def released (xs : Setting) := possible xs && !(phase 0 xs || phase 5 xs)

private theorem subtract_initial (l : List Setting) :
    count l released + count l (phase 0) + count l (phase 5) =
    count l possible + count l (both 0 5) := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    have once : (released x).toNat + (phase 0 x).toNat + (phase 5 x).toNat =
        (possible x).toNat + (both 0 5 x).toNat := by
      unfold released possible both
      cases phase 0 x <;> cases phase 5 x <;> simp
    simp only [plus]
    omega

theorem renewal_count (n : Nat) :
    count (settings n) released + 4*3^n + 3*2^n = 4*4^n + 3 := by
  have h := subtract_initial (settings n)
  have each (i : Nat) : count (settings n) (phase i) = (count cells (clears i))^n :=
    power n (clears i)
  simp only [each,pair] at h
  change count (settings n) released + 4^n + 4^n = count (settings n) possible + 1^n at h
  rw [Nat.one_pow] at h
  have total := census n
  omega

open Circuit Rack
variable {n m : Nat}

def flatten (p q : Panel n m) : Setting :=
  (List.finRange n).flatMap fun i => (List.finRange m).map fun j => site p q i j

theorem membership (p q : Panel n m) : flatten p q ∈ settings (n*m) := by
  rw [occurs]
  have h (l : List (Fin n)) :
      (l.flatMap (fun i => (List.finRange m).map fun j => site p q i j)).length = l.length*m := by
    induction l with
    | nil => simp
    | cons i l ih => simp [ih,Nat.succ_mul,Nat.add_comm]
  exact (h _).trans (by rw [List.length_finRange])

theorem phase_iff (p q : Panel n m) (k : Nat) : phase k (flatten p q) = true ↔ ClearAt k p q := by
  rw [phase,List.all_eq_true]
  constructor
  · intro h i j
    exact h _ (List.mem_flatMap.mpr ⟨i,List.mem_finRange _,
      List.mem_map.mpr ⟨j,List.mem_finRange _,rfl⟩⟩)
  intro h z hz
  obtain ⟨i,_,a⟩ := List.mem_flatMap.mp hz
  obtain ⟨j,_,rfl⟩ := List.mem_map.mp a
  exact h i j

theorem physical (p q : Panel n m) (r : Bool) (xs : List (Address n m)) (ok : Complete xs) :
    possible (flatten p q) = true ↔
    ∃ t, EmptySide r (orbit (layout n m) xs t (ready r p q)) := by
  rw [possible_iff,blank_iff r p q xs ok]
  exact exists_congr fun k => (show (∀ z ∈ flatten p q, clears k.val z = true) ↔ ClearAt k.val p q by
    rw [← phase_iff,phase,List.all_eq_true])

theorem newly_empty (p q : Panel n m) (r : Bool) (xs : List (Address n m)) (ok : Complete xs) :
    released (flatten p q) = true ↔
    (∃ t, EmptySide r (orbit (layout n m) xs t (ready r p q))) ∧
      ¬ EmptySide r (ready r p q) := by
  have base : EmptySide r (ready r p q) ↔ ClearAt 0 p q ∨ ClearAt 5 p q :=
    blank_at r p q xs ok 0
  rw [released,Bool.and_eq_true,physical p q r xs ok,base,Bool.not_eq_true',
    ← Bool.not_eq_true,Bool.or_eq_true,phase_iff,phase_iff]

#print axioms newly_empty
#print axioms renewal_count
#print axioms unique
#print axioms possible_iff
#print axioms census
#print axioms bound
#print axioms physical
end OperationalNetwork.Inquiry.Scarcity

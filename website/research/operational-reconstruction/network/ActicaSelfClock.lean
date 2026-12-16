import ActicaReturnLoop
import ActicaInventory
import ActicaTail
import ActicaAutonomy
set_option autoImplicit false

/-! Dynamics of the isolated regular sector, without any chosen
commands, wiring, branch controller or retained transcript. At every
tick the actual state is supplied to both slots. -/
namespace OperationalNetwork.Actica.SelfClock
open Cycles ReturnLoop
variable {A B : Type} {G : Arena A} {x : A}
local infixl:70 " ◇ " => G.mul

def OddPoint (G : Arena A) (x : A) := ∃ m, rep G x (2*m+1) = G.e
def bound (G : Arena A) := G.names.length.log2
def Collapse (G : Arena A) := ∃ n, ∀ x, step G x n = G.e

theorem power (x : A) (n : Nat) : step G x n = rep G x (2^n) := by
  induction n with
  | zero => exact (one _).symm
  | succ n ih => rw [step,ih,Nat.pow_succ,times,two]

theorem advance (x : A) (n : Nat) : step G (x ◇ x) n = step G x (n+1) := by
  rw [power,power,Nat.pow_succ,Nat.mul_comm,times,two]

private theorem oddPower (h : OddPoint G x) (n : Nat) : OddPoint G (rep G x n) := by
  obtain ⟨m,t⟩ := h
  exact ⟨m,by rw [← times,Nat.mul_comm,times,t,idle]⟩

private theorem survives (h : OddPoint G x) (n : Nat) : OddPoint G (step G x n) := by
  rw [power]
  exact oddPower h _

private theorem covers (h : OddPoint G x) (n : Nat) :
    ∃ u, OddPoint G u ∧ step G u n = x := by
  induction n with
  | zero => exact ⟨x,h,rfl⟩
  | succ n ih =>
    obtain ⟨u,p,rfl⟩ := ih
    obtain ⟨m,t⟩ := p
    refine ⟨rep G u (m+1),oddPower ⟨m,t⟩ _,?_⟩
    rw [← advance,← two,← times,Nat.mul_comm,Nat.mul_succ,rep,t,G.left]

/-- Dividing an even return by two gives a return of the square.
This argument bounds the transient without knowing minimal orders. -/
private theorem halve (b p : Nat) (pos : 0 < p) (lt : p < 2^(b+1))
    (endAt : rep G x p = G.e) : OddPoint G (step G x b) := by
  induction b generalizing p x with
  | zero =>
    have ph : p = 1 := by omega
    rw [ph] at endAt
    exact ⟨0,endAt⟩
  | succ b ih =>
    have decomp := Nat.div_add_mod p 2
    rcases Nat.mod_two_eq_zero_or_one p with even|odd
    · rw [even,Nat.add_zero,Nat.mul_comm] at decomp
      rw [Nat.pow_succ _ (b+1)] at lt
      rw [← advance]
      refine ih (p/2) (by omega) (by omega) ?_
      rw [← two,← times,Nat.mul_comm,decomp]
      exact endAt
    rw [odd] at decomp
    exact survives ⟨p/2,by rwa [decomp]⟩ _

section
variable [DecidableEq A]

theorem after (G : Arena A) (x : A) : OddPoint G (step G x (bound G)) := by
  obtain ⟨p,pos,le,ret⟩ := periodBound G x
  have nonempty := Nat.ne_of_gt (Nat.lt_of_lt_of_le pos le)
  exact halve _ p pos (Nat.lt_of_le_of_lt le ((Nat.log2_lt nonempty).mp
    (Nat.lt_succ_self _))) ret

theorem imageIff : (∃ u, step G u (bound G) = x) ↔ OddPoint G x := by
  constructor
  · rintro ⟨u,rfl⟩
    exact after _ _
  intro h
  obtain ⟨u,_,hit⟩ := covers h (bound G)
  exact ⟨u,hit⟩

end

theorem collapseIff :
    Collapse G ↔ ∀ x, ∃ n, rep G x (2^n) = G.e := by
  constructor
  · rintro ⟨n,h⟩ x
    exact ⟨n,(power x n).symm.trans (h x)⟩
  intro h
  have all (xs : List A) : ∃ n, ∀ m ≥ n, ∀ x ∈ xs, step G x m = G.e := by
    induction xs with
    | nil => exact ⟨0,fun _ _ _ hx => False.elim (List.not_mem_nil hx)⟩
    | cons x xs ih =>
      obtain ⟨n,head⟩ := h x
      obtain ⟨k,tail⟩ := ih
      refine ⟨max n k, fun m le y mem => ?_⟩
      rcases List.mem_cons.mp mem with rfl|t
      · obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_trans (Nat.le_max_left _ _) le)
        rw [power,Nat.pow_add,times,head,idle]
      exact tail m (Nat.le_trans (Nat.le_max_right _ _) le) y t
  obtain ⟨n,good⟩ := all G.names
  exact ⟨n,fun x => good n (Nat.le_refl _) _ (G.full x)⟩

/-- Each initial state may have its own delay. No persistent record
is supplied by an external trace of the earlier transient. -/
def Persists (G : Arena A) (read goal : A → B) :=
  ∀ x, ∃ n, ∀ m ≥ n, read (step G x m) = goal x

theorem invariant {read goal : A → B} (h : Persists G read goal) (x : A) :
    goal (x ◇ x) = goal x := by
  have eq (u : A) (n : Nat) :
      Autonomy.run (fun t => G.mul t t) n u = step G u n := by
    induction n generalizing u with
    | zero => rfl
    | succ n ih => rw [Autonomy.run,ih,advance]
  have report : Autonomy.Stays (fun u => G.mul u u) (fun _ => True) goal read := by
    intro u _
    obtain ⟨n,p⟩ := h u
    exact ⟨n,fun m le => by rw [eq]; exact p m le⟩
  exact Autonomy.shift report trivial trivial

theorem noRecord (blank : Collapse G) {read goal : A → B} (h : Persists G read goal) (x : A) :
    goal x = goal G.e := by
  have fixed (n : Nat) : goal (step G x n) = goal x := by
    induction n with
    | zero => rfl
    | succ n ih => rw [step,invariant h,ih]
  obtain ⟨n,stop⟩ := blank
  rw [← fixed n,stop]

/-- A clock driven by the isolated square cannot make every initial
phase advance under a fixed-point-free update. The idle preparation
itself forces a fixed point, even after an arbitrary start-up. -/
theorem clock {f : B → B} (phase : A → B)
    (tick : ∀ x, ∃ n, ∀ m ≥ n, phase (step G x (m+1)) = f (phase (step G x m))) :
    f (phase G.e) = phase G.e := by
  obtain ⟨n,t⟩ := tick G.e
  have k := t n (Nat.le_refl _)
  rw [power,power,idle,idle] at k
  exact k.symm

section
variable [DecidableEq A]

theorem oddIff : Collapse G ↔ ∀ x, OddPoint G x → x = G.e := by
  constructor
  · rintro ⟨n,h⟩ x odd
    obtain ⟨u,_,hit⟩ := covers odd n
    exact hit.symm.trans (h u)
  intro erased
  exact ⟨bound G,fun x => erased _ (after _ _)⟩

theorem boundedIff : Collapse G ↔ ∀ x, step G x (bound G) = G.e :=
  ⟨fun h x => oddIff.mp h _ (after G x),fun h => ⟨_,h⟩⟩

omit [DecidableEq A] in
private theorem reflect (h : OddPoint G x) : x ◇ x = G.e ↔ x = G.e := by
  constructor
  · intro sq
    obtain ⟨m,t⟩ := h
    rw [rep,times,two,sq,idle,G.left] at t
    exact t
  rintro rfl
  exact G.left _

/-- A single bit suffices to witness the failure of universal erasure. -/
def tag (G : Arena A) (x : A) := decide (step G x (bound G) = G.e)

theorem steady : Persists G (tag G) (tag G) := by
  intro x
  have bit (u : A) : tag G (u ◇ u) = tag G u := by
    unfold tag
    exact decide_eq_decide.mpr (by rw [advance,step]; exact reflect (after G u))
  refine ⟨0,fun n _ => ?_⟩
  induction n with
  | zero => rfl
  | succ n ih => rw [step,bit,ih (Nat.zero_le n)]

theorem recordIff :
    Collapse G ↔ ∀ read goal : A → Bool, Persists G read goal → ∀ x, goal x = goal G.e := by
  refine ⟨fun h _ _ => noRecord h,fun no => boundedIff.mpr fun x => ?_⟩
  have v := no _ _ steady x
  unfold tag at v
  rw [power G.e,idle] at v
  exact of_decide_eq_true (v.trans (decide_eq_true rfl))

/-- The selected sector has a genuine transient, exactly two steps.
One square can retain a sign. The next loses even that distinction. -/
theorem selectedTwo (h : inventory G = true) :
    (∀ x, step G x 2 = G.e) ∧ ∃ x, step G x 1 ≠ G.e := by
  obtain ⟨⟨a,b,ne⟩,_,fine⟩ := selectedIff.mp ((inventoryIff _).mp h)
  have law := trackIff.mp fine.transport
  refine ⟨fun x => ?_,a,law.active ne⟩
  change (x ◇ x) ◇ (x ◇ x) = G.e
  rcases law.squares ne x with k|k
  · rw [k.2.2,G.left]
  rw [k.2,law.fourth ne]

theorem quaternion :
    (∀ x, step Witness.G x 2 = Witness.G.e) ∧ ∃ x, step Witness.G x 1 ≠ Witness.G.e :=
  selectedTwo (by decide)

end

/-! Dropping inverses and the unit still cannot produce a clock
that advances from every preparation. Pulses may choose any finite
nonempty binary expression in copies of the *current* state. -/
namespace Bare
variable (act : A → A → A)

/-- n counts compositions with the seed, so this is the positive
power with n+1 factors. There is no designated empty product. -/
def series (x : A) : Nat → A
  | 0 => x
  | n+1 => act (series x n) x

variable (assoc : ∀ u v w, act (act u v) w = act u (act v w))
include assoc in
private theorem join (x : A) (i j : Nat) :
    act (series act x i) (series act x j) = series act x (i+j+1) := by
  induction j with
  | zero => rfl
  | succ j ih => rw [series,← assoc,ih]; rfl

include assoc in
theorem idempotent (states : List A) (full : ∀ u, u ∈ states) (x : A) :
    ∃ n, act (series act x n) (series act x n) = series act x n := by
  obtain ⟨i,j,lt,_,same⟩ := Tail.repeatVisit states full (series act x)
  have repeats (k : Nat) : series act x (i+(j-i)*k) = series act x i := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [Nat.mul_succ,← Nat.add_assoc]
      have lift (u v t : Nat) (eq : series act x u = series act x v) :
          series act x (u+t) = series act x (v+t) := by
        induction t with
        | zero => exact eq
        | succ t h => exact congrArg (fun z => act z x) h
      rw [lift _ _ _ ih,Nat.add_sub_of_le (Nat.le_of_lt lt),same]
  let d := (j-i)*(2*i+2)
  have large : 2*i+2 ≤ d := Nat.le_mul_of_pos_left _ (Nat.sub_pos_of_lt lt)
  have right : act (series act x i) (series act x (d-1)) = series act x i := by
    rw [join act assoc,show i+(d-1)+1 = i+d by omega]
    exact repeats _
  have factor :
      series act x (d-1) = act (series act x (d-i-2)) (series act x i) := by
    rw [join act assoc,show d-i-2+i+1 = d-1 by omega]
  refine ⟨d-1,?_⟩
  calc
    _ = act (act (series act x (d-i-2)) (series act x i)) (series act x (d-1)) :=
      congrArg (fun u => act u (series act x (d-1))) factor
    _ = _ := by rw [assoc,right,← factor]

/-- A controller may choose the bracketings adaptively. Empty
eliminates the fixed-constant case of Trial.Program. -/
def term (x : A) : Trial.Program Empty → A
  | .input => x
  | .fixed a => nomatch a
  | .act p q => act (term x p) (term x q)

private theorem frozen {u : A} (h : act u u = u) (p : Trial.Program Empty) :
    term act u p = u := by
  induction p with
  | input => rfl
  | fixed a => nomatch a
  | act p q hp hq => rw [term,hp,hq,h]

include assoc in
theorem still (states : List A) (full : ∀ u, u ∈ states) (x : A) :
    ∃ z, ∀ p : Trial.Program Empty, term act z p = z := by
  obtain ⟨n,h⟩ := idempotent act assoc states full x
  exact ⟨_,frozen act h⟩

include assoc in
theorem phase (states : List A) (full : ∀ u, u ∈ states) (x : A)
    (run : A → Nat → A) (start : ∀ u, run u 0 = u)
    (move : ∀ u k, ∃ p, run u (k+1) = term act (run u k) p)
    (read : A → B) (f : B → B)
    (tick : ∀ u, ∃ n, ∀ m ≥ n, read (run u (m+1)) = f (read (run u m))) :
    ∃ z, f (read z) = read z := by
  obtain ⟨z,fix⟩ := still act assoc states full x
  have hold (n : Nat) : run z n = z := by
    induction n with
    | zero => exact start _
    | succ n ih =>
      obtain ⟨p,hp⟩ := move z n
      rw [hp,ih,fix]
  obtain ⟨n,h⟩ := tick z
  have k := h n (Nat.le_refl _)
  rw [hold,hold] at k
  exact ⟨z,k.symm⟩
end Bare

#print axioms Bare.idempotent
#print axioms Bare.still
#print axioms Bare.phase
#print axioms power
#print axioms imageIff
#print axioms collapseIff
#print axioms noRecord
#print axioms clock
#print axioms oddIff
#print axioms boundedIff
#print axioms recordIff
#print axioms selectedTwo
#print axioms quaternion
end OperationalNetwork.Actica.SelfClock

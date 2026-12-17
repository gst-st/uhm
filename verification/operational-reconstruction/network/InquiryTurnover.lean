import InquiryRack
import InquiryCircuit
set_option autoImplicit false

/-! Closed turnover of two retained boards. The only routing after a
scan exchanges its two output banks. Spare bits and waiting frames pass
through untouched by this exchange. No receiver is discarded or supplied.
The theorems concern correctly paired rails and the ready workspace. -/
namespace OperationalNetwork.Inquiry.Turnover
open Descent Rack Circuit

section Device
variable {V : Type}

def exchange (s : Plant V) : Plant V := {s with source := s.target, target := s.source}

def turn (g : Layout V) (r : Bool) (w : Board V × Board V) :=
  (build g r w.1 w.2,w.1)

def EmptySide (r : Bool) (s : Plant V) :=
  s.source = coded r blank ∨ s.target = coded r blank

theorem coded_iff (r : Bool) (p q : Board V) : coded r p = coded r q ↔ p = q := by
  constructor
  · intro h
    exact funext fun i => Bool.xor_left_inj.mp (congrArg Prod.fst (congrFun h i))
  exact congrArg (coded r)

theorem ready_iff (r : Bool) (w v : Board V × Board V) :
    ready r w.1 w.2 = ready r v.1 v.2 ↔ w = v := by
  constructor
  · intro h
    exact Prod.ext ((coded_iff r _ _).mp (congrArg Plant.source h))
      ((coded_iff r _ _).mp (congrArg Plant.target h))
  rintro rfl
  rfl

theorem empty_iff (r : Bool) (p q : Board V) :
    EmptySide r (ready r p q) ↔ p = blank ∨ q = blank :=
  or_congr (coded_iff r p blank) (coded_iff r q blank)

variable [DecidableEq V] (g : Layout V)

def strike (xs : List V) (s : Plant V) := exchange (scan g s xs)

def undo (xs : List V) (s : Plant V) := scan g (exchange s) xs

def orbit (xs : List V) (t : Nat) (s : Plant V) := Nat.repeat (strike g xs) t s

theorem hit (r : Bool) (p q : Board V) (xs : List V) (ok : Complete xs) :
    strike g xs (ready r p q) = ready r (build g r p q) p := by
  rw [strike,serial g r p q xs ok]
  rfl

theorem inverse (r : Bool) (p q : Board V) (xs : List V) (ok : Complete xs) :
    undo g xs (ready r p q) = ready r q (build g r q p) :=
  serial g r q p xs ok

theorem reversible (r : Bool) (p q : Board V) (xs : List V) (ok : Complete xs) :
    undo g xs (strike g xs (ready r p q)) = ready r p q ∧
    strike g xs (undo g xs (ready r p q)) = ready r p q := by
  rw [hit g r p q xs ok,inverse g r _ _ xs ok,inverse g r _ _ xs ok,hit g r _ _ xs ok,
    back,back]
  exact ⟨rfl,rfl⟩

theorem closure (r : Bool) (p q : Board V) (xs : List V) (ok : Complete xs) (t : Nat) :
    let w := Nat.repeat (turn g r) t (p,q)
    orbit g xs t (ready r p q) = ready r w.1 w.2 := by
  dsimp only
  induction t with
  | zero => rfl
  | succ t ih =>
    change strike g xs (orbit g xs t (ready r p q)) = _
    rw [ih,hit g r _ _ xs ok]
    rfl

end Device

variable {n m : Nat}
abbrev Panel (n m : Nat) := Board (Address n m)
abbrev Cell := (Bool × Bool) × (Bool × Bool)

def site (p q : Panel n m) (i : Fin n) (j : Fin m) : Cell :=
  ((p (i,j,false),p (i,j,true)),(q (i,j,false),q (i,j,true)))

def zeroPair := (false,false)
def onePair := (true,true)

/-- The two target switches toggle together only when both source
switches conduct. The old source becomes the entire new target. -/
def step (z : Cell) : Cell :=
  let live := z.1.1 && z.1.2
  ((z.2.1 ^^ live,z.2.2 ^^ live),z.1)

private theorem site_step (r : Bool) (p q : Panel n m) (i : Fin n) (j : Fin m) :
    site (build (layout n m) r p q) p i j = step (site p q i j) := by
  simp only [site,step,readout,layout,Bool.not_false,Bool.not_true]
  rw [Bool.and_comm (p (i,j,true))]

theorem project (r : Bool) (p q : Panel n m) (i : Fin n) (j : Fin m) (t : Nat) :
    let w := Nat.repeat (turn (layout n m) r) t (p,q)
    site w.1 w.2 i j = Nat.repeat step t (site p q i j) := by
  dsimp only
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [Nat.repeat.eq_2,Nat.repeat.eq_2,← ih]
    exact site_step r _ _ i j

private theorem pair_ext (w v : Panel n m × Panel n m) :
    w = v ↔ ∀ i j, site w.1 w.2 i j = site v.1 v.2 i j := by
  constructor
  · rintro rfl i j
    rfl
  intro h
  apply Prod.ext <;> funext ⟨i,j,b⟩
  · cases b
    · exact congrArg (fun z => z.1.1) (h i j)
    · exact congrArg (fun z => z.1.2) (h i j)
  cases b
  · exact congrArg (fun z => z.2.1) (h i j)
  · exact congrArg (fun z => z.2.2) (h i j)

/-- One common time is required across every edge. The addresses can
be visited in any complete order during the physical scan. -/
theorem state_iff (r : Bool) (p q a b : Panel n m) (xs : List (Address n m))
    (ok : Complete xs) (t : Nat) :
    orbit (layout n m) xs t (ready r p q) = ready r a b ↔
      ∀ i j, Nat.repeat step t (site p q i j) = site a b i j := by
  rw [closure _ r _ _ xs ok]
  rw [ready_iff r _ (a,b),pair_ext]
  simp only [project]

private theorem repeat_add {A : Type} (f : A → A) (a b : Nat) (x : A) :
    Nat.repeat f (a+b) x = Nat.repeat f b (Nat.repeat f a x) := by
  induction b with
  | zero => rfl
  | succ b ih => exact congrArg f ih

private theorem reduce {A : Type} {f : A → A} {x : A} {d : Nat}
    (cyc : Nat.repeat f d x = x) (t : Nat) :
    Nat.repeat f t x = Nat.repeat f (t % d) x := by
  have multiple (k : Nat) : Nat.repeat f (d*k) x = x := by
    induction k with
    | zero => rfl
    | succ k ih => rw [Nat.mul_succ,repeat_add,ih,cyc]
  have eq := repeat_add f (d*(t/d)) (t%d) x
  rwa [Nat.add_comm,Nat.mod_add_div,multiple] at eq

/-- The all-zero cell and identical broken copies are fixed. Two
well-paired boards otherwise have period three. A single 11 alongside
a mixed pair gives period four. The remaining unequal pairs swap. -/
def period (z : Cell) : Nat :=
  if z.1 = onePair ∨ z.2 = onePair then
    if z.1.1 = z.1.2 ∧ z.2.1 = z.2.2 then 3 else 4
  else if z.1 = z.2 then 1 else 2

private theorem period_table (z : Cell) :
    0 < period z ∧ Nat.repeat step (period z) z = z ∧
    (∀ k : Fin (period z), Nat.repeat step k.val z = z ↔ k.val = 0) ∧
    12 % period z = 0 := by
  rcases z with ⟨⟨a,b⟩,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem local_return (t : Nat) (z : Cell) :
    Nat.repeat step t z = z ↔ t % period z = 0 := by
  obtain ⟨pos,cyc,first,_⟩ := period_table z
  rw [reduce cyc t]
  exact first ⟨t % period z,Nat.mod_lt _ pos⟩

theorem returns_iff (r : Bool) (p q : Panel n m) (xs : List (Address n m))
    (ok : Complete xs) (t : Nat) :
    orbit (layout n m) xs t (ready r p q) = ready r p q ↔
      ∀ i j, t % period (site p q i j) = 0 := by
  rw [state_iff r _ _ _ _ xs ok]
  simp only [local_return]

theorem twelve (r : Bool) (p q : Panel n m) (xs : List (Address n m)) (ok : Complete xs) :
    orbit (layout n m) xs 12 (ready r p q) = ready r p q :=
  (returns_iff r p q xs ok 12).mpr fun i j => (period_table (site p q i j)).2.2.2

theorem reachable_iff (r : Bool) (p q a b : Panel n m) (xs : List (Address n m))
    (ok : Complete xs) :
    (∃ t, orbit (layout n m) xs t (ready r p q) = ready r a b) ↔
      ∃ k : Fin 12, ∀ i j, Nat.repeat step k.val (site p q i j) = site a b i j := by
  constructor
  · rintro ⟨t,h⟩
    have cyc : Nat.repeat (strike (layout n m) xs) 12 (ready r p q) = ready r p q :=
      twelve r p q xs ok
    refine ⟨⟨t%12,Nat.mod_lt _ (by decide)⟩,(state_iff r p q a b xs ok _).mp ?_⟩
    exact (reduce cyc t).symm.trans h
  rintro ⟨k,h⟩
  exact ⟨k.val,(state_iff r p q a b xs ok _).mpr h⟩

/-- Local phases at which the source side is vacant. In particular,
two mixed pairs and a mixed pair facing 11 can never supply a vacancy.
The nonconstant vacancy patterns have period two or three. -/
def clears (k : Nat) (z : Cell) : Bool :=
  if z.1 = zeroPair then
    if z.2 = zeroPair then true else if z.2 = onePair then k%3 == 0 else k%2 == 0
  else if z.2 = zeroPair then
    if z.1 = onePair then k%3 == 2 else k%2 == 1
  else z.1 == onePair && z.2 == onePair && k%3 == 1

private theorem clear_table (z : Cell) (k : Fin 12) :
    ((Nat.repeat step k.val z).1 = zeroPair ↔ clears (k.val%6) z = true) ∧
    ((Nat.repeat step k.val z).2 = zeroPair ↔ clears ((k.val+5)%6) z = true) := by
  revert k
  rcases z with ⟨⟨a,b⟩,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem vacancy (t : Nat) (z : Cell) :
    ((Nat.repeat step t z).1 = zeroPair ↔ clears (t%6) z = true) ∧
    ((Nat.repeat step t z).2 = zeroPair ↔ clears ((t+5)%6) z = true) := by
  have cyc := (local_return 12 z).mpr (period_table z).2.2.2
  have h := clear_table z ⟨t%12,Nat.mod_lt _ (by decide)⟩
  change ((Nat.repeat step (t%12) z).1 = zeroPair ↔ clears ((t%12)%6) z = true) ∧
    ((Nat.repeat step (t%12) z).2 = zeroPair ↔ clears ((t%12+5)%6) z = true) at h
  rwa [← reduce cyc t,show t%12%6 = t%6 by omega,
    show (t%12+5)%6 = (t+5)%6 by omega] at h

private theorem zero_iff (p : Panel n m) :
    p = blank ↔ ∀ i j, (p (i,j,false),p (i,j,true)) = zeroPair := by
  constructor
  · rintro rfl i j
    rfl
  intro h
  funext ⟨i,j,b⟩
  cases b
  · exact congrArg Prod.fst (h i j)
  exact congrArg Prod.snd (h i j)

private theorem empty_cells (r : Bool) (w : Panel n m × Panel n m) :
    EmptySide r (ready r w.1 w.2) ↔
      (∀ i j, (site w.1 w.2 i j).1 = zeroPair) ∨
      (∀ i j, (site w.1 w.2 i j).2 = zeroPair) :=
  (empty_iff r _ _).trans (or_congr (zero_iff _) (zero_iff _))

def ClearAt (k : Nat) (p q : Panel n m) :=
  ∀ i j, clears k (site p q i j) = true

theorem blank_at (r : Bool) (p q : Panel n m) (xs : List (Address n m))
    (ok : Complete xs) (t : Nat) :
    EmptySide r (orbit (layout n m) xs t (ready r p q)) ↔
      ClearAt (t%6) p q ∨ ClearAt ((t+5)%6) p q := by
  rw [closure _ r p q xs ok,empty_cells]
  simp only [project,(vacancy _ _).1,(vacancy _ _).2,ClearAt]

/-- One common residue has to work for every edge of the same bank.
An empty target is just the previous phase of an empty source. -/
theorem blank_iff (r : Bool) (p q : Panel n m) (xs : List (Address n m))
    (ok : Complete xs) :
    (∃ t, EmptySide r (orbit (layout n m) xs t (ready r p q))) ↔
      ∃ k : Fin 6, ClearAt k.val p q := by
  constructor
  · rintro ⟨t,h⟩
    rcases (blank_at r p q xs ok t).mp h with l|u
    · exact ⟨⟨t%6,Nat.mod_lt _ (by decide)⟩,l⟩
    exact ⟨⟨(t+5)%6,Nat.mod_lt _ (by decide)⟩,u⟩
  rintro ⟨k,h⟩
  refine ⟨k.val,(blank_at r p q xs ok k.val).mpr (.inl ?_)⟩
  rwa [Nat.mod_eq_of_lt k.isLt]

def zero : Matrix n m := fun _ _ => false

def plus (P Q : Matrix n m) : Matrix n m := fun i j => P i j ^^ Q i j

theorem installed_hit (r : Bool) (P Q : Matrix n m) (xs : List (Address n m))
    (ok : Complete xs) :
    strike (layout n m) xs (ready r (install P) (install Q)) =
      ready r (install (plus P Q)) (install P) := by
  rw [hit _ r _ _ xs ok]
  have eq : build (layout n m) r (install P) (install Q) = install (plus P Q) := by
    funext ⟨i,j,b⟩
    rw [readout]
    simp [install,plus,layout,Bool.xor_comm]
  rw [eq]

/-- With two equal copies present, the new source is vacant and the old
source remains intact as the target. Both carriers stay in the device. -/
theorem twins (r : Bool) (P : Matrix n m) (xs : List (Address n m)) (ok : Complete xs) :
    strike (layout n m) xs (ready r (install P) (install P)) = ready r blank (install P) := by
  have eq : plus P P = zero := by funext i j; simp [plus,zero]
  rw [installed_hit r P P xs ok,eq]
  rfl

private theorem regular_period (t : Nat) (a b : Bool) :
    t % period ((a,a),(b,b)) = 0 ↔ t%3 = 0 ∨ (a = false ∧ b = false) := by
  cases a <;> cases b <;> simp [period,onePair,Nat.mod_one]

theorem installed_returns_iff (r : Bool) (P Q : Matrix n m) (xs : List (Address n m))
    (ok : Complete xs) (t : Nat) :
    orbit (layout n m) xs t (ready r (install P) (install Q)) =
      ready r (install P) (install Q) ↔ t%3 = 0 ∨ (P = zero ∧ Q = zero) := by
  rw [returns_iff r _ _ xs ok]
  simp only [site,install,regular_period]
  constructor
  · intro all
    by_cases h : t%3 = 0
    · exact .inl h
    exact .inr ⟨funext fun i => funext fun j => ((all i j).resolve_left h).1,
      funext fun i => funext fun j => ((all i j).resolve_left h).2⟩
  rintro (h|⟨rfl,rfl⟩) i j
  · exact .inl h
  exact .inr ⟨rfl,rfl⟩

theorem installed_three (r : Bool) (P Q : Matrix n m) (xs : List (Address n m))
    (ok : Complete xs) :
    orbit (layout n m) xs 3 (ready r (install P) (install Q)) =
      ready r (install P) (install Q) :=
  (installed_returns_iff r P Q xs ok 3).mpr (.inl rfl)

private theorem matrix_phase (a b : Bool) (k : Fin 6) :
    clears k.val ((a,a),(b,b)) = true ↔
      if k.val%3 = 0 then a = false else if k.val%3 = 1 then a = b else b = false := by
  revert k
  cases a <;> cases b <;> decide

theorem installed_blank_iff (r : Bool) (P Q : Matrix n m) (xs : List (Address n m))
    (ok : Complete xs) :
    (∃ t, EmptySide r (orbit (layout n m) xs t (ready r (install P) (install Q)))) ↔
      P = zero ∨ Q = zero ∨ P = Q := by
  rw [blank_iff r _ _ xs ok]
  constructor
  · rintro ⟨k,h⟩
    have all (i : Fin n) (j : Fin m) := (matrix_phase (P i j) (Q i j) k).mp (h i j)
    by_cases a : k.val%3 = 0
    · left
      funext i j
      simpa only [ite_eq_left a,zero] using all i j
    by_cases b : k.val%3 = 1
    · right; right
      funext i j
      simpa only [ite_eq_right a,ite_eq_left b] using all i j
    right; left
    funext i j
    simpa only [ite_eq_right a,ite_eq_right b,zero] using all i j
  rintro (rfl|rfl|rfl)
  · exact ⟨0,fun i j => (matrix_phase false (Q i j) 0).mpr rfl⟩
  · exact ⟨2,fun i j => (matrix_phase (P i j) false 2).mpr rfl⟩
  exact ⟨1,fun i j => (matrix_phase (P i j) (P i j) 1).mpr rfl⟩

theorem order (n m : Nat) : Complete (addresses n m) :=
  ⟨addresses_nodup n m,addresses_full⟩

section Examples
/-! Two independent edges suffice to attain the bounds and to distinguish
local vacancies from an empty bank. -/
def stripe : Panel 1 2 := fun a => decide (a.2.1.val = 0)
def chipped : Panel 1 2 := fun a => stripe a || a.2.2

private theorem columns (j : Fin 2) : j = 0 ∨ j = 1 :=
  (show ∀ j : Fin 2, j = 0 ∨ j = 1 by decide) j

variable (r : Bool) (xs : List (Address 1 2)) (ok : Complete xs)
include ok

/-- One three-cycle and one four-cycle require all twelve strikes. -/
theorem sharp (t : Nat) :
    orbit (layout 1 2) xs t (ready r full chipped) = ready r full chipped ↔
      t%12 = 0 := by
  rw [returns_iff r _ _ xs ok]
  constructor
  · intro h
    have h3 : t%3 = 0 := h 0 0
    have h4 : t%4 = 0 := h 0 1
    omega
  intro h i j
  rcases columns j with rfl|rfl
  · change t%3 = 0
    omega
  change t%4 = 0
  omega

/-- Neither bank starts empty. The two vacancies coincide for the
first time at strike four, on residues 1 mod 3 and 0 mod 2. -/
theorem delayed (t : Nat) :
    EmptySide r (orbit (layout 1 2) xs t (ready r stripe chipped)) ↔
      t%6 = 4 ∨ t%6 = 5 := by
  have clear (k : Nat) : ClearAt k stripe chipped ↔ k%6 = 4 := by
    constructor
    · intro h
      have a : (k%3 == 1) = true := h 0 0
      have b : (k%2 == 0) = true := h 0 1
      rw [beq_iff_eq] at a b
      omega
    intro h i j
    rcases columns j with rfl|rfl
    · change (k%3 == 1) = true
      rw [beq_iff_eq]
      omega
    change (k%2 == 0) = true
    rw [beq_iff_eq]
    omega
  rw [blank_at r _ _ xs ok,clear,clear]
  exact or_congr (by rw [Nat.mod_mod]) (by constructor <;> intro h <;> omega)

/-- Both edges individually admit a vacancy, but on incompatible phases. -/
theorem incompatible :
    (∀ i j, ∃ k : Fin 6, clears k.val (site stripe full i j) = true) ∧
    ¬ ∃ t, EmptySide r (orbit (layout 1 2) xs t (ready r stripe full)) := by
  constructor
  · intro i j
    rcases columns j with rfl|rfl
    · exact ⟨1,rfl⟩
    exact ⟨0,rfl⟩
  rw [blank_iff r _ _ xs ok]
  rintro ⟨k,h⟩
  have a : (k.val%3 == 1) = true := h 0 0
  have b : (k.val%3 == 0) = true := h 0 1
  rw [beq_iff_eq] at a b
  omega

end Examples

#print axioms closure
#print axioms reversible
#print axioms state_iff
#print axioms returns_iff
#print axioms twelve
#print axioms reachable_iff
#print axioms blank_iff
#print axioms installed_hit
#print axioms twins
#print axioms installed_returns_iff
#print axioms installed_blank_iff
#print axioms sharp
#print axioms delayed
#print axioms incompatible
end OperationalNetwork.Inquiry.Turnover

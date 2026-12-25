import ActicaReceiverFactors
import ActicaRendezvous
set_option autoImplicit false

/-! Two periodic readings of one counter, with just one input pulse.
Isolation concerns the endpoint and all its possible continuations.
The other display may move during the execution of the word. -/
namespace UHM.AutonomyClock
open MathFoundations.Autogeny.ActionObservation
open ReceiverFactors

def clock (m n : Nat) : System Nat Unit (Bool × Unit) Nat where
  step _ x := x+1
  read i x := x % (if i.1 then n else m)

private theorem periodic (m : Nat) : Rendezvous.Period (fun x => x%m) m :=
  fun x => Nat.add_mod_right x m

private theorem common {t m n u v : Nat} (a : t%m = u%m) (b : t%n = v%n) :
    u % Nat.gcd m n = v % Nat.gcd m n := by
  have l := Nat.gcd_dvd_left m n
  have r := Nat.gcd_dvd_right m n
  rw [← Nat.mod_mod_of_dvd u l,← Nat.mod_mod_of_dvd v r,← a,← b,
    Nat.mod_mod_of_dvd t l,Nat.mod_mod_of_dvd t r]

/-- Apply the periodic contact criterion to the two requested residues.
The first common period already contains every attainable phase pair. -/
theorem window (m n u v : Nat) (pm : 0 < m) (pn : 0 < n) :
    (∃ t, t < Nat.lcm m n ∧ t%m = u%m ∧ t%n = v%n) ↔
      u % Nat.gcd m n = v % Nat.gcd m n := by
  constructor
  · rintro ⟨_,_,a,b⟩
    exact common a b
  intro h
  let target := fun x y => x = u%m ∧ y = v%n
  apply (Rendezvous.window target (periodic m) (periodic n) pm pn).mp
  apply (Rendezvous.criterion target (periodic m) (periodic n) pm pn).mpr
  refine ⟨u%m,Nat.mod_lt _ pm,v%n,Nat.mod_lt _ pn,?_,Nat.mod_mod _ _,Nat.mod_mod _ _⟩
  rw [Nat.mod_mod_of_dvd u (Nat.gcd_dvd_left m n),Nat.mod_mod_of_dvd v
    (Nat.gcd_dvd_right m n),h]

theorem meet (m n u v : Nat) (pm : 0 < m) (pn : 0 < n) :
    (∃ t, t < m*n ∧ t%m = u%m ∧ t%n = v%n) ↔
      u % Nat.gcd m n = v % Nat.gcd m n := by
  constructor
  · rintro ⟨_,_,a,b⟩
    exact common a b
  intro h
  obtain ⟨t,lt,k⟩ := (window m n u v pm pn).mpr h
  exact ⟨t,Nat.lt_of_lt_of_le lt (Nat.lcm_le_mul pm pn),k⟩

theorem ticks (m n : Nat) (w : List Unit) (x : Nat) :
    run (clock m n) w x = x+w.length := by
  induction w generalizing x with
  | nil => rfl
  | cons _ w ih =>
    change run (clock m n) w (x+1) = _
    rw [ih,List.length_cons,Nat.add_right_comm,Nat.add_assoc]

/-- The current residue determines all future readings of that
display, and the empty continuation reads the residue itself. -/
theorem classes (m n : Nat) (i : Bool) (p q : List Unit) :
    key (clock m n) 0 i p = key (clock m n) 0 i q ↔
      p.length % (if i then n else m) = q.length % (if i then n else m) := by
  rw [future]
  constructor
  · intro h
    have e := h () []
    rw [ticks,ticks,ticks,ticks,Nat.zero_add,Nat.zero_add] at e
    exact e
  intro h _ w
  rw [ticks,ticks,ticks,ticks,Nat.zero_add,Nat.zero_add]
  let k := if i then n else m
  change (p.length+w.length)%k = (q.length+w.length)%k
  rw [← Nat.mod_add_mod p.length k,← Nat.mod_add_mod q.length k,h]

/-- A single word simulates the desired two local programs uniformly
over all reachable starts exactly when its length gives both shifts. -/
theorem shifts (m n : Nat) (u v w : List Unit) :
    (∀ p, key (clock m n) 0 false (p++w) = key (clock m n) 0 false (p++u) ∧
      key (clock m n) 0 true (p++w) = key (clock m n) 0 true (p++v)) ↔
    w.length % m = u.length % m ∧ w.length % n = v.length % n := by
  constructor
  · intro h
    exact ⟨(classes m n false w u).mp (h []).1,(classes m n true w v).mp (h []).2⟩
  rintro ⟨a,b⟩ p
  have add (x y k : Nat) (e : x%k = y%k) : (p.length+x)%k = (p.length+y)%k := by
    rw [← Nat.add_mod_mod p.length x k,e,Nat.add_mod_mod]
  rw [classes,classes]
  simp only [List.length_append]
  exact ⟨add _ _ m a,add _ _ n b⟩

/-- The witness is an ordinary word of the original one-letter
system. No phase-dependent choice of the program is permitted. -/
theorem program (m n : Nat) (pm : 0 < m) (pn : 0 < n) (u v : List Unit) :
    (∃ w : List Unit, w.length < Nat.lcm m n ∧ ∀ p,
      key (clock m n) 0 false (p++w) = key (clock m n) 0 false (p++u) ∧
      key (clock m n) 0 true (p++w) = key (clock m n) 0 true (p++v)) ↔
    u.length % Nat.gcd m n = v.length % Nat.gcd m n := by
  rw [← window m n u.length v.length pm pn]
  constructor
  · rintro ⟨w,lt,h⟩
    exact ⟨w.length,lt,(shifts _ _ _ _ _).mp h⟩
  rintro ⟨t,lt,h⟩
  refine ⟨List.replicate t (),?_,(shifts _ _ _ _ _).mpr ?_⟩
  · rwa [List.length_replicate]
  rwa [List.length_replicate]

theorem independent (m n : Nat) (pm : 0 < m) (pn : 0 < n) :
    ReceiverFactors.Local (clock m n) 0 ↔ Nat.gcd m n = 1 := by
  rw [ReceiverFactors.criterion]
  constructor
  · intro all
    obtain ⟨w,h⟩ := all [()] []
    obtain ⟨a,b⟩ := (shifts m n [()] [] w).mp h
    have eq : 1 % Nat.gcd m n = 0 % Nat.gcd m n := common a b
    rw [Nat.zero_mod] at eq
    exact Nat.eq_one_of_dvd_one (Nat.dvd_of_mod_eq_zero eq)
  intro one u v
  obtain ⟨w,_,h⟩ := (program m n pm pn u v).mpr
    (by rw [one,Nat.mod_one,Nat.mod_one])
  exact ⟨w,h⟩

end UHM.AutonomyClock

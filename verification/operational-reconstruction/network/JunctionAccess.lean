import Std
set_option autoImplicit false

/-! Two periodic visits to the same site under a single autonomous step.
The phases are readings of the moving state. Neither part can be held
at the junction while the other advances. -/
namespace UHM.JunctionAccess

/- Split a multiple of the gcd into multiples of the two periods.
The Euclidean reduction replaces a multiple of q % p by one of q,
absorbing the difference in the multiple of p. -/
private theorem split (p q : Nat) (z : Int) (h : (Nat.gcd p q : Int) ∣ z) :
    ∃ x : Int, (p : Int) ∣ x ∧ (q : Int) ∣ z - x := by
  induction p, q using Nat.gcd.induction with
  | H0 q =>
    rw [Nat.gcd_zero_left] at h
    exact ⟨0,Int.dvd_zero _,by rwa [Int.sub_zero]⟩
  | H1 p q _ ih =>
    rw [Nat.gcd_rec] at h
    obtain ⟨_,⟨k,rfl⟩,rest⟩ := ih h
    refine ⟨z - q*k,?_,k,by omega⟩
    have shift : (p : Int) ∣ ((q : Int) % p - q) * k :=
      Int.dvd_mul_of_dvd_left Int.dvd_emod_sub_self
    rw [Int.sub_mul] at shift
    rw [Int.natCast_emod] at rest
    have sum := Int.dvd_add rest shift
    rwa [show z - (q : Int) % p * k + ((q : Int) % p * k - q*k) = z - q*k by omega] at sum

private theorem necessary {p q t : Nat} {a b : Int}
    (u : (p : Int) ∣ a + t) (v : (q : Int) ∣ b + t) :
    (Nat.gcd p q : Int) ∣ a - b := by
  have h := Int.dvd_sub (Int.dvd_trans (Int.ofNat_dvd.mpr (Nat.gcd_dvd_left p q)) u)
    (Int.dvd_trans (Int.ofNat_dvd.mpr (Nat.gcd_dvd_right p q)) v)
  rwa [Int.add_sub_add_right] at h

/- Reduce an integer witness into the requested forward interval. -/
private theorem align {p q : Nat} {a b : Int} (hp : 0 < p) (hq : 0 < q)
    (h : (Nat.gcd p q : Int) ∣ a - b) (N : Nat) :
    ∃ t : Nat, N ≤ t ∧ t < N + Nat.lcm p q ∧ (p : Int) ∣ a + t ∧ (q : Int) ∣ b + t := by
  obtain ⟨x,u,v⟩ := split p q _ h
  let L := Nat.lcm p q
  let z := x - a - N
  have pos : 0 < (L : Int) := Int.natCast_pos.mpr (Nat.lcm_pos hp hq)
  have lo := Int.emod_nonneg z (Int.ne_of_gt pos)
  have hi := Int.emod_lt_of_pos z pos
  let t := N + (z % L).toNat
  have d : (L : Int) ∣ (t : Int) - (x - a) := by
    rw [show (t : Int) - (x - a) = z % L - z by unfold t z; unfold z at lo; omega]
    exact Int.dvd_emod_sub_self
  refine ⟨t,by unfold t; omega,by unfold t; omega,?_,?_⟩
  · have e := Int.dvd_trans (Int.ofNat_dvd.mpr (Nat.dvd_lcm_left p q)) d
    rw [show a + t = x + ((t : Int) - (x - a)) by omega]
    exact Int.dvd_add u e
  · have e := Int.dvd_trans (Int.ofNat_dvd.mpr (Nat.dvd_lcm_right p q)) d
    rw [show b + t = ((t : Int) - (x - a)) - (a - b - x) by omega]
    exact Int.dvd_sub e v

variable {X : Type} {T : X → X}

/-- Phase zero marks the common site on this route. -/
structure Route (T : X → X) where
  period : Nat
  positive : 0 < period
  phase : X → Nat
  reduced : ∀ x, phase x < period
  advance : ∀ x, phase (T x) = (phase x + 1) % period

variable (A B C : Route T) (x : X)

theorem Route.motion (t : Nat) :
    A.phase (Nat.repeat T t x) = (A.phase x + t) % A.period := by
  induction t with
  | zero => exact (Nat.mod_eq_of_lt (A.reduced x)).symm
  | succ t ih =>
    rw [← Nat.add_assoc,← Nat.mod_add_mod _ A.period 1,← ih]
    exact A.advance _

def Meeting (t : Nat) : Prop :=
  A.phase (Nat.repeat T t x) = 0 ∧ B.phase (Nat.repeat T t x) = 0

private theorem atSite (t : Nat) :
    A.phase (Nat.repeat T t x) = 0 ↔ (A.period : Int) ∣ (A.phase x : Int) + t := by
  rw [A.motion,← Nat.dvd_iff_mod_eq_zero,← Int.natCast_add,Int.ofNat_dvd]

/-- A compatible pair meets in every interval of one common period. -/
theorem window (N : Nat) :
    (∃ t, N ≤ t ∧ t < N + Nat.lcm A.period B.period ∧ Meeting A B x t) ↔
      (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x := by
  simp only [Meeting,atSite]
  exact ⟨fun ⟨_,_,_,u,v⟩ => necessary u v,fun h => align A.positive B.positive h N⟩

theorem accessible :
    (∃ t, Meeting A B x t) ↔
      (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x := by
  constructor
  · rintro ⟨t,u,v⟩
    exact necessary ((atSite A x t).mp u) ((atSite B x t).mp v)
  · intro h
    obtain ⟨t,_,_,ok⟩ := (window A B x 0).mpr h
    exact ⟨t,ok⟩

theorem recurrent :
    (∀ N, ∃ t, N ≤ t ∧ Meeting A B x t) ↔
      (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x := by
  constructor
  · intro h
    obtain ⟨t,_,ok⟩ := h 0
    exact (accessible A B x).mp ⟨t,ok⟩
  · intro h N
    obtain ⟨t,lo,_,ok⟩ := (window A B x N).mpr h
    exact ⟨t,lo,ok⟩

private theorem again {s : Nat} (h : A.phase (Nat.repeat T s x) = 0) (t : Nat) :
    A.phase (Nat.repeat T t x) = 0 ↔ (A.period : Int) ∣ (t : Int) - s := by
  rw [atSite] at h ⊢
  apply Int.dvd_iff_dvd_of_dvd_sub
  rwa [show (A.phase x : Int) + t - (t - (s : Int)) = A.phase x + (s : Int) by omega]

/-- Once a meeting is known, its residue modulo the lcm describes
all meetings, including the ones before it. -/
theorem spacing {s : Nat} (h : Meeting A B x s) (t : Nat) :
    Meeting A B x t ↔ t % Nat.lcm A.period B.period = s % Nat.lcm A.period B.period := by
  rw [Meeting,again A x h.1,again B x h.2,← Int.natCast_inj,Int.natCast_emod,
    Int.natCast_emod,Int.emod_eq_emod_iff_emod_sub_eq_zero,← Int.dvd_iff_emod_eq_zero]
  simp only [Int.ofNat_dvd_left,Nat.lcm_dvd_iff]

private theorem readings {s : Nat} (h : Meeting A B x s) (r t : Nat) :
    (Meeting A B x t ∧ C.phase (Nat.repeat T t x) = r % C.period) ↔
    (Nat.lcm A.period B.period : Int) ∣ -(s : Int) + t ∧
    (C.period : Int) ∣ (C.phase x : Int) - r + t := by
  rw [spacing A B x h,C.motion]
  simp only [← Int.natCast_inj (m := _ % _) (n := _ % _),Int.natCast_emod,
    Int.emod_eq_emod_iff_emod_sub_eq_zero,← Int.dvd_iff_emod_eq_zero,Int.natCast_add]
  rw [show -(s : Int) + t = (t : Int) - s by omega,
    show (C.phase x : Int) - r + t = C.phase x + (t : Int) - r by omega]

/-- Conditional on one actual meeting, which readings of a third
phase on the same trajectory occur at arbitrarily late meetings? -/
theorem comparison {s : Nat} (h : Meeting A B x s) (r : Nat) :
    (∀ N, ∃ t, N ≤ t ∧ Meeting A B x t ∧ C.phase (Nat.repeat T t x) = r % C.period) ↔
    (Nat.gcd (Nat.lcm A.period B.period) C.period : Int) ∣
      (r : Int) - C.phase (Nat.repeat T s x) := by
  simp only [readings A B C x h]
  have changeOrigin :
      (Nat.gcd (Nat.lcm A.period B.period) C.period : Int) ∣
      (-(s : Int) - ((C.phase x : Int) - r)) - (r - (C.phase (Nat.repeat T s x) : Int)) := by
    rw [C.motion,Int.natCast_emod,Int.natCast_add]
    rw [show (-(s : Int) - ((C.phase x : Int) - r)) -
      (r - ((C.phase x : Int) + s) % C.period) =
      ((C.phase x : Int) + s) % C.period - ((C.phase x : Int) + s) by omega]
    exact Int.dvd_trans (Int.ofNat_dvd.mpr (Nat.gcd_dvd_right _ _)) Int.dvd_emod_sub_self
  rw [← Int.dvd_iff_dvd_of_dvd_sub changeOrigin]
  constructor
  · intro hit
    obtain ⟨_,_,u,v⟩ := hit 0
    exact necessary u v
  · intro ok N
    obtain ⟨t,lo,_,u,v⟩ := align (Nat.lcm_pos A.positive B.positive) C.positive ok N
    exact ⟨t,lo,u,v⟩

/-- All residues are sampled recurrently precisely when the two routes
can meet and their meeting interval is coprime to the comparison period. -/
theorem allPhases :
    (∀ r N, ∃ t, N ≤ t ∧ Meeting A B x t ∧ C.phase (Nat.repeat T t x) = r % C.period) ↔
    (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x ∧
      Nat.gcd (Nat.lcm A.period B.period) C.period = 1 := by
  constructor
  · intro every
    obtain ⟨s,_,h,_⟩ := every 0 0
    refine ⟨(accessible A B x).mp ⟨s,h⟩,?_⟩
    have next := (comparison A B C x h _).mp (every (C.phase (Nat.repeat T s x) + 1))
    rw [Nat.add_comm,Int.natCast_add,Int.add_sub_cancel] at next
    exact Nat.eq_one_of_dvd_one (Int.ofNat_dvd.mp next)
  · rintro ⟨ok,free⟩ r
    obtain ⟨s,h⟩ := (accessible A B x).mpr ok
    apply (comparison A B C x h r).mpr
    rw [free,Int.natCast_one]
    exact Int.one_dvd _

theorem Route.returns (N : Nat) :
    ∃ t, N ≤ t ∧ A.phase (Nat.repeat T t x) = 0 := by
  obtain ⟨t,lo,u,_⟩ := (recurrent A A x).mpr (by rw [Int.sub_self]; exact Int.dvd_zero _) N
  exact ⟨t,lo,u⟩

/- Two finite rings, advanced simultaneously. -/
def turn (y : Fin 4 × Fin 6) : Fin 4 × Fin 6 := (y.1 + 1, y.2 + 1)

def short : Route turn where
  period := 4
  positive := by decide
  phase y := y.1.val
  reduced y := y.1.isLt
  advance _ := rfl

def long : Route turn where
  period := 6
  positive := by decide
  phase y := y.2.val
  reduced y := y.2.isLt
  advance _ := rfl

/-- Starting one step apart, both parts return indefinitely, yet
there is no first contact. -/
theorem apart :
    (∀ N, ∃ t, N ≤ t ∧ short.phase (Nat.repeat turn t (0,1)) = 0) ∧
    (∀ N, ∃ t, N ≤ t ∧ long.phase (Nat.repeat turn t (0,1)) = 0) ∧
    ¬ ∃ t, Meeting short long (0,1) t := by
  refine ⟨short.returns _,long.returns _,?_⟩
  rw [accessible]
  decide

/-- Changing just the second initial phase gives one meeting per
twelve steps, with the first at step four. -/
theorem aligned (t : Nat) : Meeting short long (0,2) t ↔ t % 12 = 4 :=
  spacing short long (0,2) (s := 4) ⟨rfl,rfl⟩ t

end UHM.JunctionAccess

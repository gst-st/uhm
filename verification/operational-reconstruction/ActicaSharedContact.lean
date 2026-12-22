import ActicaReturnPace
import ActicaReturnFamily
import InquiryReserve
set_option autoImplicit false

/-! A local competition experiment. Count admissions of copies to
a shared site, not freely multiplying descendants. The input is the
three observed contact streams, with no period supplied to the site. -/
namespace UHM.ActicaSharedContact
open OperationalNetwork.Actica.Autonomy
open ContactTransport ActicaReturnControls ActicaReturnLineage ActicaReturnPace

variable {X : Type} {xs : List X} {L : X → X → X} {a b : X} {p q d : Nat}

/-- An unchanged response is forced if every use behind a common
injective action must reproduce the reference effect. -/
theorem compatible [DecidableEq X] (full : ∀ x, x ∈ xs) (law : Law L) (s : X) (i : Nat) :
    (∀ z, L s (L (run (L a) (i+1) b) z) = L s (L b z)) ↔ matchAt xs L a b i = true := by
  rw [readback full]
  exact ⟨fun h => funext fun z => law.cancel s (h z),fun h z => by rw [h]⟩

open OperationalNetwork.Inquiry.Reserve in
/-- Two separate copies fit individually but not jointly exactly
at a single remaining blank. No recycling inside the contact. -/
theorem contention (stock copies : Nat) :
    (Feasible ⟨stock,copies⟩ [.copy] ∧ ¬ Feasible ⟨stock,copies⟩ [.copy,.copy]) ↔
    stock = 1 := by
  cases stock with
  | zero =>
    constructor
    · rintro ⟨⟨y,h⟩,_⟩
      change none = some y at h
      contradiction
    · intro h; contradiction
  | succ n =>
    cases n with
    | zero =>
      refine ⟨fun _ => rfl,fun _ => ⟨⟨⟨0,copies+1⟩,rfl⟩,?_⟩⟩
      rintro ⟨y,h⟩
      change none = some y at h
      contradiction
    | succ n =>
      exact ⟨fun h => False.elim (h.2 ⟨⟨n,copies+2⟩,rfl⟩),fun h => False.elim (Nat.noConfusion (Nat.succ.inj h))⟩

/-- Deterministic anonymous decision with no side input. The second
output uses the same rule with arguments swapped. Non-idling applies
only to an uncontested request. A simultaneous tie cannot be broken
without additional structure. -/
structure Admissible (f : Bool → Bool → Bool) : Prop where
  valid : ∀ x y, f x y = true → x = true
  exclusive : ∀ x y, f x y = true → f y x ≠ true
  serve : f true false = true

def accept (x y : Bool) := x && !y

theorem localRule (f : Bool → Bool → Bool) : Admissible f ↔ f = accept := by
  constructor
  · intro h
    funext x y
    cases x with
    | false =>
      exact Bool.eq_false_iff.mpr (fun eq => Bool.false_ne_true (h.valid false y eq))
    | true =>
      cases y
      · exact h.serve
      · exact Bool.eq_false_iff.mpr (fun eq => h.exclusive true true eq eq)
  · rintro rfl
    exact ⟨by decide,by decide,rfl⟩

/-- A mask indicates pulses at which the place is free. It may itself
be the observed reply of another source. -/
def count (z : Nat → Bool) (n : Nat) := ((List.range n).filter z).length
def demand (s x : Nat → Bool) (i : Nat) := s i && x i
def admitAt (s x y : Nat → Bool) (i : Nat) := s i && accept (x i) (y i)

variable {x y s : Nat → Bool}

theorem advance (z : Nat → Bool) (n : Nat) :
    count z (n+1) = count z n + (if z n then 1 else 0) := by
  unfold count
  rw [List.range_succ,List.filter_append,List.length_append]
  cases h : z n <;> simp [h]

/-- Each collision removes exactly one request from both counts. -/
theorem balance (s x y : Nat → Bool) (n : Nat) :
    count (admitAt s x y) n + count (demand s y) n =
    count (admitAt s y x) n + count (demand s x) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have e : (if admitAt s x y n then 1 else 0) + (if demand s y n then 1 else 0) =
        (if admitAt s y x n then 1 else 0) + (if demand s x n then 1 else 0) := by
      unfold admitAt demand accept
      cases s n <;> cases x n <;> cases y n <;> rfl
    rw [advance,advance,advance,advance]
    omega

def Period (x : Nat → Bool) (p : Nat) := ∀ i, x i = true ↔ p ∣ (i+1)

theorem measured [DecidableEq X] (full : ∀ x, x ∈ xs) (law : Law L)
    (first : First L a b p) : Period (matchAt xs L a b) p := due full law first

theorem joint (hs : Period s d) (hx : Period x p) :
    Period (demand s x) (Nat.lcm d p) := by
  intro i
  rw [demand,Bool.and_eq_true,hs,hx,Nat.lcm_dvd_iff]

private theorem nextDiv (n p : Nat) :
    (n+1)/p = n/p + if p ∣ n+1 then 1 else 0 := by
  by_cases z : p = 0
  · subst p
    simp
  have pos := Nat.pos_of_ne_zero z
  have lo := Nat.div_mul_le_self n p
  have hi : n < (n/p+1)*p := (Nat.div_lt_iff_lt_mul pos).mp (Nat.lt_succ_self (n/p))
  by_cases hit : p ∣ n+1
  · rw [ite_eq_left hit]
    have eq := Nat.mul_div_cancel' hit
    rw [Nat.mul_comm] at eq
    have higher : n/p < (n+1)/p := (Nat.div_lt_iff_lt_mul pos).mpr (by omega)
    have le : (n+1)/p ≤ n/p+1 := by
      apply Nat.le_of_not_gt
      intro lt
      have more := Nat.mul_lt_mul_of_pos_right lt pos
      omega
    omega
  · simp only [ite_eq_right hit, Nat.add_zero]
    apply Nat.div_eq_of_lt_le (by omega)
    have ne : n+1 ≠ (n/p+1)*p := fun eq => hit ⟨n/p+1,eq.trans (Nat.mul_comm _ _)⟩
    omega

theorem divide (hx : Period x p) (n : Nat) : count x n = n / p := by
  induction n with
  | zero => simp [count]
  | succ n ih => simp only [advance,ih,nextDiv,hx n]

/-- The denominator for each line is the least common multiple with
the source of openings. This holds at every pulse, even mid-cycle. -/
theorem comparison (hs : Period s d) (hx : Period x p) (hy : Period y q) (n : Nat) :
    count (admitAt s y x) n ≤ count (admitAt s x y) n ↔
      n / Nat.lcm d q ≤ n / Nat.lcm d p := by
  have eq := balance s x y n
  rw [divide (joint hs hx),divide (joint hs hy)] at eq
  constructor <;> intro le <;> omega

/-- Strict reversal for an environment whose openings track the
second line. No grant to the first, even if it has the shorter period. -/
theorem reversal (hx : Period x p) (hy : Period y q)
    (pos : 0 < q) (miss : ¬ p ∣ q) :
    (∀ n, count (admitAt y x y) n = 0) ∧ 0 < count (admitAt y y x) q := by
  have never (n : Nat) : count (admitAt y x y) n = 0 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [advance,ih]
      unfold admitAt accept
      cases y n <;> simp
  have hot := (hy (q-1)).mpr (by rw [Nat.sub_add_cancel pos]; exact Nat.dvd_refl _)
  have cold := Bool.eq_false_iff.mpr (fun eq => miss (by
    have h := (hx (q-1)).mp eq
    rwa [Nat.sub_add_cancel pos] at h))
  refine ⟨never,?_⟩
  have h := advance (admitAt y y x) (q-1)
  rw [Nat.sub_add_cancel pos] at h
  rw [h]
  simp [admitAt,accept,hot,cold]

/-- Exact order across arbitrary supplies, including irregular and
correlated ones. The necessity uses just one realizable response stream. -/
theorem robust (hx : Period x p) (hy : Period y q) (pos : 0 < q) :
    (∀ z n, count (admitAt z y x) n ≤ count (admitAt z x y) n) ↔ p ∣ q := by
  constructor
  · intro h
    exact Decidable.byContradiction fun miss =>
      let ⟨zero,won⟩ := reversal hx hy pos miss
      Nat.not_lt_of_ge ((zero q) ▸ h y q : count (admitAt y y x) q ≤ 0) won
  · intro divides z n
    have never (i : Nat) : admitAt z y x i = false := by
      apply Bool.eq_false_iff.mpr
      intro hit
      have pair := (Bool.and_eq_true _ _).mp ((Bool.and_eq_true _ _).mp hit).2
      have yes := (hx i).mpr (Nat.dvd_trans divides ((hy i).mp pair.1))
      simp [yes] at pair
    have no (j : Nat) : count (admitAt z y x) j = 0 := by
      induction j with
      | zero => rfl
      | succ k ih => rw [advance,ih,never]; rfl
    rw [no]
    exact Nat.zero_le _

/-- No line has a universally safe period against *all* realizable
contenders and supply streams. One can take a fresh independent
copy of the contender for the common supply clock. -/
theorem challenger (hx : Period x p) (large : 2 ≤ p) :
    ∃ (n : Nat) (M : Fin n → Fin n → Fin n) (c e : Fin n),
    Control M c e ∧ First M c e (p+1) ∧
    let r := matchAt (List.finRange n) M c e
    (∀ t, count (admitAt r x r) t = 0) ∧ 0 < count (admitAt r r x) (p+1) := by
  obtain ⟨n,M,c,e,_,ctrl,first,_⟩ := ActicaReturnFamily.every (p+1) (by omega)
  refine ⟨n,M,c,e,ctrl,first,?_⟩
  apply reversal hx (measured (fun u : Fin n => List.mem_finRange u) ctrl.law first) (by omega)
  intro a
  have h : p ∣ 1 := (Nat.dvd_add_iff_right (Nat.dvd_refl p)).mpr a
  have le := Nat.le_of_dvd (by decide) h
  omega

/-- A priority bit or an extra communication round is required
if the deterministic site must also serve a tie. -/
theorem draw {f : Bool → Bool → Bool} (h : Admissible f) :
    f true true = false := Bool.eq_false_iff.mpr (fun e => h.exclusive _ _ e e)

/-! A shared opening can be used for a temporary copy and then
returned. Reusing a blank cannot be counted as accumulating offspring. -/
namespace Site
open OperationalNetwork.Inquiry.Reserve

def useOne (s x y : Nat → Bool) (i : Nat) : List Event :=
  if admitAt s x y i || admitAt s y x i then [.copy,.recycle] else []

def logbook (s x y : Nat → Bool) (n : Nat) :=
  (List.range n).flatMap (useOne s x y)

theorem recycled (s x y : Nat → Bool) (n : Nat) :
    OperationalNetwork.Inquiry.Reserve.run ⟨1,0⟩ (logbook s x y n) = some ⟨1,0⟩ ∧
    inflow (logbook s x y n) = 0 ∧
    made (logbook s x y n) = count (admitAt s x y) n + count (admitAt s y x) n := by
  induction n with
  | zero => exact ⟨rfl,rfl,rfl⟩
  | succ n ih =>
    have single :
        OperationalNetwork.Inquiry.Reserve.run ⟨1,0⟩ (useOne s x y n) = some ⟨1,0⟩ ∧
        inflow (useOne s x y n) = 0 ∧
        made (useOne s x y n) =
          (if admitAt s x y n then 1 else 0) + (if admitAt s y x n then 1 else 0) := by
      unfold useOne admitAt accept
      cases s n <;> cases x n <;> cases y n <;> exact ⟨rfl,rfl,rfl⟩
    have grow : logbook s x y (n+1) = logbook s x y n ++ useOne s x y n := by
      simp [logbook,List.range_succ]
    rw [grow,run_append,ih.1,Option.bind_some,single.1,inflow_append,ih.2.1,single.2.1,
        made_append,ih.2.2,single.2.2,advance,advance]
    exact ⟨rfl,rfl,by omega⟩

end Site
end UHM.ActicaSharedContact

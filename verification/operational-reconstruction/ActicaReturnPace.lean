import ActicaReturnLineage
set_option autoImplicit false

/-! Two lines can experience different numbers of pulses between
censuses. Count observed matches, with no period or regularity assumed.
Monotone pulse counts give the physical case. -/
namespace UHM.ActicaReturnPace
open ActicaReturnControls ActicaReturnLineage ContactTransport
open OperationalNetwork.Inquiry.Lineage OperationalNetwork.Actica.Autonomy

variable {X Y : Type} [DecidableEq X] [DecidableEq Y]
variable {xs : List X} {ys : List Y} {L : X → X → X} {M : Y → Y → Y}
variable {a b : X} {c d : Y} {B m n p q : Nat}

def matchesBy (xs : List X) (L : X → X → X) (a b : X) (i : Nat) :=
  ((List.range i).filter (matchAt xs L a b)).length

def Ahead (u v : Nat → Nat) :=
  ∀ gap, ∃ k, ∀ i ≥ k, v i + gap ≤ u i

def Dwindles (m n : Nat) (f g : Nat → List Nat) (s t : Nat → Nat) :=
  ∀ r : Nat, ∃ k, ∀ i ≥ k,
    (r+1) * size n (history g (t i)) <
    (together m n (history f (s i)) (history g (t i))).length

theorem observed (xs : List X) (L : X → X → X) (a b : X) (B i : Nat) :
    gain (history (slots xs L a b B) i) = B ^ matchesBy xs L a b i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    unfold history matchesBy at *
    rw [List.range_succ,List.map_append,gain_append,ih,List.filter_append,List.length_append]
    cases e : matchAt xs L a b i <;>
      simp [gain_cons,gain_nil,slots,e,Nat.pow_succ]

theorem criterion (hm : 0 < m) (hn : 0 < n) (many : 1 < B) (s t : Nat → Nat) :
    Dwindles m n (slots xs L a b B) (slots ys M c d B) s t ↔
      Ahead (matchesBy xs L a b ∘ s) (matchesBy ys M c d ∘ t) := by
  let u := matchesBy xs L a b ∘ s
  let v := matchesBy ys M c d ∘ t
  simp only [Dwindles,together_length,Nat.succ_mul,Nat.add_lt_add_iff_right,
    size_eq,observed]
  constructor
  · intro win gap
    obtain ⟨k,pass⟩ := win (m*B^gap)
    refine ⟨k,fun i hi => ?_⟩
    apply Nat.le_of_not_gt
    intro lt
    have fail : m*B^(u i) ≤ m*B^(v i + gap) :=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by omega) (Nat.le_of_lt lt))
    rw [Nat.add_comm,Nat.pow_add,← Nat.mul_assoc] at fail
    exact Nat.not_lt_of_le (Nat.le_trans fail
      (Nat.mul_le_mul_left _ (Nat.le_mul_of_pos_left _ hn))) (pass i hi)
  · intro lead r
    obtain ⟨gap,grows⟩ := outgrows many (r*n)
    have more := grows gap (Nat.le_refl _)
    rw [Nat.one_pow,Nat.mul_one] at more
    obtain ⟨k,wide⟩ := lead gap
    refine ⟨k,fun i hi => ?_⟩
    change r*(n*B^(v i)) < m*B^(u i)
    calc
      _ = r*n*B^(v i) := (Nat.mul_assoc _ _ _).symm
      _ < B^gap*B^(v i) := Nat.mul_lt_mul_of_pos_right more (Nat.pow_pos (by omega))
      _ = B^(v i + gap) := by rw [Nat.add_comm,Nat.pow_add]
      _ ≤ B^(u i) := Nat.pow_le_pow_right (by omega) (wide i hi)
      _ ≤ _ := Nat.le_mul_of_pos_left _ hm

theorem count (full : ∀ x, x ∈ xs) (law : Law L) (first : First L a b p) (k : Nat) :
    matchesBy xs L a b (p*k) = k := by
  have e := (observed xs L a b 2 (p*k)).symm.trans
    (gain_cycles (cycle full law first (show 0 < 2 by decide)) k)
  have mono {i j : Nat} (lt : i < j) : 2^i < (2:Nat)^j := by
    have next : 2^(i+1) ≤ 2^j := Nat.pow_le_pow_right (by decide) lt
    rw [Nat.pow_succ] at next
    have pos : 0 < (2:Nat)^i := Nat.pow_pos (by decide)
    omega
  exact Nat.le_antisymm (Nat.le_of_not_gt (fun h => (Nat.ne_of_lt (mono h)) e.symm))
    (Nat.le_of_not_gt (fun h => (Nat.ne_of_lt (mono h)) e))

omit [DecidableEq X] in
theorem shifted (law : Law L) (first : First L a b p) (u j : Nat) :
    L (run (L a) (p*u+j) b) = L (run (L a) j b) := by
  have returns (j : Nat) : L (run (L a) (p+j) b) = L (run (L a) j b) := by
    induction j with
    | zero => exact first.2.1
    | succ j ih =>
      rw [← Nat.add_assoc,append (L a) (p+j) 1,
        append (L a) j 1]
      apply (law.unique a _ _).mp
      intro x
      change L (L a (run (L a) (p+j) b)) (L a x) = _
      rw [law.moves,ih]
  induction u with
  | zero => rw [Nat.mul_zero,Nat.zero_add]
  | succ u ih => rw [Nat.mul_succ,Nat.add_comm (p*u),Nat.add_assoc,returns,ih]

theorem due (full : ∀ x, x ∈ xs) (law : Law L) (first : First L a b p) (i : Nat) :
    matchAt xs L a b i = true ↔ p ∣ (i+1) := by
  rw [readback full, Nat.dvd_iff_mod_eq_zero]
  have eq := shifted law first ((i+1)/p) ((i+1)%p)
  rw [Nat.div_add_mod] at eq
  rw [eq]
  constructor
  · intro back
    exact Nat.eq_zero_of_not_pos (fun pos => first.2.2 _ pos (Nat.mod_lt _ first.1) back)
  · intro h
    rw [h]
    rfl

theorem count_all (full : ∀ x, x ∈ xs) (law : Law L) (first : First L a b p) (k : Nat) :
    matchesBy xs L a b k = k / p := by
  have rest (j : Nat) (lt : j < p) :
      matchesBy xs L a b (p*(k/p)+j) = k/p := by
    induction j with
    | zero => exact count full law first (k/p)
    | succ j ih =>
      let i := p*(k/p)+j
      have miss : matchAt xs L a b i = false := by
        apply Bool.eq_false_iff.mpr
        intro hit
        have h := (readback full).mp hit
        unfold i at h
        rw [Nat.add_assoc,shifted law first] at h
        exact first.2.2 (j+1) (Nat.succ_pos _) lt h
      change matchesBy xs L a b (i+1) = _
      have prior : matchesBy xs L a b i = k/p := ih (by omega)
      unfold matchesBy at prior ⊢
      simp [List.range_succ, List.filter_append,miss,prior]
  have e := rest (k%p) (Nat.mod_lt _ first.1)
  rwa [Nat.div_add_mod] at e

/-- The calendars enter the result only through completed cycles.
The theorem holds at all census sequences, also across idle spans. -/
theorem calendars (full : ∀ x, x ∈ xs) (cover : ∀ y, y ∈ ys)
    (law : Law L) (other : Law M) (first : First L a b p) (second : First M c d q)
    (hm : 0 < m) (hn : 0 < n) (many : 1 < B) (s t : Nat → Nat) :
    Dwindles m n (slots xs L a b B) (slots ys M c d B) s t ↔
      Ahead (fun i => s i / p) (fun i => t i / q) := by
  rw [criterion hm hn many]
  simp only [Ahead,Function.comp_apply,count_all full law first,count_all cover other second]

/-- Equal yield can favour any first period. The first source
experiences two cycles per census interval and the second one.
No intermediate birth or missed pulse is dropped from the census. -/
theorem doubled (full : ∀ x, x ∈ xs) (cover : ∀ y, y ∈ ys) (law : Law L)
    (other : Law M) (first : First L a b p) (second : First M c d q)
    (hm : 0 < m) (hn : 0 < n) (many : 1 < B) :
    Dwindles m n (slots xs L a b B) (slots ys M c d B)
      (fun i => p * (2*i)) (fun i => q*i) := by
  apply (criterion hm hn many _ _).mpr
  intro gap
  refine ⟨gap,fun i hi => ?_⟩
  simp only [Function.comp_apply,count full law first,count cover other second]
  omega

end UHM.ActicaReturnPace

import LawRescaling
set_option autoImplicit false

/-! Scale selection with defects. A uniform bound on the threshold
offset is allowed, with no periodicity or probability law on the source.
The phase error uses each origin in a full period once. -/
namespace UHM.LawScale
variable {p : Int → Int} {b : Nat}

def clip (i j : Int) (n : Nat) := max j (min (j+n) i)
def Bounded (p : Int → Int) (c : Int) :=
  ∀ i, i-c ≤ p i ∧ p i ≤ i+c
def Travel (p : Int → Int) (r : Bool) (L : Int) :=
  ∀ i n, addr p r i n ≤ i+L
def Live (p : Int → Int) (r : Bool) := r = true ∧ ∀ i, i < p i

theorem motion (p : Int → Int) (r : Bool) (i : Int) (n : Nat) :
    i ≤ addr p r i n ∧ addr p r i n ≤ i+n := by
  induction n with
  | zero => rw [addr]; constructor <;> omega
  | succ n ih =>
    rw [addr]
    unfold gate tick
    cases r <;> simp only [Bool.false_eq_true,↓reduceIte] <;> constructor <;> omega

theorem pinned (p : Int → Int) (r : Bool) (i : Int) (n : Nat)
    (short : addr p r i n < i+n) :
    ∀ m, addr p r i m ≤ i+n := by
  have step : ∀ t, addr p r i t < i+t → addr p r i (t+1) = addr p r i t := by
    intro t
    induction t with
    | zero => rw [addr]; intro h; omega
    | succ t ih =>
      intro miss
      by_cases h : addr p r i t < i+t
      · rw [addr,ih h]
        exact ih h
      have a := motion p r i t
      have eq : addr p r i (t+1) = addr p r i t := by
        rw [addr] at miss ⊢
        unfold gate tick at miss ⊢
        cases r <;> simp only [Bool.false_eq_true,↓reduceIte] at miss ⊢
        split at miss <;> split <;> omega
      rw [addr,eq]
      exact eq
  intro m
  by_cases h : m ≤ n
  · have := motion p r i m; omega
  have stable (d : Nat) : addr p r i (n+d) = addr p r i n := by
    induction d with
    | zero => rfl
    | succ d ih =>
      rw [Nat.add_succ,step (n+d) (by omega),ih]
  have := stable (m-n)
  rw [show n+(m-n)=m by omega] at this
  omega

/-- After the initial gap is accounted for, errors in the local gate
do not add up. A single offset bound controls every history length. -/
theorem tracking {c : Int} (h : Bounded p c) (r : Bool) (i j : Int) (n : Nat) :
    let target := clip (addr p r i n) j n
    target-c ≤ block p r i j n ∧ block p r i j n ≤ target+c := by
  have nn : 0 ≤ c := by have := h 0; omega
  simp only [clip]
  induction n with
  | zero => simp only [block,addr]; constructor <;> omega
  | succ n ih =>
    have hp := h (addr p r i n)
    have bound := bounds p r i j n
    have move : addr p r i n ≤ addr p r i (n+1) ∧
        addr p r i (n+1) ≤ addr p r i n+1 := by
      rw [addr]
      unfold gate tick
      cases r <;> simp only [Bool.false_eq_true,↓reduceIte] <;> constructor <;> omega
    rw [block,gate,tick]
    by_cases ok : block p r i j n < p (addr p r i n)
    · rw [ite_eq_left ok]; constructor <;> omega
    rw [ite_eq_right ok]
    have link : addr p r i (n+1) ≤ addr p r i n ∨
        addr p r i (n+1) ≤ p (addr p r i n) := by
      rw [addr]
      unfold gate tick
      cases r <;> simp only [Bool.false_eq_true,↓reduceIte] <;> first | omega | split <;> omega
    constructor <;> omega

def sumPhase (f : Int → Int) (a : Int) : Nat → Int
  | 0 => 0
  | n+1 => sumPhase f a n + f (a+n)

theorem shiftSum (f : Int → Int) (a : Int) (n : Nat) :
    sumPhase f (a+1) n - sumPhase f a n = f (a+n) - f a := by
  induction n with
  | zero => simp [sumPhase]
  | succ n ih =>
    rw [sumPhase,sumPhase, show a+1+n=a+↑(n+1) by omega]
    omega

theorem bin_sum (hb : 0 < b) (a : Int) : sumPhase (bin b 0) a b = a := by
  have diff (x) : sumPhase (bin b 0) (x+1) b = sumPhase (bin b 0) x b+1 := by
    have t := shiftSum (bin b 0) x b
    rw [bin_step hb] at t
    omega
  have zero (n : Nat) (le : n ≤ b) : sumPhase (bin b 0) 0 n = 0 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [sumPhase,ih (by omega)]
      simp only [Int.zero_add]
      unfold bin
      rw [Int.add_zero]
      exact Int.ediv_eq_zero_of_lt (by omega) (by omega)
  have start := zero b (Nat.le_refl _)
  cases a with
  | ofNat n =>
    change sumPhase (bin b 0) (↑n) b = (↑n:Int)
    induction n with
    | zero => exact start
    | succ n ih => rw [Int.natCast_succ,diff,ih]
  | negSucc n =>
    induction n with
    | zero =>
      have h := diff (-1)
      rw [show (-1:Int)+1=0 by decide] at h
      change sumPhase (bin b 0) (-1) b = -1
      omega
    | succ n ih =>
      have h := diff (Int.negSucc (n+1))
      rw [show Int.negSucc (n+1)+1 = Int.negSucc n by omega] at h
      omega

def dist (x y : Int) := max (x-y) (y-x)

theorem divided (hb : 0 < b) (a x y : Int) :
    sumPhase (fun r => dist (bin b r x) (bin b r y)) a b = dist x y := by
  have aux (u v : Int) (le : v ≤ u) (n : Nat) :
      sumPhase (fun r => dist (bin b r u) (bin b r v)) a n =
      sumPhase (bin b 0) (u+a) n - sumPhase (bin b 0) (v+a) n := by
    induction n with
    | zero => simp [sumPhase]
    | succ n ih =>
      simp only [sumPhase,ih]
      have h : (v+(a+n))/(b:Int) ≤ (u+(a+n))/(b:Int) :=
        Int.ediv_le_ediv (by omega) (by omega)
      unfold bin dist
      simp only [Int.add_zero,Int.add_assoc]
      omega
  by_cases h : y ≤ x
  · rw [aux x y h,bin_sum hb,bin_sum hb]; unfold dist; omega
  rw [show (fun r => dist (bin b r x) (bin b r y)) =
      (fun r => dist (bin b r y) (bin b r x)) by funext r; unfold dist;omega,
    aux y x (by omega),bin_sum hb,bin_sum hb]
  unfold dist;omega

/-- A complete sweep of lattice origins. The mean loss is loss / b. -/
def loss (p : Int → Int) (r : Bool) (H : Table) (b : Nat) (i j a : Int) :=
  sumPhase (fun s => dist (bin b s (block p r i j b)) (H (bin b s i) (bin b s j))) a b

theorem loss_offset (hb : 0 < b) (p : Int → Int) (r : Bool) (k i j a : Int) :
    loss p r (gate (offset k)) b i j a = dist (block p r i j b) (clip (i+k*b) j b) := by
  rw [← divided hb a]
  unfold loss
  congr 1
  funext s
  unfold clip
  rw [bin_clip hb,bin_add hb]
  rfl

variable {r : Bool} {H G : Table} {c L : Int}

theorem live_cost (hb : 0 < b) (h : Bounded p c) (live : Live p r) (i j a : Int) :
    loss p r (gate (offset 1)) b i j a ≤ c := by
  obtain ⟨rfl,moves⟩ := live
  have t := tracking h true i j b
  rw [running moves] at t
  rw [loss_offset hb,Int.one_mul]
  unfold dist
  omega

theorem stopped_cost (hb : 0 < b) (h : Bounded p c) (stop : Travel p r L) (i j a : Int) :
    loss p r (gate (offset 0)) b i j a ≤ c+L := by
  have t := tracking h r i j b
  have lo := motion p r i b
  have hi := stop i b
  rw [loss_offset hb,Int.zero_mul,Int.add_zero]
  unfold clip at t ⊢
  unfold dist
  omega

private theorem sum_lower {a : Int} {n : Nat} {f : Int → Int}
    (hi : ∀ s, a ≤ s → s < a+n → 1 ≤ f s) : (n : Int) ≤ sumPhase f a n := by
  induction n with
  | zero => rw [sumPhase]; omega
  | succ n ih =>
    have pre := ih (fun s l u => hi s l (by omega))
    have last := hi (a+n) (by omega) (by omega)
    rw [sumPhase]
    omega

private theorem add_sum (a : Int) (n : Nat) (f g : Int → Int) :
    sumPhase (fun s => f s + g s) a n = sumPhase f a n + sumPhase g a n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [sumPhase,ih,Int.add_assoc,Int.add_comm,Int.add_left_comm]

def Good (p : Int → Int) (r : Bool) (H : Table) (b : Nat) :=
  ∀ i j a, 2 * loss p r H b i j a < (b : Int)

theorem unique_good (hb : 0 < b) (h : Good p r H b) (g : Good p r G b) : H = G := by
  funext x y
  by_cases e : H x y = G x y
  · exact e
  have low : (b:Int) ≤ loss p r H b (x*b) (y*b) 0 + loss p r G b (x*b) (y*b) 0 := by
    unfold loss
    rw [← add_sum]
    apply sum_lower
    intro s l u
    have flat (z : Int) : bin b s (z*b) = z := by
      unfold bin
      rw [Int.add_comm,Int.add_mul_ediv_right _ _ (by omega),Int.ediv_eq_zero_of_lt l (by omega)]
      omega
    rw [flat x,flat y]
    unfold dist
    omega
  have := h (x*b) (y*b) 0
  have := g (x*b) (y*b) 0
  omega

/-- A coexistence witness works against every proposed table, without
boundedness, a fitted offset or assumptions on the other entries. -/
theorem diagonal_conflict (hb : 0 < b) (H : Table) (i : Int) {k : Int}
    (run : addr p true i b = i+k*b) (wrong : H 0 0 ≠ k) :
    (b:Int) ≤ loss p true H b i i (-i) := by
  apply sum_lower
  intro s l u
  have flat : bin b s i = 0 := Int.ediv_eq_zero_of_lt (by omega) (by omega)
  rw [self,run,bin_add hb,flat]
  unfold dist
  omega

theorem stop_at {i : Int} (h : p i ≤ i) (n : Nat) : addr p true i n = i := by
  induction n with
  | zero => rfl
  | succ n ih => rw [addr,ih]; simp [gate,tick,Int.not_lt.mpr h]

theorem regimes (hb : 0 < b) (small : ∀ i, loss p r H b i i (-i) < (b:Int)) :
    Live p r ∨ Travel p r b := by
  cases r with
  | false =>
    right
    intro i n
    rw [held]
    omega
  | true =>
    by_cases z : H 0 0 = 0
    · right
      intro i n
      apply pinned p true i b _ n
      have := motion p true i b
      by_cases e : addr p true i b = i+b
      · have bad := diagonal_conflict (p := p) hb H i (k := 1)
          (by rw [e,Int.one_mul]) (by omega)
        have := small i
        omega
      omega
    left
    refine ⟨rfl,?_⟩
    intro i
    by_cases moving : i < p i
    · exact moving
    have bad := diagonal_conflict (p := p) hb H i (k := 0)
      (by rw [stop_at (i := i) (by omega),Int.zero_mul,Int.add_zero]) z
    have := small i
    omega

/-- For every requested reciprocal precision there is a scale above
which it holds simultaneously for every pair and every origin sweep. -/
def Emerges (p : Int → Int) (r : Bool) (H : Table) :=
  ∀ m : Nat, ∃ n : Nat, ∀ b : Nat, n < b → ∀ i j a, (m:Int) * loss p r H b i j a < (b:Int)

theorem from_bound (bound : ∀ b : Nat, 0 < b → ∀ i j a, loss p r H b i j a ≤ c) :
    Emerges p r H := by
  intro m
  refine ⟨((m:Int)*c).toNat,?_⟩
  intro b hb i j a
  have := Int.mul_le_mul_of_nonneg_left (bound b (by omega) i j a) (Int.natCast_nonneg m)
  omega

theorem unique_limit (h : Emerges p r H) (g : Emerges p r G) : H = G := by
  obtain ⟨n,hn⟩ := h 2
  obtain ⟨m,hm⟩ := g 2
  exact unique_good (b := n+m+1) (by omega) (hn _ (by omega)) (hm _ (by omega))

theorem emergence (h : Bounded p c) :
    Emerges p r H ↔ (Live p r ∧ H = gate (offset 1)) ∨
      ((∃ L, Travel p r L) ∧ H = gate (offset 0)) := by
  have moving (l : Live p r) := from_bound (fun _ hb => live_cost hb h l)
  have halted (e : ∃ L, Travel p r L) : Emerges p r (gate (offset 0)) := by
    obtain ⟨_,t⟩ := e
    exact from_bound (fun _ hb => stopped_cost hb h t)
  constructor
  · intro ok
    obtain ⟨n,hn⟩ := ok 1
    have small (i : Int) := hn (n+1) (by omega) i i (-i)
    simp only [Int.natCast_one,Int.one_mul] at small
    rcases regimes (b := n+1) (by omega) small with l|t
    · exact Or.inl ⟨l,unique_limit ok (moving l)⟩
    · exact Or.inr ⟨⟨_,t⟩,unique_limit ok (halted ⟨_,t⟩)⟩
  rintro (⟨l,rfl⟩|⟨e,rfl⟩)
  · exact moving l
  exact halted e

end UHM.LawScale

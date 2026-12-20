import Std
set_option autoImplicit false

/-! An operational selection test on an integer chain. Both the microscopic
threshold and the entire macroscopic table are unknown. A block uses either
a frozen address or a repeated self-application of that address. -/
namespace UHM.LawScale

abbrev Table := Int → Int → Int
def tick (a j : Int) := if j < a then j+1 else j
def gate (p : Int → Int) (i j : Int) := tick (p i) j
def offset (k : Int) (i : Int) := i+k

def addr (p : Int → Int) (renew : Bool) (i : Int) : Nat → Int
  | 0 => i
  | n+1 => let a := addr p renew i n; if renew then gate p a a else a

def block (p : Int → Int) (renew : Bool) (i j : Int) : Nat → Int
  | 0 => j
  | n+1 => gate p (addr p renew i n) (block p renew i j n)

def bin (b : Nat) (r i : Int) := (i+r)/(b:Int)

/-- One table, every placement of the spatial origin, no chosen phase. -/
def Exact (p : Int → Int) (renew : Bool) (b : Nat) (H : Table) :=
  ∀ i j r, bin b r (block p renew i j b) = H (bin b r i) (bin b r j)

variable {p : Int → Int} {renew : Bool} {b : Nat} {H : Table}

theorem bounds (p : Int → Int) (r : Bool) (i j : Int) (n : Nat) :
    j ≤ block p r i j n ∧ block p r i j n ≤ j+n := by
  induction n with
  | zero => rw [block]; constructor <;> omega
  | succ n ih => rw [block,gate,tick]; split <;> constructor <;> omega

theorem full_first (p : Int → Int) (r : Bool) (i j : Int) (n : Nat)
    (pos : 0 < n) (h : block p r i j n = j+n) : j < p i := by
  induction n with
  | zero => omega
  | succ n ih =>
    have u := bounds p r i j n
    rw [block,gate,tick] at h
    by_cases e : n=0
    · subst n
      change (if j < p i then j+1 else j) = j + (1:Int) at h
      by_cases lt : j < p i
      · exact lt
      rw [ite_eq_right lt] at h
      omega
    apply ih (by omega)
    split at h <;> omega

/-- The largest threshold reached anywhere in a nonempty block controls
whether a signal moves at all. The address trajectory ignores that signal. -/
theorem wall (p : Int → Int) (r : Bool) (i : Int) (n : Nat) :
    ∃ w : Int, ∀ j, block p r i j (n+1) = j ↔ w ≤ j := by
  induction n with
  | zero =>
    refine ⟨p i,fun j => ?_⟩
    change (if j < p i then j+1 else j) = j ↔ p i ≤ j
    split <;> constructor <;> intro <;> omega
  | succ n ih =>
    obtain ⟨w,hw⟩ := ih
    refine ⟨max w (p (addr p r i (n+1))), fun j => ?_⟩
    have := (bounds p r i j (n+1)).1
    constructor
    · intro rest
      rw [block,gate,tick] at rest
      have prev := (hw j).mp (by split at rest <;> omega)
      split at rest <;> omega
    intro rest
    have prev := (hw j).mpr (by omega)
    rw [block,prev,gate,tick,ite_eq_right (by omega)]

theorem immobile (i j : Int) (stop : block p renew i j b = j)
    (n : Nat) (lt : n < b) : p (addr p renew i n) ≤ j := by
  induction b with
  | zero => omega
  | succ b ih =>
    have := (bounds p renew i j b).1
    rw [block,gate,tick] at stop
    by_cases e : n=b
    · subst n; split at stop <;> omega
    apply ih (by split at stop <;> omega) (by omega)

private theorem locate {x k r : Int} (hb : 0 < b) :
    bin b r x = k ↔ k*b ≤ x+r ∧ x+r < k*b+b := by
  have pos : (0:Int) < ↑b := by omega
  unfold bin
  rw [show k*(b:Int)+b=(k+1)*(b:Int) by rw [Int.add_mul,Int.one_mul],
    ← Int.le_ediv_iff_mul_le pos,← Int.ediv_lt_iff_lt_mul pos]
  constructor
  · intro e; constructor <;> omega
  · intro e; omega

private theorem endBin (hb : 0 < b) (a z : Int) (hz : 0 ≤ z) (le : z ≤ b) :
    bin b (a*b + b-1) z = if z=0 then a else a+1 := by
  split
  · apply (locate hb).mpr; constructor <;> omega
  · apply (locate hb).mpr; rw [Int.add_mul,Int.one_mul]; constructor <;> omega

/-- No macroscopic response shape is postulated. One origin places
the two incident sites at the right ends of their bins. -/
theorem macroShape (hb : 0 < b) (law : Exact p renew b H) :
    ∃ K, H = gate (offset K) := by
  obtain ⟨n,e⟩ : ∃ n, b=n+1 := ⟨b-1,by omega⟩
  obtain ⟨w,hw⟩ := wall p renew 0 n
  rw [←e] at hw
  refine ⟨(w+b-1)/(b:Int),?_⟩
  funext x y
  let j := (y-x)*(b:Int)
  let r := x*(b:Int)+b-1
  have input : j+r=y*(b:Int)+b-1 := by unfold j r; rw [Int.sub_mul]; omega
  have x0 : bin b r 0=x := (locate hb).mpr (by unfold r; constructor <;> omega)
  have yj : bin b r j=y := (locate hb).mpr (by constructor <;> omega)
  have lim := bounds p renew 0 j b
  let z := block p renew 0 j b-j
  have out : bin b r (block p renew 0 j b) = bin b (y*b+b-1) z := by
    unfold bin; rw [show block p renew 0 j b+r=z+(y*b+b-1) by unfold z; omega]
  have cmp := Int.le_ediv_iff_mul_le (a:=y-x+1) (b:=w+b-1)
    (show (0:Int)<↑b by omega)
  rw [Int.add_mul,Int.one_mul] at cmp
  have cond : y < x+(w+b-1)/(b:Int) ↔ j < w := by
    constructor
    · intro lt
      have := cmp.mp (by omega)
      unfold j; omega
    · intro lt
      unfold j at lt
      have := cmp.mpr (by omega)
      omega
  have eout := law 0 j r
  rw [x0,yj,out,endBin hb y z (by unfold z;omega) (by unfold z;omega)] at eout
  rw [←eout,gate,offset,tick]
  unfold z
  by_cases rest : block p renew 0 j b = j
  · have stop := (hw j).mp rest
    rw [rest,Int.sub_self,ite_eq_left rfl,ite_eq_right (fun h => Int.not_lt.mpr stop (cond.mp h))]
  have moves := cond.mpr (Int.lt_of_not_ge (fun h => rest ((hw j).mpr h)))
  rw [ite_eq_right (by omega : block p renew 0 j b - j ≠ 0),ite_eq_left moves]

/-- How much fine offset a one-step coarse threshold K requires.
A renewing, advancing source contributes b-1 ticks of its own. -/
def lift (renew : Bool) (b : Nat) (K : Int) :=
  if renew = true ∧ 0 < K then K*b - (b-1 : Int) else K*b

theorem edgeTests (hb : 0 < b) {K : Int}
    (law : Exact p renew b (gate (offset K))) (i : Int) :
    i+K*b-b < p i ∧ block p renew i (i+K*b) b = i+K*b := by
  have h := law i (i+K*b-b) (-i)
  have x : bin b (-i) i = 0 := (locate hb).mpr (by rw [Int.zero_mul]; constructor <;> omega)
  have y : bin b (-i) (i+K*b-b) = K-1 :=
    (locate hb).mpr (by rw [Int.sub_mul,Int.one_mul]; constructor <;> omega)
  rw [x,y,gate,offset,tick,ite_eq_left (by omega)] at h
  have u := (locate hb).mp (show bin b (-i) (block p renew i (i+K*b-b) b) = K by omega)
  have t := bounds p renew i (i+K*b-b) b
  have h' := law i (i+K*b) (b-1-i : Int)
  have x' : bin b (b-1-i : Int) i = 0 := (locate hb).mpr (by rw [Int.zero_mul]; constructor <;> omega)
  have y' : bin b (b-1-i : Int) (i+K*b) = K := (locate hb).mpr (by constructor <;> omega)
  rw [x',y',gate,offset,tick,ite_eq_right (by omega)] at h'
  have v := (locate hb).mp h'
  have z := (bounds p renew i (i+K*b) b).1
  exact ⟨full_first p renew i _ b hb (by omega), by omega⟩

theorem running (live : ∀ i, i < p i) (i : Int) (n : Nat) :
    addr p true i n = i+n := by
  induction n with
  | zero => simp [addr]
  | succ n ih =>
    rw [addr,ih]
    change tick (p (i+n)) (i+n) = _
    rw [tick,ite_eq_left (live _)]
    omega

theorem stationary (stop : ∀ i, p i ≤ i) (i : Int) (n : Nat) :
    addr p true i n = i := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [addr,ih]
    change tick (p i) i = _
    rw [tick,ite_eq_right (by have := stop i; omega)]

theorem held (p : Int → Int) (i : Int) (n : Nat) : addr p false i n = i := by
  induction n with
  | zero => rfl
  | succ n ih => simp [addr,ih]

private theorem still (i j : Int) (fixed : ∀ n, addr p renew i n = i)
    (off : p i ≤ j) (n : Nat) : block p renew i j n = j := by
  induction n with
  | zero => rfl
  | succ n ih => rw [block,fixed,ih,gate,tick,ite_eq_right (by omega)]

theorem microShape (hb : 0 < b) {K : Int}
    (law : Exact p renew b (gate (offset K))) :
    p = offset (lift renew b K) := by
  have stop (i) := (edgeTests hb law i).2
  have top (i) : p i ≤ i+K*b := immobile i _ (stop i) 0 hb
  funext i
  unfold offset lift
  split
  · rename_i h
    obtain ⟨rfl,positive⟩ := h
    have live (a) : a < p a := by
      have prod := Int.mul_le_mul_of_nonneg_right (show 1 ≤ K by omega)
        (Int.natCast_nonneg b)
      rw [Int.one_mul] at prod
      have := (edgeTests hb law a).1
      omega
    let a := i-((b:Int)-1)
    have endStep := immobile a _ (stop a) (b-1) (by omega)
    rw [running live,show a + ↑(b-1) = i by unfold a; omega] at endStep
    have := (edgeTests hb law i).1
    unfold a at endStep
    omega
  · rename_i h
    have fixed : ∀ n, addr p renew i n = i := by
      cases renew
      · exact held p i
      apply stationary
      intro a
      have prod := Int.mul_le_mul_of_nonneg_right (show K ≤ 0 by simp at h; omega)
        (Int.natCast_nonneg b)
      rw [Int.zero_mul] at prod
      have := top a
      omega
    have eq := law i (p i) (-i)
    rw [still i _ fixed (Int.le_refl _),gate,offset,tick,
      show bin b (-i) i = 0 from (locate hb).mpr (by rw [Int.zero_mul]; constructor <;> omega)] at eq
    have outside : K ≤ bin b (-i) (p i) := by split at eq <;> omega
    have lo := (Int.le_ediv_iff_mul_le (show (0:Int)<↑b by omega)).mp outside
    have := top i
    omega

theorem trajectory (r : Bool) (k i : Int) (n : Nat) :
    addr (offset k) r i n = if r = true ∧ 0 < k then i+n else i := by
  cases r
  · exact held _ _ _
  by_cases h : 0 < k
  · rw [ite_eq_left ⟨rfl,h⟩]
    exact running (fun j => by unfold offset; omega) i n
  rw [ite_eq_right (fun t => h t.2)]
  exact stationary (fun j => by unfold offset; omega) i n

/-- No smooth extension is used. At positive time the signal is clipped
by the last effective threshold and its own one-step speed. -/
theorem clipped (r : Bool) (k i j : Int) (n : Nat) :
    block (offset k) r i j (n+1) =
    max j (min (j+n+1) (i+k+(if r = true ∧ 0 < k then (n:Int) else 0))) := by
  induction n with
  | zero => rw [block,addr,block,gate,offset,tick]; split <;> simp <;> omega
  | succ n ih =>
    rw [block,ih,trajectory,gate,offset,tick]
    by_cases live : r = true ∧ 0 < k
    · simp only [live]; split <;> omega
    · simp only [live,↓reduceIte]; split <;> omega

theorem lift_sign (r : Bool) (hb : 0 < b) (K : Int) : 0 < lift r b K ↔ 0 < K := by
  unfold lift
  by_cases h : 0 < K
  · have m := Int.mul_le_mul_of_nonneg_right (show 1 ≤ K by omega) (Int.natCast_nonneg b)
    rw [Int.one_mul] at m
    split <;> constructor <;> intro <;> omega
  · have m := Int.mul_le_mul_of_nonneg_right (show K ≤ 0 by omega) (Int.natCast_nonneg b)
    rw [Int.zero_mul] at m
    split <;> constructor <;> intro <;> omega

theorem lifted_block (r : Bool) (hb : 0 < b) (K i j : Int) :
    block (offset (lift r b K)) r i j b = max j (min (j+b) (i+K*b)) := by
  cases b with
  | zero => omega
  | succ n =>
    rw [clipped]
    simp only [lift_sign r hb]
    unfold lift
    split <;> omega

theorem bin_add (hb : 0 < b) (r x k : Int) :
    bin b r (x+k*b) = bin b r x+k := by
  unfold bin
  rw [show x+k*(b:Int)+r = x+r+k*b by omega,Int.add_mul_ediv_right _ _ (by omega)]

theorem bin_step (hb : 0 < b) (r x : Int) : bin b r (x+b) = bin b r x + 1 := by
  simpa only [Int.one_mul] using bin_add hb r x 1

theorem bin_clip (hb : 0 < b) (r j t : Int) :
    bin b r (max j (min (j+b) t)) = tick (bin b r t) (bin b r j) := by
  have mono (x y : Int) (e : x ≤ y) : bin b r x ≤ bin b r y :=
    Int.ediv_le_ediv (by omega) (by omega)
  have s := bin_step hb r j
  by_cases low : t ≤ j
  · have := mono _ _ low
    rw [show max j (min (j+b) t) = j by omega,tick,ite_eq_right (by omega)]
  by_cases high : j+b ≤ t
  · have := mono _ _ high
    rw [show max j (min (j+b) t) = j+b by omega,tick,ite_eq_left (by omega),s]
  have := mono j t (by omega)
  have := mono t (j+b) (by omega)
  rw [show max j (min (j+b) t) = t by omega,tick]
  split <;> omega

theorem realize (r : Bool) (hb : 0 < b) (K : Int) :
    Exact (offset (lift r b K)) r b (gate (offset K)) := by
  intro i j a
  rw [lifted_block r hb,bin_clip hb,bin_add hb]
  rfl

theorem classification (hb : 0 < b) :
    Exact p renew b H ↔
    ∃ K, H = gate (offset K) ∧ p = offset (lift renew b K) := by
  constructor
  · intro law
    obtain ⟨K,rfl⟩ := macroShape hb law
    exact ⟨K,rfl,microShape hb law⟩
  rintro ⟨K,rfl,rfl⟩
  exact realize _ hb K

/-- The threshold function is identifiable, including at negative positions. -/
theorem gate_inj {u v : Int → Int} (eq : gate u = gate v) : u = v := by
  funext i
  have a := congrFun (congrFun eq i) (u i)
  have d := congrFun (congrFun eq i) (v i)
  unfold gate tick at a d
  split at a <;> split at a <;> split at d <;> split at d <;> omega

theorem fixed_offset (h : 1 < b) (r : Bool) (k : Int) :
    lift r b k = k ↔ k=0 ∨ (r=true ∧ k=1) := by
  have nz : (b:Int)-1 ≠ 0 := by omega
  unfold lift
  split
  · rename_i live
    have one := live.1
    constructor
    · intro eq
      have z : (k-1)*((b:Int)-1) = 0 := by
        rw [Int.sub_mul,Int.mul_sub,Int.mul_one,Int.one_mul]; omega
      have := (Int.mul_eq_zero.mp z).resolve_right nz
      exact .inr ⟨one,by omega⟩
    · rintro (rfl|⟨_,rfl⟩)
      · omega
      rw [Int.one_mul]; omega
  · rename_i off
    constructor
    · intro eq
      have z : k*((b:Int)-1)=0 := by rw [Int.mul_sub,Int.mul_one,eq]; omega
      exact .inl ((Int.mul_eq_zero.mp z).resolve_right nz)
    · rintro (rfl|⟨rfl,rfl⟩)
      · rw [Int.zero_mul]
      exact False.elim (off ⟨rfl,by decide⟩)

/-- A single exact nontrivial scale already forces stability on all scales. -/
theorem fixed (h : 1 < b) :
    Exact p renew b (gate p) ↔
      p = offset 0 ∨ (renew=true ∧ p=offset 1) := by
  have hb : 0 < b := by omega
  constructor
  · intro pass
    obtain ⟨K,eq,law⟩ := (classification hb).mp pass
    have ep := gate_inj eq
    have f : lift renew b K = K := by
      have a := congrFun (law.symm.trans ep) 0
      simpa [offset] using a
    rcases (fixed_offset h renew K).mp f with rfl | ⟨rfl,rfl⟩
    · exact .inl ep
    · exact .inr ⟨rfl,ep⟩
  rintro (rfl|⟨rfl,rfl⟩)
  · exact (classification hb).mpr ⟨0,rfl,by rw [(fixed_offset h renew 0).mpr (.inl rfl)]⟩
  · exact (classification hb).mpr ⟨1,rfl,by rw [(fixed_offset h true 1).mpr (.inr ⟨rfl,rfl⟩)]⟩

theorem every (h : 1 < b) (pass : Exact p renew b (gate p))
    (d : Nat) (hd : 0 < d) : Exact p renew d (gate p) := by
  by_cases e : d=1
  · obtain ⟨K,eq,_⟩ := (classification (show 0 < b by omega)).mp pass
    refine (classification hd).mpr ⟨K,eq,?_⟩
    rw [e, show lift renew 1 K=K by simp [lift]]
    exact gate_inj eq
  exact (fixed (show 1 < d by omega)).mpr ((fixed h).mp pass)

/-- Two compatible steps of renormalization also work as one block. -/
theorem lift_comp (r : Bool) (b : Nat) {d : Nat} (hd : 0 < d) (k : Int) :
    lift r b (lift r d k) = lift r (b*d) k := by
  rw [lift]
  by_cases h : r = true ∧ 0 < k
  · have h' : r = true ∧ 0 < lift r d k := ⟨h.1,(lift_sign r hd _).mpr h.2⟩
    rw [ite_eq_left h',lift,lift,ite_eq_left h,ite_eq_left h,Int.natCast_mul,Int.sub_mul,Int.sub_mul,
      Int.one_mul,Int.mul_assoc,Int.mul_comm (d:Int) (b:Int)]
    omega
  have h' : ¬ (r = true ∧ 0 < lift r d k) := fun a => h ⟨a.1,(lift_sign r hd _).mp a.2⟩
  rw [ite_eq_right h',lift,lift,ite_eq_right h,ite_eq_right h,Int.natCast_mul,
    Int.mul_assoc,Int.mul_comm (d:Int) (b:Int)]

theorem compose {d : Nat} (hb : 0 < b) (hd : 0 < d) {u : Int → Int}
    (first : Exact p renew b (gate u)) (second : Exact u renew d H) :
    Exact p renew (b*d) H := by
  obtain ⟨k,rfl,rfl⟩ := (classification hd).mp second
  rw [microShape hb first,lift_comp _ _ hd]
  exact realize _ (Nat.mul_pos hb hd) _

private theorem free_run (p : Int → Int) (r : Bool) (n : Nat) :
    ∃ L : Int, ∀ j, j ≤ L → block p r 0 j n = j+n := by
  induction n with
  | zero => exact ⟨0,fun _ _ => by simp [block]⟩
  | succ n ih =>
    obtain ⟨L,h⟩ := ih
    refine ⟨min L (p (addr p r 0 n)-n-1),fun j le => ?_⟩
    rw [block,h j (by omega),gate,tick,ite_eq_left (by omega)]
    omega

/-- If the output is a gate, the duration must equal the spatial width.
In particular a fixed point cannot choose its clock separately. -/
theorem clock (hb : 0 < b) {t : Nat} {u : Int → Int}
    (law : ∀ i j r, bin b r (block p renew i j t) =
      gate u (bin b r i) (bin b r j)) : t=b := by
  obtain ⟨L,h⟩ := free_run p renew t
  let y := min (L/(b:Int)) (u 0-1)
  have hi : y*(b:Int) ≤ L :=
    (Int.le_ediv_iff_mul_le (by omega)).mp (by unfold y; omega)
  have step (r : Int) (lo : 0 ≤ r) (lt : r < b) :
      (y+1)*b ≤ (y*b+t)+r ∧ (y*b+t)+r < (y+1)*b+b := by
    have e := law 0 (y*b) r
    rw [h _ hi,show bin b r 0 = 0 from (locate hb).mpr (by rw [Int.zero_mul];constructor <;> omega),
      show bin b r (y*b) = y from (locate hb).mpr (by constructor <;> omega),
      gate,tick,ite_eq_left (show y < u 0 by unfold y; omega)] at e
    exact (locate hb).mp e
  have a := step 0 (by omega) (by omega)
  have c := step (b-1 : Int) (by omega) (by omega)
  rw [Int.add_mul,Int.one_mul] at a c
  omega

theorem bin_comp {d : Nat} (hb : 0 < b) (r s x : Int) :
    bin d s (bin b r x) = bin (b*d) (r+s*b) x := by
  unfold bin
  rw [Int.natCast_mul,←Int.add_assoc,←Int.add_mul_ediv_right (x+r) s (show (b:Int)≠0 by omega)]
  cases d with
  | zero => simp
  | succ d =>
    have pos : (0:Int) < ↑b := by omega
    have pos' : (0:Int) < ↑(d+1) := by omega
    have le (z t : Int) : z ≤ t / (b:Int) / ↑(d+1) ↔ z ≤ t / (↑b*↑(d+1)) := by
      rw [Int.le_ediv_iff_mul_le pos',Int.le_ediv_iff_mul_le pos,
        Int.le_ediv_iff_mul_le (Int.mul_pos pos pos'),Int.mul_assoc,Int.mul_comm (↑(d+1):Int) ↑b]
    exact Int.le_antisymm ((le _ _).mp (Int.le_refl _)) ((le _ _).mpr (Int.le_refl _))

/-- Self-application agrees with both modes only where licensed by the
block test. A self-renewing address always computes its own diagonal. -/
theorem self (p : Int → Int) (i : Int) (n : Nat) :
    block p true i i n = addr p true i n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [block,ih]; rfl

end UHM.LawScale

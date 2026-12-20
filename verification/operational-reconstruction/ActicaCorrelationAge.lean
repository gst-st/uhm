import ActicaOrientationBias
set_option autoImplicit false

/-! An even preparation is allowed to evolve. The exact orientation
budget at age k is the loss of overlap at delay 2k. For a mark within a
stationary background a single pair of endpoint readings attains it. -/
namespace UHM.CorrelationAge
open OrientationBias

variable {X : Type} (D : Motion X) {xs : List X} {w : X → Nat}

def aged (w : X → Nat) (k : Nat) : X → Nat := w ∘ Nat.repeat D.back k

def loss (xs : List X) (w : X → Nat) (t : Nat) :=
  (xs.map fun x => w x - w (Nat.repeat D.step t x)).sum

theorem join (f : X → X) (a b : Nat) (x : X) :
    Nat.repeat f (a+b) x = Nat.repeat f b (Nat.repeat f a x) := by
  induction b with
  | zero => rfl
  | succ b ih => exact congrArg f ih

theorem cancel (k : Nat) (x : X) :
    Nat.repeat D.back k (Nat.repeat D.step k x) = x := by
  induction k with
  | zero => rfl
  | succ k ih =>
    have first (x : X) : Nat.repeat D.back (k+1) x = Nat.repeat D.back k (D.back x) := by
      rw [Nat.add_comm k 1, join D.back]
      rfl
    rw [first]
    change Nat.repeat D.back k (D.back (D.step _)) = _
    rw [D.undo, ih]

theorem shift (flow : Closed xs D.step) (f : X → Nat) (k : Nat) :
    (xs.map f).sum = (xs.map fun x => f (Nat.repeat D.step k x)).sum := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [ih]
    have p := (List.Perm.map (fun x => f (Nat.repeat D.step k x)) flow).sum_nat.symm
    simp only [List.map_map, Function.comp_def] at p
    simp only [Nat.add_comm k 1, join D.step 1 k]
    exact p

theorem doubleDelay (flow : Closed xs D.step) (even : ∀ x, w (D.turn x) = w x)
    (k : Nat) : surplus xs D.turn (aged D w k) = loss D xs w (k+k) := by
  unfold surplus loss
  rw [shift D flow _ k]
  apply congrArg List.sum
  apply List.map_congr_left
  intro x _
  simp only [aged,Function.comp_def,cancel,← (flipIterate D k _).1,even,join]

theorem noOrientation (flow : Closed xs D.step) (mirror : Closed xs D.turn)
    (even : ∀ x, w (D.turn x) = w x) (k : Nat) :
    surplus xs D.turn (aged D w k) = 0 ↔ ∀ x ∈ xs, w (Nat.repeat D.step (k+k) x) = w x := by
  rw [surplusZero mirror D.invol]
  have transport (p : X → Prop) : (∀ x ∈ xs, p x) ↔ ∀ x ∈ xs, p (Nat.repeat D.step k x) := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [ih,Nat.add_comm k 1]
      simp only [join D.step 1 k]
      have part (x) (hx : x ∈ xs) := (List.Perm.mem_iff flow).mpr hx
      constructor
      · intro h x hx
        exact h _ ((List.Perm.mem_iff flow).mp (List.mem_map.mpr ⟨x,hx,rfl⟩))
      · intro h x hx
        obtain ⟨y,hy,rfl⟩ := List.mem_map.mp (part x hx)
        exact h y hy
  rw [transport]
  simp only [aged, Function.comp_def,cancel,← (flipIterate D k _).1,even,join]

theorem subadd (flow : Closed xs D.step) (w : X → Nat) (a b : Nat) :
    loss D xs w (a+b) ≤ loss D xs w a + loss D xs w b := by
  unfold loss
  rw [shift D flow (fun x => w x - w (Nat.repeat D.step b x)) a]
  clear flow
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    simp only [List.map_cons,List.sum_cons,join] at ih ⊢
    omega

/-- Mix two branches at equal distances from the same even boundary.
The multiplicities are stated independently of the dynamics. -/
theorem branches (flow : Closed xs D.step) (even : ∀ x, w (D.turn x) = w x)
    (k m n : Nat) (le : n ≤ m) :
    surplus xs D.turn (fun x => m * aged D w k x + n * w (Nat.repeat D.step k x)) =
      (m-n) * loss D xs w (k+k) := by
  rw [← doubleDelay D flow even]
  have delta (a b : Nat) : m*a+n*b-(m*b+n*a) = (m-n)*(a-b) := by
    have product (v : Nat) : m*v = (m-n)*v + n*v := by
      rw [← Nat.add_mul,Nat.sub_add_cancel le]
    rw [product a,product b,Nat.mul_sub]
    omega
  have paired (x : X) : w (Nat.repeat D.step k x) = aged D w k (D.turn x) := by
    simp only [aged,Function.comp_def,← (flipIterate D k x).1,even]
  simp only [paired,D.invol,surplus,delta]
  clear flow
  induction xs with
  | nil => simp
  | cons x xs ih => simp only [List.map_cons,List.sum_cons,Nat.mul_add,ih]

variable (W : X → Nat) (K : X → Bool)

theorem steady (fixed : ∀ x, W (D.step x) = W x) (k : Nat) (x : X) :
    W (Nat.repeat D.step k x) = W x ∧ W (Nat.repeat D.back k x) = W x := by
  induction k with
  | zero => exact ⟨rfl,rfl⟩
  | succ k ih =>
    have back (y : X) : W (D.back y) = W y := by rw [← fixed (D.back y),redo]
    exact ⟨(fixed _).trans ih.1,(back _).trans ih.2⟩

theorem markLoss (flow : Closed xs D.step) (fixed : ∀ x, W (D.step x) = W x)
    (symm : ∀ x, W (D.turn x) = W x) (even : ∀ x, K (D.turn x) = K x) (k : Nat) :
    surplus xs D.turn (aged D (restrict W K) k) =
      mass xs W (fun x => K x && !K (Nat.repeat D.step (k+k) x)) := by
  rw [doubleDelay D flow (fun x => by simp only [restrict,symm,even])]
  unfold loss mass
  apply congrArg List.sum
  apply List.map_congr_left
  intro x _
  cases h : K x <;> cases j : K (Nat.repeat D.step (k+k) x) <;>
    simp [restrict,h,j,(steady D W fixed _ x).1]

theorem attained (fixed : ∀ x, W (D.step x) = W x)
    (symm : ∀ x, W (D.turn x) = W x) (even : ∀ x, K (D.turn x) = K x) (k : Nat) :
    let u := aged D (restrict W K) k
    mass xs u (K ∘ Nat.repeat D.back k) =
      mass xs u (K ∘ Nat.repeat D.step k) + surplus xs D.turn u := by
  dsimp only
  unfold mass surplus
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons,List.sum_cons,ih]
    have flipped : aged D (restrict W K) k (D.turn x) =
        restrict W K (Nat.repeat D.step k x) := by
      simp only [aged,Function.comp_def,← (flipIterate D k x).1,restrict,even,symm]
    rw [flipped]
    cases p : K (Nat.repeat D.back k x) <;> cases q : K (Nat.repeat D.step k x) <;>
      simp only [aged,Function.comp_def,restrict,p,q,Bool.false_eq_true,↓reduceIte,
        (steady D W fixed k x).1,(steady D W fixed k x).2] <;> omega

end UHM.CorrelationAge

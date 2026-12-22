import OrderLab
set_option autoImplicit false

/-! An internal phase may replace viability of a thin set. The initial
phase is arbitrary and remains part of the law. No external reset. -/
namespace UHM.OrderPhase
open OperationalNetwork.Bell OrderFeedback
variable {X Y : Type} {act : Bool → X → X} {q : X → Y} {T : Y → Y} {m : Nat}

abbrev Clock (m : Nat) := Fin (m+1)
def top (m : Nat) : Clock m := ⟨m,Nat.lt_succ_self _⟩
def tick (i : Clock m) : Clock m :=
  if i.val = 0 then top m else ⟨i.val-1,by omega⟩

theorem faithful : Function.Injective (tick (m := m)) := by
  intro i j h
  have e := congrArg Fin.val h
  unfold tick top at e
  split at e <;> split at e <;> simp only at e <;> apply Fin.ext <;> omega

def branch (m : Nat) (act : Bool → X → X) (b : Bool) (s : Clock m × X) :=
  (tick s.1, act b s.2)

def view (m : Nat) (q : X → Y) (s : Clock m × X) := (s.1,q s.2)

theorem project (P : Projects act q T) :
    Projects (branch m act) (view m q) (view m T ∘ fun z => (tick z.1,z.2)) := by
  refine ⟨fun b x => Prod.ext rfl (P.square b _),?_⟩
  intro x y e
  obtain ⟨a,h⟩ := Prod.mk.inj e
  exact Prod.ext (faithful a) (P.cancel h)

def policy (m : Nat) (act : Bool → X → X) (R : X → Bool) (s : Clock m × X) :=
  !(basin act R s.1.val (act false s.2))

abbrev run (m : Nat) (act : Bool → X → X) (R : X → Bool) :=
  loop (branch m act) id (policy m act R)

variable {R : X → Bool}

theorem follow (i : Clock m) (x : X) (on : basin act R (i.val+1) x = true) :
    basin act R i.val (act (policy m act R (i,x)) x) = true := by
  obtain ⟨b,h⟩ := (path _ _).mp on
  unfold policy
  simp only
  cases e : basin act R i.val (act false x) with
  | true => exact e
  | false =>
    cases b with
    | false => rw [e] at h; contradiction
    | true => exact h

theorem rotate (i : Clock m) (x : X) :
    (orbit (run m act R) i.val (i,x)).1 = (0 : Clock m) := by
  obtain ⟨j,h⟩ := i
  induction j generalizing x with
  | zero => rfl
  | succ j ih =>
    rw [← shift]
    exact ih _ (Nat.lt_of_succ_lt h)

theorem land (i : Clock m) (x : X) (on : basin act R (i.val+1) x = true) :
    R (orbit (run m act R) (i.val+1) (i,x)).2 = true := by
  obtain ⟨j,h⟩ := i
  induction j generalizing x with
  | zero => exact follow ⟨0,h⟩ x on
  | succ j ih =>
    rw [← shift]
    exact ih _ (Nat.lt_of_succ_lt h) (follow ⟨j+1,h⟩ x on)

theorem block (P : Projects act q T) (thin : Thin q R)
    (hit : ∀ x, basin act R (m+1) x = true) (x y : X) (e : q x = q y) :
    orbit (run m act R) (m+1) (top m,x) = orbit (run m act R) (m+1) (top m,y) := by
  have eq := ((project (m := m) P).sameClass id (policy m act R) (m+1)
    (top m,x) (top m,y)).mpr (Prod.ext rfl e)
  obtain ⟨a,b⟩ := Prod.mk.inj eq
  exact Prod.ext a (thin _ _ (land (top m) x (hit x)) (land (top m) y (hit y)) b)

theorem align (i : Clock m) (x : X) :
    ∃ k ≤ m, (orbit (run m act R) k (i,x)).1 = top m := by
  by_cases high : i.val = m
  · exact ⟨0,Nat.zero_le _,Fin.ext high⟩
  · refine ⟨i.val+1,by omega,?_⟩
    change tick (orbit (run m act R) i.val (i,x)).1 = _
    rw [rotate]
    rfl

theorem autonomous (P : Projects act q T) (thin : Thin q R)
    (hit : ∀ x, basin act R (m+1) x = true) :
    Exact (run m act R) (view m q) (m+(m+1)) := by
  have same := (project (m := m) P).sameClass id (policy m act R)
  rintro ⟨i,x⟩ ⟨j,y⟩
  refine ⟨fun e => (same _ _ _).mp (congrArg (view m q) e),fun e => ?_⟩
  obtain ⟨k,le,atTop⟩ := align (act := act) (R := R) i x
  let F := run m act R
  have mid (u v : Clock m × X) (a : u.1 = top m) (b : view m q u = view m q v) :
      orbit F (m+1) u = orbit F (m+1) v := by
    obtain ⟨p,z⟩ := u
    obtain ⟨r,w⟩ := v
    obtain ⟨pr,h⟩ := Prod.mk.inj b
    change p = top m at a
    change p = r at pr
    subst r
    subst p
    exact block P thin hit z w h
  have h := mid _ _ atTop ((same k _ _).mpr e)
  rw [EffectRetention.plus,EffectRetention.plus] at h
  rw [show m+(m+1) = k+(m+1)+(m-k) by omega,← EffectRetention.plus,
    ← EffectRetention.plus _ _ _ (j,y),h]

theorem reflect (P : Projects act q T) {W : Type} (J : W → X) (G : W → W)
    (step : ∀ w, ∃ b, J (G w) = act b (J w)) (n : Nat) (u v : W)
    (eq : q (J (orbit G n u)) = q (J (orbit G n v))) : q (J u) = q (J v) := by
  induction n with
  | zero => exact eq
  | succ n ih =>
    obtain ⟨_,a⟩ := step (orbit G n u)
    obtain ⟨_,b⟩ := step (orbit G n v)
    simp only [orbit,a,b,P.square] at eq
    exact ih (P.cancel eq)

/-- A finite-horizon merger with arbitrary auxiliary state can be
compiled into an autonomous phase controller with full state access.
The free seed need not be the same for different initial states. -/
def Merger (act : Bool → X → X) (q : X → Y) (n : Nat) :=
  ∃ (W : Type) (J : W → X) (G : W → W) (seed : X → W),
    (∀ x, J (seed x) = x) ∧ (∀ w, ∃ b, J (G w) = act b (J w)) ∧
    ∀ x y, q x = q y → J (orbit G n (seed x)) = J (orbit G n (seed y))

theorem criterion [DecidableEq X] (xs : List X) (cover : ∀ x, x ∈ xs)
    (P : Projects act q T) :
    Merger act q (m+1) ↔ ∃ R, Thin q R ∧ ∀ x, basin act R (m+1) x = true := by
  constructor
  · rintro ⟨W,J,G,seed,start,step,same⟩
    let out := fun x => J (orbit G (m+1) (seed x))
    let H := fun x => xs.any fun z => decide (out z = x)
    have mem (x : X) : H x = true ↔ ∃ z, out z = x := by
      simp only [H,List.any_eq_true,decide_eq_true_eq]
      exact ⟨fun ⟨z,_,eq⟩ => ⟨z,eq⟩,fun ⟨z,eq⟩ => ⟨z,cover z,eq⟩⟩
    have reach (n : Nat) (w : W) (on : H (J (orbit G n w)) = true) :
        basin act H n (J w) = true := by
      induction n generalizing w with
      | zero => exact on
      | succ n ih =>
        obtain ⟨b,e⟩ := step w
        rw [← shift] at on
        exact (path _ _).mpr ⟨b,by rw [← e]; exact ih _ on⟩
    refine ⟨H,?_,fun x => ?_⟩
    · intro x y hx hy eq
      obtain ⟨u,rfl⟩ := (mem x).mp hx
      obtain ⟨v,rfl⟩ := (mem y).mp hy
      exact same u v (by rw [← start u,← start v]; exact reflect P J G step (m+1) _ _ eq)
    · rw [← start x]
      exact reach (m+1) (seed x) ((mem _).mpr ⟨x,rfl⟩)
  · rintro ⟨H,thin,hit⟩
    exact ⟨Clock m × X,Prod.snd,run m act H,fun x => (top m,x),fun _ => rfl,
      fun w => ⟨policy m act H w,rfl⟩,fun x y h => congrArg Prod.snd (block P thin hit x y h)⟩

/-- No stationary merger of a nonempty carrier to one point is
possible when neither order has a fixed point. -/
theorem noRest (x : X) (moving : ∀ b y, act b y ≠ y)
    (rule : X → Bool) (n : Nat) : ¬ Exact (loop act id rule) (fun _ => ()) n := by
  intro e
  let F := loop act id rule
  have h : orbit F n (F x) = orbit F n x := (e (F x) x).mpr rfl
  rw [shift] at h
  exact moving _ (orbit F n x) h

namespace Triangle
def a := OrderLab.a
def b (i : Fin 3) : Fin 3 := if i = 0 then 0 else if i = 1 then 2 else 1
def pair := order a b
def trivialLaw (_ : Fin 3) := ()
def seen (s : Bool × Fin 3) := s.1 == decide (s.2 = 2)
def turn (r : Bool) (s : Bool × Fin 3) := (!s.1,pair r s.2)

theorem stationary (rule : Fin 3 → Bool) (n : Nat) : ¬ Exact (loop pair id rule) trivialLaw n :=
  noRest 0 (by decide) rule n

theorem two : Exact (loop turn seen id) Prod.fst 2 := by
  have h : ∀ p i, orbit (loop turn seen id) 2 (p,i) = (p,if p then 1 else 0) := by decide
  rintro ⟨p,i⟩ ⟨r,j⟩
  rw [h,h,Prod.mk.injEq]
  exact ⟨fun e => e.1,fun e => ⟨e,by change p = r at e; rw [e]⟩⟩

end Triangle

/-- A testable obstruction for controllers of any size. A protected
coordinate of the allowed rounds need not survive individual pulses. -/
theorem barrier {Z : Type} (r : X → Z) (S : Z → Z) (inj : Function.Injective S)
    (both : ∀ b x, r (act b x) = S (r x)) {x y : X} (same : q x = q y)
    (different : r x ≠ r y) (n : Nat) : ¬ Merger act q n := by
  rintro ⟨W,J,G,seed,start,step,h⟩
  have e := reflect (act := act) (q := r) (T := S) ⟨both,inj⟩ J G step n (seed x) (seed y) (congrArg r (h _ _ same))
  rw [start,start] at e
  exact different e

namespace Four
open OrderQuotient OrderDynamics
def f (b : Bool) (x : Fin 4) : Fin 4 :=
  if b then ([3,0,2,1] : List (Fin 4))[x.val]'(by exact x.isLt)
  else ([2,3,1,0] : List (Fin 4))[x.val]'(by exact x.isLt)
def island (x : Fin 4) := decide (x = 3)

theorem permutation : ∀ b i j, f b i = f b j → i = j := by decide

theorem blocked (n : Nat) : ¬ Merger (order (f false) (f true)) (law f) n := by
  have h : Same f 1 2 := .swap true false 1
  have k : Same f 3 1 := .step false h
  have e : law f 3 = law f 1 := congrArg (mark f) (label_eq.mpr k)
  exact barrier island id (fun _ _ s => s) (by decide) e (by decide) n

end Four
end UHM.OrderPhase

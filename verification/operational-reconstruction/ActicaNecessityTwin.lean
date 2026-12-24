import ActicaPredictClosure
import ActicaSurvivor
set_option autoImplicit false

/-! Two senders suffice for every binary application on a reflecting ray.
Equal phases advance. Opposite phases take an inward step. One family
then folds its distant tail, retaining its parity. No fold acts on the
diagonal. The ports report parity and contact with zero. -/
namespace UHM.NecessityTwin
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open MathFoundations.Autogeny.Autopoiema
open FreeLaw

def phase (x : Nat) := decide (x % 2 = 1)
def port (i : Fin 2) (x : Nat) := if i = 0 then phase x else decide (x = 0)

def fold (k x : Nat) :=
  if x ≤ k then x else if x % 2 = (k+1) % 2 then k+1 else k+2

def limit : Option Nat → Nat → Nat
  | none, x => x
  | some k, x => fold k x

def inward : Nat → Nat
  | 0 => 1
  | x+1 => x

variable (m : Option Nat)

def step (a : Bool) (x : Nat) :=
  if a = phase x then x+1 else limit m (inward x)

def act (a x : Nat) := step m (phase a) x
def source : ExistenceLaw.Source Nat 2 := ⟨act m,fun x i => (port i x).toNat⟩
def lab : System Nat Bool (Fin 2) Bool := ⟨step m,port⟩

/-- The actual evaluation in the Actica realization, with the same
two readings as the Autogeny certificate. The orbit stays embedded. -/
def instrument : System (Nat × Option Nat) Bool (Fin 2) Bool :=
  actual (lift (act m)) (fun a : Bool => embed a.toNat)
    (fun i z => port i (z.2.getD 0))

private theorem phaseIff (x y : Nat) : phase x = phase y ↔ x % 2 = y % 2 := by
  simp only [phase,decide_eq_decide]
  constructor
  · intro h
    by_cases a : x % 2 = 1
    · exact a.trans (h.mp a).symm
    have b : y % 2 ≠ 1 := fun e => a (h.mpr e)
    omega
  intro h
  rw [h]

private theorem folding (k x : Nat) :
    fold k x % 2 = x % 2 ∧ fold k x ≤ x ∧ fold k x < k+3 ∧
    (fold k x = x ∨ k < fold k x ∧ k < x) := by
  unfold fold
  split
  · exact ⟨rfl,Nat.le_refl _,by omega,.inl rfl⟩
  split <;> exact ⟨by omega,by omega,by omega,.inr ⟨by omega,by omega⟩⟩

private theorem limits (x : Nat) : limit m x % 2 = x % 2 ∧ limit m x ≤ x := by
  cases m with
  | none => exact ⟨rfl,Nat.le_refl _⟩
  | some k => exact ⟨(folding k x).1,(folding k x).2.1⟩

theorem active (a : Bool) (x : Nat) : phase (step m a x) ≠ phase x := by
  rw [Ne,phaseIff]
  unfold step
  split
  · omega
  rw [(limits m _).1]
  cases x with
  | zero => decide
  | succ x =>
    rw [inward]
    omega

theorem organization : Joint (lift (act m)) ∧
    Nonempty (SelfReproCert (Survivor.source (source m) (fun _ => True))) := by
  refine ⟨liftJoint _,(Survivor.correspondence _ _).mpr ?_⟩
  intro x _
  refine ⟨?_,trivial⟩
  intro e
  have t : (phase x).toNat = (phase (step m (phase x) x)).toNat := congrFun e 0
  have inj : ∀ a b : Bool, a.toNat = b.toNat → a = b := by decide
  exact active m (phase x) x (inj _ _ t.symm)

theorem diagonal (x : Nat) : act m x x = x+1 := ite_eq_left rfl

theorem autonomous (x t : Nat) :
    ExistenceLaw.state (source m) x t = x+t ∧
    ∀ i, ExistenceLaw.stock (source m) x t i = (port i (x+t)).toNat := by
  have hit : ExistenceLaw.state (source m) x t = x+t := by
    induction t with
    | zero => rfl
    | succ t ih =>
      change act m (ExistenceLaw.state (source m) x t) (ExistenceLaw.state (source m) x t) = _
      rw [diagonal,ih,Nat.add_assoc]
  refine ⟨hit,fun i => ?_⟩
  unfold ExistenceLaw.stock
  rw [hit]
  rfl

/-- Even the added levels and idle labels agree under self-application. -/
theorem sameLift (n : Option Nat) (z : Nat × Option Nat) :
    (lift (act m)).act z z = (lift (act n)).act z z := by
  rcases z with ⟨l,_|x⟩
  · rfl
  change (l+l,some (act m x x)) = (l+l,some (act n x x))
  rw [diagonal,diagonal]

/-- The representatives 0 and 1 occur on the common autonomous orbit
from zero. Their actions exhaust the senders on the embedded ray. -/
theorem senders (a : Bool) (x : Nat) :
    ExistenceLaw.state (source m) 0 a.toNat = a.toNat ∧
    (instrument m).step a (embed x) = embed (step m a x) ∧
    (∀ y, (instrument m).step (phase y) (embed x) = embed (act m y x)) := by
  have realize (b : Bool) : (instrument m).step b (embed x) = embed (step m b x) := by
    cases b <;> rfl
  exact ⟨((autonomous m _ _).1.trans (Nat.zero_add _)),realize _,fun y => realize (phase y)⟩

theorem realize (w : List Bool) (x : Nat) :
    run (instrument m) w (embed x) = embed (run (lab m) w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    rw [run,(senders m a x).2.1]
    exact ih _

theorem classes (x : Nat) (p q : List Bool) :
    atWord (instrument m) (embed x) p = atWord (instrument m) (embed x) q ↔
      Equivalent (lab m) (run (lab m) p x) (run (lab m) q x) := by
  rw [AccessProfile.same,equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [realize]
  exact Iff.rfl

private theorem retreat (x : Nat) :
    (lab m).step (!phase (x+1)) (x+1) = limit m x := by
  change step m _ _ = _
  simp [step,inward]

/-- The finite predictor is not a consequence of losing access to
physical states. Any preparation can be recovered from every other. -/
theorem control (x : Nat) : ∃ f : Nat → List Bool,
    ∀ y, run (lab m) (f y) x = y := by
  have back : ∃ w, run (lab m) w x = 0 := by
    induction x using Nat.strongRecOn with
    | ind x ih =>
      cases x with
      | zero => exact ⟨[],rfl⟩
      | succ x =>
        obtain ⟨w,e⟩ := ih (limit m x) (Nat.lt_succ_of_le (limits m x).2)
        exact ⟨(!phase (x+1))::w,by rw [run,retreat,e]⟩
  obtain ⟨p,h⟩ := back
  let f := Nat.rec (motive := fun _ => List Bool) p (fun y w => w ++ [phase y])
  refine ⟨f,fun y => ?_⟩
  induction y with
  | zero => exact h
  | succ y ih =>
    change run (lab m) (f y ++ [phase y]) x = _
    rw [append,ih]
    exact diagonal m y

def Near (n x y : Nat) := x % 2 = y % 2 ∧ (x = y ∨ n < x ∧ n < y)

private theorem reading {n x y : Nat} (h : Near n x y) (i : Fin 2) : port i x = port i y := by
  have zero : x = 0 ↔ y = 0 := by
    rcases h.2 with rfl|⟨hx,hy⟩
    · exact Iff.rfl
    exact ⟨by omega,by omega⟩
  simp only [port,(phaseIff x y).mpr h.1,zero]

private theorem advance {n x y : Nat} (h : Near n x y) : Near n (x+1) (y+1) := by
  rcases h with ⟨e,rfl|⟨hx,hy⟩⟩
  · exact ⟨rfl,.inl rfl⟩
  exact ⟨by omega,.inr ⟨by omega,by omega⟩⟩

private theorem descend {n x y : Nat} (h : Near (n+1) x y) : Near n (inward x) (inward y) := by
  rcases h with ⟨e,rfl|⟨hx,hy⟩⟩
  · exact ⟨rfl,.inl rfl⟩
  cases x with
  | zero => exact False.elim (Nat.not_lt_zero _ hx)
  | succ x =>
    cases y with
    | zero => exact False.elim (Nat.not_lt_zero _ hy)
    | succ y =>
      change Near n x y
      exact ⟨by omega,.inr ⟨by omega,by omega⟩⟩

private theorem compatible {n k x y : Nat} (h : Near n x y) (le : n ≤ k) :
    Near n x (fold k y) := by
  have g := folding k y
  refine ⟨h.1.trans g.1.symm,?_⟩
  rcases g.2.2.2 with e|⟨a,b⟩
  · rw [e]
    exact h.2
  refine .inr ⟨?_,Nat.lt_of_le_of_lt le a⟩
  rcases h.2 with rfl|⟨hx,_⟩
  · exact Nat.lt_of_le_of_lt le b
  exact hx

private theorem mimic (k : Nat) (w : List Bool) (le : w.length ≤ k+1) (x y : Nat)
    (h : Near w.length x y) : Near 0 (run (lab none) w x) (run (lab (some k)) w y) := by
  induction w generalizing x y with
  | nil => exact h
  | cons a w ih =>
    rw [List.length_cons] at le h
    apply ih (Nat.le_of_succ_le le)
    change Near _ (step _ _ _) (step _ _ _)
    unfold step
    rw [(phaseIff x y).mpr h.1]
    split
    · have e := advance h
      exact ⟨e.1,e.2.imp_right fun t =>
        ⟨Nat.lt_of_succ_lt t.1,Nat.lt_of_succ_lt t.2⟩⟩
    exact compatible (descend h) (Nat.le_of_succ_le_succ le)

/-- Uniform agreement on every short intervention, from every state. -/
theorem agreement (k x : Nat) (w : List Bool) (le : w.length ≤ k+1) (i : Fin 2) :
    (instrument none).read i (run (instrument none) w (embed x)) =
    (instrument (some k)).read i (run (instrument (some k)) w (embed x)) := by
  rw [realize,realize]
  exact reading (mimic k w le x x ⟨rfl,.inl rfl⟩) i

private theorem pin (x : Nat) (b : ∀ k, m = some k → x ≤ k) :
    limit m x = x ∧ ∀ y, x = limit m y → x = y := by
  cases m with
  | none => exact ⟨rfl,fun _ => id⟩
  | some k =>
    have le := b k rfl
    refine ⟨ite_eq_left le,fun y h => ?_⟩
    change x = fold k y at h
    have alt := (folding k y).2.2.2
    omega

private theorem phaseEq {m : Option Nat} {x y : Nat} (e : Equivalent (lab m) x y) :
    phase x = phase y := e _ (.seed 0)

/-- Repeated inward interventions disclose the precise depth of any
point below the folding threshold, including its immediate successor. -/
private theorem recover (x y : Nat) (b : ∀ k, m = some k → x ≤ k+1)
    (e : Equivalent (lab m) x y) : x = y := by
  induction x generalizing y with
  | zero =>
    have on : true = decide (y = 0) := e _ (.seed 1)
    exact (of_decide_eq_true on.symm).symm
  | succ x ih =>
    cases y with
    | zero =>
      have off : false = true := e _ (.seed 1)
      contradiction
    | succ y =>
      have same := equivalent_step _ e (!phase (x+1))
      rw [retreat,phaseEq e,retreat] at same
      have le (k : Nat) (t : m = some k) := Nat.le_of_succ_le_succ (b k t)
      obtain ⟨fixed,unique⟩ := pin m x le
      rw [fixed] at same
      exact congrArg Nat.succ (unique _ (ih _ (fun k t => Nat.le_succ_of_le (le k t)) same))

theorem openIff (x y : Nat) : Equivalent (lab none) x y ↔ x = y := by
  refine ⟨recover none x y (by simp),?_⟩
  rintro rfl
  exact equivalent_refl _ _

private theorem folds {k x y : Nat} (h : Near k x y) : fold k x = fold k y := by
  rcases h with ⟨e,rfl|⟨hx,hy⟩⟩
  · rfl
  simp only [fold,ite_eq_right (Nat.not_le.mpr hx),ite_eq_right (Nat.not_le.mpr hy),e]

theorem foldedIff (k x y : Nat) : Equivalent (lab (some k)) x y ↔ Near (k+1) x y := by
  constructor
  · intro e
    refine ⟨(phaseIff x y).mp (phaseEq e),?_⟩
    rcases Nat.lt_or_ge (k+1) x with hx|hx
    · rcases Nat.lt_or_ge (k+1) y with hy|hy
      · exact .inr ⟨hx,hy⟩
      exact .inl (recover _ _ _ (by simpa using hy) (equivalent_symm _ e)).symm
    exact .inl (recover _ _ _ (by simpa using hx) e)
  intro h
  rw [equivalent_iff_all_words]
  intro i w
  induction w generalizing x y with
  | nil => exact reading h i
  | cons a w ih =>
    apply ih
    change Near _ (step _ _ _) (step _ _ _)
    unfold step
    rw [(phaseIff x y).mpr h.1]
    split
    · exact advance h
    have same : limit (some k) (inward x) = limit (some k) (inward y) := folds (descend h)
    rw [same]
    exact ⟨rfl,.inl rfl⟩

-- Avoid the classical proof of List.nodup_range.
private theorem distinct (n : Nat) : (List.range n).Nodup := by
  induction n with
  | zero => exact .nil
  | succ n ih =>
    rw [List.range_succ,List.Nodup,List.pairwise_append]
    refine ⟨ih,List.pairwise_singleton _ _,fun a ha b hb => ?_⟩
    rw [List.mem_singleton] at hb
    exact fun e => (Nat.ne_of_lt (List.mem_range.mp ha)) (e.trans hb)

/-- All k+4 classes occur from every preparation. -/
theorem census (k x : Nat) : ∃ slots : List (Reach (instrument (some k)) (embed x)),
    slots.Nodup ∧ slots.length = k+4 ∧ AccessProfile.Covers (instrument (some k)) (embed x) slots := by
  obtain ⟨f,all⟩ := control (some k) x
  let point := fun i => atWord (instrument (some k)) (embed x) (f i)
  refine ⟨(List.range (k+4)).map point,?_,by rw [List.length_map,List.length_range],?_⟩
  · rw [List.Nodup,List.pairwise_map]
    apply (distinct (k+4)).imp_of_mem
    intro i j hi hj ne eq
    have near := (classes _ _ _ _).mp eq
    rw [all,all,foldedIff] at near
    rw [List.mem_range] at hi hj
    unfold Near at near
    omega
  intro p
  let y := run (lab (some k)) p x
  have facts := folding (k+1) y
  refine List.mem_map.mpr ⟨fold (k+1) y,List.mem_range.mpr facts.2.2.1,?_⟩
  unfold point
  rw [classes,all,foldedIff]
  exact ⟨facts.1,facts.2.2.2⟩

theorem unbounded (x : Nat) : ¬ PredictClosure.Finite (instrument none) (embed x) := by
  rintro ⟨slots,cov⟩
  obtain ⟨f,all⟩ := control none x
  obtain ⟨i,p,pos,_,eq⟩ := PersistentCuts.collision
    (a := fun i => atWord (instrument none) (embed x) (f i)) slots (fun _ => cov _)
  rw [classes,all,all,openIff] at eq
  omega

theorem afterHistory (k x : Nat) (p : List Bool) :
    PredictClosure.Finite (instrument (some k)) (run (instrument (some k)) p (embed x)) ∧
    ¬ PredictClosure.Finite (instrument none) (run (instrument none) p (embed x)) := by
  rw [realize,realize]
  obtain ⟨slots,_,_,cover⟩ := census k (run (lab (some k)) p x)
  exact ⟨⟨slots,cover⟩,unbounded _⟩

/-- The first possible distinguishing length is attained. Start at
k+4 on both rays. One inward step leaves k+3 or k+1 respectively. -/
theorem sharp (k : Nat) : ∃ w : List Bool, w.length = k+2 ∧
    (instrument none).read 1 (run (instrument none) w (embed (k+4))) ≠
    (instrument (some k)).read 1 (run (instrument (some k)) w (embed (k+4))) := by
  have path (d : Nat) (h : d ≤ k+1) :
      ∃ w : List Bool, w.length = d ∧ run (lab none) w (d+2) = 2 ∧
        run (lab (some k)) w d = 0 := by
    induction d with
    | zero => exact ⟨[],rfl,rfl,rfl⟩
    | succ d ih =>
      obtain ⟨w,size,u,v⟩ := ih (Nat.le_of_succ_le h)
      refine ⟨(!phase (d+1))::w,congrArg Nat.succ size,?_,?_⟩
      · rw [run,(phaseIff (d+1) (d+3)).mpr (by omega),retreat]
        exact u
      rw [run,retreat,(pin (some k) d (by simpa using Nat.le_of_succ_le_succ h)).1]
      exact v
  obtain ⟨w,size,u,v⟩ := path (k+1) (Nat.le_refl _)
  have folded : limit (some k) (k+3) = k+1 := by
    change fold k (k+3) = k+1
    simp only [fold,ite_eq_right (show ¬ k+3 ≤ k by omega),
      ite_eq_left (show (k+3)%2 = (k+1)%2 by omega)]
  refine ⟨(!phase (k+4))::w,congrArg Nat.succ size,?_⟩
  rw [realize,realize,run,run,retreat,retreat,folded,v]
  change port 1 (run (lab none) w (k+3)) ≠ port 1 0
  rw [u]
  decide
end UHM.NecessityTwin

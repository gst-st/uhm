import PortQuotient
import ProtocolMetric
set_option autoImplicit false

/-!
The primitive is a list of available observed successors, not an
assignment of passage times. Only a change of class contributes an
event. The controller can continue from every occurrence of a class
in exactly the same ways. No embedding, global time or inverse given.
-/
namespace OperationalNetwork.ActionTime

abbrev Source (X : Type) := X → List X

variable {X : Type} (s : Source X) {x y z : X} {n k : Nat}

def Move (x y : X) := y ∈ s x ∧ x ≠ y

/-- The empty history is allowed. Repeating a class is silent. -/
inductive Walk (s : Source X) : X → X → Nat → Prop where
  | idle (x : X) : Walk s x x 0
  | more {x y z : X} {n : Nat} : Move s x y → Walk s y z n → Walk s x z (n+1)

def Leads (x y : X) := ∃ n, Walk s x y n

def Closed (B : X → Prop) := ∀ x y, Move s x y → B x → B y

variable {s} in
theorem join (h : Walk s x y n) (t : Walk s y z k) : Walk s x z (n+k) := by
  induction h with
  | idle => simpa using t
  | more edge _ ih => rw [Nat.succ_add]; exact .more edge (ih t)

theorem one (m : Move s x y) : Walk s x y 1 := .more m (.idle _)

theorem cut : Leads s x y ↔ ∀ B, Closed s B → B x → B y := by
  constructor
  · rintro ⟨_,p⟩ B step source
    induction p with
    | idle => exact source
    | more e _ ih => exact ih (step _ _ e source)
  intro across
  exact across (Leads s x) (fun _ _ e ⟨_,w⟩ => ⟨_,join w (one s e)⟩) ⟨_,.idle x⟩

theorem oneWay : Leads s x y ∧ ¬ Leads s y x ↔
    Leads s x y ∧ ∃ B, Closed s B ∧ B y ∧ ¬ B x := by
  constructor
  · rintro ⟨go,stop⟩
    exact ⟨go,Leads s y,fun _ _ e ⟨_,w⟩ => ⟨_,join w (one s e)⟩,⟨_,.idle y⟩,stop⟩
  rintro ⟨go,B,h,b,a⟩
  exact ⟨go,fun p => a ((cut s).mp p B h b)⟩

theorem noExit (rev : ∀ a b, Move s a b → Move s b a) (go : Leads s x y) :
    Leads s y x := by
  obtain ⟨_,w⟩ := go
  induction w with
  | idle => exact ⟨_,.idle _⟩
  | more e _ ih =>
    obtain ⟨_,t⟩ := ih
    exact ⟨_,join t (one s (rev _ _ e))⟩

variable [DecidableEq X]

/-- A test of reachability, independent of whether an exact clock exists. -/
def within (s : Source X) (x y : X) : Nat → Bool
  | 0 => decide (x = y)
  | n+1 => decide (x = y) || (s x).any fun a => decide (x ≠ a) && within s a y n

theorem withinIff : within s x y k = true ↔ ∃ n ≤ k, Walk s x y n := by
  induction k generalizing x with
  | zero =>
    rw [within,decide_eq_true_iff]
    constructor
    · rintro rfl; exact ⟨_,Nat.le_refl _,.idle _⟩
    rintro ⟨n,le,w⟩
    obtain rfl : n = 0 := by omega
    cases w; rfl
  | succ k ih =>
    rw [within,Bool.or_eq_true,decide_eq_true_iff,List.any_eq_true]
    constructor
    · rintro (rfl|⟨a,edge,e⟩)
      · exact ⟨_,Nat.zero_le _,.idle _⟩
      rw [Bool.and_eq_true,decide_eq_true_iff,ih] at e
      obtain ⟨ne,n,le,w⟩ := e
      exact ⟨_,Nat.succ_le_succ le,.more ⟨edge,ne⟩ w⟩
    rintro ⟨n,le,w⟩
    cases w with
    | idle => exact .inl rfl
    | more edge t =>
      refine .inr ⟨_,edge.1,?_⟩
      rw [Bool.and_eq_true]
      exact ⟨decide_eq_true edge.2,ih.mpr ⟨_,Nat.le_of_succ_le_succ le,t⟩⟩

/-- Truncate at b even if no route exists. The sentinel b is not a
claimed arrival. -/
def level (s : Source X) (x : X) (b : Nat) (y : X) := scan (within s x y) b

theorem below (b : Nat) (lt : level s x b y < b) :
    ∃ n ≤ level s x b y, Walk s x y n := by
  apply (withinIff s).mp
  unfold level at *
  cases b with
  | zero => omega
  | succ b =>
    rw [scan] at lt ⊢
    split at lt
    · rename_i h; rw [ite_eq_left h]; exact h
    · omega

theorem first (b : Nat) (w : Walk s x y n) : level s x b y ≤ n := by
  by_cases ok : n ≤ b
  · exact (scanWitness _ _ n ok ((withinIff s).mpr ⟨n,Nat.le_refl _,w⟩)).2
  exact Nat.le_trans (scanBound _ _) (Nat.le_of_not_le ok)

omit [DecidableEq X] in
def Local (s : Source X) (f : X → Nat) :=
  ∀ i j, Move s i j → f j ≤ f i + 1

omit [DecidableEq X] in
theorem rate (f : X → Nat) (h : Local s f) (w : Walk s x y n) : f y ≤ f x + n := by
  induction w with
  | idle => exact Nat.le_refl _
  | more e _ ih => have := h _ _ e; omega

theorem localLevel (x : X) (b : Nat) : Local s (level s x b) := by
  intro i j e
  by_cases near : level s x b i < b
  · obtain ⟨_,le,w⟩ := below s b near
    exact Nat.le_trans (first s b (join w (one s e))) (Nat.succ_le_succ le)
  exact Nat.le_trans (scanBound _ _) (by omega)

/-- Reachability within k changes iff every locally bounded reading
satisfies the k-step inequality. The separating witness is explicit. -/
theorem dual : (∃ n ≤ k, Walk s x y n) ↔
    ∀ f : X → Nat, Local s f → f y ≤ f x + k := by
  constructor
  · rintro ⟨n,le,w⟩ f h
    exact Nat.le_trans (rate s f h w) (Nat.add_le_add_left le _)
  intro all
  have r := all _ (localLevel s x (k+1))
  have start := first s (k+1) (Walk.idle x)
  obtain ⟨n,le,w⟩ := below s (x := x) (y := y) (k+1) (by omega)
  exact ⟨n,by omega,w⟩

/-- Supply a route witness, never a presumed shortest distance. -/
def experiment (bound : X → X → Nat)
    (routes : ∀ i j, ∃ n ≤ bound i j, Walk s i j n) : Experiment X where
  hit := within s
  bound := bound
  witnessed i j := (withinIff s).mpr (routes i j)
  idle i := decide_eq_true (Eq.refl i)
  separates i j eq := of_decide_eq_true eq
  compose i j t a b p q := by
    obtain ⟨_,le,u⟩ := (withinIff s).mp p
    obtain ⟨_,lt,v⟩ := (withinIff s).mp q
    exact ⟨_,Nat.le_refl _,(withinIff s).mpr ⟨_,Nat.add_le_add le lt,join u v⟩⟩

/-- For a rooted source choose ANY attainable upper bound at each
point. The sweep itself finds the first arrival. -/
structure Cover (s : Source X) (root : X) where
  bound : X → Nat
  route : ∀ x, ∃ n ≤ bound x, Walk s root x n

variable {root : X} (cover : Cover s root)

def arrival (y : X) := level s root (cover.bound y) y

include cover in
theorem attained (y : X) : Walk s root y (arrival s cover y) := by
  obtain ⟨n,le,w⟩ := cover.route y
  have test := scanWitness _ _ _ le ((withinIff s).mpr ⟨_,Nat.le_refl _,w⟩)
  obtain ⟨a,upper,g⟩ := (withinIff s).mp test.1
  have eq : a = arrival s cover y := Nat.le_antisymm upper (first s (cover.bound y) g)
  exact eq ▸ g

theorem intrinsic (other : Cover s root) (y : X) :
    arrival s cover y = arrival s other y :=
  Nat.le_antisymm (first s _ (attained s other y)) (first s _ (attained s cover y))

theorem noShorter (e : Move s x y) : arrival s cover y ≤ arrival s cover x + 1 :=
  first s _ (join (attained s cover x) (one s e))

/-- Modulus zero means an exact count. A phase is a function of the
present state, rather than an independent counter attached to a path. -/
def Clock (s : Source X) (period : Nat) (f : X → Nat) :=
  ∀ a b, Move s a b → f b % period = (f a + 1) % period

def Rejoins (s : Source X) (root : X) (period : Nat) :=
  ∀ y a b, Walk s root y a → Walk s root y b → a % period = b % period

omit [DecidableEq X] in
theorem phase {p : Nat} {f : X → Nat} (clock : Clock s p f) (w : Walk s x y n) :
    f y % p = (f x + n) % p := by
  induction w with
  | idle => rfl
  | @more i j z n e _ ih =>
    rw [ih,← Nat.mod_add_mod,clock i j e,Nat.mod_add_mod,Nat.add_assoc,Nat.add_comm 1 n]

omit [DecidableEq X] in
theorem cancelPhase {p a b r : Nat} (e : (r + a) % p = (r + b) % p) : a % p = b % p := by
  obtain ⟨u,v,h⟩ := Nat.mod_eq_mod_iff.mp e
  rw [Nat.add_assoc,Nat.add_assoc] at h
  exact Nat.mod_eq_mod_iff.mpr ⟨u,v,Nat.add_left_cancel h⟩

omit [DecidableEq X] in
theorem agree {p : Nat} {f : X → Nat} (clock : Clock s p f) (root : X) : Rejoins s root p := by
  intro y a b u v
  exact cancelPhase ((phase s clock u).symm.trans (phase s clock v))

theorem fromRejoins {p : Nat} (h : Rejoins s root p) : Clock s p (arrival s cover) :=
  fun i j e => h j _ _ (attained s cover j) (join (attained s cover i) (one s e))

include cover in
theorem clockIff (p : Nat) :
    (∃ f, Clock s p f) ↔ Rejoins s root p :=
  ⟨fun ⟨_,h⟩ => agree s h root,fun h => ⟨_,fromRejoins s cover h⟩⟩

omit [DecidableEq X] in
theorem loop {p : Nat} {f : X → Nat} (clock : Clock s p f) (w : Walk s x x n) :
    p ∣ n := Nat.dvd_of_mod_eq_zero (by
      have := agree s clock x x n 0 w (.idle x)
      rwa [Nat.zero_mod] at this)

omit [DecidableEq X] in
theorem reversibleBound {p : Nat} {f : X → Nat} (clock : Clock s p f)
    (e : Move s x y) (back : Move s y x) : p ∣ 2 :=
  loop s clock (join (one s e) (one s back))

include cover in
/-- A common phase is also exactly the divisibility condition on all
return walks when every endpoint admits some route back. -/
theorem returnIff (back : ∀ x, Leads s x root) (p : Nat) :
    (∃ f, Clock s p f) ↔ ∀ n, Walk s root root n → p ∣ n := by
  constructor
  · rintro ⟨_,h⟩ n w; exact loop s h w
  intro h
  apply (clockIff s cover p).mpr
  intro y a b u v
  obtain ⟨k,t⟩ := back y
  apply cancelPhase (r := k)
  rw [Nat.add_comm k a,Nat.add_comm k b,Nat.mod_eq_zero_of_dvd (h _ (join u t)),
    Nat.mod_eq_zero_of_dvd (h _ (join v t))]

theorem residue {a b p : Nat} (le : a ≤ b) : a % p = b % p ↔ p ∣ b - a := by
  constructor
  · intro eq
    have e : (a + (b-a)) % p = (a + 0) % p := by
      rw [Nat.add_sub_of_le le,Nat.add_zero,eq]
    have h := cancelPhase e
    rw [Nat.zero_mod] at h
    exact Nat.dvd_of_mod_eq_zero h
  rintro ⟨c,h⟩
  exact Nat.mod_eq_mod_iff.mpr ⟨c,0,by rw [Nat.mul_comm c p,← h,Nat.zero_mul,Nat.add_zero,Nat.add_sub_of_le le]⟩

def slack (x y : X) :=
  if x = y then 0 else arrival s cover x + 1 - arrival s cover y

def meet {Y : Type} (w : List Y) (f : Y → Nat) :=
  w.foldr (fun i n => Nat.gcd (f i) n) 0

theorem divides {Y : Type} (w : List Y) (f : Y → Nat) (p : Nat) :
    p ∣ meet w f ↔ ∀ i ∈ w, p ∣ f i := by
  induction w with
  | nil => simp [meet]
  | cons x w ih =>
    change p ∣ Nat.gcd (f x) (meet w f) ↔ _
    rw [List.forall_mem_cons,← ih]
    exact ⟨fun h => ⟨Nat.dvd_trans h (Nat.gcd_dvd_left _ _),Nat.dvd_trans h (Nat.gcd_dvd_right _ _)⟩,
      fun h => Nat.dvd_gcd h.1 h.2⟩

def modulus (nodes : List X) := meet nodes (fun i => meet (s i) (slack s cover i))

theorem spectrum (nodes : List X) (all : ∀ i, i ∈ nodes) (p : Nat) :
    (∃ f, Clock s p f) ↔ p ∣ modulus s cover nodes := by
  rw [clockIff s cover,modulus,divides]
  constructor
  · intro h i _
    apply (divides _ _ _).mpr
    intro j edge
    by_cases eq : i = j
    · simp [slack,eq]
    have move : Move s i j := ⟨edge,eq⟩
    rw [slack,ite_eq_right eq,← residue (noShorter s cover move)]
    exact fromRejoins s cover h i j move
  intro h
  have good : Clock s p (arrival s cover) := by
    intro i j move
    have a := (divides _ _ _).mp (h i (all i)) j move.1
    rw [slack,ite_eq_right move.2] at a
    exact (residue (noShorter s cover move)).mpr a
  exact agree s good root

theorem independent {otherRoot : X} (other : Cover s otherRoot) (nodes ns : List X)
    (all : ∀ i, i ∈ nodes) (full : ∀ i, i ∈ ns) :
    modulus s cover nodes = modulus s other ns :=
  Nat.dvd_antisymm
    ((spectrum s other ns full _).mp ((spectrum s cover nodes all _).mpr (Nat.dvd_refl _)))
    ((spectrum s cover nodes all _).mp ((spectrum s other ns full _).mpr (Nat.dvd_refl _)))

#print axioms dual
#print axioms spectrum
#print axioms independent
end OperationalNetwork.ActionTime

import ObservationDepth
import FreeLayer
import ActionTime
set_option autoImplicit false

/-! Derive the graph and its event counts from Autogeny experiments.
A second result tests the unrestricted Actica action repertoire directly.
In particular the number of generated classes is not a spatial dimension. -/
namespace UHM.ActionOrigins
open MathFoundations.Autogeny.ActionObservation OperationalNetwork.ActionTime
open UHM.ObservationDepth

variable {X A O : Type}

structure Lab (X A O : Type) where
  m : System X A O Bool
  cap : Nat
  valid : Capacity m cap
  questions : List O
  actions : List A
  complete : ∀ o, o ∈ questions
  offered : ∀ a, a ∈ actions

variable (l : Lab X A O)

def responses : Setoid X where
  r := Equivalent l.m
  iseqv := ⟨equivalent_refl _,equivalent_symm _,equivalent_trans _⟩

abbrev Point := Quotient (responses l)
def point (x : X) : Point l := Quotient.mk _ x

theorem eqIff (x y : X) : point l x = point l y ↔ Equivalent l.m x y :=
  ⟨Quotient.exact,fun e => Quotient.sound (s := responses l) e⟩

def act (a : A) : Point l → Point l :=
  Quotient.lift (fun x => point l (l.m.step a x))
    (fun _ _ h => Quotient.sound (equivalent_step l.m h a))

def source (p : Point l) : List (Point l) := l.actions.map (fun a => act l a p)

/-- Use the proved separating-word bound on observational capacity.
No representative is chosen from a quotient by an oracle. -/
def compare (x y : X) := (search l.m l.questions l.actions (l.cap-2) x y).isNone

theorem correct (x y : X) : compare l x y = true ↔ point l x = point l y := by
  rw [compare,Option.isNone_iff_eq_none,eqIff]
  exact searchExact _ _ _ l.valid l.complete l.offered

def coincides : Point l → Point l → Bool :=
  Quotient.lift₂ (compare l) (by
    intro a b c d ac bd
    rw [Bool.eq_iff_iff,correct,correct,(eqIff l a c).mpr ac,(eqIff l b d).mpr bd])

theorem eqTest (x y : Point l) : coincides l x y = true ↔ x = y :=
  Quotient.inductionOn₂ x y (correct l)

instance : DecidableEq (Point l) :=
  fun x y => decidable_of_iff _ (eqTest l x y)

/-- A count obtained from raw commands and their actual effects. -/
def events : List A → X → Nat
  | [], _ => 0
  | a :: w, x =>
    let y := l.m.step a x
    if compare l x y then events w y else events w y + 1

theorem project (x : X) (w : List A) :
    Walk (source l) (point l x) (point l (run l.m w x)) (events l w x) := by
  induction w generalizing x with
  | nil => exact .idle _
  | cons a w ih =>
    rw [events,run]
    by_cases same : compare l x (l.m.step a x) = true
    · rw [ite_eq_left same,(correct l _ _).mp same]
      exact ih _
    rw [ite_eq_right same]
    have e : Move (source l) (point l x) (point l (l.m.step a x)) :=
      ⟨List.mem_map.mpr ⟨a,l.offered a,rfl⟩,mt (correct l _ _).mpr same⟩
    exact .more e (ih _)

theorem lift (x : X) (z : Point l) (n : Nat) (path : Walk (source l) (point l x) z n) :
    ∃ w, point l (run l.m w x) = z ∧ events l w x = n ∧ w.length = n := by
  induction n generalizing x with
  | zero =>
    cases path
    exact ⟨[],rfl,rfl,rfl⟩
  | succ n ih =>
    cases path with
    | @more i j _ _ edge later =>
      obtain ⟨a,_,rfl⟩ := List.mem_map.mp edge.1
      obtain ⟨w,eq,ev,len⟩ := ih (l.m.step a x) later
      have diff : ¬ compare l x (l.m.step a x) = true := mt (correct l _ _).mp edge.2
      exact ⟨a::w,eq,by simp only [events,ite_eq_right diff,ev],congrArg Nat.succ len⟩

theorem reachable (x y : X) :
    Leads (source l) (point l x) (point l y) ↔
    ∃ w, Equivalent l.m (run l.m w x) y := by
  constructor
  · rintro ⟨n,path⟩
    obtain ⟨w,e,_⟩ := lift l x _ n path
    exact ⟨w,(eqIff l _ _).mp e⟩
  rintro ⟨w,eq⟩
  rw [← (eqIff l _ _).mpr eq]
  exact ⟨_,project l x w⟩

theorem operationalBall (x y : X) (k : Nat) :
    (∃ w, Equivalent l.m (run l.m w x) y ∧ events l w x ≤ k) ↔
    ∀ f : Point l → Nat, Local (source l) f → f (point l y) ≤ f (point l x) + k := by
  rw [← dual]
  constructor
  · rintro ⟨w,e,le⟩
    rw [← (eqIff l _ _).mpr e]
    exact ⟨_,le,project l x w⟩
  rintro ⟨n,le,path⟩
  obtain ⟨w,eq,ev,_⟩ := lift l x _ n path
  exact ⟨w,(eqIff l _ _).mp eq,ev.symm ▸ le⟩

theorem phaseIff (x : X) (cover : Cover (source l) (point l x)) (nodes : List (Point l))
    (all : ∀ p, p ∈ nodes) (k : Nat) :
    k ∣ modulus (source l) cover nodes ↔
    ∀ u v, Equivalent l.m (run l.m u x) (run l.m v x) →
      events l u x % k = events l v x % k := by
  rw [← spectrum (source l) cover nodes all,clockIff (source l) cover]
  constructor
  · intro h u v eq
    exact h _ _ _ (project l x u) (by rw [(eqIff l _ _).mpr eq]; exact project l x v)
  intro h z a b p q
  obtain ⟨u,ea,rfl,_⟩ := lift l x z a p
  obtain ⟨v,eb,rfl,_⟩ := lift l x z b q
  exact h u v ((eqIff l _ _).mp (ea.trans eb.symm))

open UHM.EndogenousActions UHM.FreeLayer UHM.InformationLaws UHM.ActicaSelection
open MathFoundations.Metatheory.DualActica13

def unrestricted (c : Census X) (m : X → X → X) (x : X) := c.states.map (fun u => m u x)

/-- An obstruction to reading physical distance and time directly off
the unrestricted calibrated sector. Every distinction is one step
away. Two- and three-step returns destroy every nontrivial phase. -/
theorem collapse [DecidableEq X] (c : Census X) {m : X → X → X} (law : Laws m) :
    let s := unrestricted c m
    (∀ x y, x ≠ y → Walk s x y 1 ∧ ¬ Walk s x y 0) ∧
    (∀ k, (∃ f, Clock s k f) ↔ k = 1) ∧
    (∀ (f : X → Nat), (∀ x y, Move s x y → f x ≤ f y) → ∀ x y, f x = f y) := by
  intro s
  obtain ⟨d,_,_⟩ := derive c law
  have link (x y : X) (ne : x ≠ y) : Move s x y := by
    obtain ⟨u,e⟩ := d x y ne
    exact ⟨List.mem_map.mpr ⟨u,c.all u,e⟩,ne⟩
  refine ⟨fun i j ne => ⟨one s (link i j ne),?_⟩,?_,?_⟩
  · intro w; cases w; exact ne rfl
  · intro k
    constructor
    · rintro ⟨f,clock⟩
      obtain ⟨i,j,ij⟩ := law.many
      obtain ⟨z,u,v⟩ := law.together i j ij
      have a : i ≠ z := fun e => u (by rw [e,law.self])
      have b : j ≠ z := fun e => v (by rw [e,law.self])
      have pair := reversibleBound s clock (link i j ij) (link j i (Ne.symm ij))
      have triple : k ∣ 3 := loop s clock (join (one s (link i j ij))
        (join (one s (link j z b)) (one s (link z i (Ne.symm a)))))
      exact Nat.dvd_antisymm (Nat.dvd_gcd pair triple) (Nat.one_dvd _)
    rintro rfl
    exact ⟨fun _ => 0,fun _ _ _ => by simp⟩
  intro f rising
  have le (i j : X) : f i ≤ f j := by
    by_cases e : i = j
    · rw [e]; exact Nat.le_refl _
    exact rising i j (link i j e)
  exact fun i j => Nat.le_antisymm (le i j) (le j i)

theorem unrestrictedSector [DecidableEq X] (c : Census X) {S : Actica13Sig}
    {r : O → S.C.Obj → Bool} (B : Sector S r X) (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ u, Equivalent (contexts S r) (S.act (B.rep u) (B.rep u)) (B.rep u))
    (enough : Sufficient B.op) {p q z : X} (diff : p ≠ q) (same : ¬ Disagree B p q z) :
    ∀ k, (∃ f, Clock (unrestricted c B.op) k f) ↔ k = 1 :=
  (collapse c (FreeLayer.extract B sat reflects cal enough diff same)).2.1

#print axioms operationalBall
#print axioms phaseIff
#print axioms collapse
#print axioms unrestrictedSector
end UHM.ActionOrigins

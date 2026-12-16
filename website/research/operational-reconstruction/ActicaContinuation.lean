import ActicaFeedTrial
set_option autoImplicit false

namespace UHM.ActicaFeedTrial.Raw
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Actica.SingleRun OperationalNetwork.Actica.SingleRun.Inquiry
open UHM.ActicaSelection

/-! No inverse, finiteness, stability or name for the current object.
H connects original objects with still possible present ones. E is
the requested equivalence, for example agreement in all contexts. -/
variable {S : Actica13Sig} {A C : Type} (rep : A → S.C.Obj)
  (f : S.C.Obj → Bool) (E : S.C.Obj → S.C.Obj → Prop)
  (H : S.C.Obj → S.C.Obj → Prop)

def transport (b : Bool) (a : Option A) (x w : S.C.Obj) :=
  ∃ z, H x z ∧ f z = b ∧ w = advance S rep a z

inductive Ready : (S.C.Obj → S.C.Obj → Prop) → Prop where
  | stop {P} (back : ∀ x z, P x z → E z x)
      (known : ∀ x z y w, P x z → P y w → f z = f w → E x y) : Ready P
  | ask {P} (c : Bool → Option A)
      (next : ∀ b, Ready (transport rep f P b (c b))) : Ready P

local notation "run" => execute S rep f

def Solved (p : Plan A Bool C) :=
  (∀ x z, H x z → E (run p z).2 x) ∧
  ∀ x z y w, H x z → H y w → (run p z).1 = (run p w).1 → E x y

theorem necessary (p : Plan A Bool C) (h : Solved rep f E H p) : Ready rep f E H := by
  induction p generalizing H with
  | done g =>
    exact .stop h.1 fun x z y w u v t => h.2 x z y w u v (congrArg g t)
  | query c k ih =>
    apply Ready.ask c
    intro b
    apply ih
    constructor
    · rintro x _ ⟨z,u,t,rfl⟩
      have l := h.1 x z u
      rwa [execute,t] at l
    rintro x _ y _ ⟨z,u,t,rfl⟩ ⟨w,v,s,rfl⟩ eq
    apply h.2 x z y w u v
    rwa [execute,execute,t,s]

theorem earlier (p : Plan A Bool (List Bool)) (z : S.C.Obj) (b : Bool) :
    run (prepend b p) z = (b :: (run p z).1,(run p z).2) := by
  induction p generalizing z with
  | done => rfl
  | query c k ih => exact ih _ _

theorem criterion : Ready rep f E H ↔ ∃ p : Plan A Bool (List Bool), Solved rep f E H p := by
  refine ⟨fun ok => ?_,fun ⟨p,h⟩ => necessary rep f E H p h⟩
  induction ok with
  | stop back known =>
    refine ⟨.done (fun b => [b]),back,?_⟩
    intro x z y w u v eq
    exact known x z y w u v (List.cons.inj eq).1
  | @ask P c _ ih =>
    obtain ⟨p,hp⟩ := ih false
    obtain ⟨q,hq⟩ := ih true
    let k := fun b : Bool => if b then q else p
    have works : ∀ b, Solved rep f E (transport rep f P b (c b)) (k b) := by
      intro b
      cases b
      · exact hp
      exact hq
    refine ⟨.query c (fun b => prepend b (k b)),?_,?_⟩
    · intro x z u
      rw [execute,earlier]
      exact (works (f z)).1 x _ ⟨z,u,rfl,rfl⟩
    intro x z y w u v eq
    rw [execute,execute,earlier,earlier] at eq
    obtain ⟨t,_⟩ := List.cons.inj eq
    rw [t, List.cons.injEq] at eq
    exact (works (f w)).2 x _ y _ ⟨z,u,t,rfl⟩ ⟨w,v,rfl,rfl⟩ eq.2

#print axioms criterion
end UHM.ActicaFeedTrial.Raw

namespace UHM.ActicaFeedTrial.Fuse
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Actica.SingleRun UHM.ActicaSelection UHM.ActicaCountermodels

/-- Labels 1, a, 0 with a² = 0. The display lights up exactly at a.
The activity coordinate is part of the source, outside this display. -/
abbrev D := Option Bool
abbrev Obj := Nat × D

def mul : D → D → D
  | none,x => x
  | some b,none => some b
  | some _,some _ => some false

def tab : Table D := ⟨none,mul,fun _ => rfl⟩
abbrev M := source tab
def sensor (_ : Unit) (x : Obj) := decide (x.2 = some true)
abbrev E := Equivalent (contexts M sensor)
abbrev readOut {C : Type} := execute (C := C) M id (sensor ())
def a : Obj := (0,some true)

theorem associative (u v w : Obj) :
    fire M (fire M u v) w = fire M u (fire M v w) := by
  apply Prod.ext
  · exact (Nat.add_assoc w.1 v.1 u.1).symm
  exact (by rintro (_|i) (_|j) (_|k) <;> rfl : ∀ i j k, mul (mul i j) k = mul i (mul j k)) u.2 v.2 w.2

theorem labels (x y : Obj) : E x y ↔ x.2 = y.2 := by
  constructor
  · intro eq
    have h := eq _ (.seed ())
    have k := equivalent_step _ eq (.inl a) _ (.seed ())
    have unique : ∀ i j : D, decide (i = some true) = decide (j = some true) →
        decide (mul (some true) i = some true) = decide (mul (some true) j = some true) →
        i = j := by rintro (_|(_|_)) (_|(_|_)) <;> decide
    exact unique _ _ h k
  intro same f hf
  induction hf generalizing x y with
  | seed => simp only [contexts,sensor,same]
  | pullback cmd _ _ ih =>
    apply ih
    cases cmd with
    | inl t => exact congrArg (mul t.2) same
    | inr t => exact congrArg (fun d => mul d t.2) same

def identify : Plan Obj Bool (Bool × Bool) :=
  .query (fun _ => some a) (fun b => .done fun c => (b,c))

theorem exactRead (x y : Obj) : (readOut identify x).1 = (readOut identify y).1 ↔ E x y := by
  rw [labels]
  let code := fun i : D => (decide (i = some true),decide (mul (some true) i = some true))
  exact (by unfold code; rintro (_|(_|_)) (_|(_|_)) <;> decide : ∀ i j, code i = code j ↔ i = j) x.2 y.2

variable {C : Type}

theorem spent (p : Plan Obj Bool C) (x : Obj) (h : (readOut p x).2.2 = none) :
    x.2 = none := by
  induction p generalizing x with
  | done => exact h
  | query c k ih =>
    have l := ih (sensor () x) _ h
    have no : ∀ i j, mul i j = none → j = none := by rintro (_|i) (_|j) <;> simp [mul]
    cases e : c (sensor () x) with
    | none =>
      rw [e] at l
      exact no x.2 x.2 l
    | some u =>
      rw [e] at l
      exact no u.2 x.2 l

/-- Any protocol returning even the idle label cannot separate it
from zero: the whole trajectory there must use idle or self. -/
theorem blind (p : Plan Obj Bool C) (m n : Nat)
    (h : (readOut p (m,none)).2.2 = none) :
    (readOut p (m,none)).1 = (readOut p (n,some false)).1 := by
  induction p generalizing m n with
  | done => rfl
  | query c k ih =>
    change (readOut (k false) (advance M id (c false) (m,none))).2.2 = none at h
    change (readOut (k false) (advance M id (c false) (m,none))).1 =
      (readOut (k false) (advance M id (c false) (n,some false))).1
    cases eq : c false with
    | none =>
      rw [eq] at h
      exact ih false (m+m) (n+n) h
    | some u =>
      rw [eq] at h
      rcases u with ⟨t,_|b⟩
      · exact ih false (m+t) (n+t) h
      have impossible : some b = (none : D) := spent (k false) _ h
      contradiction

theorem obstruction : SatAll13Act M ∧ SatA5_inj M ∧ SatTEpsHom M ∧
    (∀ x y, (readOut identify x).1 = (readOut identify y).1 ↔ E x y) ∧
    ¬ Raw.Ready (S := M) id (sensor ()) E Eq := by
  refine ⟨allThirteen tab,injective tab,homogeneous tab,exactRead,?_⟩
  intro ready
  obtain ⟨p,back,sep⟩ := (Raw.criterion (S := M) id (sensor ()) E Eq).mp ready
  have h := (labels _ _).mp (back (0,none) _ rfl)
  have impossible : none = some false := (labels _ _).mp
    (sep (0,none) _ (0,some false) _ rfl rfl (blind p 0 0 h))
  contradiction

#print axioms associative
#print axioms obstruction
end UHM.ActicaFeedTrial.Fuse

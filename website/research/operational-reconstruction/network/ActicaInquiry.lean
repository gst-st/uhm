import ActicaSingleRun
set_option autoImplicit false

/-! A pending pair represents two different initial possibilities with
the SAME transcript so far. Keep its endpoints even if they coincide.
The only observations used by the policy are the actual readings. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B C : Type} {G : Arena A} {r : A → B}

abbrev Pairs (A : Type) := List (A × A)

def step (G : Arena A) : Option A → A → A
  | none,x => G.mul x x
  | some a,x => G.mul a x

def Solves (G : Arena A) (r : A → B) (p : Plan A B C) (P : Pairs A) :=
  ∀ x y, (x,y) ∈ P → answer G r p x ≠ answer G r p y

/-- All steps count. The initial read and the read at a leaf are free. -/
def Within : Nat → Plan A B C → Prop
  | _,.done _ => True
  | 0,.query _ _ => False
  | n+1,.query _ next => ∀ b, Within n (next b)

def menu (G : Arena A) := none :: G.names.map some

theorem full (a : Option A) : a ∈ menu G := by
  cases a with
  | none => exact List.mem_cons_self
  | some a => exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨a,G.full _,rfl⟩)

/-- Preserve the earlier reading in the transcript even if later
actions take different branches to the same state. -/
def prepend (b : B) : Plan A B (List B) → Plan A B (List B)
  | .done f => .done fun z => b :: f z
  | .query c k => .query c fun z => prepend b (k z)

theorem trace (b : B) (p : Plan A B (List B)) (x : A) :
    answer G r (prepend b p) x = b :: answer G r p x := by
  induction p generalizing x with
  | done => rfl
  | query c k ih => exact ih _ _

theorem sameDepth (b : B) {n : Nat} {p : Plan A B (List B)} (h : Within n p) :
    Within n (prepend b p) := by
  induction p generalizing n with
  | done => cases n <;> trivial
  | query c k ih =>
    cases n with
    | zero => exact False.elim h
    | succ n => exact fun z => ih z (h z)

variable [DecidableEq B]

def finished (r : A → B) (P : Pairs A) :=
  P.all fun p => decide (r p.1 ≠ r p.2)

def branch (G : Arena A) (r : A → B) (P : Pairs A) (b : B) (a : Option A) :=
  (P.filter fun p => decide (r p.1 = b ∧ r p.2 = b)).map
    fun p => (step G a p.1,step G a p.2)

theorem mem {P : Pairs A} {b : B} {a : Option A} {u v : A} :
    (u,v) ∈ branch G r P b a ↔
      ∃ x y, (x,y) ∈ P ∧ r x = b ∧ r y = b ∧ step G a x = u ∧ step G a y = v := by
  simp only [branch,List.mem_map,List.mem_filter,decide_eq_true_iff,Prod.mk.injEq]
  constructor
  · rintro ⟨⟨x,y⟩,⟨p,h,k⟩,s,t⟩
    exact ⟨x,y,p,h,k,s,t⟩
  rintro ⟨x,y,p,h,k,s,t⟩
  exact ⟨(x,y),⟨p,h,k⟩,s,t⟩

theorem finishIff (r : A → B) (P : Pairs A) :
    finished r P = true ↔ ∀ x y, (x,y) ∈ P → r x ≠ r y := by
  simp only [finished,List.all_eq_true,decide_eq_true_iff]
  exact ⟨fun h x y => h (x,y),fun h ⟨x,y⟩ => h x y⟩

/-- Evaluate a branch only after knowing its current reading. Its
next command must work for every remaining candidate jointly. -/
def can (G : Arena A) (r : A → B) : Nat → Pairs A → Bool
  | 0,P => finished r P
  | n+1,P => finished r P || G.names.all fun z =>
    (menu G).any fun a => can G r n (branch G r P (r z) a)

variable {P : Pairs A} {n : Nat}

theorem later (good : finished r P = true) : can G r n P = true := by
  cases n <;> simp only [can,good,Bool.true_or]

omit [DecidableEq B] in
theorem move (p : B → Plan A B C) (c : B → Option A) (x : A) :
    answer G r (.query c p) x = answer G r (p (r x)) (step G (c (r x)) x) := by
  simp only [answer,step]
  cases c (r x) <;> rfl

theorem descend {c : B → Option A} {k : B → Plan A B C}
    (s : Solves G r (.query c k) P) (b : B) :
    Solves G r (k b) (branch G r P b (c b)) := by
  intro u v h
  obtain ⟨x,y,pair,hx,hy,rfl,rfl⟩ := mem.mp h
  have sep := s x y pair
  rwa [move,move,hx,hy] at sep

theorem combine {c : B → Option A} {k : B → Plan A B (List B)}
    (works : ∀ b, Solves G r (k b) (branch G r P b (c b))) :
    Solves G r (.query c fun b => prepend b (k b)) P := by
  intro x y pair same
  rw [move,move,trace,trace] at same
  obtain ⟨hx,eq⟩ := List.cons.inj same
  rw [hx] at eq
  exact works (r y) _ _ (mem.mpr ⟨x,y,pair,hx,rfl,rfl,rfl⟩) eq

theorem complete (p : Plan A B C) (depth : Within n p) (ok : Solves G r p P) :
    can G r n P = true := by
  induction p generalizing n P with
  | done f =>
    exact later ((finishIff r P).mpr fun x y h eq => ok x y h (congrArg f eq))
  | query c k ih =>
    cases n with
    | zero => exact False.elim depth
    | succ n =>
      rw [can,Bool.or_eq_true]
      apply Or.inr
      apply List.all_eq_true.mpr
      intro z _
      exact List.any_eq_true.mpr ⟨c (r z),full _,ih (r z) (depth _) (descend ok _)⟩

private theorem ready (ok : can G r (n+1) P = true) (more : finished r P ≠ true) (b : B) :
    ∃ a ∈ menu G, can G r n (branch G r P b a) = true := by
  rw [can,Bool.or_eq_true] at ok
  have cells := List.all_eq_true.mp (ok.resolve_left more)
  cases found : G.names.find? (fun x => decide (r x = b)) with
  | some x =>
    have tie := List.find?_some found
    have e : r x = b := of_decide_eq_true tie
    rw [← e]
    exact List.any_eq_true.mp (cells x (G.full x))
  | none =>
    refine ⟨none,full _,later ((finishIff _ _).mpr ?_)⟩
    intro u v h
    obtain ⟨x,_,_,hx,_⟩ := mem.mp h
    exact False.elim (List.find?_eq_none.mp found x (G.full x) (decide_eq_true hx))

def select (ok : can G r (n+1) P = true) (more : finished r P ≠ true) (b : B) :
    {a : Option A // can G r n (branch G r P b a) = true} :=
  let h := List.find?_isSome.mpr (ready ok more b)
  have chosen := List.find?_some (Option.some_get h).symm
  ⟨Option.get _ h,chosen⟩

/-- Return a bounded plan and proof that it solves every requested
pair. All readings, including unreachable ones, have a proved branch. -/
def build (n : Nat) (P : Pairs A) (ok : can G r n P = true) :
    {p : Plan A B (List B) // Within n p ∧ Solves G r p P} := by
  by_cases h : finished r P = true
  · refine ⟨.done (fun b => [b]),by cases n <;> trivial,?_⟩
    intro x y pair same
    exact (finishIff _ _).mp h x y pair (List.cons.inj same).1
  cases n with
  | zero => exact False.elim (h ok)
  | succ n =>
    let cmd := select ok h
    let next := fun b => build n _ (cmd b).property
    refine ⟨.query (fun b => (cmd b).val) (fun b => prepend b (next b).val),
      fun b => sameDepth b (next b).property.1,?_⟩
    exact combine (k := fun b => (next b).val) (fun b => (next b).property.2)

theorem decision : can G r n P = true ↔
    ∃ (D : Type) (p : Plan A B D), Within n p ∧ Solves G r p P := by
  refine ⟨fun ok => ⟨_,(build n P ok).val,(build n P ok).property⟩,?_⟩
  rintro ⟨_,p,d,s⟩
  exact complete p d s

#print axioms decision
end OperationalNetwork.Actica.SingleRun.Inquiry

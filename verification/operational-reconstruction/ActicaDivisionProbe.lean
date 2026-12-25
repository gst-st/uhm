import ActicaDivisionContact
set_option autoImplicit false

/-! The same transfer instructions that make two equal portions act
as a comparison probe. A temporary account can be unwound after any
successful prefix. Only the released signal enters the receiver. -/
namespace UHM.DivisionProbe
open StockScale DivisionAccess Necessity DivisionRule DivisionContact
variable {Q X A I Y : Type} [Zero Q] [Add Q]

/-- Source x, temporary balance y, final balances r and t. -/
def Move : List Q → Q → Q → Q → Q → Prop
  | [], x, y, r, t => x = r ∧ y = t
  | d::w, x, y, r, t => ∃ u, x = d+u ∧ Move w u (d+y) r t

def Runs (w : List Q) (x : Q) := ∃ r t, Move w x 0 r t

def Outcome (w : List Q) (x y z : Q) :=
  (Runs w x ∧ ¬ Runs w y ∧ z = x) ∨
  (Runs w y ∧ ¬ Runs w x ∧ z = y) ∨
  (Runs w x ∧ Runs w y ∧ z = x+y)

def Probe (G : Q → Prop) (c z : Q) :=
  ∃ x y, Reach G false (c+c) x y ∧
    ∃ w : List Q, (∀ d ∈ w, G d) ∧ w.sum = c ∧ Outcome w x y z

def Replicates (G : Q → Prop) (b : Q) :=
  ∀ q, q ≠ 0 → Fits (q+q) b → Reach G false (q+q) q q

variable {x y r t c b z : Q} {w : List Q} {G : Q → Prop}

omit [Zero Q] in
theorem reverse (m : Move w x y r t) : Move w.reverse t r y x := by
  have last (l : List Q) (d a b' u v) (k : Move l a b' (d+u) v) :
      Move (l++[d]) a b' u (d+v) := by
    induction l generalizing a b' with
    | nil => exact ⟨u,k.1,rfl,congrArg (d+·) k.2⟩
    | cons e l ih =>
      obtain ⟨j,h,n⟩ := k
      exact ⟨j,h,ih j (e+b') n⟩
  induction w generalizing x y with
  | nil => exact ⟨m.2.symm,m.1.symm⟩
  | cons d w ih =>
    obtain ⟨u,rfl,n⟩ := m
    rw [List.reverse_cons]
    exact last _ _ _ _ _ _ (ih n)

variable (s : Scale Q)
include s

theorem executable (w : List Q) (x y : Q) :
    (∃ r t, Move w x y r t) ↔ Fits w.sum x := by
  induction w generalizing x y with
  | nil => exact iff_of_true ⟨x,y,rfl,rfl⟩ ⟨x,(s.empty _).symm⟩
  | cons d w ih =>
    rw [List.sum_cons]
    constructor
    · rintro ⟨r,t,u,rfl,m⟩
      exact s.add (s.refl d) ((ih u (d+y)).mp ⟨r,t,m⟩)
    rintro ⟨a,rfl⟩
    obtain ⟨r,t,m⟩ := (ih (w.sum+a) (d+y)).mpr ⟨a,rfl⟩
    exact ⟨r,t,_,s.assoc _ _ _,m⟩

theorem pays (word : w.sum = c) (x : Q) : Runs w x ↔ Fits c x := by
  rw [← word]
  exact executable s w x 0

private theorem check (e : x+y = c+c) : Fits c x ↔ Fits y c := by
  constructor
  · intro le
    have v := s.add le (s.refl y)
    rw [e] at v
    exact s.subtract v
  intro le
  have v := s.add (s.refl x) le
  rw [e,s.comm x c] at v
  exact s.subtract v

theorem comparison (e : x+y = c+c) (word : w.sum = c) :
    (Runs w x ∧ ¬ Runs w y) ↔ Strict x y := by
  rw [pays s word x,pays s word y,check s e,check s ((s.comm y x).trans e)]
  constructor
  · exact fun h l => h.2 (s.trans l h.1)
  intro win
  have g : Band c c x := (NecessityReturn.division s).mpr ⟨y,e.symm,win⟩
  exact ⟨(check s e).mp ((s.compare c x).resolve_right g.1),g.1⟩

theorem tie (e : x+y = c+c) (word : w.sum = c) :
    (Runs w x ∧ Runs w y) ↔ x = y := by
  rw [pays s word x,pays s word y]
  refine ⟨fun h => ?_,fun same => ?_⟩
  · have l := s.antisymm h.1 ((check s ((s.comm y x).trans e)).mp h.2)
    have k := s.antisymm h.2 ((check s e).mp h.1)
    exact l.symm.trans k
  rw [same] at e ⊢
  rcases s.compare c y with u|u
  · exact ⟨u,u⟩
  have k := (check s e).mpr u
  exact ⟨k,k⟩

theorem result (e : x+y = c+c) (word : w.sum = c) (z : Q) :
    Outcome w x y z ↔ (Strict x y ∧ z = x) ∨ (Strict y x ∧ z = y) ∨ (x = y ∧ z = x+y) := by
  unfold Outcome
  rw [← and_assoc,← and_assoc,← and_assoc,
    comparison s e word,comparison s ((s.comm y x).trans e) word,tie s e word]

theorem total (e : x+y = c+c) (word : w.sum = c) : ∃ z, Outcome w x y z := by
  rcases s.compare x y with ⟨d,k⟩|⟨d,k⟩
  · rcases s.zeroTest d with rfl|p
    · rw [s.rightEmpty] at k
      exact ⟨_,(result s e word _).mpr (.inr (.inr ⟨k.symm,rfl⟩))⟩
    exact ⟨y,(result s e word _).mpr (.inr (.inl ⟨by rw [k]; exact greater s p,rfl⟩))⟩
  rcases s.zeroTest d with rfl|p
  · rw [s.rightEmpty] at k
    exact ⟨_,(result s e word _).mpr (.inr (.inr ⟨k,rfl⟩))⟩
  exact ⟨x,(result s e word _).mpr (.inl ⟨by rw [k]; exact greater s p,rfl⟩)⟩

theorem agreement (split : Reach G false (c+c) c c) :
    Probe G c = Record G false Strict c := by
  obtain ⟨w,m,d⟩ := ((oneWay _ _ s _ _).mp split).2
  funext v
  apply propext
  constructor
  · rintro ⟨x,y,h,l,_,k,a⟩
    exact ⟨x,y,h,(result s (conserved _ _ _ s h) k _).mp a⟩
  rintro ⟨x,y,h,a⟩
  exact ⟨x,y,h,w,m,d,(result s (conserved _ _ _ s h) d _).mpr a⟩

theorem accessible (repl : Replicates G b) (room : Fits (c+c) b) : Available G false c := by
  apply (oneDirection s).mpr
  intro x y e g
  apply Or.inl
  rcases s.zeroTest y with rfl|p
  · exact ⟨[],fun _ h => False.elim (List.not_mem_nil h),rfl⟩
  have le := (s.compare x y).resolve_left g
  have fits := s.add le (s.refl y)
  rw [e] at fits
  exact ((oneWay _ _ s _ _).mp (repl y p (s.trans fits room))).2

theorem law (repl : Replicates G b) (c : Q) (p : c ≠ 0) (room : Fits (c+c) b) :
    Probe G c = Band c c := by
  rw [agreement s (repl c p room)]
  exact records s (consistent s) (isolate s (pooled s)) p (accessible s repl room)

open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)

/-- The working input is the actual transfer menu, the replication
domain and the repeated delivery task. No preference relation is supplied. -/
theorem capacity {S : System X A I Y} {o : X} {a : Q} {n : Nat}
    [DecidableEq Y] (repl : Replicates G b) (pa : a ≠ 0)
    (lim : NecessityReturn.Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Transfer S o (Probe G) a b ↔ Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] :=
  criterion s (law s repl) pa lim cs menu is tests

end UHM.DivisionProbe

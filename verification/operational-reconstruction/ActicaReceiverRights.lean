import ActicaDivisionBatch
set_option autoImplicit false

/-! Requests against one common stock. A draw can lose stock or be
unavailable, but cannot use a new deposit. Identical amounts at different
positions are separate claims. No equality test on amounts is needed. -/
namespace UHM.ReceiverRights
open StockScale

structure Vault (X Q : Type) [Add Q] where
  stock : X → Q
  draw : X → Q → X → Prop
  paid : ∀ x t y, draw x t y → Fits (t + stock y) (stock x)

variable {X Q : Type} [Add Q] (V : Vault X Q)

def Pays (x : X) : List Q → Prop
  | [] => True
  | t::r => ∃ y, V.draw x t y ∧ Pays y r

/-- An execution may depend on the whole order announced. -/
def Honors (x : X) (l : List Q) := ∀ r, l.Perm r → Pays V x r

/-- Choose the next request first. One successor must then support
every order of the remaining requests, including repeated values. -/
def Keeps (x : X) (l : List Q) :=
  ∀ t r, l.Perm (t::r) → ∃ y, V.draw x t y ∧ Honors V y r

def Functional := ∀ x t y z, V.draw x t y → V.draw x t z → y = z

/-- The same requirement can be maintained after every draw.
The invariant supplies a successor before the next order is known. -/
def Protected (x : X) (l : List Q) :=
  ∃ R : X → List Q → Prop, R x l ∧
    ∀ z a, R z a → ∀ t r, a.Perm (t::r) → ∃ y, V.draw z t y ∧ R y r

variable {V} {x : X} {l r : List Q}

theorem perm (p : l.Perm r) : Honors V x l ↔ Honors V x r :=
  ⟨fun h u e => h u (p.trans e),fun h u e => h u (p.symm.trans e)⟩

theorem enough (h : Keeps V x l) : Honors V x l := by
  intro a p
  cases a with
  | nil => trivial
  | cons t a =>
    obtain ⟨y,step,rest⟩ := h t a p
    exact ⟨y,step,rest _ (.refl _)⟩

theorem preserves (f : Functional V) (h : Honors V x l) : Keeps V x l := by
  intro t a p
  obtain ⟨y,d,_⟩ := h _ p
  refine ⟨y,d,fun r e => ?_⟩
  obtain ⟨z,k,tail⟩ := h _ (p.trans (.cons t e))
  rw [f x t y z d k]
  exact tail

theorem criterion (f : Functional V) : Honors V x l ↔ Keeps V x l :=
  ⟨preserves f,enough⟩

theorem safe (h : Protected V x l) : Honors V x l := by
  obtain ⟨R,live,maintain⟩ := h
  intro a p
  induction a generalizing l x with
  | nil => trivial
  | cons t a ih =>
    obtain ⟨y,d,rest⟩ := maintain x l live t a p
    exact ⟨y,d,ih rest (.refl _)⟩

theorem remaining (h : Protected V x l) : Keeps V x l := by
  obtain ⟨R,live,maintain⟩ := h
  intro t a p
  obtain ⟨y,d,rest⟩ := maintain x l live t a p
  exact ⟨y,d,safe ⟨R,rest,maintain⟩⟩

theorem protectedIff (f : Functional V) : Protected V x l ↔ Honors V x l :=
  ⟨safe,fun h => ⟨Honors V,h,fun _ _ => preserves f⟩⟩

variable [Zero Q]

/-- The zero after the new stock is the loss. It also supplies
the witness to the budget inequality before the scale laws are used. -/
def pool : Vault Q Q where
  stock z := z
  draw z t y := z = (t+y)+0
  paid _ _ _ e := ⟨0,e⟩

variable (s : Scale Q)
include s

theorem sumPerm (p : l.Perm r) : l.sum = r.sum := by
  induction p with
  | nil => rfl
  | cons _ _ ih => rw [List.sum_cons,List.sum_cons,ih]
  | swap a b u =>
    simp only [List.sum_cons]
    rw [← s.assoc,s.comm b a,s.assoc]
  | trans _ _ p q => exact p.trans q

theorem cost (h : Pays V x l) : Fits l.sum (V.stock x) := by
  induction l generalizing x with
  | nil => exact ⟨_,(s.empty _).symm⟩
  | cons t a ih =>
    obtain ⟨y,d,p⟩ := h
    rw [List.sum_cons]
    exact s.trans (s.add (s.refl _) (ih p)) (V.paid x t y d)

theorem bound (h : Honors V x l) : Fits l.sum (V.stock x) :=
  cost s (h _ (.refl _))

theorem exactDraw {z t y : Q} : pool.draw z t y ↔ z = t+y := by
  change z = (t+y)+0 ↔ _
  rw [s.rightEmpty]

theorem unique : Functional (pool (Q := Q)) := by
  intro x t y z d e
  exact s.cancel t _ _ (((exactDraw s).mp d).symm.trans ((exactDraw s).mp e))

theorem realize {x : Q} : Honors pool x l ↔ Fits l.sum x := by
  refine ⟨bound s,fun h a p => ?_⟩
  rw [sumPerm s p] at h
  clear p
  induction a generalizing x with
  | nil => trivial
  | cons t a ih =>
    obtain ⟨u,e⟩ := h
    rw [List.sum_cons,s.assoc] at e
    exact ⟨a.sum+u,(exactDraw s).mpr e,ih ⟨u,rfl⟩⟩

theorem protectedPool {x : Q} : Protected pool x l ↔ Fits l.sum x :=
  (protectedIff (unique s)).trans (realize s)

/-- Either bill fits the original pool. A second invocation of the
singleton test would reuse stock already spent on the first bill. -/
theorem doubleClaim (u : Q) (p : u ≠ 0) :
    Honors pool (u+u) [u] ∧ Honors pool (u+u) [u+u] ∧
      ¬ Honors pool (u+u) [u,u+u] := by
  rw [realize s,realize s,realize s]
  simp only [List.sum_cons,List.sum_nil,s.rightEmpty]
  refine ⟨s.left _ _,s.refl _,fun bad => ?_⟩
  have le : Fits (u+u) u := s.subtract bad
  have eq := s.antisymm le (s.left _ _)
  exact p (s.cancel u _ _ (eq.trans (s.rightEmpty u).symm))

/-- A nondeterministic vault can require a guess of the next request
when paying the current one. It still has exact stock accounting. -/
def forecast : Vault (Q × Option Q) Q where
  stock z := z.1
  draw z t y := pool.draw z.1 t y.1 ∧ (z.2 = none ∨ z.2 = some t) ∧ ∃ u, y.2 = some u
  paid z t y d := pool.paid z.1 t y.1 d.1

theorem announced (a : List Q) : Honors forecast (a.sum,none) a := by
  intro w p
  rw [sumPerm s p]
  have run (b : Option Q) (ok : b = none ∨ b = some (w.headD 0)) :
      Pays forecast (w.sum,b) w := by
    clear p
    induction w generalizing b with
    | nil => trivial
    | cons t w ih =>
      refine ⟨(w.sum,some (w.headD 0)),⟨(exactDraw s).mpr List.sum_cons,ok,_,rfl⟩,?_⟩
      exact ih _ (.inr rfl)
  exact run none (.inl rfl)

/-- Even without losses, every announced ordering can succeed while
no first draw of u preserves both orders of the two remaining claims. -/
theorem advanceNotice (u v : Q) (ne : u ≠ v) :
    Honors forecast ([u,u,v].sum,none) [u,u,v] ∧
      ¬ Keeps forecast ([u,u,v].sum,none) [u,u,v] := by
  refine ⟨announced s _,fun keep => ?_⟩
  obtain ⟨y,⟨_,_,g,e⟩,all⟩ := keep u [u,v] (.refl _)
  have forced (t : Q) (r : List Q) (paid : Pays forecast y (t::r)) : g = t := by
    obtain ⟨_,⟨_,allowed,_⟩,_⟩ := paid
    rw [e] at allowed
    exact Option.some.inj (allowed.resolve_left (Option.some_ne_none _))
  exact ne ((forced u [v] (all _ (.refl _))).symm.trans
    (forced v [u] (all _ (.swap v u []))))

end UHM.ReceiverRights

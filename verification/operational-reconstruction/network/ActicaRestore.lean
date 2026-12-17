import ActicaInquiryTrace
set_option autoImplicit false

/-! The experiment may leave the source changed. Restoration must
choose its final command from the record, never from the true state. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B C D : Type} {G : Arena A} {r : A → B} {x y : A}

def endState (G : Arena A) (r : A → B) : Plan A B C → A → A
  | .done _,u => u
  | .query c k,u => endState G r (k (r u)) (step G (c (r u)) u)

theorem covariant (p : Plan A B C) (h : Same G r x y) :
    Same G r (endState G r p x) (endState G r p y) := by
  induction p generalizing x y with
  | done => exact h
  | query c k ih =>
    rw [endState,endState,Trial.now (Feedback.forget h)]
    exact ih _ (respectStep h _)

/-- No pair with a common record loses its last possible distinction. -/
def Keeps (G : Arena A) (r : A → B) (p : Plan A B C) :=
  ∀ u v, answer G r p u = answer G r p v →
    Same G r (endState G r p u) (endState G r p v) → Same G r u v

def Restores (G : Arena A) (r : A → B) (p : Plan A B C) :=
  ∀ u, Same G r (endState G r p u) u

theorem restoredKeeps {p : Plan A B C} (h : Restores G r p) : Keeps G r p := by
  intro u v _ e
  have eqv := Feedback.equivalence (G := G) (R := Trial.Future G r) Trial.eqv
  exact eqv.trans (eqv.symm (h u)) (eqv.trans e (h v))

def close (a : C → A) : Plan A B C → Plan A B C
  | .done f => .query (fun b => some (a (f b))) (fun b => .done fun _ => f b)
  | .query c k => .query c fun b => close a (k b)

theorem record (p : Plan A B C) (a : C → A) :
    answer G r (close a p) x = answer G r p x := by
  induction p generalizing x with
  | done => rfl
  | query c k ih => rw [close,move,move]; exact ih _

theorem final (p : Plan A B C) (a : C → A) :
    endState G r (close a p) x = G.mul (a (answer G r p x)) (endState G r p x) := by
  induction p generalizing x with
  | done => rfl
  | query c k ih => rw [close,endState,endState,move]; exact ih _

variable [DecidableEq A]

/-- Simulate one representative of the measured record. The default
is used only for impossible records, outside the range of the tree. -/
def correction (G : Arena A) (r : A → B) [DecidableEq C] (p : Plan A B C) (c : C) : A :=
  let u := (G.names.find? (fun u => decide (answer G r p u = c))).getD G.e
  G.mul u (G.rev (endState G r p u))

theorem repair [DecidableEq C] (p : Plan A B C)
    (full : ∀ u v, answer G r p u = answer G r p v → Same G r u v) :
    Restores G r (close (correction G r p) p) := by
  intro u
  rw [final]
  have hit : (G.names.find? (fun z => decide (answer G r p z = answer G r p u))).isSome :=
    List.find?_isSome.mpr ⟨u,G.full u,decide_eq_true rfl⟩
  have eq := List.find?_some (Option.some_get hit).symm
  have tie := full _ u (of_decide_eq_true eq)
  have shifted := Feedback.left Trial.shift (correction G r p (answer G r p u)) (covariant p tie)
  have eqv := Feedback.equivalence (G := G) (R := Trial.Future G r) Trial.eqv
  apply eqv.trans (eqv.symm shifted)
  unfold correction
  simp only [← Option.get_eq_getD _ (h := hit),G.assoc,G.undo,G.right]
  exact tie

/-- A known finite plan for a comparison need not solve all pairs
itself. It must preserve the unreported distinctions everywhere. -/
def Each (G : Arena A) (r : A → B) :=
  ∀ u v, ¬ Same G r u v → ∃ (E : Type) (p : Plan A B E),
    Keeps G r p ∧ answer G r p u ≠ answer G r p v

def carry (f : B → C) : Plan A B D → Plan A B (C × D)
  | .done g => .done fun b => (f b,g b)
  | .query c k => .query c fun b => carry (fun _ => f b) (k b)

def follow (q : Plan A B D) : Plan A B C → Plan A B (C × D)
  | .done f => carry f q
  | .query c k => .query c fun b => follow q (k b)

omit [DecidableEq A] in
theorem carried (q : Plan A B D) (f : B → C) :
    answer G r (carry f q) x = (f (r x),answer G r q x) := by
  induction q generalizing x f with
  | done => rfl
  | query c k ih => rw [carry,move,move]; exact ih _ _

omit [DecidableEq A] in
theorem paired (q : Plan A B D) (p : Plan A B C) :
    answer G r (follow q p) x = (answer G r p x,answer G r q (endState G r p x)) := by
  induction p generalizing x with
  | query c k ih => rw [follow,move,move,endState]; exact ih _
  | done f => exact carried q f

omit [DecidableEq A] in
theorem collect [DecidableEq B] (each : Each G r) (P : Pairs A) :
    ∃ (E : Type) (p : Plan A B E), ∀ u v, (u,v) ∈ P →
      answer G r p u = answer G r p v → Same G r u v := by
  induction k : P.length generalizing P with
  | zero =>
    rw [List.length_eq_zero_iff.mp k]
    exact ⟨B,.done id,fun _ _ h => False.elim (List.not_mem_nil h)⟩
  | succ n ih =>
    cases P with
    | nil => exact False.elim (Nat.noConfusion k)
    | cons a ps =>
      obtain ⟨x,y⟩ := a
      have len := Nat.succ.inj k
      cases tie : Trial.separate G r x y with
      | none =>
        obtain ⟨E,p,h⟩ := ih ps len
        refine ⟨E,p,?_⟩
        intro u v pair eq
        rcases List.mem_cons.mp pair with e|tail
        · obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
          exact Trial.complete.mpr (Trial.noneIff.mp tie)
        exact h _ _ tail eq
      | some w =>
        have diff : ¬ Same G r x y := by
          intro h
          have no := Trial.noneIff.mpr (Trial.complete.mp h)
          rw [tie] at no
          contradiction
        obtain ⟨F,p,safe,apart⟩ := each x y diff
        let rest := ps.map fun i => (endState G r p i.1,endState G r p i.2)
        obtain ⟨E,q,h⟩ := ih rest ((List.length_map _).trans len)
        refine ⟨F × E,follow q p,?_⟩
        intro u v pair eq
        rw [paired,paired,Prod.mk.injEq] at eq
        rcases List.mem_cons.mp pair with e|tail
        · obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
          exact False.elim (apart eq.1)
        exact safe _ _ eq.1 (h _ _ (List.mem_map.mpr ⟨(u,v),tail,rfl⟩) eq.2)

variable [DecidableEq B]

def Repeatable (G : Arena A) (r : A → B) :=
  ∃ p : Plan A B (List B), Restores G r p ∧
    ∀ u v, answer G r p u = answer G r p v ↔ Same G r u v

theorem repeatableIff : Repeatable G r ↔ Won G r (demands G r) := by
  constructor
  · rintro ⟨p,_,full⟩
    exact ⟨List B,p,(exactTarget p).mpr full⟩
  intro win
  obtain ⟨p,_,solves⟩ := build _ _ (saturation.mpr win)
  have all := (exactTarget p).mp solves
  refine ⟨_,repair p (fun _ _ => (all _ _).mp),?_⟩
  intro u v
  rw [record,record,all]

theorem eachIff : Each G r ↔ Repeatable G r := by
  constructor
  · intro each
    obtain ⟨E,p,h⟩ := collect each (allPairs G)
    exact repeatableIff.mpr ⟨E,p,fun u v pair e => requested.mp pair (h _ _ (present G u v) e)⟩
  rintro ⟨p,restored,all⟩ u v diff
  exact ⟨List B,p,restoredKeeps restored,fun tie => diff ((all _ _).mp tie)⟩

/-- Direct compiler in the guarded case. No fixed-point enumeration. -/
def cycle (G : Arena A) (r : A → B) : Plan A B (List B) :=
  let p := fixed (B := B) (harvest G r (demands G r))
  close (correction G r p) p

theorem cycleLaw (h : Guard G r) :
    Restores G r (cycle G r) ∧
      ∀ u v, answer G r (cycle G r) u = answer G r (cycle G r) v ↔ Same G r u v := by
  let p := fixed (B := B) (harvest G r (demands G r))
  have ok : Solves G r p (demands G r) :=
    fun u v mem eq => requested.mp mem (harvestComplete h _ u v mem ((execution _).mp eq))
  have all := (exactTarget p).mp ok
  refine ⟨repair p (fun _ _ => (all _ _).mp),?_⟩
  intro u v
  unfold cycle
  rw [record,record]
  exact all _ _

#print axioms cycleLaw
#print axioms eachIff
#print axioms repeatableIff
#print axioms repair
#print axioms paired
end OperationalNetwork.Actica.SingleRun.Inquiry

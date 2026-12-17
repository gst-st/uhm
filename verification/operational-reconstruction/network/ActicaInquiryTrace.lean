import ActicaInquiryWord
set_option autoImplicit false

/-! Compile all fresh comparisons to ONE open-loop word in a guarded
source, and contrast that sufficient law with exact viability. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B : Type} {G : Arena A} {r : A → B} {x y : A}

def pending (G : Arena A) (w : Word A) (P : Pairs A) :=
  P.map fun p => (last G w p.1,last G w p.2)

variable [DecidableEq A] [DecidableEq B]

def test (G : Arena A) (r : A → B) (x y : A) : Word A :=
  match Trial.separate G r x y with
  | none => []
  | some w => guarded G w

theorem testSafe (ok : Guard G r) : Safe G r (test G r x y) := by
  unfold test
  split
  · exact fun _ _ _ t => t
  exact guardedSafe ok _

theorem testComplete (tie : agrees G r (test G r x y) x y) : Same G r x y := by
  unfold test at tie
  split at tie
  next no => exact Trial.complete.mpr (Trial.noneIff.mp no)
  next w hit =>
    have eq := finalReading tie
    rw [guardedEnd,guardedEnd] at eq
    exact False.elim (Trial.sound hit eq)

/-- The recursion decreases the number of pairs still to test.
Simulate both endpoints of the remaining pairs through the word
just selected. No true hidden state is supplied to the procedure. -/
def harvest (G : Arena A) (r : A → B) : Pairs A → Word A
  | [] => []
  | (u,v)::ps =>
    let w := test G r u v
    w ++ harvest G r (pending G w ps)
termination_by ps => ps.length
decreasing_by simp [pending]

theorem harvestSafe (ok : Guard G r) (P : Pairs A) : Safe G r (harvest G r P) := by
  induction P using (harvest.induct G r) with
  | case1 => rw [harvest]; exact fun _ _ _ t => t
  | case2 u v ps _ ih => rw [harvest]; exact (testSafe ok).join ih

theorem harvestComplete (ok : Guard G r) (P : Pairs A) :
    ∀ u v, (u,v) ∈ P → agrees G r (harvest G r P) u v → Same G r u v := by
  induction P using (harvest.induct G r) with
  | case1 => exact fun _ _ h => False.elim (List.not_mem_nil h)
  | case2 x y ps _ ih =>
    intro u v mem h
    rw [harvest,split] at h
    rcases List.mem_cons.mp mem with e|tail
    · obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
      exact testComplete h.1
    apply testSafe ok _ _ h.1
    exact ih _ _ (List.mem_map.mpr ⟨(u,v),tail,rfl⟩) h.2

theorem scanLength (G : Arena A) (xs : List A) : (scan G xs).length = 2 * xs.length := by
  induction xs with
  | nil => rfl
  | cons a xs ih => rw [scan,List.length_cons,List.length_cons,List.length_cons,ih,Nat.mul_succ]

theorem cost (G : Arena A) (r : A → B) (P : Pairs A) :
    (harvest G r P).length ≤ P.length * (2 * G.names.length + 3) := by
  induction P using (harvest.induct G r) with
  | case1 => simp [harvest]
  | case2 x y ps _ ih =>
    have lim : (test G r x y).length ≤ 2 * G.names.length + 3 := by
      unfold test
      split
      · exact Nat.zero_le _
      next w _ =>
        rcases w with ⟨b,_|a⟩
        · exact Nat.succ_le_succ (Nat.zero_le _)
        simp only [guarded,probe,List.length_append,List.length_singleton,scanLength]
        omega
    simp only [pending,List.length_map] at ih
    rw [harvest,List.length_append,List.length_cons,Nat.succ_mul,Nat.add_comm]
    exact Nat.add_le_add ih lim

theorem singleTrace (ok : Guard G r) :
    let p := fixed (B := B) (harvest G r (allPairs G))
    answer G r p x = answer G r p y ↔ ∀ t, r (Trial.eval G x t) = r (Trial.eval G y t) := by
  rw [← Trial.complete]
  exact ⟨fun h => harvestComplete ok _ x y (present G _ _) (execution _ |>.mp h),
    unobservable _⟩

def demands (G : Arena A) (r : A → B) :=
  (allPairs G).filter fun p => (Trial.separate G r p.1 p.2).isSome

omit [DecidableEq A] in
theorem requested :
    (x,y) ∈ demands G r ↔ ¬ Same G r x y := by
  simp only [demands,List.mem_filter,present,true_and,Same,Trial.complete,← Trial.noneIff]
  cases Trial.separate G r x y <;> simp

theorem runAll (ok : Guard G r) : Won G r (demands G r) := by
  refine ⟨List B,fixed (harvest G r (demands G r)),?_⟩
  intro x y mem tie
  exact requested.mp mem (harvestComplete ok _ x y mem ((execution _).mp tie))

omit [DecidableEq A] in
theorem exactTarget {D : Type} (p : Plan A B D) :
    Solves G r p (demands G r) ↔ ∀ u v, answer G r p u = answer G r p v ↔ Same G r u v := by
  refine ⟨fun ok u v => ⟨?_,unobservable p⟩,?_⟩
  · intro h
    apply Trial.complete.mpr
    apply Trial.noneIff.mp
    cases e : Trial.separate G r u v with
    | none => rfl
    | some w =>
      have live : (u,v) ∈ demands G r :=
        List.mem_filter.mpr ⟨present G u v,by simp [e]⟩
      exact False.elim (ok _ _ live h)
  intro all u v mem h
  exact requested.mp mem ((all u v).mp h)

#print axioms cost
#print axioms harvestSafe
#print axioms singleTrace
#print axioms runAll
#print axioms exactTarget
end OperationalNetwork.Actica.SingleRun.Inquiry

import ActicaRecovery
set_option autoImplicit false

/-! An internal record must have room to change. The bound counts
persistent cells only, after control has finished. It assumes no
extra copy of the transcript is available to the decoder. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B C M : Type} {G : Arena A} {r : A → B}

def LeavesRecord (G : Arena A) (r : A → B) (p : Plan A B C)
    (write : C → M → M) (allowed : M → Prop) :=
  ∀ u v i j, allowed i → allowed j →
    r (endState G r p u) = r (endState G r p v) →
    write (answer G r p u) i = write (answer G r p v) j → Same G r u v

/-- If every initial cell value is possible and the update is onto,
no hidden distinction is recoverable from the new cell and restored
display alone, even if the unrecorded protocol could learn it. -/
theorem noBlank {p : Plan A B C} (back : Restores G r p) {write : C → M → M}
    (hit : ∀ c m, ∃ i, write c i = m) (m : M)
    (ok : LeavesRecord G r p write (fun _ => True)) {x y : A}
    (eq : r x = r y) : Same G r x y := by
  obtain ⟨i,u⟩ := hit (answer G r p x) m
  obtain ⟨j,v⟩ := hit (answer G r p y) m
  exact ok _ _ i j trivial trivial
    ((Trial.now (Feedback.forget (back x))).trans
      (eq.trans (Trial.now (Feedback.forget (back y))).symm)) (u.trans v.symm)

private theorem available {xs ys : List M} (nd : xs.Nodup) (inc : xs ⊆ ys) :
    xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨l,s,rfl⟩ := List.append_of_mem (inc List.mem_cons_self)
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp nd
    have sub : xs ⊆ l ++ s := by
      intro y h
      rcases List.mem_append.mp (inc (List.mem_cons_of_mem _ h)) with a|b
      · exact List.mem_append_left _ a
      rcases List.mem_cons.mp b with e|c
      · exact False.elim (fresh (e ▸ h))
      exact List.mem_append_right _ c
    have k := Nat.succ_le_succ (ih tail sub)
    rw [List.length_append] at k
    rw [List.length_append,List.length_cons,List.length_cons,Nat.add_succ]
    exact k

/-- On any one display class, d distinct futures and k possible old
cell values require d*k distinct final register values. -/
theorem capacity {p : Plan A B C} (back : Restores G r p) {write : C → M → M}
    (injective : ∀ c, Function.Injective (write c)) {allowed : M → Prop}
    (ok : LeavesRecord G r p write allowed)
    (states : List A) (tied : ∀ x ∈ states, ∀ y ∈ states, r x = r y)
    (apart : states.Pairwise fun x y => ¬ Same G r x y)
    (old : List M) (nd : old.Nodup) (ready : ∀ i ∈ old, allowed i)
    (cells : List M) (full : ∀ m, m ∈ cells) :
    states.length * old.length ≤ cells.length := by
  let emit := fun x => old.map (write (answer G r p x))
  have distinct : (states.flatMap emit).Nodup := by
    apply List.pairwise_flatMap.mpr
    constructor
    · intro x _
      exact List.pairwise_map.mpr (List.Pairwise.imp (fun ne e => ne (injective _ e)) nd)
    have aux (xs : List A) (sub : xs ⊆ states)
        (a : xs.Pairwise fun x y => ¬ Same G r x y) :
        xs.Pairwise fun u v => ∀ i ∈ emit u, ∀ j ∈ emit v, i ≠ j := by
      induction xs with
      | nil => exact .nil
      | cons x xs ih =>
        obtain ⟨h,k⟩ := List.pairwise_cons.mp a
        have sub' : xs ⊆ states := fun _ mem => sub (List.mem_cons_of_mem _ mem)
        refine .cons ?_ (ih sub' k)
        intro y hy i hi j hj eq
        obtain ⟨u,hu,rfl⟩ := List.mem_map.mp hi
        obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hj
        apply h y hy
        exact ok x y u v (ready _ hu) (ready _ hv)
          ((Trial.now (Feedback.forget (back x))).trans
            ((tied x (sub List.mem_cons_self) y (sub' hy)).trans
              (Trial.now (Feedback.forget (back y))).symm)) eq
    exact aux states (fun _ h => h) apart
  have count (xs : List A) : (xs.flatMap emit).length = xs.length * old.length := by
    induction xs with
    | nil => exact (Nat.zero_mul _).symm
    | cons a xs ih =>
      rw [List.flatMap_cons,List.length_append,ih,List.length_cons,Nat.succ_mul,Nat.add_comm]
      exact congrArg _ (List.length_map _)
  rw [← count]
  exact available distinct fun _ _ => full _

/-- Sharp for reversible register writes when the class index is
known. A transposition can replace the blank without touching the
old payload. No arithmetic or permanent erase primitive is needed. -/
def exchange {d k : Nat} (blank i : Fin d) (m : Fin d × Fin k) : Fin d × Fin k :=
  (if m.1 = blank then i else if m.1 = i then blank else m.1,m.2)

theorem tight {d k : Nat} (blank : Fin d) (i : Fin d) :
    (∀ m : Fin d × Fin k, exchange blank i (exchange blank i m) = m) ∧
    (∀ j : Fin k, exchange blank i (blank,j) = (i,j)) := by
  constructor
  · rintro ⟨x,j⟩
    by_cases e : i = blank
    · subst i; by_cases h : x = blank <;> simp [exchange,h]
    by_cases h : x = blank
    · subst x; simp [exchange,e]
    by_cases u : x = i
    · subst x; simp [exchange,e]
    simp [exchange,h,u]
  intro j
  simp [exchange]

variable [DecidableEq A] [DecidableEq B]

/-- A second independently writable copy of the same arena can
store a representative by applying a single left command. -/
def labelFor (G : Arena A) (r : A → B) (p : Plan A B (List B)) (s : List B) :=
  (G.names.find? (fun u => decide (answer G r p u = s))).getD G.e

def inscribe (G : Arena A) (r : A → B) (p : Plan A B (List B)) (s : List B) :=
  G.mul (labelFor G r p s)

omit [DecidableEq A] in
private theorem known (p : Plan A B (List B)) (x : A) :
    answer G r p (labelFor G r p (answer G r p x)) = answer G r p x := by
  have hit : (G.names.find? fun z => decide (answer G r p z = answer G r p x)).isSome :=
    List.find?_isSome.mpr ⟨x,G.full _,decide_eq_true rfl⟩
  have h := List.find?_some (Option.some_get hit).symm
  unfold labelFor
  rw [← Option.some_get hit]
  exact of_decide_eq_true h

omit [DecidableEq A] in
/-- The same interface suffices to read the register. If p restores,
it also leaves the written register ready for the next reading. -/
theorem replay (p : Plan A B (List B)) (x : A) :
    answer G r p (inscribe G r p (answer G r p x) G.e) = answer G r p x := by
  rw [inscribe,G.right]
  exact known _ _

/-- An identification budget excludes the one final restoring command. -/
theorem synthesizedWithin {p : Plan A B (List B)} {n : Nat} (hit : synthesize G r n = some p) :
    Within (n+1) p := by
  have extend (a : List B → A) (q : Plan A B (List B)) (m : Nat) (h : Within m q) :
      Within (m+1) (close a q) := by
    induction q generalizing m with
    | done => exact fun _ => by cases m <;> trivial
    | query c next ih =>
      cases m with
      | zero => exact False.elim h
      | succ m => exact fun b => ih b m (h b)
  unfold synthesize at hit
  split at hit
  next ok =>
    obtain rfl := Option.some.inj hit
    exact extend _ _ _ (build _ _ ok).property.1
  contradiction

theorem internalIff : Each G r ↔ ∃ p : Plan A B (List B),
    Restores G r p ∧ LeavesRecord G r p (inscribe G r p) (fun m => m = G.e) ∧
    ∀ s, Function.Injective (inscribe G r p s) := by
  constructor
  · intro each
    obtain ⟨p,back,all⟩ := eachIff.mp each
    refine ⟨p,back,?_,fun _ _ _ e => G.sameLeft e⟩
    rintro x y i j rfl rfl _ same
    unfold inscribe at same
    rw [G.right,G.right] at same
    exact (all x y).mp ((known p x).symm.trans
      ((congrArg (answer G r p) same).trans (known p y)))
  rintro ⟨p,back,kept,_⟩
  apply eachIff.mpr
  apply repeatableIff.mpr
  refine ⟨List B × B,follow (.done id) p,?_⟩
  intro u v pair tie
  rw [paired,paired,Prod.mk.injEq] at tie
  exact requested.mp pair (kept _ _ _ _ rfl rfl tie.2
    (congrArg (fun s => inscribe G r p s G.e) tie.1))

#print axioms synthesizedWithin
#print axioms replay
#print axioms noBlank
#print axioms capacity
#print axioms tight
#print axioms internalIff
end OperationalNetwork.Actica.SingleRun.Inquiry

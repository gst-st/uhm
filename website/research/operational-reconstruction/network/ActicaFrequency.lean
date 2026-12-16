import ActicaQuartet
set_option autoImplicit false

/-! Count the commands that return to idle after two executions.
The list must name each effective command exactly once. -/
namespace OperationalNetwork.Actica
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

def returnCount (G : Arena A) := G.names.countP fun x => decide (G.mul x x = G.e)

def misses (G : Arena A) (f : A → Bool) := (G.names.map (miss f)).sum

theorem countWeight (G : Arena A) :
    misses G (changed G) = returnCount G := by
  unfold misses returnCount
  induction G.names with
  | nil => rfl
  | cons x l ih =>
    rw [List.countP_cons,List.map_cons,List.sum_cons,ih,Nat.add_comm]
    simp only [changed,miss,decide_eq_true_iff,ite_not]

/-- Construct the permutation by locating each successive entry in the
other list. Equality of commands is decidable on the actual table. -/
private theorem rearrange {l r : List A} (left : l.Nodup) (right : r.Nodup)
    (same : ∀ x, x ∈ l ↔ x ∈ r) : l.Perm r := by
  induction l generalizing r with
  | nil =>
    cases r with
    | nil => exact .nil
    | cons x _ => exact False.elim (List.not_mem_nil ((same x).mpr List.mem_cons_self))
  | cons x l ih =>
    obtain ⟨p,q,rfl⟩ := List.append_of_mem ((same x).mp List.mem_cons_self)
    have move : (p ++ x :: q).Perm (x :: (p ++ q)) := List.perm_middle
    obtain ⟨nl,dl⟩ := List.nodup_cons.mp left
    obtain ⟨nr,dr⟩ := List.nodup_cons.mp (move.nodup_iff.mp right)
    refine (List.Perm.cons x (ih dl dr ?_)).trans move.symm
    intro y
    by_cases e : y = x
    · subst y; simp [nl,nr]
    simpa only [List.mem_cons,e,false_or] using (same y).trans move.mem_iff

/-- Translating the entire list simply permutes its entries. -/
private theorem shiftedCount (nd : G.names.Nodup) (f : A → Bool) (c : A) :
    (G.names.map fun x => miss f (c ◇ x)).sum = (G.names.map (miss f)).sum := by
  have mapped : (G.names.map (G.mul c)).Nodup :=
    nd.map _ (fun _ _ ne eq => ne (G.sameLeft eq))
  have perm : (G.names.map (G.mul c)).Perm G.names := by
    apply rearrange mapped nd
    intro y
    have hit : y ∈ G.names.map (G.mul c) :=
      List.mem_map.mpr ⟨G.rev c ◇ y,G.full _,G.restore _ _⟩
    exact iff_of_true hit (G.full y)
  have e := (perm.map (miss f)).sum_nat
  rwa [List.map_map,Function.comp_def] at e

omit [DecidableEq A] in
private theorem addCounts (f g : A → Nat) (l : List A) :
    (l.map fun x => f x + g x).sum = (l.map f).sum + (l.map g).sum := by
  induction l with
  | nil => rfl
  | cons x l ih => simp only [List.map_cons,List.sum_cons,ih]; omega

omit [DecidableEq A] in
/-- Equality of the totals forces equality on every individual row. -/
private theorem lower (f : A → Nat) (one : ∀ x, 1 ≤ f x) (l : List A) :
    l.length ≤ (l.map f).sum ∧
      (l.length = (l.map f).sum ↔ ∀ x ∈ l, f x = 1) := by
  induction l with
  | nil => exact ⟨Nat.le_refl _,⟨fun _ _ impossible => False.elim (List.not_mem_nil impossible),
      fun _ => rfl⟩⟩
  | cons x l ih =>
    rw [List.map_cons,List.sum_cons,List.length_cons,List.forall_mem_cons,← ih.2]
    have first := one x
    have rest := ih.1
    refine ⟨by omega,fun eq => ⟨by omega,by omega⟩,?_⟩
    rintro ⟨eq,tail⟩
    omega

theorem quartetSum (nd : G.names.Nodup) (f : A → Bool) (a b : A) :
    (G.names.map (quartet G f a b)).sum = 4 * misses G f := by
  unfold quartet misses
  rw [addCounts,addCounts,addCounts,shiftedCount nd,shiftedCount nd,shiftedCount nd]
  omega

theorem quarterBound (ne : a ◇ b ≠ b ◇ a) (nd : G.names.Nodup)
    {f : A → Bool} (h : Flat G f) : G.names.length ≤ 4 * misses G f := by
  rw [← quartetSum nd f a b]
  exact (lower _ (quartetBound ne h) _).1

theorem flatChanged (h : CommonDouble G) : Flat G (changed G) :=
  fun u v p q => h u v (of_decide_eq_true p) (of_decide_eq_true q)

theorem frequencyIff (ne : a ◇ b ≠ b ◇ a) (nd : G.names.Nodup) :
    Transport G ↔ CommonDouble G ∧ G.names.length = 4 * returnCount G := by
  constructor
  · intro t
    have h := ((diagonalIff ne).mp t).1
    refine ⟨h,?_⟩
    rw [← countWeight,← quartetSum nd _ a b]
    exact (lower _ (quartetBound ne (flatChanged h)) _).2.mpr (fun x _ => quartetExact ne t x)
  rintro ⟨h,eq⟩
  apply (diagonalIff ne).mpr
  refine ⟨h,?_⟩
  intro u v su sv
  apply Decidable.byContradiction
  intro apart
  rw [← countWeight,← quartetSum nd _ u v] at eq
  have once := (lower _ (quartetBound apart (flatChanged h)) _).2.mp eq G.e (G.full _)
  simp only [quartet,G.right,miss,changed,su,sv,decide_eq_true_iff,ne_eq,not_true_eq_false,ite_false] at once
  omega

/-- In a commutative source, any chosen non-idle fibre of the
square map can be translated disjointly off itself. -/
theorem halfBound (nd : G.names.Nodup) {f : A → Bool} (h : Flat G f)
    (off : ∀ t, t ◇ t = G.e → f t ≠ true)
    (comm : ∀ x y, x ◇ y = y ◇ x) : G.names.length ≤ 2 * misses G f := by
  obtain ⟨x,ref⟩ : ∃ x, ∀ y, f y = true → x ◇ x = y ◇ y := by
    cases test : G.names.any f with
    | true =>
      obtain ⟨x,_,live⟩ := List.any_eq_true.mp test
      exact ⟨x,fun y => h x y live⟩
    | false =>
      exact ⟨G.e,fun y live => False.elim (List.any_eq_false.mp test y (G.full y) live)⟩
  have one (y : A) : 1 ≤ miss f y + miss f (G.rev x ◇ y) := by
    unfold miss
    by_cases ret : f y = true
    case neg => rw [ite_eq_right ret]; omega
    have sq : (G.rev x ◇ y) ◇ (G.rev x ◇ y) = G.e := by
      rw [G.assoc,← G.assoc y,comm y (G.rev x),G.assoc (G.rev x) y,← ref y ret,
        G.cancel,G.undo]
    rw [ite_eq_right (off _ sq)]; omega
  have e := (lower _ one G.names).1
  rw [addCounts,shiftedCount nd] at e
  unfold misses
  omega

theorem orderOfFrequency (nd : G.names.Nodup) {f : A → Bool} (h : Flat G f)
    (off : ∀ t, t ◇ t = G.e → f t ≠ true)
    (bound : 4 * misses G f ≤ G.names.length) :
    ∃ a b, a ◇ b ≠ b ◇ a := by
  cases test : G.names.any (fun x => G.names.any fun y => decide (x ◇ y ≠ y ◇ x)) with
  | true =>
    obtain ⟨x,_,hit⟩ := List.any_eq_true.mp test
    obtain ⟨y,_,ne⟩ := List.any_eq_true.mp hit
    exact ⟨x,y,of_decide_eq_true ne⟩
  | false =>
    have comm : ∀ x y, x ◇ y = y ◇ x := by
      intro x y
      apply Decidable.byContradiction
      intro ne
      exact List.any_eq_false.mp test x (G.full x)
        (List.any_eq_true.mpr ⟨y,G.full y,decide_eq_true ne⟩)
    have half := halfBound nd h off comm
    have positive := List.length_pos_of_mem (G.full G.e)
    exfalso
    omega

theorem changedOff (t : A) (eq : t ◇ t = G.e) : changed G t ≠ true :=
  fun e => of_decide_eq_true e eq

theorem flatBound (nd : G.names.Nodup) {f : A → Bool} (h : Flat G f)
    (off : ∀ t, t ◇ t = G.e → f t ≠ true) : G.names.length ≤ 4 * misses G f := by
  by_cases bound : 4 * misses G f ≤ G.names.length
  · obtain ⟨a,b,ne⟩ := orderOfFrequency nd h off bound
    exact quarterBound ne nd h
  omega

/-- The lower bound holds even before any comparison of orders. -/
theorem doubleBound (nd : G.names.Nodup) (h : CommonDouble G) :
    G.names.length ≤ 4 * returnCount G := by
  rw [← countWeight]
  exact flatBound nd (flatChanged h) changedOff

/-- This criterion needs only the repeated-command observations.
Even the existence of two commands sensitive to order is inferred. -/
theorem optimalIff (nd : G.names.Nodup) :
    (Transport G ∧ ∃ a b, a ◇ b ≠ b ◇ a) ↔
      CommonDouble G ∧ 4 * returnCount G ≤ G.names.length := by
  constructor
  · rintro ⟨t,a,b,ne⟩
    obtain ⟨h,eq⟩ := (frequencyIff ne nd).mp t
    exact ⟨h,Nat.le_of_eq eq.symm⟩
  rintro ⟨h,bound⟩
  obtain ⟨a,b,ne⟩ := orderOfFrequency nd (flatChanged h) changedOff (by rwa [countWeight])
  exact ⟨(frequencyIff ne nd).mpr ⟨h,Nat.le_antisymm (doubleBound nd h) bound⟩,a,b,ne⟩

def multiplicity (G : Arena A) (j : A) :=
  G.names.countP fun x => decide (G.mul x x = j)

private def hits (G : Arena A) (j x : A) := decide (G.mul x x = j)

private theorem accounting (j : A) :
    multiplicity G j + misses G (hits G j) = G.names.length := by
  unfold multiplicity misses
  induction G.names with
  | nil => rfl
  | cons x l ih =>
    rw [List.countP_cons,List.map_cons,List.sum_cons,List.length_cons]
    unfold miss hits
    unfold miss hits at ih
    cases e : decide (x ◇ x = j) <;> simp only [Bool.false_eq_true,ite_true,ite_false] <;> omega

private theorem uniform (j : A) : Flat G (hits G j) :=
  fun _ _ p q => (of_decide_eq_true p).trans (of_decide_eq_true q).symm

private theorem excludes {j : A} (ne : j ≠ G.e) (t : A) (ret : t ◇ t = G.e) :
    hits G j t ≠ true := fun e => ne ((of_decide_eq_true e).symm.trans ret)

/-- No restriction on the number of different squares. -/
theorem peakBound (nd : G.names.Nodup) {j : A} (ne : j ≠ G.e) :
    4 * multiplicity G j ≤ 3 * G.names.length := by
  have bound := flatBound nd (uniform j) (excludes ne)
  have count := accounting (G := G) j
  omega

/-- A single peak forces the full transport law and conversely.
No mixed products, preselected contrast or binary alphabet are inputs. -/
theorem peakIff (nd : G.names.Nodup) :
    (Transport G ∧ ∃ a b, a ◇ b ≠ b ◇ a) ↔
      ∃ j, j ≠ G.e ∧ 4 * multiplicity G j = 3 * G.names.length := by
  constructor
  · rintro ⟨t,a,b,d⟩
    have live := (trackIff.mp t).active d
    obtain ⟨common,rate⟩ := (frequencyIff d nd).mp t
    refine ⟨_,live,?_⟩
    have eq : hits G (a ◇ a) = changed G := by
      funext x
      simp only [hits,changed,decide_eq_decide]
      exact ⟨fun e f => live (e.symm.trans f),fun h => common _ _ h live⟩
    have sum := accounting (G := G) (a ◇ a)
    rw [eq,countWeight] at sum
    omega
  rintro ⟨j,d,size⟩
  have sum := accounting (G := G) j
  have sat : G.names.length = 4 * misses G (hits G j) := by omega
  have order := orderOfFrequency nd (uniform j) (excludes d) (Nat.le_of_eq sat.symm)
  have top (x y : A) (apart : x ◇ y ≠ y ◇ x) : x ◇ x = j := by
    have eq := sat.trans (quartetSum nd _ x y).symm
    have once := (lower _ (quartetBound apart (uniform j)) _).2.mp eq G.e (G.full _)
    apply Decidable.byContradiction
    intro no
    simp only [quartet,G.right,miss,hits,decide_eq_true_iff,ite_eq_right (Ne.symm d),
      ite_eq_right no] at once
    omega
  refine ⟨trackIff.mpr ?_,order⟩
  intro x y
  by_cases same : x ◇ y = y ◇ x
  · exact .inl same
  exact .inr (returnFromMoving same top)

#print axioms peakBound
#print axioms peakIff
#print axioms quartetSum
#print axioms quarterBound
#print axioms frequencyIff
#print axioms halfBound
#print axioms orderOfFrequency
#print axioms doubleBound
#print axioms optimalIff
end OperationalNetwork.Actica

import ActicaInquiry
set_option autoImplicit false

/-! Saturation on finite pair supports. No horizon is imposed on
an adversarial plan. Even unreachable branches of a Plan can have
unbounded depth if the sensor codomain is infinite. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry
variable {A B C : Type} {G : Arena A} {r : A → B}
  {P Q : Pairs A} {n : Nat}

def Won (G : Arena A) (r : A → B) (P : Pairs A) :=
  ∃ (D : Type) (p : Plan A B D), Solves G r p P

/-- The support proof uses all subsets. The bounded constructor itself
never needs to allocate this family. -/
private def subsets {X : Type} : List X → List (List X)
  | [] => [[]]
  | a :: xs =>
    let rest := subsets xs
    rest ++ rest.map (a :: ·)

private theorem filters {X : Type} (p : X → Bool) (xs : List X) :
    xs.filter p ∈ subsets xs := by
  induction xs with
  | nil => exact List.mem_cons_self
  | cons a xs ih =>
    rw [List.filter_cons,subsets]
    split
    · exact List.mem_append_right _ (List.mem_map.mpr ⟨_,ih,rfl⟩)
    exact List.mem_append_left _ ih

def allPairs (G : Arena A) : Pairs A :=
  G.names.flatMap fun x => G.names.map fun y => (x,y)

theorem present (G : Arena A) (x y : A) : (x,y) ∈ allPairs G :=
  List.mem_flatMap.mpr ⟨x,G.full _,List.mem_map.mpr ⟨y,G.full _,rfl⟩⟩

private theorem strict {X : Type} {p q : X → Bool} (mono : ∀ x, p x = true → q x = true)
    {x : X} {xs : List X} (mem : x ∈ xs) (old : p x = false) (new : q x = true) :
    xs.countP p < xs.countP q := by
  induction xs with
  | nil => exact False.elim (List.not_mem_nil mem)
  | cons y ys ih =>
    rw [List.countP_cons,List.countP_cons]
    rcases List.mem_cons.mp mem with e|t
    · subst y
      have le := List.countP_mono_left (l := ys) (fun z _ => mono z)
      rw [old,new]
      simp only [Bool.false_eq_true,ite_false,ite_true,Nat.add_zero]
      exact Nat.lt_succ_of_le le
    have lt := ih t
    cases eq : p y with
    | false => simp only [Bool.false_eq_true,ite_false,Nat.add_zero]; exact Nat.lt_of_lt_of_le lt (Nat.le_add_right _ _)
    | true => rw [mono y eq]; simp only [ite_true]; exact Nat.succ_lt_succ lt

variable [DecidableEq B]

theorem extend (old : can G r n P = true) : can G r (n+1) P = true := by
  induction n generalizing P with
  | zero => exact later old
  | succ n ih =>
    rw [can,Bool.or_eq_true] at old ⊢
    rcases old with ready|checks
    · exact .inl ready
    apply Or.inr
    apply List.all_eq_true.mpr
    intro z h
    obtain ⟨a,mem,cert⟩ := List.any_eq_true.mp (List.all_eq_true.mp checks z h)
    exact List.any_eq_true.mpr ⟨a,mem,ih cert⟩

theorem restrict (small : ∀ x y, (x,y) ∈ P → (x,y) ∈ Q)
    (ok : can G r n Q = true) : can G r n P = true :=
  complete (build n Q ok).val (build n Q ok).property.1
    fun x y h => (build n Q ok).property.2 x y (small x y h)

private theorem plateau (stop : ∀ S, can G r (n+1) S = true → can G r n S = true)
    (p : Plan A B C) (s : Solves G r p P) : can G r n P = true := by
  induction p generalizing P with
  | done f => exact later ((finishIff _ _).mpr fun x y h e => s x y h (congrArg f e))
  | query c k ih =>
    apply stop
    rw [can,Bool.or_eq_true]
    exact .inr (List.all_eq_true.mpr fun z _ => List.any_eq_true.mpr
      ⟨c (r z),full _,ih _ (descend s _)⟩)

private theorem growth [DecidableEq A] (win : Won G r P) (fail : can G r n P = false) :
    (subsets (allPairs G)).countP (can G r n) <
    (subsets (allPairs G)).countP (can G r (n+1)) := by
  apply Decidable.byContradiction
  intro no
  obtain ⟨_,p,ok⟩ := win
  suffices stop : ∀ S, can G r (n+1) S = true → can G r n S = true from
    Bool.noConfusion (fail.symm.trans (plateau stop p ok))
  intro S got
  let pred := fun a => decide (a ∈ S)
  let T := (allPairs G).filter pred
  have same (x y : A) : (x,y) ∈ T ↔ (x,y) ∈ S := by
    simp only [T,List.mem_filter,pred,decide_eq_true_iff,present,true_and]
  apply restrict (fun x y => (same x y).mpr)
  have new := restrict (fun x y => (same x y).mp) got
  cases old : can G r n T with
  | true => rfl
  | false => exact False.elim (no (strict (fun _ => extend) (filters pred _) old new))

def horizon (G : Arena A) := 2 ^ (G.names.length * G.names.length)

private theorem size (G : Arena A) : (subsets (allPairs G)).length = horizon G := by
  have n (xs : Pairs A) : (subsets xs).length = 2 ^ xs.length := by
    induction xs with
    | nil => rfl
    | cons a l ih => rw [subsets,List.length_append,List.length_map,ih,List.length_cons,
                           Nat.pow_succ,Nat.mul_two]
  have k (xs : List A) :
      (xs.flatMap fun x => G.names.map fun y => (x,y)).length = xs.length * G.names.length := by
    induction xs with
    | nil => exact (Nat.zero_mul _).symm
    | cons x l ih => rw [List.flatMap_cons,List.length_append,List.length_map,ih,
                           List.length_cons,Nat.succ_mul,Nat.add_comm]
  rw [n,allPairs,k,horizon]

theorem saturation [DecidableEq A] : can G r (horizon G) P = true ↔ Won G r P := by
  constructor
  · intro ok
    exact ⟨_,(build _ P ok).val,(build _ P ok).property.2⟩
  intro win
  have bound (k : Nat) (miss : can G r k P = false) :
      k < (subsets (allPairs G)).countP (can G r (k+1)) := by
    induction k with
    | zero => exact Nat.lt_of_le_of_lt (Nat.zero_le _) (growth win miss)
    | succ k ih =>
      have prev : can G r k P = false := by
        cases h : can G r k P with
        | false => rfl
        | true => exact Bool.noConfusion (miss.symm.trans (extend h))
      exact Nat.lt_of_le_of_lt (ih prev) (growth win miss)
  cases h : can G r (horizon G) P with
  | true => rfl
  | false =>
    have lt := Nat.lt_of_lt_of_le (bound _ h) List.countP_le_length
    rw [size] at lt
    exact False.elim (Nat.lt_irrefl _ lt)

/-- A trap names a nonempty unresolved comparison after a possible
reading for which each available action stays inside the family.
A vacuous or impossible reading cannot certify failure. -/
def Trap (G : Arena A) (r : A → B) (T : Pairs A → Prop) :=
  ∀ S, T S → finished r S = false ∧
    ∃ z, ∀ a, T (branch G r S (r z) a)

theorem loses {T : Pairs A → Prop} (closed : Trap G r T) (stuck : T P) : ¬ Won G r P := by
  rintro ⟨D,p,ok⟩
  induction p generalizing P with
  | done f =>
    have clear := (finishIff _ _).mpr fun x y pair same => ok x y pair (congrArg f same)
    exact Bool.noConfusion ((closed P stuck).1.symm.trans clear)
  | query c k ih =>
    obtain ⟨z,all⟩ := (closed _ stuck).2
    exact ih (r z) (all (c (r z))) (descend ok _)

private theorem failed {f : A → Bool} {xs : List A} (bad : xs.all f = false) :
    ∃ z ∈ xs, ¬ f z = true := by
  induction xs with
  | nil => exact Bool.noConfusion bad
  | cons x xs ih =>
    rw [List.all_cons] at bad
    cases h : f x with
    | false => exact ⟨x,List.mem_cons_self,fun j => Bool.noConfusion (h.symm.trans j)⟩
    | true =>
      rw [h,Bool.true_and] at bad
      obtain ⟨z,k,miss⟩ := ih bad
      exact ⟨z,List.mem_cons_of_mem _ k,miss⟩

theorem obstruction [DecidableEq A] : Trap G r (fun S => ¬ Won G r S) := by
  intro S dead
  have fail : can G r (horizon G + 1) S = false := by
    cases e : can G r (horizon G + 1) S with
    | false => rfl
    | true => exact False.elim (dead ⟨_,(build _ S e).val,(build _ S e).property.2⟩)
  rw [can,Bool.or_eq_false_iff] at fail
  obtain ⟨z,_,h⟩ := failed fail.2
  refine ⟨fail.1,z,fun a win => h ?_⟩
  exact List.any_eq_true.mpr ⟨a,full _,saturation.mpr win⟩

theorem trapIff [DecidableEq A] :
    (¬ Won G r P) ↔ ∃ T, Trap G r T ∧ T P :=
  ⟨fun h => ⟨_,obstruction,h⟩,fun ⟨_,closed,stuck⟩ => loses closed stuck⟩

/-- Which next actions preserve the possibility of finishing?
Read the answer first, then select one action shared by its class. -/
theorem viable [DecidableEq A] :
    Won G r P ↔ ∀ b, ∃ a, Won G r (branch G r P b a) := by
  constructor
  · rintro ⟨D,p,ok⟩ b
    cases p with
    | done f =>
      refine ⟨none,D,.done f,?_⟩
      intro u v h
      obtain ⟨x,y,pair,hx,hy,_⟩ := mem.mp h
      exact False.elim (ok x y pair (congrArg f (hx.trans hy.symm)))
    | query c k => exact ⟨c b,D,k b,descend ok b⟩
  intro all
  have test : can G r (horizon G + 1) P = true := by
    rw [can,Bool.or_eq_true]
    apply Or.inr
    apply List.all_eq_true.mpr
    intro z _
    obtain ⟨a,h⟩ := all (r z)
    exact List.any_eq_true.mpr ⟨a,full _,saturation.mpr h⟩
  exact ⟨_,(build _ P test).val,(build _ P test).property.2⟩

/-- A chosen branch is safe precisely when the original task can
be solved by a plan taking that action on the specified reading. -/
theorem firstIff [DecidableEq A] (w : Won G r P) (b : B) (a : Option A) :
    Won G r (branch G r P b a) ↔
    ∃ (D : Type) (c : B → Option A) (k : B → Plan A B D),
      c b = a ∧ Solves G r (.query c k) P := by
  constructor
  · intro good
    have picks (v : B) : ∃ t ∈ menu G,
        (v = b → t = a) ∧ can G r (horizon G) (branch G r P v t) = true := by
      by_cases e : v = b
      · subst v
        exact ⟨a,full _,fun _ => rfl,saturation.mpr good⟩
      obtain ⟨u,ok⟩ := viable.mp w v
      exact ⟨u,full _,fun h => False.elim (e h),saturation.mpr ok⟩
    let rule (v : B) (t : Option A) := decide (v = b → t = a) &&
      can G r (horizon G) (branch G r P v t)
    have hit (v : B) : ((menu G).find? (rule v)).isSome := by
      obtain ⟨u,m,h,t⟩ := picks v
      exact List.find?_isSome.mpr ⟨u,m,Bool.and_eq_true_iff.mpr ⟨decide_eq_true h,t⟩⟩
    let c := fun v => Option.get _ (hit v)
    have ok (v : B) : rule v (c v) = true := List.find?_some (Option.some_get (hit v)).symm
    let plan := fun v => build _ _ (Bool.and_eq_true_iff.mp (ok v)).2
    refine ⟨List B,c,fun v => prepend v (plan v).val,
      of_decide_eq_true (Bool.and_eq_true_iff.mp (ok b)).1 rfl,?_⟩
    exact combine (k := fun v => (plan v).val) (fun v => (plan v).property.2)
  rintro ⟨D,c,k,rfl,ok⟩
  exact ⟨D,k b,descend ok b⟩

#print axioms firstIff
#print axioms trapIff
#print axioms saturation
end OperationalNetwork.Actica.SingleRun.Inquiry

import ActicaPrincipleLaw
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- Reachable offers enumerated from the observed records, including
possible duplicates. This is a finite search space, not a horizon. -/
def offers (r : Book) := r.flatMap fun e =>
  (List.range (e.1+1)).flatMap fun p =>
    (List.range (e.2+1)).map fun q => (p,q)

theorem offered (r : Book) (u : Nat × Nat) :
    u ∈ offers r ↔ can r u.1 u.2 := by
  rcases u with ⟨x,y⟩
  simp only [offers,List.mem_flatMap,List.mem_map,List.mem_range,
    Prod.mk.injEq,Nat.lt_succ_iff,can]
  constructor
  · rintro ⟨e,h,p,l,q,k,rfl,rfl⟩
    exact ⟨e,h,l,k⟩
  rintro ⟨e,h,l,k⟩
  exact ⟨e,h,_,l,_,k,rfl,rfl⟩

def works (r : Book) (u z : Nat × Nat) : Bool :=
  r.any fun e => decide (u.1+z.1 ≤ e.1) && decide (u.2+z.2 ≤ e.2)

theorem works_iff (r : Book) (u z : Nat × Nat) :
    works r u z = true ↔ can r (u.1+z.1) (u.2+z.2) := by
  simp only [works,List.any_eq_true,Bool.and_eq_true,decide_eq_true_eq,can]

def judge (w r : Book) (u v : Nat × Nat) : Bool :=
  w.all fun z => !(works r v z) || works r u z

theorem judged (w r : Book) (u v : Nat × Nat) :
    judge w r u v = true ↔ law w r u v := by
  rw [judge,List.all_eq_true,law]
  simp only [← works_iff,Bool.or_eq_true,Bool.not_eq_true']
  constructor
  · intro g z mem h
    exact (g z mem).resolve_left (by simp [h])
  intro g z mem
  cases e : works r v z with
  | false => exact .inl rfl
  | true => exact .inr (g z mem e)

def fault (w r : Book) (z : Nat × Nat) : Bool :=
  let xs := offers r
  xs.any fun v => works r v z && xs.any fun u => judge w r u v && !(works r u z)

def breaks (w r : Book) (z : Nat × Nat) :=
  ∃ u v, law w r u v ∧ can r (v.1+z.1) (v.2+z.2) ∧ ¬ can r (u.1+z.1) (u.2+z.2)

theorem faulty {w r : Book} (init : (0,0) ∈ w) (z : Nat × Nat) :
    fault w r z = true ↔ breaks w r z := by
  simp only [fault,List.any_eq_true,Bool.and_eq_true,Bool.not_eq_true',offered,
    Bool.eq_false_iff,Ne,works_iff,judged]
  constructor
  · rintro ⟨v,_,yes,u,_,l,no⟩
    exact ⟨u,v,l,yes,no⟩
  rintro ⟨u,v,h,yes,no⟩
  have v0 := mono yes (Nat.le_add_right _ _) (Nat.le_add_right _ _)
  exact ⟨v,v0,yes,u,h _ init v0,h,no⟩

/-- The source only checks one extra contact after a protected context. -/
def fringe (w : Book) :=
  w.flatMap fun z => [(z.1+1,z.2),(z.1,z.2+1)]

def inspect (w r : Book) := (fringe w).find? (fault w r)

theorem caught {w r : Book} (init : (0,0) ∈ w) {z : Nat × Nat}
    (h : inspect w r = some z) :
    z ∈ fringe w ∧ z ∈ offers r ∧ z ∉ w ∧
    ∃ u v, law w r u v ∧ ¬ law (z::w) r u v := by
  have hit := (faulty init z).mp (List.find?_some h)
  obtain ⟨u,v,l,yes,no⟩ := hit
  have ok : z ∈ offers r := (offered _ _).mpr
    (mono yes (Nat.le_add_left _ _) (Nat.le_add_left _ _))
  exact ⟨List.mem_of_find?_eq_some h,ok,fun mem => no (l z mem yes),
    u,v,l,fun next => no (next z List.mem_cons_self yes)⟩

theorem silent {w r : Book} (init : (0,0) ∈ w) :
    inspect w r = none ↔ ExactOn w r := by
  rw [inspect,List.find?_eq_none]
  constructor
  · intro test
    have safe (u v : Nat × Nat) (h : law w r u v) (z : Nat × Nat) (mem : z ∈ fringe w)
        (yes : can r (v.1+z.1) (v.2+z.2)) : can r (u.1+z.1) (u.2+z.2) := by
      by_cases fit : works r u z = true
      · exact (works_iff _ _ _).mp fit
      exact False.elim (test z mem ((faulty init z).mpr
        ⟨u,v,h,yes,fun hh => fit ((works_iff _ _ _).mpr hh)⟩))
    apply (fixed_point init).mp
    intro u v h
    constructor
    · intro z mem
      have m : (z.1+1,z.2) ∈ fringe w :=
        List.mem_flatMap.mpr ⟨z,mem,List.mem_cons_self⟩
      simpa only [move,Nat.add_zero,Nat.add_assoc,Nat.one_add] using safe u v h _ m
    intro z mem
    have m : (z.1,z.2+1) ∈ fringe w :=
      List.mem_flatMap.mpr ⟨z,mem,List.mem_cons_of_mem _ List.mem_cons_self⟩
    simpa only [move,Nat.add_zero,Nat.add_assoc,Nat.one_add] using safe u v h _ m
  intro full z _ bad
  obtain ⟨u,v,l,yes,no⟩ := (faulty init z).mp bad
  exact no ((full u v).mp l _ _ yes)

end UHM.Principle

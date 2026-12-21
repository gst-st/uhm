import ActicaControlNetwork
import ActicaMotionHorizon
set_option autoImplicit false

/-! A finite sequence depending only on the sites and the available
contacts. It detects a refusal from every admissible start with a mixed
occupancy layer and restores that start, even when some requests fail. -/
namespace UHM.ControlSurvey
open BondTree DirectDemand ControlNetwork ControlOrder MotionLaw
variable {V : Type} [DecidableEq V] {es : List (Edge V)} {vs : List V}

private theorem tour (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es)
    (tasks : List (Field V × Field V)) :
    ∃ w, (∀ a ∈ w, a ∈ es) ∧ ∀ x y, (x,y) ∈ tasks → size vs x = size vs y →
      ∃ u v, w = u ++ v ∧ sweep u x = y := by
  induction tasks with
  | nil => exact ⟨[],by simp,by simp⟩
  | cons pair tasks ih =>
    obtain ⟨w,inside,t⟩ := ih
    rcases pair with ⟨x,y⟩
    by_cases same : size vs x = size vs y
    · obtain ⟨r,used,p⟩ := route nd all conn same
      refine ⟨r ++ (r.reverse ++ w),?_,?_⟩
      · intro a h
        simp only [List.mem_append,List.mem_reverse] at h
        exact h.elim (used a) (fun z => z.elim (used a) (inside a))
      intro s z h eq
      rcases List.mem_cons.mp h with e|m
      · cases e; exact ⟨_,_,rfl,p⟩
      obtain ⟨u,v,split,q⟩ := t s z m eq
      exact ⟨(r ++ r.reverse) ++ u,v,by simp [split],
        by rw [sweep_append,sweep_append,reverse_sweep,q]⟩
    refine ⟨w,inside,?_⟩
    intro s z h eq
    rcases List.mem_cons.mp h with e|m
    · cases e; contradiction
    exact t s z m eq

theorem reset (K : Field V → Bool) (w : List (Edge V)) (x : Field V) :
    play (act K) x (w ++ w.reverse) = x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    have last (u : List (Edge V)) (z : Field V) :
        play (act K) z (u ++ [a]) = act K a (play (act K) z u) := by
      induction u generalizing z with
      | nil => rfl
      | cons i u k => exact k _
    rw [List.reverse_cons,List.cons_append,play,← List.append_assoc,last,ih]
    exact undo K (exchange_exchange a) x

private theorem amount (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    (w : List (Edge V)) (x : Field V) : size vs (sweep w x) = size vs x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    rw [sweep,ih]
    exact (mass_exchange_iff nd a ⟨all _,all _⟩ (fun _ => true) x).mpr (.inl rfl)

/-- Quantifier order matters. The same finite word covers every choice
of the admissibility predicate and every possible starting state. -/
theorem universal (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es) :
    ∃ w, (∀ e ∈ w, e ∈ es) ∧ ∀ K x, K x = true →
      play (act K) x w = x ∧ (Refusal K x w ↔ ∃ y, size vs x = size vs y ∧ K y = false) := by
  let xs := MotionHorizon.states vs
  have cover (x : Field V) : x ∈ xs := MotionHorizon.supported vs x (fun i _ => all i)
  obtain ⟨w,inside,t⟩ := tour nd all conn (xs.flatMap fun x => xs.map fun y => (x,y))
  refine ⟨w ++ w.reverse,fun e h => inside e (by simpa using h),?_⟩
  intro K x ok
  refine ⟨reset K w x,?_⟩
  constructor
  · rintro ⟨u,a,_,_,_,_,no⟩
    have p := amount nd all [a] (sweep u x)
    exact ⟨_,((p.trans (amount nd all u x)).symm),no⟩
  rintro ⟨y,eq,bad⟩
  obtain ⟨u,v,p,q⟩ := t x y (List.mem_flatMap.mpr
    ⟨x,cover x,List.mem_map.mpr ⟨y,cover y,rfl⟩⟩) eq
  rw [p,List.append_assoc]
  exact blocked u _ ok (by rw [q,bad])

open ControlBit SingleContact

/-- Trials may be all finite prefixes of one infinite schedule, or
independent experiments, each from x. Singleton calibration rules out a
hidden forbidden state below any atom. The initial x is already known. -/
def Covers (vs : List V) (x : Field V) (trials : List (Edge V) → Prop) :=
  ∀ y, size vs x = size vs y → x ≠ y → (∀ i, ¬ Below y (atom i)) →
    ∃ w, trials w ∧ ∃ u v, w = u ++ v ∧ sweep u x = y

/-- Forbid y and all placements containing it. On y's own layer this
deletes y alone. This predicate does not refer to a schedule. -/
def avoid (vs : List V) (y z : Field V) : Bool :=
  !(vs.all fun i => !y i || z i)

omit [DecidableEq V] in
theorem excluded (all : ∀ i, i ∈ vs) (y z : Field V) :
    avoid vs y z = false ↔ Below y z := by
  simp only [avoid,Bool.not_eq_false',List.all_eq_true]
  constructor
  · intro h i hi
    simpa [hi] using h i (all i)
  intro h i _
  cases q : y i with
  | false => rfl
  | true => exact h i q

omit [DecidableEq V] in
theorem inherited (all : ∀ i, i ∈ vs) (y : Field V) : Down (avoid vs y) := by
  intro s z sub ok
  cases eq : avoid vs y s with
  | true => rfl
  | false =>
    have bad := (excluded all y z).mpr fun i hi => sub i ((excluded all y s).mp eq i hi)
    exact absurd ok (by rw [bad]; decide)

omit [DecidableEq V] in
theorem unique_exclusion (all : ∀ i, i ∈ vs) {y z : Field V}
    (same : size vs z = size vs y) (no : avoid vs y z = false) : z = y := by
  have le := (excluded all y z).mp no
  have rev := ContactIndependence.layer vs all (fun x i => !x i) y z same.symm le
  funext i
  have a := le i
  have b := rev i
  cases p : y i <;> cases q : z i <;> simp [p,q] at a b ⊢

/-- Necessary and sufficient coverage, including the order of quantifiers.
Guarantee for every hereditary constraint is stronger than the detection
of a specific, known obstruction. -/
theorem robust (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    (x : Field V) (trials : List (Edge V) → Prop) :
    Covers vs x trials ↔
      ∀ K, Down K → (∀ i, K (atom i) = true) → K x = true →
        (∃ y, size vs x = size vs y ∧ K y = false) →
        ∃ w, trials w ∧ Refusal K x w := by
  constructor
  · rintro cover K down single ok ⟨y,mass,no⟩
    have ne : x ≠ y := fun eq => by rw [eq,no] at ok; contradiction
    have many : ∀ i, ¬ Below y (atom i) := by
      intro i le
      have t := down _ _ le (single i)
      rw [no] at t
      contradiction
    obtain ⟨w,h,u,v,rfl,q⟩ := cover y mass ne many
    exact ⟨_,h,blocked u v ok (by rw [q,no])⟩
  intro guarantee y mass ne many
  have single (i : V) : avoid vs y (atom i) = true := by
    cases h : avoid vs y (atom i) with
    | true => rfl
    | false => exact False.elim (many i ((excluded all y _).mp h))
  have ok : avoid vs y x = true := by
    cases h : avoid vs y x with
    | true => rfl
    | false => exact False.elim (ne (unique_exclusion all mass h))
  obtain ⟨w,h,u,a,v,rfl,_,_,no⟩ :=
    guarantee _ (inherited all y) single ok ⟨y,mass,(excluded all y y).mpr (fun _ t => t)⟩
  refine ⟨_,h,u ++ [a],v,by simp,?_⟩
  apply unique_exclusion all ((amount nd all (u ++ [a]) x).trans mass)
  rw [sweep_append]
  exact no

/-- A checked execution in which every request really moves a mark. -/
def active (K : Field V → Bool) : Field V → List (Edge V) → Bool
  | _, [] => true
  | x, e::w => (x e.1 != x e.2) && K (exchange e x) && active K (exchange e x) w

theorem active_run (K : Field V → Bool) (x : Field V) (w : List (Edge V))
    (ok : K x = true) (h : active K x w = true) :
    play (act K) x w = sweep w x ∧ ¬ Refusal K x w := by
  induction w generalizing x with
  | nil =>
    refine ⟨rfl,?_⟩
    rintro ⟨u,a,v,eq,_⟩
    simp at eq
  | cons e w ih =>
    simp only [active,Bool.and_eq_true] at h
    obtain ⟨run,clean⟩ := ih (exchange e x) h.1.2 h.2
    have step : act K e x = exchange e x := admitted ok h.1.2
    refine ⟨by rw [play,step,sweep]; exact run,?_⟩
    rintro ⟨_|⟨b,u⟩,a,v,eq,agree,p,q⟩
    · cases eq
      exact Bool.noConfusion (h.1.2.symm.trans q)
    · obtain ⟨rfl,t⟩ := List.cons.inj eq
      rw [play,step,sweep] at agree
      exact clean ⟨u,a,v,t,agree,p,q⟩

open ContactIndependence (Four square)

/-- All three edges of a connected path move, twice per round, forever.
From 1010 the path visits 0110, 1100 and 1001 between returns. It never
tests the incompatibility of the second and fourth sites. -/
theorem fair_gap :
    let a : Four := (false,false)
    let b : Four := (false,true)
    let c : Four := (true,false)
    let d : Four := (true,true)
    let x : Field Four := fun i => !i.2
    let y : Field Four := fun i => i.2
    let K := avoid square y
    let block := [(a,b),(a,b),(b,c),(b,c),(c,d),(c,d)]
    Connected block ∧ Down K ∧ (∀ i, K (atom i) = true) ∧
      K x = true ∧ K y = false ∧ size square x = size square y ∧
      ∀ n, let w := (List.replicate n block).flatten
           active K x w = true ∧ play (act K) x w = x ∧ ¬ Refusal K x w := by
  intro a b c d x y K block
  have ab : BondTree.Path block a b := .edge (e := (a,b)) (by simp [block])
  have bc : BondTree.Path block b c := .edge (e := (b,c)) (by simp [block])
  have cd : BondTree.Path block c d := .edge (e := (c,d)) (by simp [block])
  have path (i : Four) : BondTree.Path block a i := by
    rcases i with ⟨_|_,_|_⟩
    · exact .refl _
    · exact ab
    · exact .trans ab bc
    · exact .trans (.trans ab bc) cd
  have all (i : Four) : i ∈ square := by rcases i with ⟨_|_,_|_⟩ <;> decide
  refine ⟨fun i j => .trans (.symm (path i)) (path j),inherited all y,?_,rfl,rfl,rfl,?_⟩
  · intro i
    rcases i with ⟨_|_,_|_⟩ <;> rfl
  have loop : sweep block x = x := by simp [block,sweep]
  have visit (n : Nat) :
      active K x (List.replicate n block).flatten = true ∧
      sweep (List.replicate n block).flatten x = x := by
    induction n with
    | zero => exact ⟨rfl,rfl⟩
    | succ n ih =>
      rw [List.replicate_succ,List.flatten_cons]
      refine ⟨?_,by rw [sweep_append,loop]; exact ih.2⟩
      have add (z : Field Four) (w t : List (Edge Four)) :
          active K z (w ++ t) = (active K z w && active K (sweep w z) t) := by
        induction w generalizing z with
        | nil => simp [active,sweep]
        | cons e w step => simp only [List.cons_append,active,sweep,step,Bool.and_assoc]
      rw [add,loop,ih.1]
      rfl
  intro n w
  obtain ⟨moves,back⟩ := visit n
  obtain ⟨run,clean⟩ := active_run K x w rfl moves
  exact ⟨moves,run.trans back,clean⟩

end UHM.ControlSurvey

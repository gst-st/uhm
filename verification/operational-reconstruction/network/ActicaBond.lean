import Std
set_option autoImplicit false

/-! A local event can add one bond when all its premises are present.
Rules and seeds are inputs. The dynamics neither invents a rule nor
supplies evidence for a cycle from the cycle itself. -/
namespace OperationalNetwork.Actica.Bond

structure Rule (E : Type) where
  needs : List E
  add : E
  deriving DecidableEq, Repr

variable {E : Type} {rules rules' : List (Rule E)} {seed seed' : List E} {x : E}

def Closed (rules : List (Rule E)) (P : E → Prop) :=
  ∀ r ∈ rules, (∀ y ∈ r.needs, P y) → P r.add

/-- Finite evidence, independent of the execution order and stopping test. -/
inductive Derived (rules : List (Rule E)) (seed : List E) : E → Prop where
  | seed {x : E} : x ∈ seed → Derived rules seed x
  | step (r : Rule E) : r ∈ rules → (∀ y ∈ r.needs, Derived rules seed y) →
      Derived rules seed r.add

theorem Derived.sound {P : E → Prop} (d : Derived rules seed x)
    (init : ∀ y ∈ seed, P y) (ok : Closed rules P) : P x := by
  induction d with
  | seed h => exact init _ h
  | step r hr _ ih => exact ok r hr ih

variable [DecidableEq E]

def fire (r : Rule E) (s : List E) :=
  if r.add ∉ s ∧ ∀ y ∈ r.needs, y ∈ s then r.add :: s else s

/-- Each event sees the changes made by earlier events in this sweep. -/
def sweep : List (Rule E) → List E → List E
  | [], s => s
  | r::rs, s => sweep rs (fire r s)

theorem fireIff {r : Rule E} :
    x ∈ fire r seed ↔ x ∈ seed ∨ x = r.add ∧ ∀ y ∈ r.needs, y ∈ seed := by
  unfold fire
  split
  next h =>
    rw [List.mem_cons,or_comm]
    exact ⟨Or.imp_right (fun eq => ⟨eq,h.2⟩),Or.imp_right And.left⟩
  next h =>
    refine ⟨Or.inl,?_⟩
    rintro (m | ⟨rfl,all⟩)
    · exact m
    exact Decidable.byContradiction fun no => h ⟨no,all⟩

theorem sweepKeeps (m : x ∈ seed) : x ∈ sweep rules seed := by
  induction rules generalizing seed with
  | nil => exact m
  | cons r rs ih => exact ih (fireIff.mpr (.inl m))

theorem sweepAdds {r : Rule E} (hr : r ∈ rules) (ready : ∀ y ∈ r.needs, y ∈ seed) :
    r.add ∈ sweep rules seed := by
  induction rules generalizing seed with
  | nil => contradiction
  | cons a rs ih =>
    rcases List.mem_cons.mp hr with rfl | later
    · exact sweepKeeps (rules := rs) (fireIff.mpr (.inr ⟨rfl,ready⟩))
    exact ih later fun y hy => fireIff.mpr (.inl (ready y hy))

private theorem preserves {P : E → Prop} (ok : Closed rules P) (init : ∀ y ∈ seed, P y) :
    ∀ y ∈ sweep rules seed, P y := by
  induction rules generalizing seed with
  | nil => exact init
  | cons r rs ih =>
    apply ih (fun a ha => ok a (List.mem_cons_of_mem _ ha))
    intro y hy
    rcases fireIff.mp hy with m | ⟨rfl,ready⟩
    · exact init y m
    exact ok r List.mem_cons_self fun z hz => init z (ready z hz)

private theorem growth (change : sweep rules seed ≠ seed) :
    ∃ r ∈ rules, r.add ∉ seed ∧ r.add ∈ sweep rules seed := by
  induction rules with
  | nil => exact False.elim (change rfl)
  | cons r rs ih =>
    rw [sweep,fire] at change ⊢
    split
    next h => exact ⟨r,List.mem_cons_self,h.1,sweepKeeps List.mem_cons_self⟩
    next h =>
      rw [ite_eq_right h] at change
      obtain ⟨a,ha,fresh,hit⟩ := ih change
      exact ⟨a,List.mem_cons_of_mem _ ha,fresh,hit⟩

/-- A complete sweep visits every rule and no other rule. The order
and multiplicity can change on every pass. -/
def Fair (rules : List (Rule E)) (plan : Nat → List (Rule E)) :=
  ∀ i r, r ∈ plan i ↔ r ∈ rules

/-- The plan is indexed by the remaining budget after this sweep. -/
def run (plan : Nat → List (Rule E)) : Nat → List E → List E
  | 0, s => s
  | n+1, s =>
    let t := sweep (plan n) s
    if t = s then s else run plan n t

variable {plan : Nat → List (Rule E)}

/-- A cover of the still missing conclusions suffices. Duplicates and
extra entries only loosen the bound. The cover stays in the proof. -/
theorem runClosed (fair : Fair rules plan) (n : Nat) (pool : List E)
    (cover : ∀ r ∈ rules, r.add ∉ seed → r.add ∈ pool) (bound : pool.length ≤ n) :
    Closed rules (fun y => y ∈ run plan n seed) := by
  induction n generalizing seed pool with
  | zero =>
    have empty := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero bound)
    intro r hr _
    change r.add ∈ seed
    exact Decidable.byContradiction fun no => List.not_mem_nil (empty ▸ cover r hr no)
  | succ n ih =>
    rw [run]
    split
    next same =>
      intro r hr ready
      have added := sweepAdds ((fair n r).mpr hr) ready
      rwa [same] at added
    next change =>
      let t := sweep (plan n) seed
      let rest := pool.filter fun y => decide (y ∉ t)
      have smaller : rest.length < pool.length := by
        obtain ⟨r,hr,no,hit⟩ := growth change
        exact List.length_filter_lt_length_iff_exists.mpr
          ⟨r.add,cover r ((fair n r).mp hr) no,fun h => of_decide_eq_true h hit⟩
      apply ih rest _ (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le smaller bound))
      intro r hr no
      exact List.mem_filter.mpr ⟨cover r hr (fun m => no (sweepKeeps m)),decide_eq_true no⟩

theorem runIff (fair : Fair rules plan) (n : Nat) (pool : List E)
    (cover : ∀ r ∈ rules, r.add ∉ seed → r.add ∈ pool) (bound : pool.length ≤ n) :
    x ∈ run plan n seed ↔ Derived rules seed x := by
  have ok := runClosed fair n pool cover bound
  clear cover bound
  constructor
  · have sound (k : Nat) (s : List E) (init : ∀ y ∈ s, Derived rules seed y) :
        ∀ y ∈ run plan k s, Derived rules seed y := by
      induction k generalizing s with
      | zero => exact init
      | succ k ih =>
        rw [run]
        split
        · exact init
        exact ih _ (preserves (fun r hr => .step r ((fair k r).mp hr)) init)
    exact sound n seed (fun _ => .seed) x
  intro d
  apply d.sound _ ok
  clear ok d
  induction n generalizing seed with
  | zero => exact fun _ => id
  | succ n ih =>
    rw [run]
    split
    · exact fun _ => id
    exact fun y hy => ih y (sweepKeeps hy)

/-- Every possible new bond occurs in the list of conclusions, so a
fixed order needs at most one sweep per rule. -/
def saturate (rules : List (Rule E)) (seed : List E) :=
  run (fun _ => rules) rules.length seed

theorem memIff : x ∈ saturate rules seed ↔ Derived rules seed x :=
  runIff (fun _ _ => Iff.rfl) rules.length (rules.map Rule.add)
    (fun r hr _ => List.mem_map.mpr ⟨r,hr,rfl⟩) (by simp)

theorem seedMem (h : x ∈ seed) : x ∈ saturate rules seed := memIff.mpr (.seed h)

theorem closed : Closed rules (fun y => y ∈ saturate rules seed) :=
  fun r hr ready => memIff.mpr (.step r hr fun y hy => memIff.mp (ready y hy))

theorem least {P : E → Prop} (init : ∀ y ∈ seed, P y) (ok : Closed rules P)
    (h : x ∈ saturate rules seed) : P x :=
  (memIff.mp h).sound init ok

theorem monotone (hr : rules ⊆ rules') (hs : seed ⊆ seed') :
    saturate rules seed ⊆ saturate rules' seed' :=
  fun _ h => least (fun _ m => seedMem (hs m)) (fun r m => closed r (hr m)) h

theorem order (hr : ∀ r, r ∈ rules ↔ r ∈ rules') (hs : ∀ y, y ∈ seed ↔ y ∈ seed') :
    x ∈ saturate rules seed ↔ x ∈ saturate rules' seed' :=
  ⟨fun m => monotone (fun r => (hr r).mp) (fun y => (hs y).mp) m,
   fun m => monotone (fun r => (hr r).mpr) (fun y => (hs y).mpr) m⟩

#print axioms runIff
#print axioms memIff
#print axioms least
#print axioms order
end OperationalNetwork.Actica.Bond

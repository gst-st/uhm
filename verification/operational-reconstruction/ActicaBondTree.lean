import Std
set_option autoImplicit false

/-! A sweep exchanges the two endpoint bits of each listed edge in
order. On a tree the sweep fixes precisely the uniform fields. -/
namespace UHM.BondTree

abbrev Edge (V : Type) := V × V
abbrev Field (V : Type) := V → Bool

variable {V : Type}

inductive Path (es : List (Edge V)) : V → V → Prop
  | refl (u : V) : Path es u u
  | edge {e : Edge V} : e ∈ es → Path es e.1 e.2
  | symm {u v : V} : Path es u v → Path es v u
  | trans {u v w : V} : Path es u v → Path es v w → Path es u w

def Connected (es : List (Edge V)) := ∀ u v, Path es u v
def Uniform (x : Field V) := ∀ u v, x u = x v
def Along (es : List (Edge V)) (x : Field V) := ∀ e ∈ es, x e.1 = x e.2

theorem Along.path {es : List (Edge V)} {x : Field V} (h : Along es x)
    {u v : V} (p : Path es u v) : x u = x v := by
  induction p with
  | refl => rfl
  | edge he => exact h _ he
  | symm _ ih => exact ih.symm
  | trans _ _ ih jk => exact ih.trans jk

/-- In reverse order each new edge joins two separate components.
A cut witnesses their separation, ruling out loops and repeated edges. -/
def Acyclic : List (Edge V) → Prop
  | [] => True
  | e :: es => (∃ d : Field V, d e.1 ≠ d e.2 ∧ Along es d) ∧ Acyclic es

/-- A bridge cut may be supplied for each occurrence in the whole list. -/
def AllBridges (es : List (Edge V)) :=
  ∀ before e after, es = before ++ e :: after →
    ∃ d : Field V, d e.1 ≠ d e.2 ∧ Along (before ++ after) d

theorem AllBridges.acyclic {es : List (Edge V)} (h : AllBridges es) : Acyclic es := by
  induction es with
  | nil => trivial
  | cons e es ih =>
    refine ⟨h [] e es rfl,ih ?_⟩
    intro before k after eq
    obtain ⟨d,sep,constant⟩ := h (e :: before) k after (congrArg (e :: ·) eq)
    exact ⟨d,sep,fun f hf => constant f (List.mem_cons_of_mem _ hf)⟩

variable [DecidableEq V]

def exchange (e : Edge V) (x : Field V) (v : V) : Bool :=
  if v = e.1 then x e.2 else if v = e.2 then x e.1 else x v

@[simp] theorem exchange_left (e : Edge V) (x : Field V) : exchange e x e.1 = x e.2 := by
  simp [exchange]

@[simp] theorem exchange_right (e : Edge V) (x : Field V) : exchange e x e.2 = x e.1 := by
  by_cases h : e.2 = e.1 <;> simp [exchange,h]

theorem exchange_fixed {e : Edge V} {x : Field V} (h : x e.1 = x e.2) :
    exchange e x = x := by
  funext v
  unfold exchange
  split
  · next eq => rw [eq,h]
  split
  · next eq => rw [eq,h]
  rfl

@[simp] theorem exchange_exchange (e : Edge V) (x : Field V) :
    exchange e (exchange e x) = x := by
  funext v
  by_cases a : v = e.1
  · rw [a,exchange_left,exchange_right]
  by_cases b : v = e.2
  · rw [b,exchange_right,exchange_left]
  simp [exchange,a,b]

def sweep : List (Edge V) → Field V → Field V
  | [], x => x
  | e :: es, x => sweep es (exchange e x)

theorem sweep_append (es fs : List (Edge V)) (x : Field V) :
    sweep (es ++ fs) x = sweep fs (sweep es x) := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih => exact ih (exchange e x)

@[simp] theorem reverse_sweep (es : List (Edge V)) (x : Field V) :
    sweep es.reverse (sweep es x) = x := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih => simp only [List.reverse_cons,sweep_append,sweep,ih,exchange_exchange]

@[simp] theorem sweep_reverse (es : List (Edge V)) (x : Field V) :
    sweep es (sweep es.reverse x) = x := by
  simpa only [List.reverse_reverse] using reverse_sweep es.reverse x

def Covers (vs : List V) (es : List (Edge V)) := ∀ e ∈ es, e.1 ∈ vs ∧ e.2 ∈ vs

/-- Only the touched sites need to be counted. -/
private theorem support (es : List (Edge V)) : ∃ vs, vs.Nodup ∧ Covers vs es := by
  have add {vs : List V} (nd : vs.Nodup) (a : V) : (vs.insert a).Nodup := by
    by_cases h : a ∈ vs <;> simp [h,nd]
  induction es with
  | nil => exact ⟨[],by simp,by simp [Covers]⟩
  | cons e es ih =>
    obtain ⟨vs,nd,cover⟩ := ih
    refine ⟨(vs.insert e.2).insert e.1,add (add nd _) _,?_⟩
    intro f hf
    rcases List.mem_cons.mp hf with rfl|inside
    · simp
    have h := cover f inside
    simp [h.1,h.2]

/-- Number of occupied sites on the true side of a cut. -/
def mass (vs : List V) (d x : Field V) : Nat :=
  (vs.map fun v => (d v && x v).toNat).sum

omit [DecidableEq V] in
private theorem mass_cons (v : V) (vs : List V) (d x : Field V) :
    mass (v :: vs) d x = (d v && x v).toNat + mass vs d x := by
  simp [mass]

omit [DecidableEq V] in
private theorem mass_perm {vs ws : List V} (perm : vs.Perm ws) (d x : Field V) :
    mass vs d x = mass ws d x :=
  (perm.map fun v => (d v && x v).toNat).sum_nat

omit [DecidableEq V] in
private theorem move_first {v : V} {vs : List V} (h : v ∈ vs) :
    ∃ rest, vs.Perm (v :: rest) := by
  obtain ⟨l,r,rfl⟩ := List.append_of_mem h
  exact ⟨l ++ r,List.perm_middle⟩

/-- Exact balance across a cut. Contacts outside the two ends cancel. -/
theorem mass_balance {vs : List V} (nd : vs.Nodup) (e : Edge V)
    (inside : e.1 ∈ vs ∧ e.2 ∈ vs) (d x : Field V) :
    mass vs d (exchange e x) + (d e.1 && x e.1).toNat + (d e.2 && x e.2).toNat =
    mass vs d x + (d e.1 && x e.2).toNat + (d e.2 && x e.1).toNat := by
  by_cases eq : e.1 = e.2
  · rw [exchange_fixed (congrArg x eq),eq]
  obtain ⟨ws,first⟩ := move_first inside.1
  have second := (List.mem_cons.mp (first.mem_iff.mp inside.2)).resolve_left (Ne.symm eq)
  obtain ⟨zs,next⟩ := move_first second
  have perm := first.trans (next.cons e.1)
  obtain ⟨left,nd'⟩ := List.nodup_cons.mp (perm.nodup nd)
  have right := (List.nodup_cons.mp nd').1
  have rest : mass zs d (exchange e x) = mass zs d x := by
    apply congrArg List.sum
    apply List.map_congr_left
    intro v hv
    have a : v ≠ e.1 := fun h => left (List.mem_cons_of_mem _ (h ▸ hv))
    have b : v ≠ e.2 := fun h => right (h ▸ hv)
    simp [exchange,a,b]
  rw [mass_perm perm d (exchange e x),mass_perm perm d x]
  simp only [mass_cons,exchange_left,exchange_right,rest]
  omega

/-- Only a crossing edge with unequal bits changes the count. -/
theorem mass_exchange_iff {vs : List V} (nd : vs.Nodup) (e : Edge V)
    (inside : e.1 ∈ vs ∧ e.2 ∈ vs) (d x : Field V) :
    mass vs d (exchange e x) = mass vs d x ↔ d e.1 = d e.2 ∨ x e.1 = x e.2 := by
  have bal := mass_balance nd e inside d x
  cases a : d e.1 <;> cases b : d e.2 <;> cases c : x e.1 <;> cases f : x e.2 <;>
    simp [a,b,c,f] at bal ⊢ <;> omega

theorem mass_sweep {vs : List V} (nd : vs.Nodup) {es : List (Edge V)}
    (cover : Covers vs es) {d : Field V} (same : Along es d) (x : Field V) :
    mass vs d (sweep es x) = mass vs d x := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih =>
    have tail := ih (fun f hf => cover f (List.mem_cons_of_mem _ hf))
      (fun f hf => same f (List.mem_cons_of_mem _ hf)) (exchange e x)
    exact tail.trans ((mass_exchange_iff nd e (cover e List.mem_cons_self) d x).mpr
      (.inl (same e List.mem_cons_self)))

/-- A fixed sweep cannot move a bit across the first cut. The remaining
exchanges stay on their own sides, so the suffix must itself fix x. -/
theorem fixed_along {es : List (Edge V)} (forest : Acyclic es) {x : Field V}
    (fixed : sweep es x = x) : Along es x := by
  induction es with
  | nil => simp [Along]
  | cons e es ih =>
    obtain ⟨⟨d,sep,same⟩,tail⟩ := forest
    obtain ⟨vs,nd,cover⟩ := support (e :: es)
    have stable := mass_sweep nd (fun f hf => cover f (List.mem_cons_of_mem e hf))
      same (exchange e x)
    rw [sweep] at fixed
    rw [fixed] at stable
    have equal := ((mass_exchange_iff nd e (cover e List.mem_cons_self) d x).mp
      stable.symm).resolve_left sep
    rw [exchange_fixed equal] at fixed
    intro f hf
    rcases List.mem_cons.mp hf with rfl|inside
    · exact equal
    exact ih tail fixed f inside

theorem Along.fixed {es : List (Edge V)} {x : Field V} (same : Along es x) :
    sweep es x = x := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    rw [sweep,exchange_fixed (same e List.mem_cons_self)]
    exact ih (fun f hf => same f (List.mem_cons_of_mem _ hf))

theorem fixed_iff {es : List (Edge V)} (forest : Acyclic es) (conn : Connected es)
    (x : Field V) : sweep es x = x ↔ Uniform x :=
  ⟨fun h a b => (fixed_along forest h).path (conn a b),
    fun h => Along.fixed (fun e _ => h e.1 e.2)⟩

end UHM.BondTree

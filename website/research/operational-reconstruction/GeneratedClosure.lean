import OrderWitness

/-! Intrinsic generation with no prescribed number of states. An
experiment admits precisely the commands with some refusal inside it.
The command indexed by a refusal need not have that raw name. -/
set_option autoImplicit false
namespace UHM.GeneratedClosure
open UHM.EndogenousActions UHM.ActionAtoms
open OperationalNetwork.Refusal
open OperationalNetwork.ChangeSpectrum

variable {X : Type} [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {x y u : X} {V : X → Prop}

def act (c : Census X) (m : X → X → X) (x y : X) := m (idle c m x) y

local infixl:70 " ⋆ " => act c m

include d h in
theorem diagonal (x : X) : x ⋆ x = x := rests c d h x

include d h in
theorem cancel (x y : X) : x ⋆ (x ⋆ y) = y := undo d h _ _

include d h in
theorem closedIff : Closed m V ↔ ∀ a b, V a → V b → V (a ⋆ b) := by
  constructor
  · exact fun cl a b ha hb => cl _ ⟨a,ha,rests c d h a⟩ b hb
  · rintro cl p ⟨a,ha,fix⟩ b hb
    have k := cl a b ha hb
    unfold act at k
    rwa [onlyIdle c d h (rests c d h a) fix] at k

include d h in
/-- When the object's own evaluation fixes it, this is precisely
ordinary term closure, without reindexing the acting slot. -/
theorem raw (self : ∀ p, m p p = p) : act c m = m := by
  funext x y
  unfold act
  rw [onlyIdle c d h (rests c d h x) (self x)]

include d h live
theorem moves (ne : x ≠ y) : x ⋆ y ≠ y :=
  fun eq => ne (uniqueStop c d h live (rests c d h x) eq)

theorem stepEdge (ne : x ≠ y) : Edge m (idle c m x) y (x ⋆ y) :=
  ⟨rfl,Ne.symm (moves c d h live ne)⟩

theorem sym (x y : X) : x ⋆ y = y ⋆ x := by
  by_cases eq : x = y
  · rw [eq]
  let A := exchange c d h live
  have addr (z : X) : (A (idle c m z)).stop = z :=
    (((A (idle c m z)).fixed z).mp (rests c d h z)).symm
  have diff : idle c m x ≠ idle c m y := by
    intro e
    exact eq ((addr x).symm.trans ((congrArg (fun p => (A p).stop) e).trans (addr y)))
  have sq : Pair (A (idle c m x)) (A (idle c m y)) := pairs c d h live _ _ diff
  have ok := sq.middle
  rw [addr,addr] at ok
  exact ok

/-- A common successful step preserves the address of the edge. -/
theorem parallel (a : u ≠ x) (b : u ≠ y) (e : x ≠ y) :
    (u ⋆ x) ⋆ (u ⋆ y) = x ⋆ y := by
  have xy : Edge m (idle c m (x ⋆ y)) x y :=
    ⟨(sym c d h live (x ⋆ y) x).trans (cancel c d h x y),e⟩
  have r : (x ⋆ y) ⋆ (u ⋆ x) = u ⋆ y :=
    square (m := m) d h xy (stepEdge c d h live b) (stepEdge c d h live a)
  rw [sym c d h live (x ⋆ y) (u ⋆ x)] at r
  exact (congrArg (act c m (u ⋆ x)) r.symm).trans (cancel c d h _ _)

theorem interchange (b : u ≠ y) (e : u ≠ x ⋆ y) (xy : x ≠ y) :
    x ⋆ (u ⋆ y) = u ⋆ (x ⋆ y) := by
  exact square (m := m) d h (stepEdge c d h live xy) (stepEdge c d h live e)
    (stepEdge c d h live b)

/-- Exactly one new input. All other positions must be obtained by
successful actions or inherited from the previous experiment. -/
def grow (c : Census X) (m : X → X → X) (V : X → Prop) (u z : X) :=
  V z ∨ z = u ∨ ∃ a, V a ∧ z = act c m u a

theorem fresh (cl : Closed m V) (out : ¬ V u) (a : V x) :
    ¬ V (u ⋆ x) ∧ u ⋆ x ≠ u := by
  constructor
  · intro hit
    have v := (closedIff c d h).mp cl x _ a hit
    rw [sym c d h live u x,cancel c d h] at v
    exact out v
  · rw [sym c d h live u x]
    exact moves c d h live (fun eq => out (eq ▸ a))

theorem extension (cl : Closed m V) (out : ¬ V u) : Closed m (grow c m V u) := by
  have old := (closedIff c d h).mp cl
  let W := grow c m V u
  have neq {z} (inV : V z) : u ≠ z := fun e => out (e.symm ▸ inV)
  have left {a b} (ha : V a) (hb : W b) : W (a ⋆ b) := by
    rcases hb with v | rfl | ⟨z,hz,rfl⟩
    · exact .inl (old _ _ ha v)
    · exact .inr (.inr ⟨_,ha,sym c d h live _ _⟩)
    by_cases eq : a = z
    · rw [eq,sym c d h live u z,cancel c d h]
      exact .inr (.inl rfl)
    exact .inr (.inr ⟨_,old _ _ ha hz,interchange c d h live (neq hz) (neq (old _ _ ha hz)) eq⟩)
  have center {b} (hb : W b) : W (u ⋆ b) := by
    rcases hb with v | rfl | ⟨z,hz,rfl⟩
    · exact .inr (.inr ⟨_,v,rfl⟩)
    · exact .inr (.inl (diagonal c d h _))
    rw [cancel c d h]
    exact .inl hz
  refine (closedIff c d h (V := W)).mpr ?_
  intro a b ha hb
  change W (a ⋆ b)
  rcases ha with v | rfl | ⟨x,hx,rfl⟩
  · exact left v hb
  · exact center hb
  rcases hb with v | rfl | ⟨y,hy,rfl⟩
  · rw [sym c d h live]
    exact left v (.inr (.inr ⟨_,hx,rfl⟩))
  · rw [sym c d h live,cancel c d h]
    exact .inl hx
  by_cases eq : x = y
  · rw [eq,diagonal c d h]
    exact .inr (.inr ⟨_,hy,rfl⟩)
  rw [parallel c d h live (neq hx) (neq hy) eq]
  exact .inl (old _ _ hx hy)

/-- A computable update. Repeated observations and consequences of
earlier observations do not count as independent inputs. -/
def advance (c : Census X) (m : X → X → X) (l : List X) (u : X) :=
  if u ∈ l then l else l ++ u :: l.map (act c m u)

structure Stage (m : X → X → X) (l : List X) : Prop where
  once : l.Nodup
  closed : Closed m (· ∈ l)

variable {l : List X}

omit d h live in
theorem adjacent (u z : X) (out : u ∉ l) :
    z ∈ advance c m l u ↔ grow c m (· ∈ l) u z := by
  simp only [advance,ite_eq_right out,List.mem_append,List.mem_cons,List.mem_map,grow]
  exact or_congr Iff.rfl (or_congr Iff.rfl
    (exists_congr fun _ => and_congr Iff.rfl eq_comm))

theorem next (w : Stage m l) (u : X) : Stage m (advance c m l u) := by
  by_cases old : u ∈ l
  · rwa [advance,ite_eq_left old]
  have far {a} (h₁ : a ∈ l) := fresh c d h live w.closed old h₁
  have dup : (l.map (act c m u)).Nodup := by
    apply List.pairwise_map.mpr
    exact w.once.imp (fun {a b} ne eq => ne (by
      have g := congrArg (act c m u) eq
      rwa [cancel c d h,cancel c d h] at g))
  have once : u ∉ l.map (act c m u) := by
    intro hit
    obtain ⟨a,ha,e⟩ := List.mem_map.mp hit
    exact (far ha).2 e
  constructor
  · rw [advance,ite_eq_right old]
    refine List.nodup_append.mpr ⟨w.once,List.nodup_cons.mpr ⟨once,dup⟩,?_⟩
    rintro a ha b hb rfl
    rcases List.mem_cons.mp hb with eq | hit
    · exact old (eq ▸ ha)
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hit
    exact (far hx).1 ha
  · have eq : (· ∈ advance c m l u) = grow c m (· ∈ l) u :=
      funext (fun z => propext (adjacent c u z old))
    rw [eq]
    exact extension c d h live w.closed old

omit d h live in
theorem length (l : List X) (u : X) :
    (advance c m l u).length = if u ∈ l then l.length else 2 * l.length + 1 := by
  by_cases e : u ∈ l
  · simp [advance,e]
  simp only [advance,ite_eq_right e,List.length_append,List.length_map,List.length_cons]
  omega

omit d h live in
theorem grows (l : List X) (u : X) : l ⊆ advance c m l u ∧ u ∈ advance c m l u := by
  by_cases old : u ∈ l
  · simp [advance,old]
  rw [advance,ite_eq_right old]
  exact ⟨fun {_} e => List.mem_append_left _ e,by simp⟩

omit live in
theorem least (cl : Closed m V) (old : ∀ z ∈ l, V z) (extra : V u) :
    ∀ z ∈ advance c m l u, V z := by
  by_cases e : u ∈ l
  · rwa [advance,ite_eq_left e]
  intro z hz
  rcases (adjacent c u z e).mp hz with hit | rfl | ⟨x,hx,rfl⟩
  · exact old z hit
  · exact extra
  · exact (closedIff c d h).mp cl _ _ extra (old x hx)

/-- A newly accessible point outside a stage is evidence for the
same extension, whichever member of the new layer was observed. -/
theorem exchangeLaw (w : Stage m l) (outside : x ∉ l) (hit : x ∈ advance c m l u) :
    ∀ z, z ∈ advance c m l x ↔ z ∈ advance c m l u := by
  have out : u ∉ l := fun inside => outside (by simpa [advance,inside] using hit)
  have left := next c d h live w x
  have right := next c d h live w u
  have back : u ∈ advance c m l x := by
    rcases (adjacent c u x out).mp hit with a | rfl | ⟨a,ha,rfl⟩
    · exact False.elim (outside a)
    · exact (grows c (m := m) l x).2
    apply (adjacent c _ _ outside).mpr
    exact .inr (.inr ⟨a,ha,by rw [sym c d h live (u ⋆ a) a, sym c d h live u a, cancel c d h]⟩)
  intro z
  exact ⟨least c d h (l := l) right.closed (fun _ e => (grows c l u).1 e) hit z,
         least c d h (l := l) left.closed (fun _ e => (grows c l x).1 e) back z⟩

/-- A sequential history is read in source order. The list stores
all consequences, not only a linearly independent sublist. -/
def history (c : Census X) (m : X → X → X) (w : List X) :=
  w.foldl (advance c m) []

def rank (c : Census X) (m : X → X → X) (w : List X) :=
  (w.foldl (fun s u =>
    if u ∈ s.1 then s else (advance c m s.1 u,s.2 + 1)) (([],0) : List X × Nat)).2

omit d h live in
theorem append (w : List X) (u : X) :
    history c m (w ++ [u]) = advance c m (history c m w) u := by
  simp [history]

omit d h live [DecidableEq X] in
theorem fromEnd {motive : List X → Prop} (w : List X) (nil : motive [])
    (append_singleton : ∀ w u, motive w → motive (w ++ [u])) : motive w := by
  have reverse (l : List X) : motive l.reverse := by
    induction l with
    | nil => exact nil
    | cons x l ih => rw [List.reverse_cons]; exact append_singleton _ _ ih
  simpa only [List.reverse_reverse] using reverse w.reverse

omit d h live in
theorem rankAppend (w : List X) (u : X) :
    rank c m (w ++ [u]) = if u ∈ history c m w then rank c m w else rank c m w + 1 := by
  let f := fun (s : List X × Nat) (v : X) =>
    if v ∈ s.1 then s else (advance c m s.1 v,s.2 + 1)
  have fst (w : List X) : (w.foldl f ([],0)).1 = history c m w := by
    induction w using fromEnd with
    | nil => rfl
    | append_singleton w v ih =>
      rw [List.foldl_append,List.foldl_cons,List.foldl_nil,append]
      by_cases hit : v ∈ (w.foldl f ([],0)).1
      · rw [← ih,advance,ite_eq_left hit]
        exact congrArg Prod.fst (ite_eq_left hit)
      rw [← ih]
      exact congrArg Prod.fst (ite_eq_right hit)
  change ((w ++ [u]).foldl f ([],0)).2 = _
  rw [List.foldl_append,List.foldl_cons,List.foldl_nil,← fst]
  by_cases e : u ∈ (w.foldl f ([],0)).1
  · rw [ite_eq_left e]
    exact congrArg Prod.snd (ite_eq_left e)
  rw [ite_eq_right e]
  exact congrArg Prod.snd (ite_eq_right e)

/-- Least closure is a consequence of the update rule. It is
independent of order, even though the sequence of stages need not be. -/
theorem generated (w : List X) :
    Stage m (history c m w) ∧ w ⊆ history c m w ∧
    ∀ W, Closed m W → (∀ z ∈ w, W z) → ∀ z ∈ history c m w, W z := by
  induction w using fromEnd with
  | nil =>
    exact ⟨⟨.nil,fun _ _ _ h => False.elim (List.not_mem_nil h)⟩,
      fun {_} h => h,fun _ _ _ _ h => False.elim (List.not_mem_nil h)⟩
  | append_singleton w u ih =>
    rw [append]
    refine ⟨next c d h live ih.1 u,?_,?_⟩
    · intro z hz
      rcases List.mem_append.mp hz with old | extra
      · exact (grows c _ u).1 (ih.2.1 old)
      · rw [List.mem_singleton.mp extra]
        exact (grows c _ u).2
    · intro W cl keep
      exact least c d h cl (ih.2.2 W cl (fun z hz => keep z (List.mem_append_left _ hz)))
        (keep u (by simp))

omit d h live in
theorem cardinal (w : List X) : (history c m w).length + 1 = 2 ^ rank c m w := by
  induction w using fromEnd with
  | nil => rfl
  | append_singleton w u ih =>
    rw [append,length,rankAppend]
    by_cases hit : u ∈ history c m w
    · rwa [ite_eq_left hit,ite_eq_left hit]
    rw [ite_eq_right hit,ite_eq_right hit,Nat.pow_succ,← ih]
    omega

theorem exactRank (w : List X) {n : Nat} :
    Count {x // x ∈ history c m w} n ↔ n + 1 = 2 ^ rank c m w := by
  let l := history c m w
  have a : Count {x // x ∈ l} l.length :=
    LocalChanges.attachedCount (generated c d h live w).1.once rfl
  rw [← cardinal]
  constructor
  · rintro ⟨k,nd,len,all⟩
    obtain ⟨t,once,size,full⟩ := a
    have le := Gap.subsetLength nd (show k ⊆ t from fun {_} _ => full _)
    have ge := Gap.subsetLength once (show t ⊆ k from fun {_} _ => all _)
    change n + 1 = l.length + 1
    omega
  intro eq
  exact Nat.succ.inj eq ▸ a

theorem all : Count X (2 ^ rank c m c.states - 1) := by
  have G := generated c d h live c.states
  refine ⟨_,G.1.once,?_,fun x => G.2.1 (c.all x)⟩
  rw [← cardinal]
  omega

open Lean Elab Command in
run_cmd
  for decl in [``closedIff, ``raw, ``sym, ``parallel, ``interchange, ``fresh, ``extension, ``next,
      ``exchangeLaw, ``rankAppend, ``generated, ``cardinal, ``exactRank, ``all] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms generated
#print axioms exactRank
#print axioms all
end UHM.GeneratedClosure

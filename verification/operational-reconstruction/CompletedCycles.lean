import JointMotion
import Lean
set_option autoImplicit false

/-!
A common formal point resolves every refused input. The completed
permutations interpret words algebraically. A witness of successful
execution, however, always stays in the original state space.
-/
namespace UHM.CompletedCycles
open OperationalNetwork.Refusal

variable {X : Type} [DecidableEq X] {F G : Exchange X} {C : X → Exchange X}

def complete (F : Exchange X) : Option X → Option X
  | none => some F.stop
  | some x => if x = F.stop then none else some (F.go x)

theorem stop (F : Exchange X) : complete F (some F.stop) = none := by
  simp [complete]

theorem active {x : X} (h : x ≠ F.stop) : complete F (some x) = some (F.go x) := by
  simp [complete,h]

theorem edge {x y : X} (u : F.go x = y) (a : x ≠ y) :
    complete F (some x) = some y := by
  have live : x ≠ F.stop := fun eq => a (by rw [← u,eq,F.atStop])
  rw [active live,u]

theorem undo (F : Exchange X) (u : Option X) : complete F (complete F u) = u := by
  cases u with
  | none => exact stop F
  | some x =>
    by_cases h : x = F.stop
    · rw [h,stop]; rfl
    · rw [active h,active (F.avoids h),F.undo]

theorem free (F : Exchange X) (u : Option X) : complete F u ≠ u := by
  cases u with
  | none => exact nofun
  | some x =>
    by_cases h : x = F.stop
    · rw [h,stop]; exact nofun
    · rw [active h]
      exact fun eq => h ((F.fixed x).mp (Option.some.inj eq))

theorem separate (p : Pair F G) (u : Option X) : complete F u ≠ complete G u := by
  cases u with
  | none => exact fun eq => p.different (Option.some.inj eq)
  | some x =>
    by_cases h : x = F.stop
    · rw [h,stop,active p.different]; exact nofun
    by_cases k : x = G.stop
    · rw [k,stop,active p.different.symm]; exact nofun
    rw [active h,active k]
    exact fun eq => p.separate x (Option.some.inj eq)

private theorem atStop (p : Pair F G) :
    complete F (complete G (some F.stop)) = complete G (complete F (some F.stop)) := by
  have h : G.go F.stop ≠ F.stop := fun e => p.different ((G.fixed _).mp e)
  rw [active p.different,active h,← p.middle,F.undo,stop]
  rfl

/-- Away from the two stops and their common neighbour this is just
the legal square. At the common neighbour both orders land at none. -/
theorem square (p : Pair F G) (u : Option X) :
    complete F (complete G u) = complete G (complete F u) := by
  cases u with
  | none =>
    change complete F (some G.stop) = complete G (some F.stop)
    rw [active p.different.symm,active p.different,p.middle]
  | some x =>
    by_cases a : x = F.stop
    · rw [a]; exact atStop p
    by_cases b : x = G.stop
    · rw [b]; exact (atStop p.symm).symm
    rw [active a,active b]
    have crossed : G.go x = F.stop ↔ F.go x = G.stop := by
      constructor
      · intro eq; rw [← G.undo x,eq,← p.middle,F.undo]
      · intro eq; rw [← F.undo x,eq,p.middle,G.undo]
    by_cases c : G.go x = F.stop
    · rw [c,crossed.mp c,stop,stop]
    have d := mt crossed.mpr c
    rw [active c,active d,p.square x a b c d]

theorem commute (pairs : ∀ i j, i ≠ j → Pair (C i) (C j)) (i j : X) (u : Option X) :
    complete (C i) (complete (C j) u) = complete (C j) (complete (C i) u) := by
  by_cases e : i = j
  · rw [e]
  · exact square (pairs i j e) u

/-- Real paths exclude refusals, including at the final edge. -/
inductive Path (C : X → Exchange X) : X → List X → X → Prop where
  | stay (x : X) : Path C x [] x
  | step {x y z : X} {w : List X} (i : X) (move : (C i).go x = y)
      (success : x ≠ y) (tail : Path C y w z) : Path C x (i :: w) z

def run (C : X → Exchange X) : List X → Option X → Option X
  | [], u => u
  | i :: w, u => run C w (complete (C i) u)

theorem Path.run_eq {x y : X} {w : List X} (h : Path C x w y) :
    run C w (some x) = some y := by
  induction h with
  | stay => rfl
  | step _ move success _ ih => rw [run,edge move success,ih]

theorem permute (pairs : ∀ i j, i ≠ j → Pair (C i) (C j)) {w v : List X}
    (p : w.Perm v) (u : Option X) : run C w u = run C v u := by
  induction p generalizing u with
  | nil => rfl
  | cons _ _ ih => exact ih _
  | swap i j l => rw [run,run,run,run,commute pairs i j]
  | trans _ _ ab bc => exact (ab u).trans (bc u)

/-- Arbitrary permutations and removal of a repeated pair. Moving
an arbitrary pair to the front permits cancellation anywhere. -/
inductive Reduce : List X → List X → Prop where
  | perm {w v} (p : List.Perm w v) : Reduce w v
  | erase (i : X) (w : List X) : Reduce (i :: i :: w) w
  | trans {w v t} (a : Reduce w v) (b : Reduce v t) : Reduce w t

theorem Reduce.sound (pairs : ∀ i j, i ≠ j → Pair (C i) (C j)) {w v : List X}
    (p : Reduce w v) (u : Option X) : run C w u = run C v u := by
  induction p with
  | perm h => exact permute pairs h u
  | erase i w => rw [run,run,undo]
  | trans _ _ ab bc => exact ab.trans bc

theorem cycle (pairs : ∀ i j, i ≠ j → Pair (C i) (C j)) {x : X} {w : List X}
    (closed : Path C x w x) :
    (∀ i, ¬ Reduce w [i]) ∧ (∀ i j, Reduce w [i,j] → i = j) := by
  have fixes {v} (r : Reduce w v) : run C v (some x) = some x :=
    (r.sound pairs _).symm.trans closed.run_eq
  refine ⟨fun i r => free (C i) (some x) (fixes r), fun i j r => ?_⟩
  by_cases e : i = j
  · exact e
  have back : complete (C j) (complete (C i) (some x)) = some x := fixes r
  have same := congrArg (complete (C j)) back
  rw [undo] at same
  exact False.elim (separate (pairs i j e) _ same)

theorem four (pairs : ∀ i j, i ≠ j → Pair (C i) (C j)) {p q s x y z w : X}
    (u : (C p).go x = y) (a : x ≠ y) (v : (C q).go y = z) (b : y ≠ z)
    (r : (C p).go z = w) (c : z ≠ w) (t : (C s).go w = x) (d : w ≠ x) :
    q = s := by
  have closed : Path C x [p,q,p,s] x :=
    .step p u a (.step q v b (.step p r c (.step s t d (.stay x))))
  exact (cycle pairs closed).2 q s
    (.trans (.perm (.cons p (.swap p q [s]))) (.erase p [q,s]))

/-! A constructive group law. Coverage is needed below, never for
the word reductions. A mere proof of coverage does not supply a
computable inverse to the stop map. The graph of addition avoids any
choice of a label, while giving totality and uniqueness separately. -/

def Translation (C : X → Exchange X) (f : Option X → Option X) :=
  ∀ i u, f (complete (C i) u) = complete (C i) (f u)

variable {f g : Option X → Option X} {u v w : Option X}

theorem Translation.comp (hf : Translation C f) (hg : Translation C g) :
    Translation C (f ∘ g) := by
  intro i x
  rw [Function.comp_apply,hg,hf,Function.comp_apply]

theorem Translation.rigid (cover : ∀ x, ∃ i, (C i).stop = x)
    (hf : Translation C f) (hg : Translation C g) (eq : f none = g none) : f = g := by
  funext u
  cases u with
  | none => exact eq
  | some x =>
    obtain ⟨i,rfl⟩ := cover x
    change f (complete (C i) none) = g (complete (C i) none)
    rw [hf,hg,eq]

theorem reach (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (u : Option X) :
    ∃ f, Translation C f ∧ f none = u := by
  cases u with
  | none => exact ⟨id,fun _ _ => rfl,rfl⟩
  | some x =>
    obtain ⟨i,rfl⟩ := cover x
    exact ⟨complete (C i),commute pairs i,rfl⟩

/-- There are no extra maps (even non-invertible maps) in the
centralizer: every nonidentity translation is one completed command. -/
theorem Translation.form (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (hf : Translation C f) :
    f = id ∨ ∃ i, f = complete (C i) := by
  cases e : f none with
  | none => exact .inl (hf.rigid cover (g := id) (fun _ _ => rfl) e)
  | some x =>
    obtain ⟨i,rfl⟩ := cover x
    exact .inr ⟨i,hf.rigid cover (g := complete (C i)) (commute pairs i) e⟩

theorem Translation.involutive (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (hf : Translation C f) (u : Option X) :
    f (f u) = u := by
  rcases hf.form pairs cover with rfl | ⟨i,rfl⟩
  · rfl
  · exact undo _ _

theorem Translation.abelian (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (hf : Translation C f)
    (hg : Translation C g) (u : Option X) :
    f (g u) = g (f u) := by
  rcases hg.form pairs cover with rfl | ⟨i,rfl⟩
  · rfl
  · exact hf i u

/-- If a word closes at one real state, its completed action is
identity everywhere. This does not assert legal execution elsewhere. -/
theorem period (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) {x : X} {l : List X} (closed : Path C x l x) :
    run C l = id := by
  have tr (w : List X) : Translation C (run C w) := by
    induction w with
    | nil => exact fun _ _ => rfl
    | cons i w ih => exact ih.comp (g := complete (C i)) (commute pairs i)
  rcases (tr l).form pairs cover with done | ⟨i,e⟩
  · exact done
  · have eq := closed.run_eq
    rw [e] at eq
    exact False.elim (free _ _ eq)

def Product (C : X → Exchange X) (u v w : Option X) :=
  ∃ f, Translation C f ∧ f none = u ∧ f v = w

/-- The law can be evaluated with *any* representative of its first argument. -/
theorem productAt (cover : ∀ x, ∃ i, (C i).stop = x)
    (hf : Translation C f) : Product C (f none) v w ↔ f v = w := by
  constructor
  · rintro ⟨g,hg,eq,out⟩
    rwa [← hg.rigid cover hf eq]
  · exact fun e => ⟨f,hf,rfl,e⟩

structure BooleanGroup (P : Option X → Option X → Option X → Prop) : Prop where
  total : ∀ u v, ∃ w, P u v w
  unique : ∀ {u v w t}, P u v w → P u v t → w = t
  neutral : ∀ u, P none u u
  selfInverse : ∀ u, P u u none
  comm : ∀ {u v w}, P u v w → P v u w
  assoc : ∀ {u v w a b t}, P u v a → P v w b → (P a w t ↔ P u b t)

/-- A Boolean group on the completion, with no imposed rank, size or
space of binary addresses. Its neutral point is the formal point. -/
theorem groupLaw (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) : BooleanGroup (Product C) := by
  constructor
  · intro x y
    obtain ⟨t,ht,rfl⟩ := reach pairs cover x
    exact ⟨_,t,ht,rfl,rfl⟩
  · rintro x y a b ⟨t,ht,rfl,rfl⟩ hb
    exact (productAt cover ht).mp hb
  · exact fun x => ⟨id,fun _ _ => rfl,rfl,rfl⟩
  · intro x
    obtain ⟨t,ht,rfl⟩ := reach pairs cover x
    exact (productAt cover ht).mpr (ht.involutive pairs cover none)
  · rintro x y z ⟨t,ht,rfl,rfl⟩
    obtain ⟨r,hr,rfl⟩ := reach pairs cover y
    exact (productAt cover hr).mpr (hr.abelian pairs cover ht none)
  · rintro x y z a b d ⟨t,ht,rfl,rfl⟩ ⟨r,hr,rfl,rfl⟩
    change Product C ((t ∘ r) none) z d ↔ _
    rw [productAt cover (ht.comp hr), productAt cover ht]
    rfl

/-- Every observed transition computes the reconstructed law directly. -/
theorem command (pairs : ∀ i j, i ≠ j → Pair (C i) (C j))
    (cover : ∀ x, ∃ i, (C i).stop = x) (i : X) (u w : Option X) :
    Product C (some (C i).stop) u w ↔ complete (C i) u = w :=
  productAt cover (f := complete (C i)) (commute pairs i)

open Lean Elab Command in
run_cmd
  for decl in [``stop, ``active, ``edge, ``undo, ``free, ``separate, ``atStop, ``square,
      ``commute, ``Path.run_eq, ``permute, ``Reduce.sound, ``cycle, ``four, ``Translation.comp,
      ``Translation.rigid, ``reach, ``Translation.form, ``Translation.involutive,
      ``Translation.abelian, ``period, ``productAt, ``groupLaw, ``command] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms cycle
#print axioms four
#print axioms groupLaw
end UHM.CompletedCycles

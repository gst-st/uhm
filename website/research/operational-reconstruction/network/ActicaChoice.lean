import ActicaNaming
import ActicaMirror
set_option autoImplicit false

namespace OperationalNetwork.Actica.Temporal
open Autonomy
variable {I X B : Type}

theorem fixedOrbit (T s : X → X) (commutes : ∀ y, T (s y) = s (T y))
    (x : X) (fixed : s x = x) (n : Nat) : s (run T n x) = run T n x := by
  induction n generalizing x with
  | zero => exact fixed
  | succ n ih => exact ih (T x) ((commutes x).symm.trans (congrArg T fixed))

/-- A symmetry fixing the full start constrains every accessible prefix.
With a uniform recoding of each line, every equivariant decision from
a comparison profile is fixed by this same symmetry. -/
theorem noCreation [DecidableEq B] (T s : X → X) (commutes : ∀ y, T (s y) = s (T y))
    (x : X) (fixed : s x = x) (read : I → X → B) (u : I → I) (rev : ∀ i, u (u i) = i)
    (moves : ∀ i a b, read (u i) (s a) = read (u i) (s b) ↔ read i a = read i b)
    (n : Nat) (pick : (I → Nat) → Option I) (law : Natural pick)
    (i : I) (e : pick (atTime (fun j => see T x (read j)) n) = some i) :
    u i = i := by
  let h := atTime (fun j => see T x (read j)) n
  have stableH : (fun j => h (u j)) = h := by
    funext j
    apply (codeEq ..).mpr
    intro a b _ _
    have eq := moves j (run T a x) (run T b x)
    rw [fixedOrbit T s commutes x fixed,fixedOrbit T s commutes x fixed] at eq
    exact eq
  have t := law u rev h
  change pick h = some i at e
  rw [stableH,e] at t
  exact Option.some.inj t.symm

variable [DecidableEq I] (pool : List I) (all : ∀ i, i ∈ pool)

def byTag (k : Nat) (h : I → Nat) : Option I :=
  pool.find? fun i => decide (h i = k) && pool.all fun j => decide (h j = h i → j = i)

include all
theorem tagIff (k : Nat) (h : I → Nat) (i : I) :
    byTag pool k h = some i ↔ h i = k ∧ Unique h i := by
  let good := fun i => decide (h i = k) && pool.all fun j => decide (h j = h i → j = i)
  have law (a : I) : good a = true ↔ h a = k ∧ Unique h a := by
    simp only [good,Bool.and_eq_true,decide_eq_true_iff,List.all_eq_true]
    exact ⟨fun t => ⟨t.1,fun j => t.2 j (all j)⟩,fun t => ⟨t.1,fun j _ => t.2 j⟩⟩
  constructor
  · exact fun e => (law i).mp (List.find?_some e)
  rintro ok
  unfold byTag
  change pool.find? good = some i
  cases e : pool.find? good with
  | none => exact False.elim ((List.find?_eq_none.mp e i (all i)) ((law i).mpr ok))
  | some j =>
    have val := ((law j).mp (List.find?_some e)).1
    exact congrArg some (ok.2 j (val.trans ok.1.symm))

theorem byTagNatural (k : Nat) : Natural (byTag pool k) := by
  intro s rev h
  apply Option.ext
  intro i
  rw [tagIff pool all,Option.map_eq_some_iff]
  constructor
  · rintro ⟨e,u⟩
    refine ⟨s i,(tagIff pool all ..).mpr ⟨e,fun j eq => ?_⟩,rev _⟩
    have y := u (s j) (by simpa only [rev] using eq)
    exact (rev j).symm.trans (congrArg s y)
  rintro ⟨j,t,rfl⟩
  obtain ⟨e,u⟩ := (tagIff pool all ..).mp t
  refine ⟨by rw [rev,e],fun a v => ?_⟩
  simp only [rev] at v
  exact (rev a).symm.trans (congrArg s (u _ v))

/-- An individually accessible line need not require a complete order.
The witness comes from a single uniform family indexed by observable tags. -/
theorem oneIff (h : I → Nat) (i : I) :
    (∃ pick, Natural pick ∧ pick h = some i) ↔ Unique h i := by
  constructor
  · rintro ⟨pick,law,hit⟩
    exact selected law h i hit
  intro u
  exact ⟨_,byTagNatural pool all (h i),(tagIff pool all _ _ _).mpr ⟨rfl,u⟩⟩

theorem totalIff (h : I → Nat) :
    (publish pool h).isSome = true ↔ ∀ i, ∃ pick, Natural pick ∧ pick h = some i := by
  rw [publishes pool all]
  exact ⟨fun d i => (oneIff pool all h i).mpr (d i),fun g i => (oneIff pool all h i).mp (g i)⟩

theorem totalHistory [DecidableEq X] [DecidableEq B]
    (states : List X) (full : ∀ x, x ∈ states) (T : X → X) (x : X) (read : I → X → B) :
    (publish pool (atTime (fun i => see T x (read i)) states.length)).isSome = true ↔
      ∀ i j, Same (see T x (read j)) (see T x (read i)) → j = i := by
  rw [publishes pool all]
  exact ⟨fun d i j t => d i j ((horizon states full T x _ _).mpr t),
    fun d i j t => d i j ((horizon states full T x _ _).mp t)⟩

#print axioms noCreation
#print axioms totalIff
#print axioms totalHistory
end OperationalNetwork.Actica.Temporal

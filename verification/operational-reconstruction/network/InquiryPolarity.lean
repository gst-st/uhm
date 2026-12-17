import InquiryIsotropy
import InquiryPort
import InquiryRoutes
set_option autoImplicit false

/-! A common word of symmetric conservative contacts and passive
permutations commutes with global bit complementation. A fixed output
position on two complementary pairs therefore cannot report parity. -/
namespace OperationalNetwork.Inquiry.Polarity
open Branching

abbrev Field (V : Type) := V → Bool
variable {V A : Type} {n : Nat} {F : Field V → Field V}

def complement (x : Field V) : Field V := fun i => !x i
def SelfDual (F : Field V → Field V) := ∀ x, F (complement x) = complement (F x)

theorem symmetric {f : State n → State n} (iso : Isotropic f) (mass : Conserves f) :
    SelfDual f := by
  rcases isotropy iso mass with rfl|rfl
  · exact fun _ => rfl
  intro x
  change middle (invert x) = invert (middle x)
  have bal := weight_invert x
  have same : 2 * weight (invert x) = n ↔ 2 * weight x = n := by
    constructor <;> intro h <;> omega
  simp only [middle,same]
  split <;> rfl

/-- Every placement uses a fixed set of positions and the same local
law in all surrounding states. Positions outside it retain their bits. -/
inductive Letter : (Field V → Field V) → Prop
  | passive (p : V → V) (perm : Permutes p) : Letter (fun x => x ∘ p)
  | contact {m : Nat} {G : Field V → Field V}
      (site : Fin m → V) (distinct : Function.Injective site)
      (f : State m → State m) (iso : Isotropic f) (mass : Conserves f)
      (inside : ∀ x, G x ∘ site = f (x ∘ site))
      (outside : ∀ x i, (∀ j, site j ≠ i) → G x i = x i) : Letter G

theorem Letter.dual [DecidableEq V] (h : Letter F) : SelfDual F := by
  cases h with
  | passive => exact fun _ => rfl
  | @contact m _ site _ f iso mass inside outside =>
    intro x
    funext i
    by_cases mem : i ∈ (List.finRange m).map site
    · obtain ⟨j,_,rfl⟩ := List.mem_map.mp mem
      have eq : F (complement x) ∘ site = complement (F x ∘ site) := by
        rw [inside,inside]
        exact symmetric iso mass (x ∘ site)
      exact congrFun eq j
    have away : ∀ j, site j ≠ i := fun j eq =>
      mem (List.mem_map.mpr ⟨j,List.mem_finRange _,eq⟩)
    rw [outside _ _ away]
    exact congrArg Bool.not (outside x i away).symm

theorem word [DecidableEq V] {act : A → Field V → Field V} {w : List A}
    (ok : ∀ a ∈ w, Letter (act a)) : SelfDual (Routes.run act w) := by
  induction w with
  | nil => exact fun _ => rfl
  | cons a w ih =>
    intro x
    have head := (ok a List.mem_cons_self).dual
    have tail := ih (fun b hb => ok b (List.mem_cons_of_mem _ hb))
    rw [Routes.run,Routes.run,head,tail]

/-- The only two-variable Boolean functions respecting simultaneous
complementation are a projection or a complemented projection. -/
theorem projections (g : Bool → Bool → Bool)
    (dual : ∀ x y, g (!x) (!y) = !g x y) :
    ∃ r : Bool, (∀ x y, g x y = (x ^^ r)) ∨ (∀ x y, g x y = (y ^^ r)) := by
  have a : g true true = !g false false := dual false false
  have b : g true false = !g false true := dual false true
  refine ⟨g false false,?_⟩
  by_cases same : g false true = g false false
  · left
    intro x y
    cases x <;> cases y <;> simp [a,b,same]
  right
  have diff := Bool.eq_not_of_ne same
  intro x y
  cases x <;> cases y <;> simp [a,b,diff]

/-- Only the two experiments 00 and 11 are needed. The other output
positions can contain arbitrary data. -/
theorem SelfDual.no_xor (h : SelfDual F) {prepare : Bool → Bool → Field V}
    (opposite : prepare true true = complement (prepare false false)) (i : V) :
    ¬ ∀ x y, F (prepare x y) i = (x ^^ y) := by
  intro works
  have eq := works true true
  rw [opposite,h,complement,works] at eq
  exact Bool.false_ne_true eq.symm

def encode (x y : Bool) : Field (Fin 4) := Port.toState (x,!x,y,!y)

theorem encode_flip (x y : Bool) : encode (!x) (!y) = complement (encode x y) :=
  Port.flip_state (x,!x,y,!y)

variable {act : A → Field (Fin 4) → Field (Fin 4)} {w : List A}

theorem four_outputs (ok : ∀ a ∈ w, Letter (act a)) (i : Fin 4) :
    ∃ r : Bool, (∀ x y, Routes.run act w (encode x y) i = (x ^^ r)) ∨
      (∀ x y, Routes.run act w (encode x y) i = (y ^^ r)) := by
  apply projections (fun x y => Routes.run act w (encode x y) i)
  intro x y
  rw [encode_flip,word ok]
  rfl

theorem four_at (ok : ∀ a ∈ w, Letter (act a)) (i : Fin 4) :
    ¬ ∀ x y, Routes.run act w (encode x y) i = (x ^^ y) :=
  (word ok).no_xor (prepare := encode) (encode_flip false false) i

theorem four (ok : ∀ a ∈ w, Letter (act a)) :
    ¬ ∀ x y, Routes.run act w (encode x y) = encode (x ^^ y) x := by
  intro works
  exact four_at ok 0 fun x y => congrFun (works x y) 0

/-! On a larger finite field, producing parity requires an input
position that does not reverse between the two experiments. -/

private theorem fit {xs ys : List V} (h : xs.Nodup) (sub : xs ⊆ ys) :
    xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp h
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    have rest : xs ⊆ l ++ r := by
      intro i hi
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem _ hi)) with a|b
      · exact .inl a
      exact .inr ((List.mem_cons.mp b).resolve_left (fun eq => miss (eq ▸ hi)))
    have le := ih tail rest
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

theorem extra {f : Field (Fin n) → Field (Fin n)} (dual : SelfDual f)
    {prepare : Bool → Bool → Field (Fin n)} {i : Fin n}
    (parity : ∀ x y, f (prepare x y) i = (x ^^ y)) :
    ∃ j, prepare true true j = prepare false false j := by
  let test := fun j => decide (prepare true true j = prepare false false j)
  by_cases found : (List.finRange n).any test = true
  · obtain ⟨j,_,hit⟩ := List.any_eq_true.mp found
    exact ⟨j,of_decide_eq_true hit⟩
  have opposite : prepare true true = complement (prepare false false) := by
    funext j
    exact Bool.eq_not_of_ne fun eq =>
      found (List.any_eq_true.mpr ⟨j,List.mem_finRange _,decide_eq_true eq⟩)
  exact False.elim (dual.no_xor opposite i parity)

/-- Other positions may be initialized arbitrarily. Four distinct
positions carrying the input pairs leave a fifth position necessary
even if just one output bit is required and all other bits are discarded. -/
theorem five {op : A → Field (Fin n) → Field (Fin n)}
    (ok : ∀ a ∈ w, Letter (op a)) {prepare : Bool → Bool → Field (Fin n)}
    (site : Fin 4 → Fin n) (distinct : Function.Injective site)
    (rails : ∀ x y, prepare x y ∘ site = encode x y)
    (i : Fin n) (parity : ∀ x y, Routes.run op w (prepare x y) i = (x ^^ y)) :
    5 ≤ n := by
  obtain ⟨j,same⟩ := extra (word ok) parity
  have free : j ∉ (List.finRange 4).map site := by
    intro mem
    obtain ⟨k,_,rfl⟩ := List.mem_map.mp mem
    have eq : prepare true true ∘ site = complement (prepare false false ∘ site) := by
      rw [rails,rails]
      exact encode_flip false false
    exact (Bool.not_eq_self _).mp ((congrFun eq k).symm.trans same)
  have nd : ((List.finRange 4).map site).Nodup :=
    List.pairwise_map.mpr (List.Pairwise.imp (fun ne eq => ne (distinct eq)) (List.nodup_finRange _))
  have within : j :: (List.finRange 4).map site ⊆ List.finRange n := fun _ _ => List.mem_finRange _
  simpa only [List.length_cons,List.length_map,List.length_finRange] using
    fit (List.nodup_cons.mpr ⟨free,nd⟩) within

#print axioms symmetric
#print axioms Letter.dual
#print axioms word
#print axioms projections
#print axioms SelfDual.no_xor
#print axioms encode_flip
#print axioms four_outputs
#print axioms four_at
#print axioms four
#print axioms fit
#print axioms extra
#print axioms five
end OperationalNetwork.Inquiry.Polarity

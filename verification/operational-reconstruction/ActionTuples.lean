import ActionFormula
set_option autoImplicit false
namespace UHM.ActionTuples
open UHM.FreeLayer UHM.FreeLayer.Layer UHM.LayerEmbedding UHM.EndogenousActions
open UHM.ActionFormula

/-! Eliminate any finite tuple of existential inputs. At each step the
old alternatives are tried by substitution. The entire complement has
one symbolic representative over the CURRENT table. A later input may
use a value constructed using earlier ones, or require a further layer. -/

def Slots : Nat → Type
  | 0 => Empty
  | n+1 => Option (Slots n)

variable {X Y Z V : Type}

def bind (z : Y) (v : V → Y) : Option V → Y
  | none => z
  | some i => v i

def put (j : X → Y) (a : Y) : Expr X (Option V) → Expr Y V
  | .known x => .known (j x)
  | .unknown none => .known a
  | .unknown (some i) => .unknown i
  | .act t u => .act (put j a t) (put j a u)

def pin (j : X → Y) (a : Y) : Formula X (Option V) → Formula Y V
  | .eq p q => .eq (put j a p) (put j a q)
  | .neg p => .neg (pin j a p)
  | .both p q => .both (pin j a p) (pin j a q)

theorem putSpec (j : X → Y) (a : Y) (e : Y → Z) (q : Z → Z → Z) (v : V → Z)
    (t : Expr X (Option V)) :
    run q e v (put j a t) = run q (e ∘ j) (bind (e a) v) t := by
  induction t with
  | known => rfl
  | unknown i => cases i <;> rfl
  | act _ _ l r => rw [put,run,run,l,r]

theorem pinSpec [DecidableEq Z] (j : X → Y) (a : Y) (e : Y → Z) (q : Z → Z → Z) (v : V → Z)
    (f : Formula X (Option V)) :
    check q e v (pin j a f) = check q (e ∘ j) (bind (e a) v) f := by
  induction f with
  | eq => rw [pin,check,check,putSpec,putSpec]
  | neg _ h => rw [pin,check,check,h]
  | both _ _ l r => rw [pin,check,check,l,r]

/-- The bound here is the size of the ambient table. It never limits
the number of steps in an action expression. -/
def solve (total : Nat) : (n : Nat) → {A : Type} → [DecidableEq A] →
    Census A → (A → A → A) → Formula A (Slots n) → Bool
  | 0, _, _, _, m, f => check m id (fun i => Empty.elim i) f
  | n+1, _, _, c, m, f =>
    (c.states.any fun x => solve total n c m (pin id x f)) ||
    (decide (c.states.length < total) &&
      solve total n (census c) (mul m) (pin old tip f))

variable [DecidableEq Y] {q : Y → Y → Y} (d : Census Y) (law : Laws q)

include law in
theorem exactTest (n : Nat) :
    ∀ {A : Type} [DecidableEq A] (c : Census A) {m : A → A → A} {e : A → Y},
    Embeds m q e → ∀ f : Formula A (Slots n),
    solve d.states.length n c m f = true ↔ ∃ v, check q e v f = true := by
  induction n with
  | zero =>
    intro A _ c m e inc f
    let z : Slots 0 → A := fun i => Empty.elim i
    change check m id z f = true ↔ _
    rw [preserve inc]
    constructor
    · exact fun h => ⟨_,h⟩
    rintro ⟨v,h⟩
    have eq : v = e ∘ z := funext (fun i => Empty.elim i)
    exact eq ▸ h
  | succ n ih =>
    intro A _ c m e inc f
    change ((c.states.any fun x => solve d.states.length n c m (pin id x f)) ||
      (decide (c.states.length < d.states.length) &&
        solve d.states.length n (census c) (mul m) (pin old tip f))) = true ↔ _
    rw [Bool.or_eq_true,List.any_eq_true,Bool.and_eq_true,decide_eq_true_iff]
    constructor
    · rintro (⟨a,_,answer⟩|⟨larger,answer⟩)
      · obtain ⟨v,ok⟩ := (ih c inc (pin id a f)).mp answer
        exact ⟨bind (e a) v,(pinSpec id a e q v f).symm.trans ok⟩
      obtain ⟨z,out⟩ := (room c d inc).mpr larger
      have extend := universal d law inc out
      obtain ⟨v,ok⟩ := (ih (census c) extend (pin old tip f)).mp answer
      exact ⟨bind z v,(pinSpec old tip (interpret e q z) q v f).symm.trans ok⟩
    rintro ⟨v,ok⟩
    change Option (Slots n) → Y at v
    let rest (i : Slots n) := v (some i)
    have good : check q e (bind (v none) rest) f = true := by
      have eq : bind (v none) rest = v := funext (fun i => by cases i <;> rfl)
      rwa [eq]
    by_cases inside : v none ∈ c.states.map e
    · obtain ⟨a,ha,eq⟩ := List.mem_map.mp inside
      left
      refine ⟨a,ha,(ih c inc (pin id a f)).mpr ⟨rest,?_⟩⟩
      apply (pinSpec id a e q rest f).trans
      rw [eq]
      exact good
    have fresh : Extra e (v none) :=
      fun x eq => inside (List.mem_map.mpr ⟨x,c.all x,eq.symm⟩)
    refine .inr ⟨(room c d inc).mp ⟨_,fresh⟩,
      (ih (census c) (universal d law inc fresh) (pin old tip f)).mpr ⟨rest,?_⟩⟩
    exact (pinSpec old tip (interpret e q (v none)) q rest f).trans good
omit [DecidableEq Y] in
theorem branches (total n : Nat) [DecidableEq X] (c : Census X) (m : X → X → X)
    (f : Formula X (Slots (n+1))) :
    solve total (n+1) c m f = true ↔
      (∃ x, solve total n c m (pin id x f) = true) ∨
        (c.states.length < total ∧ solve total n (census c) (mul m) (pin old tip f) = true) := by
  change ((c.states.any fun x => solve total n c m (pin id x f)) ||
      (decide (c.states.length < total) &&
        solve total n (census c) (mul m) (pin old tip f))) = true ↔ _
  rw [Bool.or_eq_true,List.any_eq_true,Bool.and_eq_true,decide_eq_true_iff]
  exact or_congr ⟨fun ⟨x,_,ans⟩ => ⟨x,ans⟩,fun ⟨x,ans⟩ => ⟨x,c.all x,ans⟩⟩ Iff.rfl

theorem monotone {a b : Nat} (le : a ≤ b) (n : Nat) :
    ∀ {A : Type} [DecidableEq A] (c : Census A) (m : A → A → A)
      (f : Formula A (Slots n)), solve a n c m f = true → solve b n c m f = true := by
  induction n with
  | zero => exact fun _ _ _ h => h
  | succ n ih =>
    intro A _ c m f
    rw [branches,branches]
    rintro (⟨x,yes⟩|⟨gt,yes⟩)
    · exact .inl ⟨x,ih _ _ _ yes⟩
    exact .inr ⟨Nat.lt_of_lt_of_le gt le,ih _ _ _ yes⟩

def capacity (s : Nat) : Nat → Nat
  | 0 => s
  | k+1 => capacity (2*s+1) k

theorem count (s k : Nat) : capacity s k + 1 = (s+1) * 2^k := by
  induction k generalizing s with
  | zero => simp [capacity]
  | succ k ih =>
    rw [capacity,ih,show 2*s+1+1 = (s+1)*2 by omega,Nat.mul_assoc,
        Nat.mul_comm 2,Nat.pow_succ]

theorem lower (s k : Nat) : s ≤ capacity s k := by
  induction k generalizing s with
  | zero => exact Nat.le_refl _
  | succ k ih => exact Nat.le_trans (show s ≤ 2*s+1 by omega) (ih _)

include law in
/-- Every realizable finite request is realized at one of the first n
extensions, never exceeding the size of its actual witness sector. -/
theorem bounded (n : Nat) :
    ∀ {A : Type} [DecidableEq A] (c : Census A) {m : A → A → A} {e : A → Y},
    Embeds m q e → ∀ f : Formula A (Slots n), solve d.states.length n c m f = true →
    ∃ k, k ≤ n ∧ capacity c.states.length k ≤ d.states.length ∧
      solve (capacity c.states.length k) n c m f = true := by
  induction n with
  | zero =>
    intro A _ c m e keep f answer
    have nd : (c.states.map e).Nodup :=
      List.pairwise_map.mpr (c.once.imp fun {a b} diff eq => diff (keep.inj a b eq))
    have bound := OperationalNetwork.ChangeSpectrum.Gap.subsetLength nd
      (show c.states.map e ⊆ d.states from fun {_} _ => d.all _)
    rw [List.length_map] at bound
    exact ⟨0,Nat.le_refl _,bound,answer⟩
  | succ n ih =>
    intro A _ c m e keep f answer
    rcases (branches _ _ _ _ _).mp answer with ⟨x,ok⟩|⟨gt,ok⟩
    · obtain ⟨k,h,le,ans⟩ := ih c keep _ ok
      exact ⟨k,Nat.le_succ_of_le h,le,(branches _ _ _ _ _).mpr (.inl ⟨x,ans⟩)⟩
    obtain ⟨z,out⟩ := (room c d keep).mpr gt
    obtain ⟨k,h,le,ans⟩ := ih (census c) (universal d law keep out) _ ok
    rw [size c] at le ans
    have high : c.states.length < capacity c.states.length (k+1) :=
      Nat.lt_of_lt_of_le (show c.states.length < 2*c.states.length+1 by omega) (lower _ _)
    exact ⟨k+1,Nat.succ_le_succ h,le,(branches _ _ _ _ _).mpr (.inr ⟨high,ans⟩)⟩

open Lean Elab Command in
run_cmd
  for decl in [``putSpec, ``pinSpec, ``exactTest, ``branches, ``monotone, ``count, ``bounded] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms putSpec
#print axioms pinSpec
#print axioms exactTest
#print axioms branches
#print axioms monotone
#print axioms count
#print axioms bounded
end UHM.ActionTuples

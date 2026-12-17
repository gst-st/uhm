import ActionTuples
set_option autoImplicit false
namespace UHM.AdmissionThreshold
open UHM.ActionFormula UHM.ActionTuples UHM.FreeLayer UHM.LayerEmbedding UHM.EndogenousActions
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaRealization (table realized)
open UHM.ActicaCountermodels (source)
open UHM.DemandModels (enrich enrichPreserves levels)

/-! Minimal extra rank, computed without a target size. No solution means
failure throughout the indicated class of finite extensions. -/

def earliest (p : Nat → Bool) : Nat → Option Nat
  | 0 => if p 0 then some 0 else none
  | n+1 => match earliest p n with
    | some k => some k
    | none => if p (n+1) then some (n+1) else none

theorem leastSpec (p : Nat → Bool) (n : Nat) :
    match earliest p n with
    | none => ∀ i, i ≤ n → p i ≠ true
    | some k => k ≤ n ∧ p k = true ∧ ∀ i, i ≤ n → p i = true → k ≤ i := by
  induction n with
  | zero =>
    by_cases ok : p 0 = true
    · simp [earliest,ok]
    rw [earliest,ite_eq_right ok]
    intro i low
    rwa [Nat.eq_zero_of_le_zero low]
  | succ n ih =>
    rw [earliest]
    cases e : earliest p n with
    | some k =>
      rw [e] at ih
      exact ⟨Nat.le_succ_of_le ih.1,ih.2.1,fun i low yes => by
        by_cases le : i ≤ n
        · exact ih.2.2 i le yes
        have kn := ih.1
        omega⟩
    | none =>
      rw [e] at ih
      by_cases ok : p (n+1) = true
      · simp only [ok,ite_true]
        exact ⟨Nat.le_refl _,trivial,fun i _ yes => Nat.lt_of_not_le fun low => ih i low yes⟩
      simp only [ite_eq_right ok]
      intro i low
      by_cases le : i ≤ n
      · exact ih i le
      rwa [show i = n+1 by omega]

theorem capMono {a b : Nat} (s : Nat) (le : a ≤ b) :
    capacity s a ≤ capacity s b := by
  have step := Nat.mul_le_mul_left (s+1) (Nat.pow_le_pow_right (by decide : 0 < 2) le)
  rw [← count,← count] at step
  exact Nat.le_of_succ_le_succ step

variable {X Y : Type} [DecidableEq X] [DecidableEq Y] {m : X → X → X} {q : Y → Y → Y}
    {e : X → Y} (c : Census X) (d : Census Y) {n : Nat}

def need (c : Census X) (m : X → X → X) {n : Nat} (f : Formula X (Slots n)) :=
  earliest (fun k => solve (capacity c.states.length k) n c m f) n

theorem atSize (law : Laws q) (inc : Embeds m q e) (f : Formula X (Slots n)) :
    (∃ v, check q e v f = true) ↔
      ∃ k, need c m f = some k ∧ capacity c.states.length k ≤ d.states.length := by
  let p (k : Nat) := solve (capacity c.states.length k) n c m f
  have spec := leastSpec p n
  rw [← exactTest d law n c inc]
  constructor
  · intro yes
    obtain ⟨i,le,room,ok⟩ := bounded d law n c inc f yes
    cases h : earliest p n with
    | none => rw [h] at spec; exact False.elim (spec i le ok)
    | some k =>
      rw [h] at spec
      exact ⟨k,h,Nat.le_trans (capMono _ (spec.2.2 i le ok)) room⟩
  rintro ⟨k,h,le⟩
  change earliest p n = some k at h
  rw [h] at spec
  exact monotone le n c m f spec.2.1

/-- Construct a sector of each predicted size. No embedding theorem for
vector spaces or preferred family of coordinate models is used. -/
theorem tower (k : Nat) :
    ∀ {A : Type} [DecidableEq A] (b : Census A) {op : A → A → A}, Laws op →
      ∃ (Z : Type) (_ : DecidableEq Z) (t : Census Z) (r : Z → Z → Z) (j : A → Z),
        Laws r ∧ Embeds op r j ∧ t.states.length = capacity b.states.length k := by
  induction k with
  | zero =>
    intro A inst b op law
    exact ⟨A,inst,b,op,id,law,here,rfl⟩
  | succ k ih =>
    intro A _ b op law
    obtain ⟨Z,inst,t,r,j,frame,keep,sizeZ⟩ := ih (census b) (larger b law)
    rw [size] at sizeZ
    refine ⟨Z,inst,t,r,j ∘ Layer.old,frame,⟨?_,?_⟩,sizeZ⟩
    · exact fun a b h => Layer.old.inj (keep.inj _ _ h)
    · exact fun a b => keep.op (Layer.old a) (Layer.old b)

def RealizedAt (c : Census X) (m : X → X → X) (f : Formula X (Slots n)) (k : Nat) :=
  ∃ (Z : Type) (dec : DecidableEq Z) (t : Census Z) (r : Z → Z → Z) (j : X → Z),
    Laws r ∧ Embeds m r j ∧ t.states.length = capacity c.states.length k ∧
    ∃ v, @check X Z (Slots n) dec r j v f = true

theorem sharp (law : Laws m) (f : Formula X (Slots n)) (k : Nat) :
    RealizedAt c m f k ↔ ∃ i, need c m f = some i ∧ i ≤ k := by
  constructor
  · rintro ⟨Z,dec,t,r,j,frame,keep,len,yes⟩
    letI := dec
    obtain ⟨i,ans,le⟩ := (atSize c t frame keep f).mp yes
    rw [len] at le
    refine ⟨i,ans,?_⟩
    by_cases cmp : i ≤ k
    · exact cmp
    have low := capMono c.states.length (show k+1 ≤ i by omega)
    have strict : capacity c.states.length k < capacity c.states.length (k+1) := by
      have a := ActionTuples.count c.states.length k
      have b := ActionTuples.count c.states.length (k+1)
      rw [Nat.pow_succ,← Nat.mul_assoc,← a] at b
      omega
    omega
  rintro ⟨i,ans,le⟩
  obtain ⟨Z,dec,t,r,j,frame,keep,len⟩ := tower k c law
  letI := dec
  refine ⟨Z,dec,t,r,j,frame,keep,len,(atSize c t frame keep f).mpr ⟨i,ans,?_⟩⟩
  rw [len]
  exact capMono _ le

/-! One A-9 witness is a tuple acting pointwise. Its components supply
a single simultaneous assignment even when several occurrences of the
same unknown are tested. The product need not itself satisfy Laws. -/
def team (q : Y → Y → Y) (n : Nat) (u x : Slots n → Y) : Slots n → Y :=
  fun i => q (u i) (x i)

def outcome (q : Y → Y → Y) (e : X → Y) (n : Nat)
    (a : Nat × Option (Slots n → Y)) (f : Formula X (Slots n)) :=
  ∃ v, a = (0,some v) ∧ check q e v f = true

theorem allPolicies (law : Laws q) (inc : Embeds m q e)
    (policy : Formula X (Slots n) → Prop) :
    SatAll13Act (enrich (source (table (team q n))) policy (outcome q e n)) ↔
      ∀ f, policy f → solve d.states.length n c m f = true := by
  constructor
  · rintro ⟨_,_,_,_,_,_,_,_,_,rich,_⟩ f ok
    obtain ⟨_,v,_,ans⟩ := rich (.inr f) ok
    exact (exactTest d law n c inc f).mpr ⟨v,ans⟩
  intro valid
  apply enrichPreserves _ _ (realized _).1 (levels _)
  intro f ok
  obtain ⟨v,ans⟩ := (exactTest d law n c inc f).mp (valid f ok)
  exact ⟨_,v,rfl,ans⟩

theorem never (law : Laws m) (f : Formula X (Slots n)) :
    need c m f = none ↔ ∀ k, ¬ RealizedAt c m f k := by
  constructor
  · intro eq k h
    obtain ⟨_,hit,_⟩ := (sharp c law f k).mp h
    rw [eq] at hit
    contradiction
  intro no
  cases h : need c m f with
  | none => rfl
  | some i => exact False.elim (no i ((sharp c law f i).mpr ⟨i,h,Nat.le_refl _⟩))

open Lean Elab Command in
run_cmd
  for decl in [``leastSpec, ``capMono, ``atSize, ``tower, ``sharp, ``allPolicies, ``never] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms leastSpec
#print axioms capMono
#print axioms atSize
#print axioms tower
#print axioms sharp
#print axioms allPolicies
#print axioms never
end UHM.AdmissionThreshold

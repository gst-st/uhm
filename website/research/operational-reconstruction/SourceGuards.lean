import EndogenousActions
import Lean

/-!
Independence of source conditions. All finite computations below are
closed propositions evaluated by the kernel. The five-site example uses
every admissible edge in each of the five selected binary directions.
The nine-site example uses two groups of five vertices, deleting the
last vertex from a decomposition into perfect matchings.
-/
set_option autoImplicit false
namespace UHM.SourceGuards
open UHM.EndogenousActions
open OperationalNetwork.Refusal
open OperationalNetwork.ChangeSpectrum

private theorem countFin (n : Nat) : Count (Fin n) 7 ↔ n = 7 := by
  constructor
  · rintro ⟨l,nd,len,all⟩
    have low := Gap.subsetLength (List.nodup_finRange n)
      (show List.finRange n ⊆ l from fun {_} _ => all _)
    have high := Gap.subsetLength nd
      (show l ⊆ List.finRange n from fun {_} _ => List.mem_finRange _)
    rw [List.length_finRange,len] at low high
    exact Nat.le_antisymm low high
  · rintro rfl
    exact ⟨_,List.nodup_finRange _,List.length_finRange,List.mem_finRange⟩

section Three

/-- Testing only four-step returns misses a change of label on a
two-step return. Each column here still offers every target. -/
def drift (p x : Fin 3) : Fin 3 :=
  if x = 0 then p else if x = 1 then [0,2,1].get p else [1,2,0].get p

theorem driftObserved : ∀ x y, x ≠ y → ∃ a, ¬ (drift a x = x ↔ drift a y = y) := by decide

theorem driftDirect : Direct drift := by unfold Direct; decide

theorem driftFocus : Focus drift := by
  refine ⟨0,1,by decide,⟨1,?_⟩,?_⟩ <;> unfold conflict <;> decide

theorem driftFour {p q s x y z w} (a : Edge drift p x y) (b : Edge drift q y z)
    (c : Edge drift p z w) (d : Edge drift s w x) : q = s := by
  have test : ∀ p q s x, let y := drift p x; let z := drift q y; let w := drift p z
    x ≠ y → y ≠ z → z ≠ w → w ≠ x → drift s w = x → q = s := by decide
  obtain ⟨rfl,a⟩ := a
  obtain ⟨rfl,b⟩ := b
  obtain ⟨rfl,c⟩ := c
  exact test p q s x a b c d.moves d.to

theorem withoutTwo : Direct drift ∧ Focus drift ∧ ¬ Checks drift ∧ ¬ Count (Fin 3) 7 ∧
    (∃ p x, drift p (drift p x) ≠ x) := by
  refine ⟨driftDirect,driftFocus,?_,fun ct => (by decide : 3 ≠ 7) ((countFin _).mp ct),
    0,2,by decide⟩
  intro h
  have a : Edge drift 0 2 1 := ⟨rfl,by decide⟩
  have b : Edge drift 1 1 2 := ⟨rfl,by decide⟩
  exact (by decide : (0 : Fin 3) ≠ 1) (h.two a b)

end Three

section Five
def star (p x : Fin 5) : Fin 5 :=
  if p = 4 then
    if x = 4 then x else if x.val % 2 = 0 then x+1 else x-1
  else if x = 4 then p else if x = p then 4 else x

def direction (p : Fin 5) : BitVec 3 :=
  if p = 4 then 1 else BitVec.ofNat 3 (4+p.val)

def point (x : Fin 5) := BitVec.ofNat 3 x.val

/-- An edge is admitted exactly when translation by the prescribed
direction stays in the five-site support. In particular no successful
translation has been turned into a refusal. -/
theorem maximal : ∀ p x y : Fin 5,
    (star p x = y ∧ x ≠ y) ↔ direction p = point x ^^^ point y := by decide

theorem faithful : ∀ p q, direction p = direction q → p = q := by decide

private theorem delta {p x y} (h : Edge star p x y) :
    direction p = point x ^^^ point y := (maximal p x y).mp ⟨h.to,h.moves⟩

theorem starChecks : Checks star := by
  constructor
  · intro p q x y a b
    exact faithful p q ((delta a).trans ((BitVec.xor_comm _ _).trans (delta b).symm))
  · intro p q s x y z w a b c d
    have opp : point x ^^^ point y = point z ^^^ point w := (delta a).symm.trans (delta c)
    have close : point x ^^^ (point y ^^^ point z) = point w := by
      rw [← BitVec.xor_assoc,opp,BitVec.xor_comm,← BitVec.xor_assoc,BitVec.xor_self,
        BitVec.zero_xor]
    apply faithful
    rw [delta b,delta d,← close,BitVec.xor_comm _ (point x),← BitVec.xor_assoc,
      BitVec.xor_self,BitVec.zero_xor]

/-- Every pair is connected by one or two successful steps, despite
the absence of a command for some single edges. -/
theorem starConnected (x y : Fin 5) (ne : x ≠ y) :
    (∃ p, Edge star p x y) ∨ ∃ p q z, Edge star p x z ∧ Edge star q z y := by
  have out (a : Fin 5) (h : a ≠ 4) : Edge star a 4 a := ⟨by simp [star,h],h.symm⟩
  have back (a : Fin 5) (h : a ≠ 4) : Edge star a a 4 := ⟨by simp [star,h],h⟩
  by_cases left : x = 4
  · subst x
    exact .inl ⟨_,out y ne.symm⟩
  by_cases right : y = 4
  · subst y
    exact .inl ⟨_,back x ne⟩
  exact .inr ⟨_,_,_,back x left,out y right⟩

theorem starFocus : Focus star := by
  refine ⟨0,1,by decide,⟨2,?_⟩,?_⟩ <;> unfold conflict <;> decide

theorem starObserved : ∀ x y, x ≠ y → ∃ a, ¬ (star a x = x ↔ star a y = y) := by decide

theorem starNotDirect : ¬ Direct star := by
  intro h
  obtain ⟨a,e⟩ := h 0 2 (by decide)
  exact (show ∀ p, star p 0 ≠ 2 by decide) a e

theorem withoutDirect :
    Checks star ∧ Active star ∧ Focus star ∧ (∀ p x, star p (star p x) = x) ∧
    ¬ Direct star ∧ ¬ Count (Fin 5) 7 ∧
    (∃ p x y, x ≠ y ∧ star p x = x ∧ star p y = y) :=
  ⟨starChecks, activeOfFocus starFocus, starFocus, by decide, starNotDirect,
    fun h => (by decide : 5 ≠ 7) ((countFin _).mp h), 0,1,2,by decide,rfl,rfl⟩

end Five

section Nine

private def flip (i : Nat) := if i = 0 then 1 else if i = 1 then 0 else i

/-- The first five colours reflect within the two pentagons and pair
their centres. The second pentagon is reindexed by (0 1). Four further
colours give the nonzero cyclic shifts across pentagons. -/
def partner (p x : Nat) :=
  if p < 5 then
    if x % 5 = p then (x + 5) % 10
    else if x < 5 then (2*p + 5 - x) % 5
    else 5 + flip ((2*flip p + 5 - flip (x % 5)) % 5)
  else if x < 5 then 5 + (x + p - 4) % 5
  else (x + 4 - p) % 5

/-- Only the edge to the deleted vertex becomes a refusal. -/
def double (p x : Fin 9) : Fin 9 :=
  let y := partner p.val x.val
  if y = 9 then x else Fin.ofNat 9 y

theorem validPartners : ∀ (p : Fin 9) (x : Fin 10),
    partner p.val x.val < 10 ∧ partner p.val x.val ≠ x.val ∧
    partner p.val (partner p.val x.val) = x.val := by decide

theorem oneRefusal : ∀ p, ∃ x, ∀ y, double p y = y ↔ y = x := by decide

theorem doubleObserved :
    ∀ x y, x ≠ y → ∃ a, ¬ (double a x = x ↔ double a y = y) := by decide

theorem doubleUndo : ∀ p x, double p (double p x) = x := by decide
theorem doubleUnique : ∀ p q x, double p x = double q x → p = q := by decide

theorem doubleDirect : Direct double := by
  let c : Census (Fin 9) := ⟨List.finRange 9, List.nodup_finRange _, List.mem_finRange⟩
  exact fun x y _ => onto c (fun a => double a x) (fun p q => doubleUnique p q x) y

theorem doubleTwo {p q x y} (a : Edge double p x y) (b : Edge double q y x) : p = q :=
  doubleUnique p q x (a.to.trans (by rw [← b.to,doubleUndo]))

theorem doubleFocus : Focus double := by
  refine ⟨0,8,by decide,⟨2,?_⟩,?_⟩ <;> unfold conflict <;> decide

/-- The legal loop 8 → 4 → 7 → 3 → 8 uses colours 8,7,8,3. -/
theorem doubleLoop :
    Edge double 8 8 4 ∧ Edge double 7 4 7 ∧ Edge double 8 7 3 ∧ Edge double 3 3 8 :=
  ⟨⟨rfl,by decide⟩,⟨rfl,by decide⟩,⟨rfl,by decide⟩,⟨rfl,by decide⟩⟩

theorem withoutFour :
    Direct double ∧ Active double ∧ Focus double ∧
    (∀ {p q x y}, Edge double p x y → Edge double q y x → p = q) ∧
    ¬ Checks double ∧ ¬ Count (Fin 9) 7 := by
  refine ⟨doubleDirect,activeOfFocus doubleFocus,doubleFocus,fun a b => doubleTwo a b,
    ?_,fun h => (by decide : 9 ≠ 7) ((countFin _).mp h)⟩
  intro checks
  obtain ⟨a,b,c,d⟩ := doubleLoop
  exact (by decide : (7 : Fin 9) ≠ 3) (checks.four a b c d)

end Nine

open Lean Elab Command in
run_cmd
  for decl in [``driftObserved, ``driftDirect, ``driftFocus, ``driftFour, ``withoutTwo,
      ``maximal, ``faithful, ``starChecks, ``starConnected, ``starFocus,
      ``starObserved, ``starNotDirect, ``withoutDirect, ``doubleUndo, ``doubleUnique, ``doubleDirect,
      ``validPartners, ``oneRefusal, ``doubleObserved, ``doubleTwo, ``doubleFocus, ``doubleLoop, ``withoutFour] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms maximal
#print axioms starConnected
#print axioms withoutDirect
#print axioms doubleUndo
#print axioms doubleLoop
#print axioms withoutFour

end UHM.SourceGuards

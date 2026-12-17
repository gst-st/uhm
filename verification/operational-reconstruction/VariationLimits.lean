import OrderWitness
set_option autoImplicit false

/-! Every pair can exhibit both order verdicts, even in arbitrarily
large sectors. Tests built only out of the old objects and predicates
remain valid after enlarging the repertoire. -/
namespace UHM.VariationLimits
open OperationalNetwork.Refusal (Count Pair Risk broken)
open OperationalNetwork.ChangeSpectrum
open UHM.EndogenousActions UHM.EndogenousExamples UHM.ActicaSelection
open UHM.ActionAtoms
open UHM.ContrastSelection (Resolves)
open UHM.ActicaRealization (table)
open UHM.ActicaCountermodels (source)
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation

variable {X : Type} [DecidableEq X] {m : X → X → X}

/-- In an active sector, once there are more than three positions
the ability to see both verdicts per pair has no additional content. -/
theorem variation (c : Census X) (d : Direct m) (h : Checks m) (a : Active m)
    {n : Nat} (ct : Count X n) {p q : X} (ne : p ≠ q) :
    ((∃ x, conflict m p q x) ∧ ∃ y, ¬ conflict m p q y) ↔ 3 < n := by
  let C := exchange c d h a
  have pair : Pair (C p) (C q) := pairs c d h a p q ne
  obtain ⟨l,nd,len,all⟩ := ct
  constructor
  · rintro ⟨_,y,agree⟩
    have safe : ¬ Risk (C p) (C q) y :=
      fun r => agree ((DefectSelection.defect pair y).mpr r)
    have bound := Gap.subsetLength (pair.distinct safe)
      (show OperationalNetwork.Refusal.block (C p) (C q) y ⊆ l from fun {_} _ => all _)
    change 7 ≤ l.length at bound
    omega
  · intro large
    refine ⟨⟨_,(DefectSelection.defect pair _).mpr Risk.left⟩,?_⟩
    let D := broken (C p) (C q)
    have hit : l.any (fun x => !D.contains x) = true := by
      apply Decidable.byContradiction
      intro no
      have sub : l ⊆ D := by
        intro x hx
        by_cases e : x ∈ D
        · exact e
        exact False.elim (no (List.any_eq_true.mpr ⟨x,hx,by simp [e]⟩))
      have low := Gap.subsetLength nd sub
      change l.length ≤ 3 at low
      omega
    obtain ⟨z,_,ok⟩ := List.any_eq_true.mp hit
    refine ⟨z,fun disagree => ?_⟩
    have inside : z ∈ D := pair.risk.mp ((DefectSelection.defect pair z).mp disagree)
    simp [inside] at ok

variable {k j : Nat}

abbrev sector (k : Nat) := embed (@step k) separated

theorem both (width : 2 ≤ k) {p q : Point k} (ne : p ≠ q) :
    ((∃ x, Disagree (sector k) p q x) ∧ ∃ y, ¬ Disagree (sector k) p q y) ↔ 3 ≤ k := by
  simp only [orderTest]
  have ct := (size k (2^k-1)).mpr rfl
  change ((∃ x, conflict step p q x) ∧ ∃ y, ¬ conflict step p q y) ↔ 3 ≤ k
  rw [variation (census k) (EndogenousExamples.direct k) (checks k) (EndogenousExamples.active width) ct ne]
  constructor
  · intro hi
    by_cases b : 3 ≤ k
    · exact b
    have e : k = 2 := by omega
    rw [e] at hi
    exact False.elim ((by decide : ¬ 3 < 2^2 - 1) hi)
  · intro b
    have low : 8 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) b
    omega

theorem independence (large : 4 ≤ k) :
    let Q := sector k
    SatAll13Act (source (table (@step k))) ∧ Accessible Q ∧ Requests Q ∧
    Resolves Q.op ∧
    (∀ x y, x ≠ y → ∃ a, ¬ (Q.op a x = x ↔ Q.op a y = y)) ∧
    (∀ p q, p ≠ q → (∃ x, Disagree Q p q x) ∧ ∃ y, ¬ Disagree Q p q y) ∧
    ¬ Atom Q.op ∧ ¬ Overlap Q ∧ ¬ Count (Point k) 7 := by
  have width : 2 ≤ k := by omega
  obtain ⟨sat,conn,req,h,o,_⟩ := family k
  have sep : Resolves (sector k).op :=
    (ContrastSelection.complete (census k) (EndogenousExamples.direct k) (EndogenousExamples.active width)).mpr h
  obtain ⟨first,second⟩ := selection (sector k) sat (census k) conn req sep
  have no : ¬ Overlap (sector k) := fun v => (show k ≠ 3 by omega) (o.mp v)
  have fail : ¬ Atom (sector k).op := fun v => no (first.mp v)
  exact ⟨sat,conn,req,sep,separated,fun _ _ ne => (both width ne).mpr (by omega),
    fail,no,fun ct => fail (second.mpr ct)⟩


/-- Zero-extension of addresses is an embedding of the uncompleted
operation in both argument slots, including the refusal case. -/
def wider (b : k ≤ j) (x : Point k) : Point j :=
  ⟨x.val,Nat.lt_of_lt_of_le x.isLt (Nat.sub_le_sub_right
    (Nat.pow_le_pow_right (by decide : 0 < 2) b) 1)⟩

theorem widerInj (b : k ≤ j) : Function.Injective (wider b) :=
  fun _ _ eq => Fin.ext (congrArg (@Fin.val (2^j-1)) eq)

theorem proper (b : k < j) : ∃ z : Point j, ∀ x : Point k, wider (Nat.le_of_lt b) x ≠ z := by
  have lt : 2^(k+1) ≤ 2^j := Nat.pow_le_pow_right (by decide : 0 < 2) b
  rw [Nat.pow_succ] at lt
  exact ⟨⟨2^k - 1,by have pos : 0 < 2^k := Nat.two_pow_pos _; omega⟩,
    fun x e => (Nat.ne_of_lt x.isLt) (congrArg (@Fin.val (2^j-1)) e)⟩

theorem natural (b : k ≤ j) (p x : Point k) :
    wider b (step p x) = step (wider b p) (wider b x) := by
  by_cases h : p = x
  · rw [(refusal p x).mpr h,(refusal _ _).mpr (congrArg (wider b) h)]
  have ne : wider b p ≠ wider b x := fun e => h (widerInj b e)
  apply EndogenousExamples.injective
  apply BitVec.eq_of_toNat_eq
  change (code (step p x)).toNat = _
  rw [success h,success ne,BitVec.toNat_xor,BitVec.toNat_xor]
  rfl

/-- A genuine proper closed part of the enlarged sector. -/
theorem retained (b : k ≤ j) : Closed (@step j) (fun z => ∃ x, wider b x = z) := by
  rintro p ⟨a,⟨x,rfl⟩,f⟩ y ⟨z,rfl⟩
  rw [(refusal _ _).mp f]
  exact ⟨step x z,natural b x z⟩

abbrev Raw (k : Nat) := Nat × Option (Point k)
abbrev system (k : Nat) :=
  contexts (source (table (@step k))) (probe (@step k))
abbrev Site (k : Nat) := Raw k ⊕ Raw k

def liftRaw (b : k ≤ j) (x : Raw k) : Raw j := (x.1, x.2.map (wider b))

theorem liftInj (b : k ≤ j) : Function.Injective (liftRaw b) := by
  intro x y eq
  exact Prod.ext (congrArg (@Prod.fst Nat (Option (Point j))) eq) (Option.map_injective (widerInj b) (congrArg (@Prod.snd Nat (Option (Point j))) eq))

theorem rawAction (b : k ≤ j) (a x : Raw k) :
    liftRaw b ((source (table (@step k))).act a x) =
      (source (table (@step j))).act (liftRaw b a) (liftRaw b x) := by
  rcases a with ⟨n,_|p⟩
  · rfl
  rcases x with ⟨u,_|y⟩
  · rfl
  exact congrArg (fun z => (u+n,some z)) (natural b p y)

theorem rawWord (b : k ≤ j) (w : List (Site k)) (x : Raw k) :
    liftRaw b (run (system k) w x) =
      run (system j) (w.map (Sum.map (liftRaw b) (liftRaw b))) (liftRaw b x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    rw [run,List.map_cons,run,ih]
    congr 1
    cases a with
    | inl a => exact rawAction b a x
    | inr u => exact rawAction b x u

/-- For any initial object, every old probe and every old finite
continuation, even substituting arbitrary objects into either slot,
all readings are reproduced by the enlarged Actica model. -/
theorem readings (b : k ≤ j) (w : List (Site k)) (x : Raw k) (o : Point k) :
    (system k).read o (run (system k) w x) =
      (system j).read (wider b o)
        (run (system j) (w.map (Sum.map (liftRaw b) (liftRaw b))) (liftRaw b x)) := by
  rw [← rawWord]
  generalize run (system k) w x = y
  apply Bool.eq_iff_iff.mpr
  change decide ((source (table (@step k))).act (0,some o) y = y) = true ↔
    decide ((source (table (@step j))).act (liftRaw b (0,some o)) (liftRaw b y) = liftRaw b y) = true
  rw [decide_eq_true_iff, decide_eq_true_iff, ← rawAction]
  exact ⟨congrArg _, fun e => liftInj b e⟩


/-- Even a judgement on the full old response function (with no word
length bound) cannot certify global minimality across proper extensions.
A complete census or an observation of the new repertoire is additional
information. -/
abbrev Transcript (k : Nat) := List (Site k) → Raw k → Point k → Bool

def record (b : k ≤ j) : Transcript k :=
  fun w x o => (system j).read (wider b o)
    (run (system j) (w.map (Sum.map (liftRaw b) (liftRaw b))) (liftRaw b x))

theorem sameRecord (b : k ≤ j) : record (Nat.le_refl k) = record b := by
  funext w x o
  exact (readings (Nat.le_refl k) w x o).symm.trans (readings b w x o)

theorem exactBranch (k : Nat) : Atom (@step k) ↔ k = 3 := by
  have d := EndogenousExamples.direct k
  have h := checks k
  exact (minimal (census k) d h).trans
    ((seven (census k) d h).symm.trans (focused k))

theorem noClassifier (b : 3 < j) (test : Transcript 3 → Prop) :
    ¬ ((test (record (Nat.le_refl 3)) ↔ Atom (@step 3)) ∧
       (test (record (Nat.le_of_lt b)) ↔ Atom (@step j))) := by
  rintro ⟨small,big⟩
  have yes := small.mpr ((exactBranch 3).mpr rfl)
  rw [sameRecord (Nat.le_of_lt b)] at yes
  exact Nat.ne_of_gt b ((exactBranch j).mp (big.mp yes))

open Lean Elab Command in
run_cmd
  for decl in [``variation, ``both, ``independence, ``widerInj, ``proper,
      ``natural, ``retained, ``liftInj, ``rawAction, ``rawWord, ``readings,
      ``sameRecord, ``exactBranch, ``noClassifier] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms independence
#print axioms noClassifier
end UHM.VariationLimits

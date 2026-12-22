import ActionPolarity
import ReportCode

/-! A physical channel may invert every observation of one line,
including future retries and alternate presentations. The whole table
is offered to the decoder at once, without a query budget. -/
set_option autoImplicit false
namespace UHM.CarrierWidth
open ActionPolarity
variable {k : Nat} {X Y : Type} [DecidableEq X] [DecidableEq Y]
variable (A : Apparatus X k) (B : Apparatus Y k)

abbrev Signs (k : Nat) := BitVec k → BitVec k → Bool

theorem upper (ok : A.Recover) : k ≤ 3 := by
  apply SignObstruction.registerBound (f := fun i x => A.phase (BitVec.ofNat k i) (BitVec.ofNat k x))
  intro i j x hi hj _ ne
  have distinct : BitVec.ofNat k i ≠ BitVec.ofNat k j := by
    intro h
    apply ne
    simpa only [BitVec.toNat_ofNat, Nat.mod_eq_of_lt hi, Nat.mod_eq_of_lt hj] using
      congrArg BitVec.toNat h
  have eq (a b : Nat) : BitVec.ofNat k (a ^^^ b) =
      (BitVec.ofNat k a ^^^ BitVec.ofNat k b) := by
    exact BitVec.ofNat_xor
  simp only [eq]
  exact A.criterion.mp ok _ _ _ distinct

def Proper (i j : BitVec k) := i ≠ 0 ∧ j ≠ 0 ∧ i ≠ j

def Presents (i j x y : BitVec k) : Prop :=
  (x = i ∧ y = j) ∨ (x = j ∧ y = i) ∨
  (x = i ∧ y = i ^^^ j) ∨ (x = i ^^^ j ∧ y = i) ∨
  (x = j ∧ y = i ^^^ j) ∨ (x = i ^^^ j ∧ y = j)

def Channel (f g : Signs k) : Prop :=
  f = g ∨ ∃ i j, Proper i j ∧ ∀ x y, g x y ≠ f x y ↔ Presents i j x y

private theorem small {i j x y : BitVec k} (lo : k ≤ 2) (h : Proper i j) :
    Proper x y ↔ Presents i j x y := by
  revert i j x y
  have casesK : k = 0 ∨ k = 1 ∨ k = 2 := by omega
  rcases casesK with rfl|rfl|rfl <;>
    simp only [Proper, Presents] <;> decide

theorem diagonal (ok : A.Recover) {i : BitVec k} (hi : i ≠ 0) : A.phase i i = true := by
  have t := A.criterion.mp ok i 0 0 hi
  have z (x : BitVec k) : 0 ^^^ x = x := BitVec.zero_xor
  simp only [z,(A.axes _).1,(A.axes _).2,Bool.xor_false] at t
  exact (show ∀ b : Bool, b ≠ false → b = true by decide) _ t

def diff (i j : BitVec k) := A.phase i j ^^ B.phase i j

private theorem two : ∀ a b c d : Bool, a ≠ b → c ≠ d → (a ^^ c) = (b ^^ d) := by decide

theorem invariant (ha : A.Recover) (hb : B.Recover) {i j : BitVec k} (h : Proper i j) :
    diff A B i j = diff A B j i ∧ diff A B i j = diff A B i (i ^^^ j) := by
  have swap {Z : Type} [DecidableEq Z] (C : Apparatus Z k) (hc : C.Recover) :
      C.phase i j ≠ C.phase j i := by
    have t := C.criterion.mp hc i j 0 h.2.2
    have z (x : BitVec k) : 0 ^^^ x = x := BitVec.zero_xor
    simp only [z,diagonal C hc h.1,diagonal C hc h.2.1] at t
    exact (show ∀ a b : Bool, (true ^^ b) ≠ (a ^^ true) → a ≠ b by decide) _ _ t
  have rotate {Z : Type} [DecidableEq Z] (C : Apparatus Z k) (hc : C.Recover) :
      C.phase i j ≠ C.phase i (i ^^^ j) := by
    have t := C.criterion.mp hc i 0 j h.1
    have z : j ^^^ 0 = j := BitVec.xor_zero
    simp only [z,(C.axes _).1,Bool.xor_false,BitVec.xor_comm j i] at t
    exact Ne.symm t
  exact ⟨two _ _ _ _ (swap A ha) (swap B hb),two _ _ _ _ (rotate A ha) (rotate B hb)⟩

/-- With at most two independent switches a single persistent fault can
make the first apparatus reproduce the second one's entire sign table. -/
theorem indistinguishable (ha : A.Recover) (hb : B.Recover) (lo : k ≤ 2) :
    Channel A.phase B.phase := by
  have proper (i j : BitVec k) (ne : B.phase i j ≠ A.phase i j) : Proper i j := by
    have hi : i ≠ 0 := by
      rintro rfl
      exact ne ((B.axes _).1.trans (A.axes _).1.symm)
    refine ⟨hi, ?_, ?_⟩
    · rintro rfl
      exact ne ((B.axes _).2.trans (A.axes _).2.symm)
    · rintro rfl
      exact ne ((diagonal B hb hi).trans (diagonal A ha hi).symm)
  have test (u v : BitVec k) : B.phase u v ≠ A.phase u v ↔ diff A B u v = true :=
    (show ∀ a b : Bool, b ≠ a ↔ (a ^^ b) = true by decide) _ _
  have spreads (i j : BitVec k) (ne : B.phase i j ≠ A.phase i j) :
      ∀ x y, B.phase x y ≠ A.phase x y ↔ Presents i j x y := by
    have h := proper i j ne
    have ij := (test _ _).mp ne
    have ji := (invariant A B ha hb h).1.symm.trans ij
    have ir := (invariant A B ha hb h).2.symm.trans ij
    have jr := (invariant A B ha hb (i := j) (j := i) ⟨h.2.1,h.1,h.2.2.symm⟩).2.symm.trans ji
    rw [BitVec.xor_comm j i] at jr
    have ri := (invariant A B ha hb (proper _ _ ((test _ _).mpr ir))).1.symm.trans ir
    have rj := (invariant A B ha hb (proper _ _ ((test _ _).mpr jr))).1.symm.trans jr
    refine fun x y => ⟨fun u => (small lo h).mp (proper _ _ u),?_⟩
    rw [test]
    rintro (⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩)
    · exact ij
    · exact ji
    · exact ir
    · exact ri
    · exact jr
    · exact rj
  -- Any discrepancy in this range reaches the canonical pair.
  by_cases same : B.phase 1 2 = A.phase 1 2
  · left
    funext i j
    apply Eq.symm
    apply Decidable.byContradiction
    intro ne
    have point : ∀ u v : BitVec k, Proper u v → Proper (1 : BitVec k) 2 := by
      have casesK : k = 0 ∨ k = 1 ∨ k = 2 := by omega
      rcases casesK with rfl|rfl|rfl <;> unfold Proper <;> decide
    exact (spreads i j ne 1 2).mpr
      ((small lo (proper i j ne)).mp (point i j (proper i j ne))) same
  · exact .inr ⟨1,2,proper _ _ same,spreads _ _ same⟩

theorem width (ha : A.Recover) (hb : B.Recover) (decideTable : Signs k → Bool)
    (first : ∀ y, Channel A.phase y → decideTable y = false)
    (second : ∀ y, Channel B.phase y → decideTable y = true) : k = 3 := by
  have hi := upper A ha
  have lo : ¬ k ≤ 2 := by
    intro smallWidth
    have both := (first _ (indistinguishable A B ha hb smallWidth)).symm.trans (second _ (.inl rfl))
    contradiction
  omega

open SignRigidity ReportCode

private instance presentsDec (i j x y : Grade) : Decidable (Presents i j x y) := by
  unfold Presents
  infer_instance

private def test (i j x y : Grade) := decide (Presents i j x y)

private def blanks : Report := (false,false,false,false,false,false,false)
private def mask (i j : Grade) : Report :=
  let t := test i j
  (t 2 4,t 1 4,t 3 4,t 1 2,t 2 5,t 1 6,t 3 5)

private theorem incidence : ∀ i j : BitVec 3,
    mask i j = perturb blanks (syndrome (mask i j)) := by
  have h : ∀ i j : BitVec 3, (mask i j == perturb blanks (syndrome (mask i j))) = true := by decide
  exact fun i j => eq_of_beq (h i j)

private def add (x y : Report) : Report :=
  let (a,b,c,d,e,f,g) := x
  let (u,v,w,r,s,t,z) := y
  (a ^^ u,b ^^ v,c ^^ w,d ^^ r,e ^^ s,f ^^ t,g ^^ z)

private theorem addFault (x : Report) (j : Fault) :
    add x (perturb blanks j) = perturb x j := by
  rcases j with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> simp [perturb, blanks, add]

theorem actual {f g : Table} (h : Channel f g) : ∃ j, perturb (read f) j = read g := by
  rcases h with rfl | ⟨i,j,_,h⟩
  · exact ⟨(false,false,false),rfl⟩
  have entry (x y : Grade) :
      difference g exampleTable x y =
      (difference f exampleTable x y ^^ test i j x y) := by
    have e : g x y ≠ f x y ↔ test i j x y = true := by
      rw [h]
      simp only [test,decide_eq_true_eq]
    exact (show ∀ a b c d : Bool, (a ≠ b ↔ d = true) →
      (a ^^ c) = ((b ^^ c) ^^ d) by decide) _ _ _ _ e
  have all : read g = add (read f) (mask i j) := by
    simp only [ReportCode.read,entry,add,mask]
  have m := incidence i j
  refine ⟨syndrome (mask i j),?_⟩
  rw [all, ← addFault, ← m]

theorem attained (C : Apparatus X 3) (ok : C.Recover) {g : Table}
    (h : Channel C.phase g) : encode (recover (read g)) = C.phase := by
  obtain ⟨j,hj⟩ := actual h
  exact ((reconstruction _ _ _).mp ⟨C.three.mp ok,hj⟩).1.symm

end UHM.CarrierWidth

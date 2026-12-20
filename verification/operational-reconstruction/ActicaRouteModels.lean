import ActicaJointContact
import ActicaSourceFreedom
set_option autoImplicit false

/-! Exact freedom of an executed A-8 ray and countermodels. -/
namespace UHM.Source.Feedback.Realization
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry Threshold Point
open FirstSource ActicaProduction SelfTrace SourceFreedom

/-- Only the nonnegative cells are visited by the chosen experiment.
Negative signals renew autonomously. -/
def inside (m : Table) (i j : Int) : Int :=
  if j < 0 then j+1 else (m i.toNat j.toNat : Int)

variable {m : Table}

theorem monotone (h : Signal m) (a : Point) {x y : Point} (e : arrow x y) :
    arrow (extend (inside m) a x) (extend (inside m) a y) := by
  cases a with
  | low => exact e
  | high => exact (shift_arrow 1 _ _).mpr e
  | cell i =>
    cases x <;> cases y <;> simp_all [arrow,extend]
    rename_i j k
    have := h i.toNat (show k.toNat ≤ j.toNat by omega)
    unfold inside
    split <;> split <;> omega

abbrev source (h : Signal m) := interior (inside m) (monotone h)
abbrev ray (h : Signal m) := ActicaSupport.stages (source h) high anchor

theorem signature (h : Signal m) : SatAll13Act (source h) ∧ SatA5_inj (source h) :=
  interior_signature _ _

theorem cell_at (h : Signal m) (i : Nat) : ray h i = cell i := by
  induction i with
  | zero => rfl
  | succ i ih => exact congrArg (shift 1) ih

theorem order (h : Signal m) : OrderedRay (source h) (ray h) := by
  intro i j
  rw [cell_at,cell_at]
  change ActicaSupport.Arrow SourceCases.system (cell i) (cell j) ↔ _
  rw [← SourceCases.at_cell,← SourceCases.at_cell,SourceCases.ordered]

theorem cell_action (h : Signal m) (i j : Nat) :
    (source h).act (ray h i) (ray h j) = ray h (m i j) := by
  rw [cell_at,cell_at,cell_at]
  change cell (inside m i j) = cell _
  simp [inside];omega

abbrev engine (h : Signal m) : AutRealObj :=
  { plant 0 with
    ev := fun a x => some ((source h).act a x)
    prod := fun x a r => if r = 0 then none else some ((source h).act a x) }

def cert (h : Signal m) : SelfReproCert (engine h) where
  witnessRes _ := (1 : Nat)
  admissible _ _ := Nat.zero_lt_succ 0
  defined_next s _ := by
    refine ⟨(source h).act s s,rfl,trivial,?_⟩
    change organization ((source h).act s s) = organization s
    cases s <;> rfl

def initial (h : Signal m) : State (engine h) := ⟨anchor,trivial⟩
abbrev stream (h : Signal m) := history (cert h) (initial h)

theorem implementation (h : Signal m) (sync : Synchronous m) :
    Link (source h) (ray h) (cert h) (initial h) m Subtype.val ∧
    Cross (cert h) (initial h) m ∧ Sound (cert h) (initial h) := by
  have next (i : Nat) : (stream h (i+1)).val =
      (source h).act (stream h i).val (stream h i).val :=
    Option.some.inj (executes (cert h) (stream h i)).2.1.symm
  have stage_eq (i : Nat) : (stream h i).val = ray h i := by
    induction i with
    | zero => rfl
    | succ i ih => rw [next,ih,cell_action,sync _]
  refine ⟨⟨stage_eq,fun i => (next i).trans (by rw [stage_eq]),cell_action h⟩,?_,?_⟩
  · intro i j r ok
    refine ⟨ok.1,?_⟩
    change (if r = (0:Nat) then none else
      some ((source h).act (stream h i).val (stream h j).val)) = some (stream h (m i j)).val
    rw [ite_eq_right (Nat.ne_of_gt ok.1),stage_eq,stage_eq,cell_action,stage_eq]
  intro i r _ ok
  have pos : 0 < (r : Nat) := by
    cases r with
    | zero => exact False.elim (Bool.false_ne_true ok)
    | succ r => exact Nat.zero_lt_succ _
  have run := provision (cert h) (initial h) i
  refine ⟨pos,?_,run.2.2⟩
  change (if r = (0:Nat) then none else
      some ((source h).act (stream h i).val (stream h i).val)) = some (stream h (i+1)).val
  rw [ite_eq_right (Nat.ne_of_gt pos),next]

/-- Exhaustive characterization, quantifying over the full signatures. -/
def Admitted (m : Table) :=
  ∃ (S : Actica13Sig) (c : Nat → S.C.Obj) (M : AutRealObj) (C : SelfReproCert M)
    (x : State M) (p : State M → S.C.Obj),
    SatAll13Act S ∧ SatA5_inj S ∧ OrderedRay S c ∧ Link S c C x m p ∧
    Cross C x m ∧ Sound C x

theorem complete : Admitted m ↔ Synchronous m ∧ Signal m := by
  constructor
  · rintro ⟨S,c,M,C,x,p,⟨_,_,_,_,a4,_⟩,_,ord,link,_,_⟩
    exact ⟨link.sync ord,onSignals link ord a4⟩
  rintro ⟨sync,h⟩
  exact ⟨source h,ray h,engine h,cert h,initial h,Subtype.val,(signature h).1,
    (signature h).2,order h,implementation h sync⟩

theorem admitted (h : Local m) : Admitted m := complete.mpr ⟨h.sync,h.signal⟩

theorem independent :
    let u : Table := fun i _ => i+1
    let v : Table := fun _ j => j+1
    Admitted u ∧ ¬ Forward u ∧ Admitted v ∧ Local v ∧
    ClosedRoute v u v false true ∧ Autonomous v ∧ ¬ Influence u ∧
    Settles v v ∧ ∀ i j, Together v i j := by
  intro u v
  have h : Local v := ⟨fun _ => rfl,fun _ j => Nat.le_succ j,
    fun _ _ => Nat.le_refl _,fun _ {_ _} le => Nat.succ_le_succ le⟩
  refine ⟨complete.mpr ⟨fun _ => rfl,fun _ {_ _} _ => Nat.le_refl _⟩,
    rollback.2.1,admitted h,h,fun _ _ => Or.inl ⟨rfl,rfl⟩,fun _ _ _ => rfl,?_,?_,
    fun _ _ => ⟨rfl,rfl⟩⟩
  · rintro ⟨_,_,_,e⟩
    exact e rfl
  intro i j
  exact ⟨0,fun t _ => by rw [play];unfold v;omega⟩

/-- Every positive age overshoots a younger positive signal. Zero is a
residual partner for every age. No amount of waiting exhausts a stock
of the founder if the experimental protocol retains that stock. -/
def reserve (i j : Nat) := if j = 0 then 1 else max i j + 1

theorem reserve_next (i j : Nat) : reserve i (j+1) = max i (j+1) + 1 :=
  ite_eq_right (Nat.succ_ne_zero j)

theorem reserve_pos (i j : Nat) : j < reserve i j := by
  cases j with
  | zero => exact Nat.zero_lt_succ _
  | succ j => rw [reserve_next];omega

theorem residual :
    Admitted reserve ∧ Local reserve ∧ Settles reserve reserve ∧ Responds reserve ∧
    Exclusive (Together reserve) 1 ∧ (∀ i, Together reserve i 0) ∧
    (∀ i j, Advance reserve i j) ∧ ¬ NoLastLoss reserve := by
  have h : Local reserve := by
    constructor
    · intro i
      cases i with
      | zero => rfl
      | succ i => rw [reserve_next];omega
    · exact fun i j => Nat.le_of_lt (reserve_pos i j)
    · intro i j le a
      cases a with
      | zero => exact Nat.le_refl _
      | succ a => rw [reserve_next,reserve_next];omega
    intro i j k le
    cases j with
    | zero => exact Nat.lt_of_le_of_lt (Nat.zero_le k) (reserve_pos _ _)
    | succ j =>
      cases k with
      | zero => omega
      | succ k => rw [reserve_next,reserve_next];omega
  have fast : Lead reserve 1 := by
    intro t
    rw [Nat.add_comm 1 t,reserve_next]
    omega
  refine ⟨admitted h,h,?_,⟨2,1,by decide⟩,h.conflict (Or.inr fast),?_,?_,?_⟩
  · intro i j
    refine ⟨0,fun t _ => ?_⟩
    induction t with
    | zero => rfl
    | succ t ih =>
      rw [play,ih (Nat.zero_le _)]
      have le := reserve_pos i j
      rw [← Nat.add_assoc j t 1,reserve_next]
      omega
  · intro i
    refine ⟨rfl,?_⟩
    cases i with
    | zero => rfl
    | succ i => rw [reserve_next];omega
  · exact fun i j => ⟨reserve_pos _ _,reserve_pos _ _⟩
  intro no
  exact (by decide : reserve (1+0) (0+0) ≠ 1+0+1) (no 1 0 1 fast 0)

/- Alternating the direction of the one-step failure can destroy
all enduring differences while every raw pair still conflicts. -/
def alternating (i j : Nat) :=
  if i < j then
    if i+1 = j ∧ i%2 = 1 then j+1 else j
  else
    if j < i ∧ j%2 = 1 then j+2 else j+1

private theorem outcomes (i j : Nat) :
    (alternating i j = j ∧ i < j ∧ (i+1 ≠ j ∨ i%2 ≠ 1)) ∨
    (alternating i j = j+1 ∧ ((i+1 = j ∧ i%2 = 1) ∨ (j ≤ i ∧ (i ≤ j ∨ j%2 ≠ 1)))) ∨
    (alternating i j = j+2 ∧ j < i ∧ j%2 = 1) := by
  unfold alternating
  by_cases lt : i < j
  · rw [ite_eq_left lt]
    by_cases e : i+1 = j ∧ i%2 = 1
    · exact Or.inr (Or.inl ⟨ite_eq_left e,Or.inl e⟩)
    refine Or.inl ⟨ite_eq_right e,lt,?_⟩
    by_cases eq : i+1 = j
    · exact Or.inr fun bad => e ⟨eq,bad⟩
    exact Or.inl eq
  rw [ite_eq_right lt]
  by_cases e : j < i ∧ j%2 = 1
  · exact Or.inr (Or.inr ⟨ite_eq_left e,e⟩)
  refine Or.inr (Or.inl ⟨ite_eq_right e,Or.inr ⟨Nat.le_of_not_gt lt,?_⟩⟩)
  rcases Nat.lt_or_ge j i with l|le
  · exact Or.inr fun bad => e ⟨l,bad⟩
  exact Or.inl le

theorem alternating_local : Local alternating := by
  constructor
  · intro i;have := outcomes i i;omega
  · intro i j;have := outcomes i j;omega
  · intro i j le a;have l := outcomes i a;have u := outcomes j a;omega
  intro i j k le
  have l := outcomes i j
  have u := outcomes i k
  omega

theorem alternating_exact (i j : Nat) : Together alternating i j ↔ i = j := by
  constructor
  · intro e
    unfold Together at e
    have l := outcomes i j
    have u := outcomes j i
    omega
  rintro rfl
  exact ⟨alternating_local.sync _,alternating_local.sync _⟩

theorem merge (i j : Nat) (odd : j%2 = 1) :
    play alternating i j 2 = j+2 := by
  change alternating (alternating i j) (j+1) = j+2
  have a := outcomes i j
  have b := outcomes (alternating i j) (j+1)
  omega

theorem merged (i j : Nat) : play alternating i j 3 = j+3 := by
  by_cases odd : j%2 = 1
  · rw [play,merge i j odd,alternating_local.sync _]
  rw [show 3 = 1+2 from rfl,restart,merge _ _ (by omega)]

theorem erasure :
    Admitted alternating ∧ Exclusive (Together alternating) 0 ∧
    Settles alternating (fun _ j => j+1) ∧ NoLastLoss alternating := by
  have settled : Settles alternating (fun _ j => j+1) := by
    intro i j
    refine ⟨2,fun t le => ?_⟩
    change play alternating i j (t+1) = j+1+t
    rw [show t+1 = 3+(t-2) by omega,restart,merged,alternating_local.self]
    omega
  refine ⟨admitted alternating_local,?_,settled,?_⟩
  · intro i j a _ _ _ x y
    exact ((alternating_exact _ _).mp x).trans ((alternating_exact _ _).mp y).symm
  intro i j s late
  have same := (alternating_local.tracking settled _ _).mpr late
  exact (alternating_local.tracking settled _ _).mp (by omega)

end UHM.Source.Feedback.Realization

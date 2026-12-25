import ActicaReceiverControl
set_option autoImplicit false

/-! A timed encounter after the paid birth. Two reference preparations
age autonomously. The controller receives only their requested readings
and feedback from the pair under test. The wiring is never an argument
to its choice of address. -/
namespace UHM.AutonomyEncounter
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.Autopoiema
open ReceiverBirth FreeLaw NecessityBirth
open NecessityTwin (phase)

abbrev Reply := Option Bool × Option Bool
abbrev Scene := Nat × Option Slots

def born (c : Bool) (n : Nat) : Scene :=
  (lift (act c)).act (embed (initial n)) (embed (initial n))

theorem preparation (c : Bool) (n : Nat) :
    Joint (lift (act c)) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial n) (2 : Nat) ∧
    device.prodStep (initial n) (device.desc (initial n)) (2 : Nat) = some (filled n) ∧
    born c n = embed (filled n) := by
  obtain ⟨joint,strict,paid,self,_⟩ := productionStep c n
  exact ⟨joint,strict,paid,self⟩

def age (c : Bool) (n k : Nat) :=
  Nat.repeat (fun x => (lift (act c)).act x x) k (born c n)

def request (c : Bool) (n u v : Nat) : Reply :=
  ((instrument c).read (false,0) (age c n u),(instrument c).read (true,0) (age c n v))

section Controller
variable {X : Type} (S : System X Cmd (Bool × Fin 2) (Option Bool))

def panel {Y A : Type} (T : System Y A (Bool × Fin 2) (Option Bool)) (x : Y) : Reply :=
  (T.read (false,0) x,T.read (true,0) x)

/-- Address the first mismatch. Stop on success. If another move is
possible, address the other place. The intervening bit can be fixed
because both interventions reverse parity even at the reflecting end. -/
def attempt (x : X) (goal : Reply) : Nat → List Cmd × Reply
  | 0 => ([],panel S x)
  | k+1 =>
    let start := panel S x
    if start == goal then ([],start) else
      let i := start.1 == goal.1
      let a := (i,false)
      let y := S.step a x
      let mid := panel S y
      if k == 0 || mid == goal then ([a],mid) else
        let b := (!i,false)
        ([a,b],panel S (S.step b y))

theorem execution (x : X) (goal : Reply) (d : Nat) :
    (attempt S x goal d).1.length ≤ d ∧
    (attempt S x goal d).2 = panel S (run S (attempt S x goal d).1 x) := by
  cases d with
  | zero => exact ⟨Nat.le_refl _,rfl⟩
  | succ k =>
    simp only [attempt]
    split
    · exact ⟨Nat.zero_le _,rfl⟩
    split
    · exact ⟨Nat.succ_le_succ (Nat.zero_le _),rfl⟩
    rename_i h
    cases k with
    | zero => exact False.elim (h rfl)
    | succ k => exact ⟨Nat.succ_le_succ (Nat.succ_le_succ (Nat.zero_le _)),rfl⟩
end Controller

def opens (c : Bool) (n u v d : Nat) : Bool :=
  let goal := request c n u v
  (attempt (instrument c) (born c n) goal d).2 == goal

def Hits (c : Bool) (n u v : Nat) (w : List Cmd) :=
  panel (instrument c) (run (instrument c) w (born c n)) = request c n u v

private theorem complement {x y : Bool} (h : x ≠ y) : x = !y := by
  cases x <;> cases y <;> first | rfl | contradiction

private theorem succPhase (n : Nat) : phase (n+1) = !(phase n) := by
  rw [← NecessityTwin.diagonal none n]
  exact complement (NecessityTwin.active _ _ _)

private theorem plus (x y : Nat) : phase (x+y) = (phase x ^^ phase y) := by
  induction y with
  | zero => exact (Bool.xor_false _).symm
  | succ y ih => rw [Nat.add_succ,succPhase,ih,succPhase y,Bool.xor_not]

theorem growth (c : Bool) (n k : Nat) : age c n k = embed (filled (n+k)) := by
  induction k with
  | zero => exact (preparation c n).2.2.2
  | succ k ih =>
    change (lift (act c)).act (age c n k) (age c n k) = _
    rw [ih]
    exact grow c _ _

private def bits (b l r : Bool) : Reply := (some (b ^^ l),some (b ^^ r))

theorem samples (c : Bool) (n u v : Nat) :
    request c n u v = (some (phase n ^^ phase u),some (phase n ^^ phase v)) := by
  unfold request
  rw [growth,growth,← plus,← plus]
  rfl

private theorem toggles (w : List Bool) (n : Nat) :
    phase (run (NecessityTwin.lab none) w n) = (phase n ^^ phase w.length) := by
  induction w generalizing n with
  | nil => exact (Bool.xor_false _).symm
  | cons a w ih =>
    rw [run,ih,List.length_cons,succPhase]
    rw [show phase ((NecessityTwin.lab none).step a n) = !phase n from
      complement (NecessityTwin.active _ _ _),Bool.not_xor,Bool.xor_not]

private theorem result (c : Bool) (n : Nat) (w : List Cmd) :
    panel (instrument c) (run (instrument c) w (born c n)) =
      bits (phase n) (phase (project c false w).length) (phase (project c true w).length) := by
  rw [(preparation c n).2.2.2]
  change panel _ (run _ _ (embed (pair n n))) = _
  rw [panel,ReceiverBirth.reading,ReceiverBirth.reading]
  exact Prod.ext (congrArg some (toggles _ n)) (congrArg some (toggles _ n))

theorem hitsIff (c : Bool) (n u v : Nat) (w : List Cmd) :
    Hits c n u v w ↔
      phase (project c false w).length = phase u ∧ phase (project c true w).length = phase v := by
  rw [Hits,result,samples]
  simp only [bits,Prod.mk.injEq,Option.some.injEq,Bool.xor_right_inj]

private theorem before (c : Bool) (n : Nat) :
    panel (instrument c) (born c n) = bits (phase n) false false :=
  result c n []

private theorem first (c : Bool) (n : Nat) (i : Bool) :
    panel (instrument c) ((instrument c).step (i,false) (born c n)) =
      bits (phase n) (c || !i) (c || i) := by
  have h := result c n [(i,false)]
  cases c <;> cases i <;> exact h

private theorem second (c : Bool) (n : Nat) (i : Bool) :
    panel (instrument c) ((instrument c).step (!i,false)
      ((instrument c).step (i,false) (born c n))) = bits (phase n) (!c) (!c) := by
  have h := result c n [(i,false),(!i,false)]
  cases c <;> cases i <;> exact h

theorem one (c : Bool) (n u v : Nat) :
    opens c n u v 1 = (if c then (phase u == phase v) else !(phase u && phase v)) := by
  simp only [opens,attempt,samples,before,first,second]
  cases c <;> cases phase n <;> cases phase u <;> cases phase v <;> rfl

theorem two (c : Bool) (n u v d : Nat) :
    opens c n u v (d+2) = (if c then (phase u == phase v) else true) := by
  simp only [opens,attempt,samples,before,first,second]
  cases c <;> cases phase n <;> cases phase u <;> cases phase v <;> rfl

/-- Even arbitrary embedded senders cannot split the two readings on
the broadcast device. This obstruction has no time bound. -/
theorem lockedRequests (n u v : Nat) (w : List Slots)
    (h : panel (full true) (run (full true) w (born true n)) = request true n u v) :
    phase u = phase v := by
  obtain ⟨z,e⟩ := locked n w
  rw [(preparation true n).2.2.2,e,samples] at h
  have l : some (phase z) = some (phase n ^^ phase u) := congrArg Prod.fst h
  have r : some (phase z) = some (phase n ^^ phase v) := congrArg Prod.snd h
  exact Bool.xor_right_inj.mp (Option.some.inj (l.symm.trans r))

theorem fullRun (c : Bool) (w : List Cmd) (x : Scene) :
    run (full c) (w.map sender) x = run (instrument c) w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih _

theorem broadcast (n u v : Nat) (w : List Cmd) (h : Hits true n u v w) :
    phase u = phase v := by
  apply lockedRequests n u v (w.map sender)
  rw [fullRun]
  exact h

private theorem short (n u v : Nat) (w : List Cmd) (le : w.length ≤ 1)
    (h : Hits false n u v w) : (!(phase u && phase v)) = true := by
  rw [hitsIff] at h
  rw [← h.1,← h.2]
  cases w with
  | nil => rfl
  | cons a w =>
    have e : w = [] := List.length_eq_zero_iff.mp (Nat.le_zero.mp (Nat.le_of_succ_le_succ le))
    subst w
    rcases a with ⟨i,b⟩
    cases i <;> rfl

/-- The same feedback procedure attains every feasible target by
its deadline, including the zero-step case. -/
theorem optimal (c : Bool) (n u v d : Nat) :
    opens c n u v d = true ↔ ∃ w : List Cmd, w.length ≤ d ∧ Hits c n u v w := by
  constructor
  · intro h
    obtain ⟨len,e⟩ := execution (instrument c) (born c n) (request c n u v) d
    refine ⟨_,len,e.symm.trans ?_⟩
    exact beq_iff_eq.mp h
  rintro ⟨w,len,hit⟩
  cases d with
  | zero =>
    have e : w = [] := List.length_eq_zero_iff.mp (Nat.le_zero.mp len)
    subst w
    exact beq_iff_eq.mpr hit
  | succ d =>
    cases d with
    | zero =>
      rw [one]
      cases c with
      | false => exact short n u v w len hit
      | true => exact beq_iff_eq.mpr (broadcast n u v w hit)
    | succ d =>
      rw [two]
      cases c with
      | false => rfl
      | true => exact beq_iff_eq.mpr (broadcast n u v w hit)

theorem localIff (c : Bool) (n : Nat) :
    ReceiverFactors.Local (instrument c) (born c n) ↔ ∀ u v, opens c n u v 2 = true := by
  rw [(preparation c n).2.2.2,ReceiverFactors.control,ReceiverBirth.autonomy]
  constructor
  · rintro rfl u v
    exact two false n u v 0
  intro h
  cases c with
  | false => rfl
  | true => exact False.elim (Bool.false_ne_true ((two true n 1 0 0).symm.trans (h 1 0)))

/-- Same initial pair and reference signals. Switching the wiring
reverses which of two one-step encounters succeeds. -/
theorem contrast (n : Nat) :
    born false n = born true n ∧
    (∀ u v, request false n u v = request true n u v) ∧
    opens false n 1 0 1 = true ∧ opens true n 1 0 1 = false ∧
    opens false n 1 1 1 = false ∧ opens true n 1 1 1 = true := by
  exact ⟨sameDiagonal _,fun u v => (samples false n u v).trans (samples true n u v).symm,
    one false n 1 0,one true n 1 0,one false n 1 1,one true n 1 1⟩

end UHM.AutonomyEncounter

import ActicaReturnGate
set_option autoImplicit false

/-! The remaining state includes exported logs, exit times, hidden
carrier labels and any correlations. No restriction on internal tests.
A word is written newest first. The most recent step may depend on the
number of earlier contacts and on the whole residual state. -/
namespace UHM.ActicaPhaseRecord
open OperationalNetwork.Inquiry.Lineage OperationalNetwork.Actica.Autonomy
open ContactTransport ActicaReturnControls ActicaReturnRepair ActicaReturnGate
variable {I E Y X : Type}

def Lossless (step : Nat → E → I → E × Y) :=
  ∀ k u v i j, step k u i = step k v j → u = v ∧ i = j

def record (step : Nat → E → I → E × Y) (start : E) : List I → E × List Y
  | [] => (start, [])
  | i :: is =>
    let prev := record step start is
    let last := step is.length prev.1 i
    (last.1, last.2 :: prev.2)

variable {step : Nat → E → I → E × Y} {start : E}

theorem duration (w : List I) : (record step start w).2.length = w.length := by
  induction w with
  | nil => rfl
  | cons _ _ ih => simp only [record,List.length_cons,ih]

theorem distinguish (loss : Lossless step) (e : E) :
    Function.Injective (record step e) := by
  intro u
  induction u with
  | nil => intro v h; cases v <;> simp [record] at *
  | cons i is ih =>
    rintro (_|⟨j,js⟩) eq
    · simp [record] at eq
    have h := Prod.mk.inj eq
    obtain ⟨head,tail⟩ := List.cons.inj h.2
    have len : is.length = js.length := by
      rw [← duration (step := step) (start := e) is, ← duration (step := step) (start := e) js, tail]
    have both : step is.length (record step e is).1 i =
        step js.length (record step e js).1 j := Prod.ext h.1 head
    rw [len] at both
    obtain ⟨old,rfl⟩ := loss _ _ _ _ _ both
    exact congrArg _ (ih (Prod.ext old tail))

/-- Correlations restrict the admissible set. Count that set, not the
product of its coordinate projections. Even the service time belongs
to the residual when it can distinguish two histories. -/
theorem retained (loss : Lossless step) (e : E) (admitted : List (List I))
    (unique : admitted.Nodup) (pool : List E) (target : List Y)
    (fits : ∀ w ∈ admitted, (record step e w).1 ∈ pool)
    (same : ∀ w ∈ admitted, (record step e w).2 = target) :
    admitted.length ≤ pool.length := by
  let R := fun w z => record step e w = (z,target)
  apply capacity R (fun _ _ _ a b => distinguish loss e (a.trans b.symm)) admitted pool unique
  intro w hw
  exact ⟨_,fits w hw,Prod.ext rfl (same w hw)⟩

def trials (d n : Nat) := paths (List.replicate n (List.finRange d))

theorem volume (d n : Nat) : (trials d n).length = d ^ n := by
  unfold trials
  rw [paths_length]
  induction n with
  | zero => rfl
  | succ n ih => rw [List.replicate_succ,gain_cons,List.length_finRange,ih,Nat.pow_succ,Nat.mul_comm]

theorem uniqueTrials (d n : Nat) : (trials d n).Nodup := by
  apply paths_nodup
  intro u hu
  have eq := (List.mem_replicate.mp hu).2
  rw [eq]
  exact List.nodup_finRange d

theorem lengths {d n : Nat} {w : List (Fin d)} (hw : w ∈ trials d n) : w.length = n := by
  induction n generalizing w with
  | zero =>
    simp [trials,paths] at hw
    rw [hw]; rfl
  | succ n ih =>
    rw [trials,List.replicate_succ] at hw
    cases w with
    | nil =>
      change [] ∈ (List.finRange d).flatMap (fun i =>
            (trials d n).map (List.cons i)) at hw
      simp at hw
    | cons i is =>
      rw [List.length_cons,ih (mem_paths _ _ _ _ |>.mp hw |>.2)]

variable {d n : Nat}

/-- The bound is exact on the prepared domain. Each new input can
exchange with a prepared blank. The stack represents the occupied
prefix. A list cell and its contents remain outside the returned port. -/
def archive (y : Y) (_ : Nat) (e : List I) (i : I) := (i :: e,y)

theorem saved (y : Y) : Lossless (archive (I := I) y) := by
  intro k u v i j eq
  exact (List.cons.inj (congrArg Prod.fst eq)).symm

theorem readArchive (w : List I) (y : Y) :
    record (archive y) [] w = (w,List.replicate w.length y) := by
  induction w <;> simp_all only [record,archive,List.length_cons,List.replicate_succ,List.length_nil,List.replicate_zero]

theorem exactSize (y : Y) (d n : Nat) :
    ∃ pool : List (List (Fin d)), pool.length = d^n ∧
      ∀ w ∈ trials d n, (record (archive y) [] w).1 ∈ pool ∧
        (record (archive y) [] w).2 = List.replicate n y := by
  refine ⟨trials d n,volume d n,?_⟩
  intro w hw
  rw [readArchive,lengths hw]
  exact ⟨hw,rfl⟩

/-- Even a different device and alphabet of residual states at
every horizon must pay the full count when all words are possible. -/
def Affordable (d K n : Nat) :=
  ∃ (E : Type) (e : E) (step : Nat → E → Fin d → E × Unit) (pool : List E),
    Lossless step ∧ pool.length ≤ K ∧ ∀ w ∈ trials d n, (record step e w).1 ∈ pool

theorem budget (K : Nat) : Affordable d K n ↔ d^n ≤ K := by
  constructor
  · rintro ⟨E,e,g,pool,loss,le,fits⟩
    have output (w : List (Fin d)) : (record g e w).2 = List.replicate w.length () := by
      induction w <;> simp_all only [record,List.length_cons,List.replicate_succ,List.length_nil,List.replicate_zero]
    rw [← volume]
    apply Nat.le_trans (retained loss e _ (uniqueTrials d n) pool (List.replicate n ()) fits _) le
    intro w hw
    rw [output,lengths hw]
  · intro size
    obtain ⟨pool,len,fits⟩ := exactSize () d n
    exact ⟨_,[],archive (),pool,saved (),by rw [len]; exact size,fun w hw => (fits w hw).1⟩

theorem bounded : (∃ K, ∀ n, Affordable d K n) ↔ d ≤ 1 := by
  constructor
  · rintro ⟨K,h⟩
    apply Nat.le_of_not_gt
    intro large
    exact Nat.not_lt_of_ge ((budget K).mp (h K))
      (Nat.lt_of_lt_of_le Nat.lt_two_pow_self (Nat.pow_le_pow_left large K))
  · intro le
    refine ⟨1,fun n => (budget _).mpr ?_⟩
    simpa only [Nat.one_pow] using Nat.pow_le_pow_left le n

variable {L : X → X → X} {a b : X} {p : Nat}

/-- Indexing a trial by the phase does not assume that the agent
sees an index. The actual input rows are distinct, so injectivity
of physical repair implies injectivity on this prepared domain. -/
theorem restrict (law : Law L) (first : First L a b p)
    {g : Nat → E → (X → X) → E × Y} (loss : Lossless g) :
    Lossless (fun k e (i : Fin (p-1)) => g k e (L (run (L a) (i.val+1) b))) := by
  intro k u v i j eq
  have h := loss _ _ _ _ _ eq
  exact ⟨h.1,distinct law first h.2⟩

/-- A bounded distinguishing capacity at every horizon is equivalent
to the *existence* of a blind repair. It does not count or forbid
measurements inside the actual apparatus. -/
theorem oneSuffices [DecidableEq X] (law : Law L) (first : First L a b p)
    (changed : L (L a b) ≠ L b) :
    (∃ K, ∀ n, Affordable (p-1) K n) ↔ Blind L a b := by
  rw [bounded,blindIff law changed]
  have pos := first.1
  have low : 2 ≤ p := by
    have bad : p ≠ 1 := by rintro rfl; exact changed first.2.1
    omega
  constructor
  · intro le
    have h : p = 2 := by omega
    subst p
    exact first.2.1
  · intro eq
    have le : p ≤ 2 := Nat.le_of_not_gt (fun lt => first.2.2 2 (by decide) lt eq)
    omega

/-- Independent trials also need an upstream source of distinctions.
A deterministic preparation is allowed to be arbitrarily complicated,
even to depend on the horizon. Its seed includes the schedule. -/
theorem initialCost {S : Type} (seeds : List S) (emit : S → List (Fin d))
    (complete : ∀ w ∈ trials d n, ∃ s ∈ seeds, emit s = w) :
    d^n ≤ seeds.length := by
  rw [← volume]
  exact capacity (fun w s => emit s = w) (fun _ _ _ a b => a.symm.trans b)
    _ _ (uniqueTrials d n) complete

theorem finiteSource {S : Type} (seeds : List S) (emit : Nat → S → List (Fin d))
    (complete : ∀ k, ∀ w ∈ trials d k, ∃ s ∈ seeds, emit k s = w) : d ≤ 1 := by
  exact bounded.mp ⟨seeds.length,fun k => (budget _).mpr
    (initialCost seeds (emit k) (complete k))⟩

/-- A physically reversible counter-control for perfectly correlated
inputs. The first port is a persistent reference. The second can be
restored at every round with no fresh archive when it always duplicates
the first. This permutation is an extension of the control operations,
not an assertion of its availability as a word of the original source. -/
def exchange [DecidableEq X] (home : X) (pair : X × X) : X × X :=
  (pair.1,if pair.2 = pair.1 then home else if pair.2 = home then pair.1 else pair.2)

theorem selfInverse [DecidableEq X] (home : X) (u : X × X) :
    exchange home (exchange home u) = u := by
  rcases u with ⟨x,y⟩
  by_cases h : y = x
  · subst y
    by_cases e : home = x <;> simp [exchange,e]
  by_cases e : y = home <;> simp [exchange,e,h]

theorem correlated [DecidableEq X] (home x : X) :
    exchange home (x,x) = (x,home) := by simp [exchange]

/-- Even for arbitrary, partially correlated histories, only the
actual support must be stored. A perfect reset on that support is
possible at the boundary with an archive of that exact size. -/
theorem matchedSupport (y : Y) (words : List (List I))
    (len : ∀ w ∈ words, w.length = n) :
    ∀ w ∈ words, (record (archive y) [] w).1 ∈ words ∧
      (record (archive y) [] w).2 = List.replicate n y := by
  intro w hw
  rw [readArchive,len w hw]
  exact ⟨hw,rfl⟩

end UHM.ActicaPhaseRecord

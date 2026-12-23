import ActicaAccumulationCompact
set_option autoImplicit false

/-! Retaining a skill with a fixed deadline is stronger than retaining
its eventual effect. The cost here is the number of forward correction
instructions. It excludes search and the reference drives. -/
namespace UHM.Accumulation
open ContactTransport ContactLearning ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {t : X} {ps qs : Path X} {d : X × X}

def WithinSteps (L : X → X → X) (t : X) (ps : Path X) (n : Nat) (y : X) :=
  ∃ w, Legal ps w ∧ w.length ≤ n ∧ play L w t = y

def Immediate (L : X → X → X) (ps qs : Path X) :=
  ∀ p ∈ ps, effect L p = id ∨ ∃ q ∈ qs, effect L q = effect L p

theorem replace (h : Immediate L ps qs) {w : Path X} (ok : Legal ps w) :
    ∃ v, Legal qs v ∧ v.length ≤ w.length ∧ play L v = play L w := by
  induction w with
  | nil => exact ⟨[],by simp [Legal],Nat.le_refl _,rfl⟩
  | cons p w ih =>
    obtain ⟨v,m,len,eq⟩ := ih (fun q mem => ok q (List.mem_cons_of_mem _ mem))
    rcases h p (ok p List.mem_cons_self) with stay|⟨q,mem,same⟩
    · refine ⟨v,m,Nat.le.step len,funext fun x => ?_⟩
      rw [eq,play,stay]
      rfl
    refine ⟨q::v,fun z hz => ?_,Nat.succ_le_succ len,funext fun x => ?_⟩
    · rcases List.mem_cons.mp hz with rfl|hz
      · exact mem
      exact m z hz
    rw [play,play,eq,same]

/-- Testing every old one-step target at one point is necessary and
sufficient for preservation of every deadline at every point. -/
theorem deadlines (h : Flat L) (v : Visits L d t) (ps qs : Path X) :
    (∀ p ∈ ps, WithinSteps L t qs 1 (effect L p t)) ↔
    (∀ x n y, WithinSteps L x ps n y → WithinSteps L x qs n y) := by
  constructor
  · intro check x n y hit
    have direct : Immediate L ps qs := by
      intro p mem
      obtain ⟨w,m,len,eq⟩ := check p mem
      have same := (oneWitness h v w [p]).mp eq
      match w with
      | [] => exact .inl same.symm
      | [q] => exact .inr ⟨q,m q List.mem_cons_self,same⟩
      | _::_::_ => simp at len
    obtain ⟨w,m,len,eq⟩ := hit
    obtain ⟨u,k,l,f⟩ := replace direct m
    exact ⟨u,k,Nat.le_trans l len,(congrFun f x).trans eq⟩
  intro all p m
  exact all t _ _ ⟨[p],by simpa [Legal] using m,Nat.le_refl _,rfl⟩

/-- Recoding never resets the count of strict acquisitions. -/
theorem recorded [DecidableEq X] {a b : X} {lamp : X → Bool} {k n : Nat}
    (e : Encounter L a b) (g : OrbitSupport.Chain L a b) (span : e.frame.Spans a)
    (bench : Bench L lamp t) (ready : closed L lamp t ps (layer L lamp t ps n) = true)
    (history : History L t ps k) (spare : X × X) (age fuel : Nat) (p : X × X)
    (hit : compact L lamp t ps n (a,b) spare age fuel = some p) :
    History L t [p] k ∧
    ∀ d r H x y u z, (Knows L d r ps H ↔ Knows L d r [p] H) ∧
      (Joint L d r ps x y u z ↔ Joint L d r [p] x y u z) := by
  obtain ⟨forward,backward⟩ := (pack e g span bench ready spare age).2 fuel p hit
  exact ⟨.keep history forward,sameTests forward backward (flat e g.faithful span)⟩

end UHM.Accumulation

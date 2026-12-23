import ActicaOrganizationMinimum
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {a c : X} {ps qs : Path X} {m : Nat} {load : Load X}

def unionLine (ps : Path X) (load : Load X) := ps ++ load.map Prod.fst

theorem subset (i : ps ⊆ qs) : Simulates L ps qs :=
  fun w ok => ⟨w,fun z m => i (ok z m),rfl⟩

theorem direct (pos : ∀ a ∈ load, 0 < a.2) (ps : Path X) :
    Timely L load (unionLine ps load) := by
  intro z mem
  refine ⟨[z.1],?_,pos z mem,rfl⟩
  intro p i
  rw [List.mem_singleton.mp i]
  exact List.mem_append.mpr (.inr (List.mem_map_of_mem mem))

variable [DecidableEq X] (e : Encounter L a c) (g : OrbitSupport.Chain L a c)
  (span : e.frame.Spans a) (b : Bench L lamp t) (clock : Period L (a,c) m)
include e g span b clock

-- Construction of a feasible comparison line. The final optimizer
-- is free to remove the entire comparison line.
theorem feasible (ps : Path X) (spare : X × X) (pos : ∀ a ∈ load, 0 < a.2) :
    ∃ qs, Fit L t (unionLine ps load) load qs := by
  let us := unionLine ps load
  have ready := whole b (visits e g.faithful span t) clock us
  obtain ⟨⟨i,done⟩,spec⟩ := pack e g span b ready spare 0
  obtain ⟨p,ok⟩ := done i (Nat.le_refl _)
  obtain ⟨forward,reverse⟩ := spec i p ok
  refine ⟨p::us,simulation.mpr ?_,faster (prior p us) (direct pos ps),p,
    List.mem_cons_of_mem _ List.mem_cons_self,forward⟩
  intro z mem
  rcases List.mem_cons.mp mem with rfl|h
  · exact simulation.mp reverse _ List.mem_cons_self
  exact ⟨[z],by simpa [Legal] using h,rfl⟩

def plan (L : X → X → X) (lamp : X → Bool) (t : X) (d : X × X)
    (m : Nat) (ps : Path X) (load : Load X) (spare : X × X) := do
  let old := unionLine ps load
  let qs ← arrange L lamp t d m old load spare
  let q ← pilot L lamp t old m qs
  return (qs,q)

theorem existsPlan (ps : Path X) (spare : X × X) (pos : ∀ a ∈ load, 0 < a.2) :
    ∃ qs q, plan L lamp t (a,c) m ps load spare = some (qs,q) := by
  let us := unionLine ps load
  have h := organize e g span b clock us load spare
  unfold plan
  cases eq : arrange L lamp t (a,c) m us load spare with
  | none =>
    rw [eq] at h
    obtain ⟨w,k⟩ := feasible e g span b clock ps spare pos
    exact (h w k).elim
  | some qs =>
    rw [eq] at h
    have yes := (approved b (flat e g.faithful span) (visits e g.faithful span t) clock).mpr h.1.2
    obtain ⟨q,hq⟩ := Option.isSome_iff_exists.mp (Bool.and_eq_true _ _ |>.mp yes).2
    exact ⟨qs,q,by simp [us] at eq hq; simp [eq,hq]⟩

end UHM.Organization

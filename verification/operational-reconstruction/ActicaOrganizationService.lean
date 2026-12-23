import ActicaOrganizationFeasible
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {a c : X} {ps qs : Path X} {m : Nat} {load : Load X} {r q d : X × X}

def answer (L : X → X → X) (lamp : X → Bool) (t : X) (qs : Path X)
    (r : X × X) (y : X) (request : (X × X) × Nat) :=
  (lookup L lamp t qs request.2 request.1).map fun w => policy L r w y

theorem served (b : Bench L lamp t) (h : Flat L) (v : Visits L d t)
    (ok : Timely L load qs) (z : (X × X) × Nat) (mem : z ∈ load)
    (r : X × X) (y : X) :
    answer L lamp t qs r y z = some (effect L z.1 (twice L r y)) := by
  have yes := List.all_eq_true.mp ((timing b h v load qs).mpr ok) _ mem
  have lifted : (lookup L lamp t qs z.2 z.1).isSome = true := by
    unfold lookup
    rw [List.find?_isSome]
    exact List.any_eq_true.mp yes
  obtain ⟨w,eq⟩ := Option.isSome_iff_exists.mp lifted
  rw [answer,eq,Option.map_some,policy,(hit b h v eq).2]
  rfl

variable [DecidableEq X] (e : Encounter L a c) (g : OrbitSupport.Chain L a c)
  (span : e.frame.Spans a) (b : Bench L lamp t) (clock : Period L (a,c) m)
include e g span b clock

theorem selected (spare : X × X) (ok : plan L lamp t (a,c) m ps load spare = some (qs,q)) :
    let us := unionLine ps load
    Timely L load qs ∧ Simulates L ps qs ∧ Simulates L us [q] ∧ Simulates L [q] qs ∧
    Simulates L qs us ∧ q ∈ (t,t)::qs ∧ ∀ rs, Fit L t us load rs → qs.length ≤ rs.length := by
  let us := unionLine ps load
  unfold plan at ok
  cases h : arrange L lamp t (a,c) m us load spare with
  | none => simp [us] at h; simp [h] at ok
  | some rs =>
    cases f : pilot L lamp t us m rs with
    | none => simp [us] at h f; simp [h,f] at ok
    | some p =>
      have e0 : (rs,p) = (qs,q) := by
        simp [us] at h f
        simpa [h,f] using ok
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj e0
      obtain ⟨⟨back,fast,_⟩,least⟩ := best e g span b clock spare h
      obtain ⟨i,j⟩ := lead b (flat e g.faithful span) (visits e g.faithful span t) clock f
      exact ⟨fast,Organization.through (subset (List.subset_append_left _ _))
        (Organization.through i j),i,j,back,List.mem_of_find?_eq_some f,least⟩

end UHM.Organization

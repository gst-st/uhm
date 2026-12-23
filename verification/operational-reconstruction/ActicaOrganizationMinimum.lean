import ActicaOrganizationPilot
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {a c : X} {ps qs : Path X} {m : Nat} {load : Load X}

def arrange (L : X → X → X) (lamp : X → Bool) (t : X) (d : X × X)
    (m : Nat) (ps : Path X) (load : Load X) (spare : X × X) :=
  let pool := shelf L lamp t d m ps spare
  seek pool (test L lamp t ps m load) (pool.length+1)

-- The candidate can run a whole survey and serve past windows.
-- It must not smuggle in an operation outside the acquired closure.
def Fit (L : X → X → X) (t : X) (ps : Path X) (load : Load X) (qs : Path X) :=
  Simulates L qs ps ∧ Meets L t ps load qs

variable [DecidableEq X] (e : Encounter L a c) (g : OrbitSupport.Chain L a c)
  (span : e.frame.Spans a) (b : Bench L lamp t) (clock : Period L (a,c) m)
include e g span b clock

theorem organize (ps : Path X) (load : Load X) (spare : X × X) :
    match arrange L lamp t (a,c) m ps load spare with
    | none => ∀ rs, ¬ Fit L t ps load rs
    | some qs => Fit L t ps load qs ∧ ∀ rs, Fit L t ps load rs → qs.length ≤ rs.length := by
  let pool := shelf L lamp t (a,c) m ps spare
  let check := test L lamp t ps m load
  have iff (rs : Path X) : check rs = true ↔ Meets L t ps load rs :=
    approved b (flat e g.faithful span) (visits e g.faithful span t) clock
  have small (rs : Path X) (ok : Fit L t ps load rs) :
      ∃ w, w.Sublist pool ∧ w.length ≤ rs.length ∧ check w = true := by
    obtain ⟨w,s,l,k⟩ := represent ((substituteShelf e g span b clock spare).mpr ok.1)
    exact ⟨w,s,l,(iff w).mpr (promote k ok.2)⟩
  have result := search pool check (pool.length+1)
  change match seek pool check (pool.length+1) with
    | none => ∀ rs, ¬ Fit L t ps load rs
    | some qs => Fit L t ps load qs ∧ ∀ rs, Fit L t ps load rs → qs.length ≤ rs.length
  cases eq : seek pool check (pool.length+1) with
  | none =>
    rw [eq] at result
    intro rs ok
    obtain ⟨w,s,_,yes⟩ := small rs ok
    exact Nat.not_succ_le_self _ (Nat.le_trans (result w s yes) s.length_le)
  | some qs =>
    rw [eq] at result
    have i : Includes L qs pool := fun p h => ⟨p,result.1.subset h,rfl⟩
    refine ⟨⟨(substituteShelf e g span b clock spare).mp i,(iff _).mp result.2.1⟩,?_⟩
    intro rs ok
    obtain ⟨w,s,l,yes⟩ := small rs ok
    exact Nat.le_trans (result.2.2.2 w s yes) l

theorem best (spare : X × X)
    (ok : arrange L lamp t (a,c) m ps load spare = some qs) :
    Fit L t ps load qs ∧ ∀ rs, Fit L t ps load rs → qs.length ≤ rs.length := by
  have cert := organize e g span b clock ps load spare
  rw [ok] at cert
  exact cert

end UHM.Organization

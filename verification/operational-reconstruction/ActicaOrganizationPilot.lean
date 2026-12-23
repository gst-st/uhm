import ActicaOrganizationPressure
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {p d : X × X} {ps qs rs : Path X} {m : Nat} {load : Load X}

-- For a singleton orbit, the marker itself is sufficient.
def pilot (L : X → X → X) (lamp : X → Bool) (t : X)
    (ps : Path X) (m : Nat) (qs : Path X) :=
  ((t,t)::qs).find? fun p =>
    let ws := layer L lamp t [p] m
    ps.all fun q => knows L lamp t ws [q]

def test (L : X → X → X) (lamp : X → Bool) (t : X)
    (ps : Path X) (m : Nat) (load : Load X) (qs : Path X) :=
  serves L lamp t load qs && (pilot L lamp t ps m qs).isSome

def Meets (L : X → X → X) (t : X) (ps : Path X) (load : Load X) (qs : Path X) :=
  Timely L load qs ∧ ∃ p ∈ (t,t)::qs, Simulates L ps [p]

theorem passive (b : Bench L lamp t) (i : p ∈ (t,t)::qs) : Simulates L [p] qs := by
  apply simulation.mpr
  intro v m
  have e := List.mem_singleton.mp m
  subst v
  rcases List.mem_cons.mp i with rfl|ok
  · exact ⟨[],by simp [Legal],funext fun x => (b.mirror t x).symm⟩
  exact ⟨[p],by simpa [Legal] using ok,rfl⟩

theorem approved (b : Bench L lamp t) (h : Flat L) (v : Visits L d t)
    (clock : Period L d m) :
    test L lamp t ps m load qs = true ↔ Meets L t ps load qs := by
  simp only [test,Bool.and_eq_true,timing b h v,pilot,List.find?_isSome,
    List.all_eq_true,Meets]
  refine and_congr_right fun _ => ?_
  exact ⟨fun ⟨p,i,g⟩ => ⟨p,i,simulation.mpr fun q m => (enough b h v clock [p] q).mp (g q m)⟩,
    fun ⟨p,i,g⟩ => ⟨p,i,fun q m => (enough b h v clock [p] q).mpr (simulation.mp g q m)⟩⟩

theorem lead (b : Bench L lamp t) (h : Flat L) (v : Visits L d t)
    (clock : Period L d m) (found : pilot L lamp t ps m qs = some p) :
    Simulates L ps [p] ∧ Simulates L [p] qs := by
  unfold pilot at found
  have ok := List.find?_some found
  exact ⟨simulation.mpr fun q k => (enough b h v clock [p] q).mp
    (List.all_eq_true.mp ok q k),passive b (List.mem_of_find?_eq_some found)⟩

theorem promote (keep : Includes L qs rs) (ok : Meets L t ps load qs) :
    Meets L t ps load rs := by
  obtain ⟨fast,p,i,g⟩ := ok
  refine ⟨faster keep fast,?_⟩
  rcases List.mem_cons.mp i with rfl|m
  · exact ⟨_,List.mem_cons_self,g⟩
  obtain ⟨q,n,e⟩ := keep p m
  refine ⟨q,List.mem_cons_of_mem _ n,Organization.through g (Includes.simulates ?_)⟩
  intro z j
  rw [List.mem_singleton.mp j]
  exact ⟨q,List.mem_singleton_self _,e⟩

end UHM.Organization

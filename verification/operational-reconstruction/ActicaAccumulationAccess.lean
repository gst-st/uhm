import ActicaAccumulationRack
import ActicaContactExhaustion
import ActicaInductionRevision
set_option autoImplicit false

/-! The meaning of a line is its action on an arbitrary witness.
Reuse the existing legal contact paths. No observation lamp or
comparison gate is needed for execution. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {p : X × X} {ps qs w : Path X} {t u : X}

def Includes (L : X → X → X) (ps qs : Path X) :=
  ∀ p ∈ ps, ∃ q ∈ qs, effect L p = effect L q

theorem Includes.keep (h : Includes L ps qs) (f : Legal ps w) :
    ∃ v, Legal qs v ∧ play L v = play L w := by
  induction w with
  | nil => exact ⟨[],by simp [Legal],rfl⟩
  | cons p w ih =>
    obtain ⟨q,inQ,same⟩ := h p (f p (by simp))
    obtain ⟨v,ok,eq⟩ := ih (fun i m => f i (List.mem_cons_of_mem _ m))
    refine ⟨q::v,fun i m => ?_,funext fun t => ?_⟩
    · rcases List.mem_cons.mp m with rfl|m
      · exact inQ
      exact ok i m
    rw [play,play,same,eq]

/-- A carrier may disappear if a whole program replaces it. -/
def Simulates (L : X → X → X) (ps qs : Path X) :=
  ∀ w, Legal ps w → ∃ v, Legal qs v ∧ play L v = play L w

theorem Includes.simulates (h : Includes L ps qs) : Simulates L ps qs :=
  fun _ => h.keep

theorem Simulates.mono (h : Simulates L ps qs) (r : Accessible L t ps u) :
    Accessible L t qs u := by
  obtain ⟨w,m,rfl⟩ := r
  obtain ⟨v,ok,eq⟩ := h w m
  exact ⟨v,ok,congrFun eq t⟩

theorem Includes.mono (h : Includes L ps qs) (r : Accessible L t ps u) :
    Accessible L t qs u := h.simulates.mono r

theorem prior (p : X × X) (ps : Path X) : Includes L ps (p::ps) :=
  fun q m => ⟨q,List.mem_cons_of_mem _ m,rfl⟩

theorem carrierChange (h : ps.map (effect L) = qs.map (effect L)) : Includes L ps qs := by
  intro p m
  have eq := List.mem_map_of_mem (f := effect L) m
  rw [h] at eq
  obtain ⟨q,n,e⟩ := List.mem_map.mp eq
  exact ⟨q,n,e.symm⟩

theorem delays (law : Law L) (ages : List ((X × X) × Nat)) :
    (ages.map (fun z => ContactTrace.wait L z.1 z.2)).map (effect L) =
      (ages.map Prod.fst).map (effect L) := by
  induction ages with
  | nil => rfl
  | cons z zs ih => simp only [List.map_cons,ContactTrace.stable law.consistency,ih]

theorem route (h : Flat L) (w : Path X) (p : X × X) (t : X) :
    play L w (effect L p t) = effect L p (play L w t) := by
  induction w with
  | nil => rfl
  | cons q qs ih =>
    rw [play,ih,play,h q p]

theorem commute (h : Flat L) (u v : Path X) (t : X) :
    play L u (play L v t) = play L v (play L u t) := by
  induction v with
  | nil => rfl
  | cons p ps ih => rw [play,route h,ih,play]

theorem add (ok : p ∈ ps) (r : Accessible L t ps u) :
    Accessible L t ps (effect L p u) := by
  obtain ⟨w,m,rfl⟩ := r
  refine ⟨p::w,fun q h => ?_,rfl⟩
  rcases List.mem_cons.mp h with rfl|h
  · exact ok
  exact m q h

theorem root (ps : Path X) (t : X) : Accessible L t ps t :=
  ⟨[],by simp [Legal],rfl⟩

end UHM.Accumulation

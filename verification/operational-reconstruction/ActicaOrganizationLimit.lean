import ActicaOrganizationCapacity
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {t : X} {q : X × X} {n : Nat} {ps : Path X}

def ReadyForAny (L : X → X → X) (t : X) (q : X × X) (ps : Path X) (k : Nat) :=
  ∀ y, Accessible L t [q] y → WithinSteps L t ps k y

theorem limit (h : Flat L) (law : Law L) (clock : Period L q n)
    {k : Nat} (all : ReadyForAny L t q ps k) : n ≤ room ps.length k := by
  have tour : Tour (effect L q) t n :=
    ⟨clock.pos,clock.back t,fun i pos lt eq =>
      (Nat.ne_of_gt pos) (clock.distinct t i 0 lt clock.pos eq)⟩
  obtain ⟨ys,len,covers⟩ := bound h t ps k
  have sub : walk (effect L q) t n ⊆ ys := by
    intro y mem
    obtain ⟨i,m,e⟩ := List.mem_map.mp mem
    exact covers _ (all y ((clock.range t y).mpr ⟨i,List.mem_range.mp m,e⟩))
  have le := OperationalNetwork.ChangeSpectrum.Gap.subsetLength
    (tour.once ((law.cancel _).comp (law.cancel _))) sub
  rwa [walk,List.length_map,List.length_range,len] at le

theorem immediate (h : Flat L) (law : Law L) (clock : Period L q n)
    (all : ReadyForAny L t q ps 1) : n ≤ ps.length+1 :=
  by simpa only [(edges ps.length).2] using limit h law clock all

theorem single (h : Flat L) (law : Law L) (clock : Period L q n)
    (t : X) (k : Nat) : ReadyForAny L t q [q] k ↔ n ≤ k+1 := by
  constructor
  · intro all
    simpa only [List.length_singleton,(edges k).1] using limit h law clock all
  intro le y r
  obtain ⟨i,lt,rfl⟩ := (clock.range t y).mp r
  have route (j : Nat) : ∃ w, Legal [q] w ∧ w.length = j ∧ play L w t = run L q t j := by
    induction j with
    | zero => exact ⟨[],by simp [Legal],rfl,rfl⟩
    | succ j ih =>
      obtain ⟨w,a,b,c⟩ := ih
      refine ⟨q::w,?_,congrArg Nat.succ b,congrArg (effect L q) c⟩
      intro z m
      rcases List.mem_cons.mp m with rfl|m
      · exact List.mem_cons_self
      exact a z m
  obtain ⟨w,a,b,c⟩ := route i
  exact ⟨w,a,by omega,c⟩

end UHM.Organization

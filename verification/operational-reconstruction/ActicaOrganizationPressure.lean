import ActicaOrganizationRepresentation
set_option autoImplicit false

/-! Each tick carries a pair of observations or a quiet interval.
An arrival starts a new window. Work is released only after the
observed window closes, with no assumption about its repetition. -/
namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {p d : X × X} {ps qs : Path X} {m : Nat}

abbrev Load (X : Type) := List ((X × X) × Nat)

def pulse (L : X → X → X) (r s : X × X) (log : Load X) : Option (X × X) → Load X
  | some (y,z) => (residual L r s y z 0,1)::log
  | none => match log with
    | [] => []
    | (p,n)::xs => (p,n+1)::xs

def windows (L : X → X → X) (r s : X × X) (events : List (Option (X × X))) :=
  events.foldl (pulse L r s) []

theorem positiveWindow (r s : X × X) (events : List (Option (X × X))) :
    ∀ a ∈ windows L r s events, 0 < a.2 := by
  have step (u : Load X) (h : ∀ a ∈ u, 0 < a.2) (v : Option (X × X)) :
      ∀ a ∈ pulse L r s u v, 0 < a.2 := by
    cases v with
    | some p => exact fun a i => (List.mem_cons.mp i).elim (by rintro rfl; exact Nat.succ_pos 0) (h a)
    | none =>
      cases u with
      | nil => exact h
      | cons z zs =>
        intro a i
        rcases List.mem_cons.mp i with rfl|tail
        · exact Nat.succ_pos _
        exact h a (List.mem_cons_of_mem _ tail)
  have aux (u : Load X) (h : ∀ a ∈ u, 0 < a.2) :
      ∀ a ∈ events.foldl (pulse L r s) u, 0 < a.2 := by
    induction events generalizing u with
    | nil => exact h
    | cons e es ih => exact ih _ (step u h e)
  exact aux [] (by simp)

def Timely (L : X → X → X) (load : Load X) (qs : Path X) :=
  ∀ a ∈ load, ∃ w, Legal qs w ∧ w.length ≤ a.2 ∧ play L w = effect L a.1

def serves (L : X → X → X) (lamp : X → Bool) (t : X) (load : Load X) (qs : Path X) :=
  load.all fun a => offers L lamp t qs a.2 a.1

theorem timing (b : Bench L lamp t) (h : Flat L) (v : Visits L d t)
    (load : Load X) (qs : Path X) :
    serves L lamp t load qs = true ↔ Timely L load qs := by
  simp only [serves,List.all_eq_true,offer b]
  constructor
  · intro ok a i
    obtain ⟨w,l,len,e⟩ := ok a i
    exact ⟨w,l,len,(oneWitness h v w [a.1]).mp e⟩
  intro ok a i
  obtain ⟨w,l,len,e⟩ := ok a i
  exact ⟨w,l,len,congrFun e t⟩

theorem faster {load : Load X} (keep : Includes L ps qs) (old : Timely L load ps) :
    Timely L load qs := by
  intro a i
  obtain ⟨w,f,k,e⟩ := old a i
  obtain ⟨u,m,l,g⟩ := Accumulation.replace (fun p j => .inr (by
    obtain ⟨q,h,b⟩ := keep p j
    exact ⟨q,h,b.symm⟩) : Immediate L ps qs) f
  exact ⟨u,m,Nat.le_trans l k,g.trans e⟩

end UHM.Organization

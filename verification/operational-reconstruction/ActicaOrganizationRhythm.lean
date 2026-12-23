import ActicaOrganizationService
set_option autoImplicit false

/-! The cadence comes from an advancing marker. No supplied period
or deadline. The history is temporary. The next round keeps only
resident instructions and uses the same reference instrument. -/
namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {d r s : X × X} {m : Nat}

structure Register (X : Type) where
  probe : X
  count : Nat
  demands : Load X

def empty (t : X) : Register X := ⟨t,0,[]⟩

def tick (L : X → X → X) (d r s : X × X) (u : Register X) (z : Option (X × X)) :
    Register X := ⟨effect L d u.probe,u.count+1,pulse L r s u.demands z⟩

def close (L : X → X → X) (lamp : X → Bool) (t : X) (d s : X × X)
    (ps : Path X) (u : Register X) :=
  if lamp u.probe then plan L lamp t d u.count ps u.demands s else none

theorem state (L : X → X → X) (d r s : X × X) (t : X)
    (xs : List (Option (X × X))) :
    xs.foldl (tick L d r s) (empty t) =
      ⟨run L d t xs.length,xs.length,windows L r s xs⟩ := by
  have go (x : X) (n : Nat) (log : Load X) :
      xs.foldl (tick L d r s) ⟨x,n,log⟩ =
        ⟨run L d x xs.length,n+xs.length,xs.foldl (pulse L r s) log⟩ := by
    induction xs generalizing x n log with
    | nil => rfl
    | cons z xs ih =>
      rw [List.foldl_cons,tick,ih,List.length_cons,List.foldl_cons,
        show xs.length+1 = 1+xs.length by omega,later]
      rw [show n+1+xs.length = n+(1+xs.length) by omega]
      rfl
  simpa only [empty,windows,Nat.zero_add] using go t 0 []

theorem boundary (b : Bench L lamp t) (clock : Period L d m) (r s : X × X)
    (xs : List (Option (X × X))) (pos : 0 < xs.length) (le : xs.length ≤ m) :
    lamp (xs.foldl (tick L d r s) (empty t)).probe = true ↔ xs.length = m := by
  rw [state]
  change lamp (run L d t xs.length) = true ↔ _
  constructor
  · intro hit
    by_cases e : xs.length = m
    · exact e
    exact False.elim ((Nat.ne_of_gt pos) (clock.distinct t _ 0 (Nat.lt_of_le_of_ne le e)
      clock.pos (b.single _ _ hit b.on)))
  intro eq
  rw [eq,clock.back,b.on]

theorem lengthPulse (L : X → X → X) (r s : X × X)
    (past : Load X) (y z : X) (m : Nat) :
    ((List.replicate m none).foldl (pulse L r s)
      (pulse L r s past (some (y,z)))) =
      (residual L r s y z 0,m+1)::past := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [List.replicate_succ',List.foldl_append,ih]
    rfl

end UHM.Organization

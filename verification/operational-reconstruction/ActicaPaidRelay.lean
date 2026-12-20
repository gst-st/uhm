import ActicaReciprocalRelay
set_option autoImplicit false

/-! Test return of the two addresses by actual production. The resource
is supplied by the experiment, not taken from the certificate. -/
namespace UHM.Source.Feedback.Transmission
open Pool SelfTrace ActicaSupport
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema

variable {M : AutRealObj} {S : Actica13Sig} {c : Nat → S.C.Obj}
  {C : SelfReproCert M} {x : State M} {place : State M → S.C.Obj} {r : Rule}

def issue (C : SelfReproCert M) (x : State M) (p : Nat → M.R) (i j : Nat) :=
  M.prod (history C x j).val (M.desc (history C x i).val) (p j)

/-- Either recipient can supply the two ordered outputs. Check both
diagonal calls since both addresses participate in the encounter. -/
def returns (C : SelfReproCert M) (x : State M) (p : Nat → M.R) (i : Nat) :=
  issue C x p i i = some (history C x (i+1)).val ∧
  issue C x p (i+1) (i+1) = some (history C x (i+2)).val ∧
  (issue C x p (i+1) i = some (history C x (i+2)).val ∨
   issue C x p i (i+1) = some (history C x (i+1)).val)

theorem funded (link : Link S c C x r.act place) (ord : OrderedRay S c)
    (fuel : Cross C x r.act) (sound : Sound C x) (p : Nat → M.R) (i : Nat) :
    returns C x p i ↔ usable C x i (p i) ∧ usable C x (i+1) (p (i+1)) ∧
      fresh (i+1) ∈ litter i (fresh i) (reciprocal r) := by
  have diag (k : Nat) :
      issue C x p k k = some (history C x (k+1)).val ↔ usable C x k (p k) := by
    refine ⟨fun hit => sound k _ (Option.isSome_iff_exists.mpr ⟨_,hit⟩),fun ok => ?_⟩
    rw [issue,(fuel k k _ ok).2,r.law.sync]
  rw [returns,diag,diag,recycled]
  have extract (l : usable C x i (p i)) (h : usable C x (i+1) (p (i+1))) :
      (issue C x p (i+1) i = some (history C x (i+2)).val ∨
       issue C x p i (i+1) = some (history C x (i+1)).val) ↔ ¬ Together r.act i (i+1) := by
    simp only [issue,(fuel (i+1) i _ l).2,(fuel i (i+1) _ h).2,Option.some.injEq,
      ages link ord,Together]
    have a := r.law.retain i (i+1)
    have b := r.law.command (show i ≤ i+1 from Nat.le_succ _) (i+1)
    have d := r.law.command (show i ≤ i+1 from Nat.le_succ _) i
    have g := r.law.signal (i+1) (show i ≤ i+1 from Nat.le_succ _)
    rw [r.law.sync] at b d g
    constructor
    · rintro (eq|eq) ⟨lo,hi⟩ <;> omega
    intro miss
    by_cases same : r.act (i+1) i = i+1
    · have ne : r.act i (i+1) ≠ i+1+1 := fun eq => miss ⟨eq,same⟩
      exact Or.inr (by omega)
    exact Or.inl (by omega)
  exact ⟨fun ⟨l,h,k⟩ => ⟨l,h,(extract l h).mp k⟩,fun ⟨l,h,k⟩ => ⟨l,h,(extract l h).mpr k⟩⟩

theorem sustained (link : Link S c C x r.act place) (ord : OrderedRay S c)
    (fuel : Cross C x r.act) (sound : Sound C x) (p : Nat → M.R) (s : Nat) :
    (∀ t, returns C x p (s+t)) ↔
      (∀ t, usable C x (s+t) (p (s+t))) ∧ (relay s (fun _ => r)).Advantage := by
  rw [relay_iff]
  refine ⟨fun h => ⟨fun t => ((funded link ord fuel sound p _).mp (h t)).1,
    fun t => ((funded link ord fuel sound p _).mp (h t)).2.2⟩,?_⟩
  rintro ⟨live,test⟩ t
  exact (funded link ord fuel sound p _).mpr ⟨live t,live (t+1),test t⟩

end UHM.Source.Feedback.Transmission

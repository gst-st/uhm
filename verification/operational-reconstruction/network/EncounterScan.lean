import EncounterRecurrence
import EncounterOrbit
set_option autoImplicit false

/-! Autonomous tests from a single seed. A collision never changes the
route of the marker. Only the probe is switched, by physical coincidence. -/
namespace UHM.EncounterScan
open EncounterRecurrence ContactTransport OperationalNetwork.Actica.Autonomy

variable {X D : Type} (S : D → D) (site : D → X) (G H : X → X)
variable [DecidableEq X]

def step (s : D × X) : D × X :=
  (S s.1,if s.2 = site s.1 then H s.2 else G s.2)

def Repeatable (d : D) := ∀ z, Returns (step S site G H) (d,z)

variable {S site G H} {d : D}

/-- If the two responses differ at the occupied site, a second
probe on the reference route merges with the first in one step. -/
theorem forced (onto : Function.Surjective G) (h : Repeatable S site G H d) :
    H (site d) = G (site d) := by
  obtain ⟨z,e⟩ := onto (H (site d))
  by_cases a : z = site d
  · exact e.symm.trans (congrArg G a)
  · have hit : step S site G H (d,z) = step S site G H (d,site d) := by
      simp only [step,ite_eq_right a,ite_true,e]
    exact False.elim (a (congrArg Prod.snd (disjoint (h z) (h _) hit)))

theorem free (eq : H (site d) = G (site d)) (z : X) :
    step S site G H (d,z) = (S d,G z) := by
  by_cases a : z = site d
  · subst z
    simp [step,eq]
  · simp [step,a]

/-- All probes reach the next slice, so no restart there is needed. -/
theorem pass (onto : Function.Surjective G) (h : Repeatable S site G H d) :
    Repeatable S site G H (S d) := by
  intro z
  obtain ⟨w,rfl⟩ := onto z
  obtain ⟨i,ret⟩ := h w
  rw [← free (S := S) (forced onto h)]
  refine ⟨i,?_⟩
  change run (step S site G H) (i+1) (run (step S site G H) 1 (d,w)) = _
  rw [← append,Nat.add_comm,append,ret]
  rfl

theorem along (onto : Function.Surjective G) (h : Repeatable S site G H d) (n : Nat) :
    H (site (run S n d)) = G (site (run S n d)) := by
  apply forced onto
  induction n with
  | zero => exact h
  | succ n ih => rw [append]; exact pass onto ih

theorem exactScan (onto : Function.Surjective G) (cycle : Returns S d) (base : Cyclic G) :
    Repeatable S site G H d ↔ ∀ n, H (site (run S n d)) = G (site (run S n d)) := by
  refine ⟨fun h => along onto h,fun eq z => ?_⟩
  have path (n : Nat) : run (step S site G H) n (d,z) = (run S n d,run G n z) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [append,ih,append S,append G]
      exact free (eq n) _
  have repeatBack {Y : Type} {F : Y → Y} {y : Y} {n : Nat}
      (r : run F n y = y) (k : Nat) : run F (k*n) y = y := by
    induction k with
    | zero => rw [Nat.zero_mul]; rfl
    | succ k ih => rw [Nat.succ_mul,append,ih,r]
  obtain ⟨i,u⟩ := cycle
  obtain ⟨j,v⟩ := base z
  refine ⟨(i+1)*j+i,?_⟩
  rw [path,Nat.add_assoc,← Nat.mul_succ,repeatBack v,Nat.mul_comm,repeatBack u]

section
omit [DecidableEq X]
variable (p : Mirror X)
def turn (d : Bool × X) : Bool × X :=
  if d.1 then (false,p.B d.2) else (true,p.A d.2)

def back (d : Bool × X) : Bool × X :=
  if d.1 then (false,p.A d.2) else (true,p.B d.2)

theorem undo (s : Bool × X) : back p (turn p s) = s := by
  rcases s with ⟨_|_,z⟩ <;> simp [turn,back,p.left,p.right]

theorem spin (xs : List X) (cover : ∀ z, z ∈ xs) : Cyclic (turn p) := by
  apply periodic (xs.map (Prod.mk false) ++ xs.map (Prod.mk true)) _
    (Function.LeftInverse.injective (undo p))
  rintro ⟨_|_,z⟩ <;> simp [cover]

def Visits (x z : X) := ∃ n, (run (turn p) n (false,x)).2 = z

theorem covers {x : X} (cycle : Returns (turn p) (false,x)) (z : X) :
    Visits p x z ↔ p.Reaches x z := by
  constructor
  · rintro ⟨n,rfl⟩
    induction n with
    | zero => exact .start
    | succ n ih =>
      rw [append]
      change p.Reaches x (turn p (run (turn p) n (false,x))).2
      unfold turn
      split
      · exact .right ih
      · exact .left ih
  · have both (w : X) (h : Visits p x w) : Visits p x (p.A w) ∧ Visits p x (p.B w) := by
      obtain ⟨n,rfl⟩ := h
      let d := run (turn p) n (false,x)
      obtain ⟨k,ret⟩ := cycle
      have prev : turn p (run (turn p) (n+k) (false,x)) = d := by
        change run (turn p) 1 _ = _
        rw [← append,Nat.add_assoc,Nat.add_comm n,append,ret]
      have next : Visits p x (turn p d).2 := ⟨n+1,by rw [append]; rfl⟩
      have last : Visits p x (back p d).2 := by
        refine ⟨n+k,?_⟩
        exact congrArg Prod.snd ((undo p _).symm.trans (congrArg (back p) prev))
      change Visits p x (p.A d.2) ∧ Visits p x (p.B d.2)
      cases e : d.1 <;> simp [turn,back,e] at next last
      · exact ⟨next,last⟩
      · exact ⟨last,next⟩
    intro path
    induction path with
    | start => exact ⟨0,rfl⟩
    | left _ ih => exact (both _ ih).1
    | right _ ih => exact (both _ ih).2

end

variable (p : Mirror X)
theorem component (xs : List X) (cover : ∀ z, z ∈ xs) (g : OpenContact.Permutes G) (x : X) :
    Repeatable (turn p) Prod.snd G H (false,x) ↔ ∀ z, p.Reaches x z → H z = G z := by
  have cycle := spin p xs cover (false,x)
  rw [exactScan g.2 cycle (periodic xs cover g.1)]
  exact ⟨fun h z path => by obtain ⟨n,rfl⟩ := (covers p cycle z).mpr path; exact h n,
    fun h n => h _ ((covers p cycle _).mp ⟨n,rfl⟩)⟩

end UHM.EncounterScan

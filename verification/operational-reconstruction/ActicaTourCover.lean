import ActicaTourCycle
set_option autoImplicit false

/-! Exact coverage of the joint repertoire of a bank. One turn emits
one pair, including the initial position but not the final return. -/
namespace UHM.Organization.JointTour
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {d r q : X × X} {m n : Nat}
  {F : X → X} {ps : Path X}

theorem cover (h : Flat L) (all : ∀ x, Visits L d x)
    (cd : Period L d m) (cq : Period L q n) (hs : Sends F (effect L d) (effect L r))
    (pack : Simulates L ps [q]) (expand : Simulates L [q] ps) (x u v : X) :
    Joint L d r ps x (F x) u v ↔
      ∃ k, k < m*n ∧ (atStep L d r q n x (F x) k).1 = (u,v) := by
  rw [fiber h (all x) hs]
  constructor
  · intro found
    obtain ⟨i,hi,hit⟩ := (cd.range x u).mp ((positive d x u).mpr (all x u))
    obtain ⟨j,hj,next⟩ := (cq.range _ _).mp
      ((shifted cq _ _ ((n-1)*i)).mpr (pack.mono found))
    refine ⟨n*i+j,?_,?_⟩
    · have le := Nat.mul_le_mul_left n hi
      rw [Nat.mul_succ] at le
      rw [Nat.mul_comm m]
      omega
    rw [position h _ _ _ _ _ _ _ hj,site,← hs.path,hit,next]
  rintro ⟨k,small,hit⟩
  obtain ⟨i,j,_,hj,rfl⟩ := window cq.pos small
  rw [position h _ _ _ _ _ _ _ hj,site,← hs.path] at hit
  obtain ⟨rfl,rfl⟩ := Prod.mk.inj hit
  exact expand.mono ((shifted cq _ _ _).mp ((cq.range _ _).mpr ⟨j,hj,rfl⟩))

def samples (L : X → X → X) (d r q : X × X) (n : Nat) (x y : X) (steps : Nat) :=
  (List.range steps).map fun k => (atStep L d r q n x y k).1

private theorem fresh {Y : Type} (f : Nat → Y) (len : Nat)
    (sep : ∀ i j, i < len → j < len → f i = f j → i = j) :
    ((List.range len).map f).Nodup := by
  induction len with
  | zero => exact List.nodup_nil
  | succ k ih =>
    rw [List.range_succ,List.map_append,List.map_singleton]
    refine List.nodup_append.mpr
      ⟨ih (fun i j hi hj => sep i j (Nat.lt_succ_of_lt hi) (Nat.lt_succ_of_lt hj)),
        List.pairwise_singleton _ _,?_⟩
    intro a ma b mb eq
    obtain ⟨i,small,rfl⟩ := List.mem_map.mp ma
    have lt := List.mem_range.mp small
    exact Nat.ne_of_lt lt (sep i k (Nat.lt_succ_of_lt lt) (Nat.lt_succ_self _)
      (eq.trans (List.mem_singleton.mp mb)))

theorem exactTour (h : Flat L) (all : ∀ x, Visits L d x)
    (cd : Period L d m) (cq : Period L q n) (wrap : ∀ t, run L q t m = t)
    (hs : Sends F (effect L d) (effect L r))
    (pack : Simulates L ps [q]) (expand : Simulates L [q] ps) (x : X) :
    let tour := samples L d r q n x (F x) (m*n)
    tour.length = m*n ∧ tour.Nodup ∧
      (∀ u v, (u,v) ∈ tour ↔ Joint L d r ps x (F x) u v) ∧
      atStep L d r q n x (F x) (m*n) = ((x,F x),0) := by
  refine ⟨by simp [samples],?_,?_,finish h cd cq wrap hs x⟩
  · exact fresh _ _ fun _ _ => once h cd cq r x (F x)
  intro u v
  simp only [samples,List.mem_map,List.mem_range]
  exact (cover h all cd cq hs pack expand x u v).symm

/-- This lower bound applies even to a different mechanism if it emits
one pair per turn. It does not count search or the elementary contacts. -/
theorem least (h : Flat L) (all : ∀ x, Visits L d x)
    (cd : Period L d m) (cq : Period L q n) (wrap : ∀ t, run L q t m = t)
    (hs : Sends F (effect L d) (effect L r))
    (pack : Simulates L ps [q]) (expand : Simulates L [q] ps)
    (x : X) (ys : List (X × X)) (complete : ∀ u v, Joint L d r ps x (F x) u v → (u,v) ∈ ys) :
    m*n ≤ ys.length := by
  obtain ⟨len,unique,exactly,_⟩ := exactTour h all cd cq wrap hs pack expand x
  rw [← len]
  apply OperationalNetwork.ChangeSpectrum.Gap.subsetLength unique
  rintro ⟨u,v⟩ seen
  exact complete u v ((exactly u v).mp seen)

end UHM.Organization.JointTour

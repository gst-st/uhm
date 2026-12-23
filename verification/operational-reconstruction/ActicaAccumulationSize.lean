import ActicaAccumulationOdd
import SevenGap
set_option autoImplicit false

/-! New independent operations are expensive even though writing
one more record is cheap. The proof exhibits three disjoint copies
of every previously accessible set. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {ps : Path X} {p : X × X} {x : X}

theorem triple (law : Law L) (h : Flat L) (o : Odd L)
    (fresh : ¬ Accessible L x ps (effect L p x)) (xs : List X)
    (nd : xs.Nodup) (seen : ∀ t ∈ xs, Accessible L x ps t) :
    ∃ ys : List X, ys.Nodup ∧ (∀ t ∈ ys, Accessible L x (p::ps) t) ∧
      ys.length = xs.length * 3 := by
  let f := effect L p
  have inj : Function.Injective f := (law.cancel p.2).comp (law.cancel p.1)
  let ys := xs.map f
  let zs := ys.map f
  have sep (t : X) (ht : t ∈ xs) : ¬ Accessible L x ps (f t) :=
    fun hit => fresh (returnToRoot h o (seen t ht) hit)
  have jump (t : X) (ht : t ∈ xs) : ¬ Accessible L x ps (f (f t)) := by
    intro hit
    obtain ⟨w,legal,rfl⟩ := seen t ht
    obtain ⟨k,period⟩ := o w
    have rev := power legal hit (2*k)
    have back (n : Nat) : Nat.repeat (play L w) n (f (f (point L x w))) =
        f (f (Nat.repeat (play L w) (n+1) x)) := by
      induction n with
      | zero => rfl
      | succ n ih =>
        rw [Nat.repeat,ih]
        unfold f
        rw [route h,route h]
        rfl
    rw [back,period] at rev
    exact fresh (halve h o rev)
  have once : ys.Nodup := nd.map f (fun _ _ ne eq => ne (inj eq))
  have again : zs.Nodup := once.map f (fun _ _ ne eq => ne (inj eq))
  have one : (xs ++ ys).Nodup := by
    refine List.nodup_append.mpr ⟨nd,once,?_⟩
    intro t ht u hu eq
    obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hu
    exact sep v hv (eq ▸ seen t ht)
  have all : (xs ++ ys ++ zs).Nodup := by
    refine List.nodup_append.mpr ⟨one,again,?_⟩
    intro t ht u hu eq
    obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hu
    obtain ⟨w,hw,rfl⟩ := List.mem_map.mp hv
    rcases List.mem_append.mp ht with m|m
    · exact jump w hw (eq ▸ seen t m)
    obtain ⟨r,hr,rfl⟩ := List.mem_map.mp m
    exact sep w hw ((inj eq) ▸ seen r hr)
  refine ⟨_,all,?_,by simp only [ys,zs,List.length_append,List.length_map]; omega⟩
  intro t m
  rcases List.mem_append.mp m with part|last
  · rcases List.mem_append.mp part with origin|first
    · exact (prior p ps).mono (seen t origin)
    obtain ⟨v,hv,rfl⟩ := List.mem_map.mp first
    exact add List.mem_cons_self ((prior p ps).mono (seen v hv))
  obtain ⟨v,hv,rfl⟩ := List.mem_map.mp last
  obtain ⟨w,hw,rfl⟩ := List.mem_map.mp hv
  exact add List.mem_cons_self (add List.mem_cons_self ((prior p ps).mono (seen w hw)))

/-- Count only strict extensions. The test excludes even long
compositions of earlier records. Silent and redundant writes may
occur between any two such extensions. -/
inductive History (L : X → X → X) (x : X) : Path X → Nat → Prop
  | empty : History L x [] 0
  | keep {ps qs n} : History L x ps n → Simulates L ps qs → History L x qs n
  | grow {ps p n} : History L x ps n → (¬ Accessible L x ps (effect L p x)) →
      History L x (p::ps) (n+1)

theorem volume (law : Law L) (h : Flat L) (o : Odd L) {n : Nat}
    (history : History L x ps n) :
    ∃ ys : List X, ys.Nodup ∧ (∀ t ∈ ys, Accessible L x ps t) ∧ ys.length = 3^n := by
  induction history with
  | empty => exact ⟨[x],by simp,by simpa using (root (L := L) [] x),rfl⟩
  | keep _ keep ih =>
    obtain ⟨ys,nd,reach,len⟩ := ih
    exact ⟨ys,nd,fun t m => keep.mono (reach t m),len⟩
  | grow _ fresh ih =>
    obtain ⟨ys,nd,reach,len⟩ := ih
    obtain ⟨zs,nz,hz,count⟩ := triple law h o fresh ys nd reach
    exact ⟨zs,nz,hz,by rw [count,len,Nat.pow_succ]⟩

theorem capacity (law : Law L) (h : Flat L) (o : Odd L) {n : Nat}
    (history : History L x ps n) (xs : List X) (full : ∀ t, t ∈ xs) :
    3^n ≤ xs.length := by
  obtain ⟨ys,nd,_,len⟩ := volume law h o history
  rw [← len]
  exact OperationalNetwork.ChangeSpectrum.Gap.subsetLength nd (fun {_} _ => full _)

end UHM.Accumulation

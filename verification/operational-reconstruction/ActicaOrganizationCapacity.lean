import ActicaOrganizationRhythm
set_option autoImplicit false

/-! Routes are counted up to commutation. Two different multiplicity
vectors may still collide, so the counting bound is only necessary. -/
namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {p : X × X} {ps w : Path X}

def room : Nat → Nat → Nat
  | 0, _ => 1
  | _+1, 0 => 1
  | k+1, n+1 => room k (n+1) + room (k+1) n

theorem peel (h : Flat L) (ok : Legal (p::ps) w) :
    Legal ps w ∨ ∃ v, Legal (p::ps) v ∧ v.length+1 = w.length ∧
      ∀ x, play L w x = effect L p (play L v x) := by
  induction w with
  | nil => exact .inl (by simp [Legal])
  | cons q w ih =>
    have rest : Legal (p::ps) w := fun z i => ok z (List.mem_cons_of_mem _ i)
    rcases List.mem_cons.mp (ok q List.mem_cons_self) with rfl|old
    · exact .inr ⟨w,rest,rfl,fun _ => rfl⟩
    rcases ih rest with tail|⟨v,m,len,eq⟩
    · refine .inl fun z i => ?_
      rcases List.mem_cons.mp i with rfl|k
      · exact old
      exact tail _ k
    refine .inr ⟨q::v,?_,congrArg Nat.succ len,fun x => ?_⟩
    · intro z i
      rcases List.mem_cons.mp i with rfl|k
      · exact List.mem_cons_of_mem _ old
      exact m _ k
    rw [play,play,eq,h q p]

theorem bound (h : Flat L) (t : X) (ps : Path X) (n : Nat) :
    ∃ ys : List X, ys.length = room ps.length n ∧ ∀ z, WithinSteps L t ps n z → z ∈ ys := by
  induction ps generalizing n with
  | nil =>
    refine ⟨[t],by simp [room],?_⟩
    rintro z ⟨w,l,_,rfl⟩
    cases w with
    | nil => exact List.mem_cons_self
    | cons p w => exact False.elim (List.not_mem_nil (l p List.mem_cons_self))
  | cons p ps ih =>
    induction n with
    | zero =>
      refine ⟨[t],by simp [room],?_⟩
      rintro z ⟨w,_,k,rfl⟩
      rw [List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero k)]
      exact List.mem_cons_self
    | succ n earlier =>
      obtain ⟨ys,len,cov⟩ := ih (n+1)
      obtain ⟨zs,l,inc⟩ := earlier
      refine ⟨ys ++ zs.map (effect L p),?_,?_⟩
      · rw [List.length_append,List.length_map,len,l,List.length_cons,room]
      rintro z ⟨w,leg,size,rfl⟩
      rcases peel h leg with old|⟨v,m,k,eq⟩
      · exact List.mem_append.mpr (.inl (cov _ ⟨w,old,size,rfl⟩))
      exact List.mem_append.mpr (.inr (List.mem_map.mpr ⟨play L v t,
        inc _ ⟨v,m,by omega,rfl⟩,(eq t).symm⟩))

theorem edges (n : Nat) : room 1 n = n+1 ∧ room n 1 = n+1 := by
  induction n with
  | zero => simp [room]
  | succ n ih =>
    constructor
    · rw [room,room,ih.1]; omega
    rw [room,room,ih.2]

end UHM.Organization

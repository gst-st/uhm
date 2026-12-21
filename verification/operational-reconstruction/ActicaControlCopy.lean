import ActicaControlNetwork
import ActicaRetainedCopy
set_option autoImplicit false

/-! Operational reproduction is quantified over encodings, decoders,
partitions and common programs. A single witness of asymmetric feasibility
suffices. Conversely even arbitrary recoding cannot avoid such a witness. -/
namespace UHM.ControlCopy
open BondTree ContactField SingleContact ControlBit ControlOrder ControlNetwork
open RetainedCopy MotionLaw
variable {V : Type} [DecidableEq V] {K : Field V → Bool} {e : Edge V}
    {vs : List V} {es : List (Edge V)}

def CanCopy (K : Field V → Bool) (es : List (Edge V)) :=
  ∃ P R E C D z w, Partition P R E ∧ (∀ a ∈ w, a ∈ es) ∧
    (∀ b x, Ready P C z b x → K x = true) ∧
    Copies P R C D z (fun x => play (act K) x w)

theorem cost (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (K : Field V → Bool) (e : Edge V)
    (x : Field V) :
    mass vs (fun _ => true) (act K e x) = mass vs (fun _ => true) x := by
  rcases local_act K e x with wait|go
  · rw [wait]
  rw [go]
  exact (mass_exchange_iff nd _ ⟨all _,all _⟩ _ _).mpr (.inl rfl)

theorem activated (h : FallingEdgeOn K (act K e)) : Barrier K e := by
  obtain ⟨u,v,i,j,p,q,_,on,rest,x,y⟩ := h
  cases a : K (exchange e u) with
  | false => exact ⟨u,p,a⟩
  | true =>
    cases b : K (exchange e v) with
    | false => exact ⟨v,q,b⟩
    | true =>
      have le : Below u v := by
        intro k ok
        by_cases t : k = i
        · rw [t,on]
        exact (rest k t).symm.trans ok
      have rel : Below (exchange e u) (exchange e v) := by
        intro t
        unfold exchange
        split
        · exact le _
        split <;> exact le _
      unfold act at x y
      rw [admitted p a] at x
      rw [admitted q b] at y
      exact False.elim (Bool.noConfusion ((rel j x).symm.trans y))

theorem first {P R E : List V} {C D : Code} {z : Field V} {w : List (Edge V)}
    (part : Partition P R E) (down : Down K)
    (valid : ∀ b x, Ready P C z b x → K x = true)
    (copy : Copies P R C D z (fun x => play (act K) x w)) :
    ∃ x y before a after, Ready P C z false x ∧ Ready P C z true y ∧
      FirstExpansion (P ++ R ++ E) (act K) x y w before a after ∧ Barrier K a := by
  obtain ⟨x,y,l,a,r,p,q,g,h⟩ := first_context_on part down valid
    (fun _ _ => safe K _) (fun t _ s _ => cost part.nodup part.full K t s) copy
  exact ⟨x,y,l,a,r,p,q,g,activated h⟩

theorem from_switch (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (mem : e ∈ es)
    {x : Field V} {k : V} (h : Switch K e (act K e) x k) : CanCopy K es := by
  let E := vs.filter fun i => decide (i ≠ k ∧ i ≠ e.1)
  let C : Code := fun b s => s = [b]
  let D : Code := fun b s => s = [if b then x e.1 else x e.2]
  obtain ⟨off,on,left,right,_⟩ := response h
  obtain ⟨u,low,ne,ok,add,_,_⟩ := h
  have part : Partition [k] [e.1] E := by
    constructor
    · have n := nd.filter (fun i => decide (i ≠ k ∧ i ≠ e.1))
      have nk : k ∉ E := by simp [E]
      have na : e.1 ∉ E := by simp [E]
      exact List.nodup_cons.mpr ⟨by simp [u.1,nk], List.nodup_cons.mpr ⟨na,n⟩⟩
    intro i
    by_cases a : i = k
    · simp [a]
    by_cases b : i = e.1
    · simp [b]
    simp [E,all,a,b]
  have form (b : Bool) (s : Field V) (r : Ready [k] C x b s) :
      s = if b then toggle x k else x := by
    have bit : s k = b := by simpa [C] using r.1
    funext i
    by_cases t : i = k
    · subst i; cases b <;> simp [toggle,low,bit]
    have fixed := r.2 i (by simp [t])
    cases b <;> simp [toggle,t,fixed]
  refine ⟨[k],[e.1],E,C,D,x,[e],part,?_,?_,fun b => ⟨fun _ => b,rfl⟩,?_,?_⟩
  · intro a ma
    rw [List.mem_singleton.mp ma]
    exact mem
  · intro b s r
    rw [form b s r]
    cases b
    · exact ok
    exact add
  · intro t p q
    have eq : x e.2 = x e.1 := by simpa [D] using p.symm.trans q
    exact ne eq.symm
  intro b s r
  rw [form b s r]
  cases b <;> simp [play,C,D,off,on,left.1,right.1]

theorem criterion (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es)
    (down : Down K) (single : ∀ i, K (atom i) = true) :
    Unequal vs K ↔ CanCopy K es := by
  constructor
  · intro h
    obtain ⟨a,m,x,k,t⟩ := (ControlNetwork.criterion nd all conn down single).mp h
    exact from_switch nd all m (fork_iff.mp t)
  rintro ⟨_,_,_,_,_,_,_,part,edges,valid,copy⟩
  obtain ⟨_,_,_,a,_,_,_,g,b⟩ := first part down valid copy
  exact (edge nd all conn).mpr ⟨a,edges a g.mem,b⟩

end UHM.ControlCopy

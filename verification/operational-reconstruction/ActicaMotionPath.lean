import ActicaFlowSchedule
set_option autoImplicit false

/-! Tracing final vacancies and final particles through actual exchanges.
Paths are directed and may repeat vertices. No ordering constraints are
imposed on the interior occupations along a proposed path. -/
namespace UHM.MotionPath
open BondTree MoveFlow FlowSchedule

variable {V : Type}

inductive Route (R : V → V → Prop) : V → V → Nat → Prop
  | zero (a) : Route R a a 0
  | cons {a b c n} : R a b → Route R b c n → Route R a c (n+1)

variable {R : V → V → Prop} {a b u v i j : V} {n m : Nat}

theorem Route.join (p : Route R a b n) (q : Route R b v m) :
    Route R a v (n+m) := by
  induction p with
  | zero => rw [Nat.zero_add]; exact q
  | @cons a b c n e _ ih =>
    rw [Nat.succ_add]
    exact .cons e (ih q)

theorem Route.last (p : Route R a b n) (e : R b v) : Route R a v (n+1) :=
  p.join (.cons e (.zero v))

theorem Route.list (p : Route R a b n) :
    ∃ zs, Links R zs ∧ zs.length = n ∧
      ∀ d : Field V, flux d zs = ((d b).toNat : Int) - (d a).toNat := by
  induction p with
  | zero => exact ⟨[],by simp [Links],rfl,by simp [flux]⟩
  | @cons a b c n e _ ih =>
    obtain ⟨zs,l,size,h⟩ := ih
    refine ⟨(a,b)::zs,?_,by simp [size],?_⟩
    · intro t ht
      rcases List.mem_cons.mp ht with rfl|f
      · exact e
      exact l t f
    intro d
    simp only [flux,h]
    omega

variable [DecidableEq V] {x y : Field V}

theorem other (_ha : x a = true) (_hb : x b = false) (t : i ≠ a) (u : i ≠ b) :
    exchange (a,b) x i = x i := by
  simp [exchange,t,u]

theorem from_one (ha : x a = true) (hb : x b = false)
    (e : exchange (a,b) x i = true) : i = b ∨ (i ≠ a ∧ x i = true) := by
  by_cases l : i = b
  · exact .inl l
  by_cases r : i = a
  · subst i
    simp [exchange,hb] at e
  exact .inr ⟨r,(other ha hb r l).symm.trans e⟩

theorem from_zero (ha : x a = true) (hb : x b = false)
    (e : exchange (a,b) x i = false) : i = a ∨ (i ≠ b ∧ x i = false) := by
  by_cases l : i = a
  · exact .inl l
  by_cases r : i = b
  · subst i
    simp [exchange,l,ha] at e
  exact .inr ⟨r,(other ha hb l r).symm.trans e⟩

theorem particle (w : Walk R x y n) (h : y i = true) :
    ∃ a k, x a = true ∧ Route R a i k ∧ k ≤ n := by
  induction w with
  | stay => exact ⟨i,0,h,.zero i,Nat.le_refl _⟩
  | @step x y a b n e ha hb _ ih =>
    obtain ⟨c,k,t,p,l⟩ := ih h
    rcases from_one ha hb t with rfl|⟨_,z⟩
    · exact ⟨a,k+1,ha,.cons e p,by omega⟩
    exact ⟨c,k,z,p,by omega⟩

theorem hole (w : Walk R x y n) (h : y i = false) :
    ∃ b k, x b = false ∧ Route R i b k ∧ k ≤ n := by
  induction w with
  | stay => exact ⟨i,0,h,.zero i,Nat.le_refl _⟩
  | @step x y a b n e ha hb _ ih =>
    obtain ⟨c,k,t,p,l⟩ := ih h
    rcases from_zero ha hb t with rfl|⟨_,z⟩
    · exact ⟨b,k+1,hb,p.last e,by omega⟩
    exact ⟨c,k,z,p,by omega⟩

/-- The first contact can belong to both traces only when it joins them. -/
theorem trace (w : Walk R x y n) (h : y i = false) (t : y j = true) :
    (∃ k, Route R i j k ∧ k ≤ n) ∨
    ∃ u v k l, x u = false ∧ x v = true ∧ Route R i u k ∧ Route R v j l ∧ k+l ≤ n := by
  induction w with
  | stay => exact .inr ⟨i,j,0,0,h,t,.zero i,.zero j,Nat.le_refl _⟩
  | @step x y a b n e ha hb _ ih =>
    rcases ih h t with ⟨k,p,l⟩|⟨u,v,k,l,hu,hv,p,q,le⟩
    · exact .inl ⟨k,p,by omega⟩
    rcases from_zero ha hb hu with rfl|⟨_,z⟩ <;>
      rcases from_one ha hb hv with rfl|⟨_,o⟩
    · exact .inl ⟨_,(p.last e).join q,by omega⟩
    · exact .inr ⟨b,v,_,_,hb,o,p.last e,q,by omega⟩
    · exact .inr ⟨u,a,_,_,z,ha,p,.cons e q,by omega⟩
    exact .inr ⟨u,v,_,_,z,o,p,q,by omega⟩

theorem distinct (w : Walk R x y n) (diff : i ≠ j) (h : y i = true) (t : y j = true) :
    ∃ a b k l, a ≠ b ∧ x a = true ∧ x b = true ∧
      Route R a i k ∧ Route R b j l ∧ k+l ≤ n := by
  induction w with
  | stay => exact ⟨i,j,0,0,diff,h,t,.zero i,.zero j,Nat.le_refl _⟩
  | @step x y a b n e ha hb _ ih =>
    obtain ⟨u,v,k,l,d,hu,hv,p,q,le⟩ := ih h t
    rcases from_one ha hb hu with rfl|⟨s,z⟩ <;>
      rcases from_one ha hb hv with rfl|⟨s',o⟩
    · contradiction
    · exact ⟨a,v,_,_,Ne.symm s',ha,o,.cons e p,q,by omega⟩
    · exact ⟨u,a,_,_,s,z,ha,p,.cons e q,by omega⟩
    exact ⟨u,v,_,_,d,z,o,p,q,by omega⟩

variable {vs : List V} (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
include nd all

theorem single (hx : x a = true) (hy : x b = false) (p : Route R a b n) :
    ∃ k, Walk R x (exchange (a,b) x) k ∧ k ≤ n := by
  obtain ⟨zs,l,size,h⟩ := p.list
  rw [← size]
  apply execute nd all l
  intro d
  rw [h]
  have t := move_mass nd all hx hy d
  omega

theorem double (ha : x a = true) (hb : x b = false)
    (hu : x u = true) (hv : x v = false) (origins : u ≠ a) (ends : v ≠ b)
    (p : Route R a b n) (q : Route R u v m) :
    ∃ k, Walk R x (exchange (u,v) (exchange (a,b) x)) k ∧ k ≤ n+m := by
  obtain ⟨zs,l,size,h⟩ := p.list
  obtain ⟨ws,l',size',h'⟩ := q.list
  rw [← size,← size',← List.length_append]
  have ok : Links R (zs ++ ws) := by
    intro e mem
    exact (List.mem_append.mp mem).elim (l e) (l' e)
  apply execute nd all ok
  intro d
  rw [append,h,h']
  have t := move_mass nd all ha hb d
  have c := (other ha hb origins (by rintro rfl; simp [hu] at hb)).trans hu
  have f := (other ha hb (i:=v) (by rintro rfl; simp [hv] at ha) ends).trans hv
  have z := move_mass nd all c f d
  omega

end UHM.MotionPath

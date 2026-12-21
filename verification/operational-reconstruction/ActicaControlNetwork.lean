import ActicaControlOrder
import ActicaMotionLaw
set_option autoImplicit false

/-! Transpositions on a connected graph generate all relocations of
a fixed population. The construction returns a blocked edge when a
feasible filling and an infeasible one have equal population. -/
namespace UHM.ControlNetwork
open BondTree DirectDemand MoveFlow SingleContact ControlBit ControlOrder
variable {V : Type} [DecidableEq V] {vs : List V}
    {es : List (Edge V)} {K : Field V → Bool}

def Unequal (vs : List V) (K : Field V → Bool) :=
  ∃ x y, size vs x = size vs y ∧ K x = true ∧ K y = false

private theorem swap (a b : V) (x : Field V) :
    exchange (a,b) x = exchange (b,a) x := by
  by_cases ab : a = b
  · subst b; rfl
  funext i
  by_cases u : i = a
  · subst i; simp [exchange,ab]
  by_cases v : i = b
  · subst i; simp [exchange,u]
  simp [exchange,u,v]

private theorem triangle {a b c : V} (ne : a ≠ c) (ab : a ≠ b) (bc : b ≠ c) (x : Field V) :
    exchange (a,c) x = exchange (a,b) (exchange (b,c) (exchange (a,b) x)) := by
  funext i
  by_cases u : i = a
  · subst i; simp [exchange,Ne.symm bc,Ne.symm ne]
  by_cases v : i = b
  · subst i; simp [exchange,ab,ne,Ne.symm ab,bc]
  by_cases z : i = c
  · subst i; simp [exchange,Ne.symm ne,Ne.symm bc,Ne.symm ab]
  simp [exchange,u,v,z]

private theorem trace {a b : V} (path : BondTree.Path es a b) :
    ∃ w, (∀ e ∈ w, e ∈ es) ∧ ∀ x, sweep w x = exchange (a,b) x := by
  induction path with
  | refl => exact ⟨[],by simp,fun _ => (exchange_fixed (by rfl)).symm⟩
  | @edge e mem => exact ⟨[e],by simpa using mem,fun _ => rfl⟩
  | symm _ ih =>
    obtain ⟨w,h,p⟩ := ih
    exact ⟨w,h,fun x => (p x).trans (swap _ _ _)⟩
  | @trans a b c _ _ l r =>
    by_cases eq : a = c
    · exact ⟨[],by simp,fun x => (exchange_fixed (congrArg x eq)).symm⟩
    by_cases ab : a = b
    · subst a; exact r
    by_cases bc : b = c
    · subst c; exact l
    obtain ⟨u,h,p⟩ := l
    obtain ⟨v,k,q⟩ := r
    refine ⟨u ++ v ++ u,?_,?_⟩
    · intro g t
      simp only [List.mem_append] at t
      rcases t with (t|t)|t
      · exact h g t
      · exact k g t
      exact h g t
    intro x
    rw [sweep_append,sweep_append,p,q,p,triangle eq ab bc]

omit [DecidableEq V] in
private theorem holes (vs : List V) (x : Field V) :
    size vs x + size vs (vacant x) = vs.length := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    have row (y : Field V) : size (i::vs) y = (y i).toNat + size vs y := by
      simp [size,mass]
    rw [row,row,List.length_cons]
    change (x i).toNat + size vs x + ((!x i).toNat + _) = _
    cases x i <;> simp only [Bool.not_false,Bool.not_true,Bool.toNat_false,Bool.toNat_true] <;> omega

theorem route (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es)
    {x y : Field V} (eq : size vs x = size vs y) :
    ∃ w, (∀ e ∈ w, e ∈ es) ∧ sweep w x = y := by
  have fits : Fits vs y (vacant y) x := by
    have h := holes vs y
    have g := holes vs x
    exact ⟨fun i t => by simp [vacant,t],Nat.le_of_eq eq.symm,by omega⟩
  obtain ⟨z,w,on,off⟩ := optimal nd all fits
  have same : z = y := by
    funext i
    cases t : y i with
    | true => exact on _ t
    | false => exact off _ (by simp [vacant,t])
  have realize {p q : Field V} {n : Nat} (r : Walk (fun _ _ => True) p q n) :
      ∃ u, (∀ e ∈ u, e ∈ es) ∧ sweep u p = q := by
    induction r with
    | stay => exact ⟨[],by simp,rfl⟩
    | @step _ _ a b _ _ _ _ _ ih =>
      obtain ⟨v,m,f⟩ := trace (conn a b)
      obtain ⟨u,t,g⟩ := ih
      exact ⟨v ++ u,fun i h => (List.mem_append.mp h).elim (m i) (t i),
        by rw [sweep_append,f,g]⟩
  rw [← same]
  exact realize w

/-- The same visible execution and free sweep agree up to this
particular step. There the prescribed exchange is inadmissible. -/
def Refusal (K : Field V → Bool) (x : Field V) (w : List (Edge V)) :=
  ∃ u a v, w = u ++ a :: v ∧ MotionLaw.play (act K) x u = sweep u x ∧
    K (sweep u x) = true ∧ K (exchange a (sweep u x)) = false

theorem blocked {x : Field V} (u v : List (Edge V)) (h : K x = true)
    (no : K (sweep u x) = false) : Refusal K x (u ++ v) := by
  induction u generalizing x with
  | nil => exact False.elim (Bool.noConfusion (h.symm.trans no))
  | cons a w ih =>
    cases t : K (exchange a x) with
    | false => exact ⟨[],a,w ++ v,rfl,rfl,h,t⟩
    | true =>
      obtain ⟨l,b,r,e,s,p,q⟩ := ih t no
      exact ⟨a::l,b,r,congrArg (List.cons a) e,by
        rw [MotionLaw.play,sweep,show act K a x = exchange a x from admitted h t,s],p,q⟩

theorem edge (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es) :
    Unequal vs K ↔ ∃ e ∈ es, Barrier K e := by
  constructor
  · rintro ⟨x,y,eq,ok,no⟩
    obtain ⟨w,h,e⟩ := route nd all conn eq
    obtain ⟨u,a,v,t,_,p,q⟩ := blocked w [] ok (by rw [e,no])
    rw [List.append_nil] at t
    exact ⟨a,h a (by rw [t]; simp),_,p,q⟩
  rintro ⟨e,_,x,p,q⟩
  have m := (mass_exchange_iff nd e ⟨all _,all _⟩ (fun _ => true) x).mpr (.inl rfl)
  exact ⟨_,_,m.symm,p,q⟩

/-- On the necessity side no eagerness, fairness, reversibility, or
explicit guard is required. Singletons alone calibrate each link. -/
theorem force_any (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es)
    (down : Down K) (F : Edge V → Field V → Field V)
    (law : ∀ e ∈ es, Local e (F e) ∧ Safe K (F e) ∧ Starts e (F e))
    (h : Unequal vs K) :
    ∃ e ∈ es, ∃ x k, Switch K e (F e) x k := by
  obtain ⟨e,mem,b⟩ := (edge nd all conn).mp h
  obtain ⟨loc,safe',start⟩ := law e mem
  exact ⟨e,mem,forced vs all down loc safe' start b⟩

theorem criterion (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (conn : Connected es)
    (down : Down K) (single : ∀ i, K (atom i) = true) :
    Unequal vs K ↔ ∃ e ∈ es, ∃ x k, Fork K e x k := by
  rw [edge nd all conn]
  exact exists_congr fun _ => and_congr_right fun _ => barrier_iff vs all down single

end UHM.ControlNetwork

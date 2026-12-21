import ActicaMoveFlow
set_option autoImplicit false

/-! A contact may be directed. Tokens are indistinguishable and every
vertex has unit capacity. No assumption of empty intermediate sites. -/
namespace UHM.FlowSchedule
open BondTree MoveFlow

variable {V : Type}
abbrev Links (R : V → V → Prop) (es : List (Edge V)) := ∀ e ∈ es, R e.1 e.2

def flux (d : Field V) : List (Edge V) → Int
  | [] => 0
  | e :: es => ((d e.2).toNat : Int) - (d e.1).toNat + flux d es

def Balances (vs : List V) (x y : Field V) (es : List (Edge V)) :=
  ∀ d, (mass vs d y : Int) = mass vs d x + flux d es

theorem append (d : Field V) (u v : List (Edge V)) :
    flux d (u ++ v) = flux d u + flux d v := by
  induction u with
  | nil => simp [flux]
  | cons a u ih => simp only [List.cons_append,flux,ih]; omega

private theorem select (x : Field V) (es : List (Edge V)) :
    (∃ u a b w, es = u ++ (a,b) :: w ∧ x a = true ∧ x b = false) ∨
      ∀ e ∈ es, x e.1 = true → x e.2 = true := by
  induction es with
  | nil => exact .inr (by simp)
  | cons e es ih =>
    obtain ⟨a,b⟩ := e
    rcases ih with ⟨u,c,d,w,e,p,q⟩|h
    · exact .inl ⟨(a,b)::u,c,d,w,by rw [e,List.cons_append],p,q⟩
    by_cases yes : x a = true ∧ x b = false
    · exact .inl ⟨[],a,b,es,rfl,yes⟩
    right
    intro f hf
    rcases List.mem_cons.mp hf with rfl|m
    · intro t
      cases h : x b with
      | true => rfl
      | false => exact False.elim (yes ⟨t,h⟩)
    exact h f m

private theorem trapped {x : Field V} {es : List (Edge V)}
    (closed : ∀ e ∈ es, x e.1 = true → x e.2 = true) :
    0 ≤ flux x es ∧ flux (fun i => !x i) es ≤ 0 := by
  induction es with
  | nil => exact ⟨Int.le_refl _,Int.le_refl _⟩
  | cons e es ih =>
    have h := ih (fun f hf => closed f (List.mem_cons_of_mem _ hf))
    have c := closed e List.mem_cons_self
    cases a : x e.1 <;> cases b : x e.2 <;> simp [flux,a,b] at c ⊢ <;>
      exact ⟨by omega,by omega⟩

private theorem compare (vs : List V) (x y : Field V) :
    mass vs x y ≤ mass vs x x ∧
    (mass vs x x ≤ mass vs x y → ∀ i ∈ vs, x i = true → y i = true) := by
  induction vs with
  | nil => exact ⟨Nat.le_refl _,by simp⟩
  | cons a vs ih =>
    have cons (d z : Field V) :
        mass (a::vs) d z = (d a && z a).toNat + mass vs d z := by simp [mass]
    rw [cons,cons]
    have le : (x a && y a).toNat ≤ (x a && x a).toNat := by
      cases x a <;> cases y a <;> decide
    refine ⟨Nat.add_le_add le ih.1,?_⟩
    intro eq i mem
    rcases List.mem_cons.mp mem with rfl|m
    · cases t : x i <;> cases u : y i <;> simp [t,u] at eq ⊢ <;> omega
    exact ih.2 (by omega) i m

private theorem zero (vs : List V) (x : Field V) : mass vs (fun i => !x i) x = 0 := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    change ((!x i) && x i).toNat + mass vs (fun i => !x i) x = 0
    rw [ih]
    cases x i <;> rfl

private theorem sterile (vs : List V) (x y : Field V) (h : mass vs (fun i => !x i) y = 0) :
    ∀ i ∈ vs, x i = false → y i = false := by
  induction vs with
  | nil => simp
  | cons a vs ih =>
    change ((!x a) && y a).toNat + mass vs (fun i => !x i) y = 0 at h
    intro i hi
    rcases List.mem_cons.mp hi with rfl|m
    · cases t : x i <;> cases u : y i <;> simp [t,u] at h ⊢
    exact ih (by omega) i m

variable {vs : List V} {x y : Field V} {es : List (Edge V)} {R : V → V → Prop}

theorem blocked (all : ∀ i, i ∈ vs) (bal : Balances vs x y es)
    (closed : ∀ e ∈ es, x e.1 = true → x e.2 = true) : x = y := by
  have t := trapped closed
  have h := bal x
  have z := bal (fun i => !x i)
  rw [zero] at z
  funext i
  cases a : x i with
  | false => exact (sterile vs x y (by omega) i (all i) a).symm
  | true => exact ((compare vs x y).2 (by omega) i (all i) a).symm

variable [DecidableEq V]

theorem execute (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    (valid : Links R es) (bal : Balances vs x y es) :
    ∃ k, Walk R x y k ∧ k ≤ es.length := by
  suffices ∀ n, ∀ (zs : List (Edge V)) (z : Field V), zs.length ≤ n →
      Links R zs → Balances vs z y zs → ∃ k, Walk R z y k ∧ k ≤ n from
    this _ es x (Nat.le_refl _) valid bal
  intro n
  induction n with
  | zero =>
    intro zs z size _ b
    have a : zs = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst zs
    exact ⟨0,blocked all b (by simp) ▸ Walk.stay z,Nat.le_refl _⟩
  | succ n ih =>
    intro zs z size ok b
    rcases select z zs with ⟨u,a,c,w,rfl,ha,hc⟩|none
    · simp only [List.length_append,List.length_cons] at size
      have sub : Links R (u ++ w) := by
        intro t ht
        apply ok
        simp at ht ⊢
        exact ht.imp_right Or.inr
      have rest : Balances vs (exchange (a,c) z) y (u ++ w) := by
        intro d
        have h := b d
        rw [append,flux] at h
        rw [append]
        have m := move_mass nd all ha hc d
        simp only at h
        omega
      obtain ⟨k,r,le⟩ := ih _ _ (by simp; omega) sub rest
      exact ⟨k+1,.step (ok (a,c) (by simp)) ha hc r,by omega⟩
    have e := blocked all b none
    subst y
    exact ⟨0,.stay z,Nat.zero_le _⟩

theorem record (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    {n : Nat} (w : Walk R x y n) :
    ∃ zs, Links R zs ∧ Balances vs x y zs ∧ zs.length = n := by
  induction w with
  | stay z => exact ⟨[],by simp [Links],by simp [Balances,flux],rfl⟩
  | @step z t a b n r ha hb _ ih =>
    obtain ⟨zs,ok,bal,len⟩ := ih
    refine ⟨(a,b)::zs,?_,?_,by simp [len]⟩
    · intro f hf
      rcases List.mem_cons.mp hf with rfl|k
      · exact r
      exact ok f k
    intro d
    have m := move_mass nd all ha hb d
    have h := bal d
    simp only [flux]
    omega

theorem criterion (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (n : Nat) :
    (∃ k, Walk R x y k ∧ k ≤ n) ↔
      ∃ zs, Links R zs ∧ Balances vs x y zs ∧ zs.length ≤ n := by
  constructor
  · rintro ⟨k,w,le⟩
    obtain ⟨zs,a,b,l⟩ := record nd all w
    exact ⟨zs,a,b,by rw [l]; exact le⟩
  rintro ⟨zs,a,b,l⟩
  obtain ⟨k,w,h⟩ := execute nd all a b
  exact ⟨k,w,Nat.le_trans h l⟩

end UHM.FlowSchedule

import ActicaMotionPath
import ActicaDirectDemand
set_option autoImplicit false

/-! Sharp simultaneous prices on directed networks. Separate trials
start in the same state. Only the final occupations are constrained. -/
namespace UHM.MotionPair
open BondTree MoveFlow MotionPath DirectDemand

variable {V : Type} [DecidableEq V]
def Within (R : V → V → Prop) (x : Field V) (goal : Field V → Prop) (n : Nat) :=
  ∃ y k, Walk R x y k ∧ goal y ∧ k ≤ n

def Cheapest (p : Nat → Prop) (m : Nat) := p m ∧ ∀ n, p n → m ≤ n

variable {R : V → V → Prop} {x : Field V} {i j : V}

def Fills (R : V → V → Prop) (x : Field V) (i : V) :=
  Within R x (fun z => z i = true)
def Clears (R : V → V → Prop) (x : Field V) (i : V) :=
  Within R x (fun z => z i = false)
def Change (R : V → V → Prop) (x : Field V) (i j : V) :=
  Within R x (fun z => z i = false ∧ z j = true)
def Both (R : V → V → Prop) (x : Field V) (i j : V) :=
  Within R x (fun z => z i = true ∧ z j = true)

def reverse (R : V → V → Prop) := fun a b => R b a

private theorem shift (a b : V) (v : Field V) :
    vacant (exchange (a,b) v) = exchange (b,a) (vacant v) := by
  funext z
  by_cases ab : a = b
  · subst b; by_cases t : z = a <;> simp [vacant,exchange,t]
  by_cases u : z = a
  · subst z; simp [vacant,exchange,ab]
  by_cases t : z = b
  · subst z; simp [vacant,exchange,Ne.symm ab]
  simp [vacant,exchange,t,u]

theorem dual {y : Field V} {n : Nat} (h : Walk R x y n) :
    Walk (reverse R) (vacant x) (vacant y) n := by
  induction h with
  | stay => exact .stay _
  | @step z y a b k r u v _ ih =>
    rw [shift] at ih
    exact .step (a:=b) (b:=a) r (by simp [vacant,v]) (by simp [vacant,u]) ih

theorem release (R : V → V → Prop) (x : Field V) (i j : V) (n : Nat) :
    Within R x (fun z => z i = false ∧ z j = false) n ↔ Both (reverse R) (vacant x) i j n := by
  constructor
  · rintro ⟨z,k,w,⟨a,b⟩,l⟩
    exact ⟨_,k,dual w,by simp [vacant,a,b],l⟩
  rintro ⟨z,k,w,⟨a,b⟩,l⟩
  have rev := dual w
  rw [complement] at rev
  exact ⟨_,k,rev,by simp [vacant,a,b],l⟩

variable {vs : List V} (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
include nd all

theorem fill (h : x i = false) (n : Nat) :
    Fills R x i n ↔ ∃ a k, x a = true ∧ Route R a i k ∧ k ≤ n := by
  constructor
  · rintro ⟨_,_,w,e,c⟩
    obtain ⟨a,k,u,p,l⟩ := particle w e
    exact ⟨a,k,u,p,Nat.le_trans l c⟩
  rintro ⟨a,k,u,p,l⟩
  obtain ⟨_,w,c⟩ := single nd all u h p
  exact ⟨_,_,w,(exchange_right _ _).trans u,Nat.le_trans c l⟩

theorem clear (h : x i = true) (n : Nat) :
    Clears R x i n ↔ ∃ a k, x a = false ∧ Route R i a k ∧ k ≤ n := by
  constructor
  · rintro ⟨_,_,w,e,c⟩
    obtain ⟨a,k,u,p,l⟩ := hole w e
    exact ⟨a,k,u,p,Nat.le_trans l c⟩
  rintro ⟨a,k,u,p,l⟩
  obtain ⟨_,w,c⟩ := single nd all h u p
  exact ⟨_,_,w,(exchange_left _ _).trans u,Nat.le_trans c l⟩

theorem competing (diff : i ≠ j) (a : x i = false) (b : x j = false) (n : Nat) :
    Both R x i j n ↔ ∃ u v k l, u ≠ v ∧ x u = true ∧ x v = true ∧
      Route R u i k ∧ Route R v j l ∧ k+l ≤ n := by
  constructor
  · rintro ⟨_,_,w,⟨s,t⟩,bound⟩
    obtain ⟨u,v,k,l,d,h,g,p,q,c⟩ := distinct w diff s t
    exact ⟨u,v,k,l,d,h,g,p,q,Nat.le_trans c bound⟩
  rintro ⟨u,v,k,l,d,h,g,p,q,c⟩
  obtain ⟨_,w,r⟩ := double nd all h a g b (Ne.symm d) (Ne.symm diff) p q
  have e : i ≠ v := by rintro rfl; simp [a] at g
  have f : v ≠ i := Ne.symm e
  refine ⟨_,_,w,⟨?_,?_⟩,Nat.le_trans r c⟩
  · simp [exchange,diff,e,h,show i ≠ u by rintro rfl; simp [a] at h]
  rw [exchange_right (v,j)]
  simp [exchange,Ne.symm d,f,g]

theorem opposite (a : x i = true) (b : x j = false) (n : Nat) :
    Change R x i j n ↔ (∃ k, Route R i j k ∧ k ≤ n) ∨
      ∃ k l, Clears R x i k ∧ Fills R x j l ∧ k+l ≤ n := by
  constructor
  · rintro ⟨_,_,w,⟨s,t⟩,bound⟩
    rcases trace w s t with ⟨k,p,c⟩|⟨u,v,k,l,h,g,p,q,c⟩
    · exact .inl ⟨k,p,Nat.le_trans c bound⟩
    exact .inr ⟨k,l,(clear nd all a _).mpr ⟨_,_,h,p,Nat.le_refl _⟩,
      (fill nd all b _).mpr ⟨_,_,g,q,Nat.le_refl _⟩,by omega⟩
  have direct {k : Nat} (p : Route R i j k) (c : k ≤ n) : Change R x i j n := by
    obtain ⟨_,w,r⟩ := single nd all a b p
    exact ⟨_,_,w,⟨(exchange_left _ _).trans b,(exchange_right _ _).trans a⟩,by omega⟩
  rintro (⟨k,p,c⟩|⟨k,l,s,t,c⟩)
  · exact direct p c
  obtain ⟨u,r,h,p,rk⟩ := (clear nd all a k).mp s
  obtain ⟨v,m,g,q,ml⟩ := (fill nd all b l).mp t
  by_cases e : u = j
  · subst u; exact direct p (by omega)
  by_cases f : v = i
  · subst v; exact direct q (by omega)
  obtain ⟨_,w,z⟩ := double nd all a h g b f (Ne.symm e) p q
  have d : i ≠ j := by rintro rfl; simp [a] at b
  have same : v ≠ u := by rintro rfl; simp [h] at g
  refine ⟨_,_,w,⟨?_,?_⟩,by omega⟩
  · simp [exchange,d,Ne.symm f,h]
  rw [exchange_right (v,j)]
  simp [exchange,f,same,g]

theorem saving (a : x i = true) (b : x j = false) {p q : Nat}
    (pi : Cheapest (Clears R x i) p) (pj : Cheapest (Fills R x j) q) :
    (∃ n, Change R x i j n ∧ n < p+q) ↔ ∃ k, Route R i j k ∧ k < p+q := by
  constructor
  · rintro ⟨n,w,l⟩
    rcases (opposite nd all a b n).mp w with ⟨k,r,t⟩|⟨u,v,s,f,c⟩
    · exact ⟨k,r,by omega⟩
    have h := pi.2 u s
    have g := pj.2 v f
    exact False.elim (Nat.not_le_of_gt l (Nat.le_trans (Nat.add_le_add h g) c))
  rintro ⟨k,r,t⟩
  exact ⟨k,(opposite nd all a b k).mpr (.inl ⟨_,r,Nat.le_refl _⟩),t⟩

/-- A genuine exclusion test, without a deadline. If one individual
goal is impossible, the right hand side also holds vacuously. -/
theorem exclusion (diff : i ≠ j) (a : x i = false) (b : x j = false) :
    (¬ ∃ n, Both R x i j n) ↔
      ∀ u v k l, x u = true → x v = true → Route R u i k → Route R v j l → u = v := by
  constructor
  · intro no u v k l h g p q
    by_cases e : u = v
    · exact e
    exact False.elim (no ⟨_,(competing nd all diff a b _).mpr
      ⟨u,v,k,l,e,h,g,p,q,Nat.le_refl _⟩⟩)
  rintro allsame ⟨n,w⟩
  obtain ⟨u,v,k,l,d,h,g,p,q,_⟩ := (competing nd all diff a b n).mp w
  exact d (allsame u v k l h g p q)

/-- The sum of independent optima is a lower bound. Equality requires
a simultaneous choice of two different individually optimal origins. -/
theorem tie (diff : i ≠ j) (a : x i = false) (b : x j = false) {p q : Nat}
    (pi : Cheapest (Fills R x i) p) (pj : Cheapest (Fills R x j) q) :
    (∀ n, Both R x i j n → p+q ≤ n) ∧
    (Both R x i j (p+q) ↔ ∃ u v, u ≠ v ∧ x u = true ∧ x v = true ∧
      Route R u i p ∧ Route R v j q) := by
  have low {z : V} {k : Nat} (h : x z = true) (r : Route R z i k) : p ≤ k :=
    pi.2 k ((fill nd all a k).mpr ⟨_,_,h,r,Nat.le_refl _⟩)
  have high {z : V} {k : Nat} (h : x z = true) (r : Route R z j k) : q ≤ k :=
    pj.2 k ((fill nd all b k).mpr ⟨_,_,h,r,Nat.le_refl _⟩)
  constructor
  · intro n w
    obtain ⟨u,v,k,l,_,h,g,r,s,c⟩ := (competing nd all diff a b n).mp w
    exact Nat.le_trans (Nat.add_le_add (low h r) (high g s)) c
  rw [competing nd all diff a b]
  constructor
  · rintro ⟨u,v,k,l,d,h,g,r,s,c⟩
    have lp := low h r
    have lq := high g s
    have ep : p = k := by omega
    have eq : q = l := by omega
    exact ⟨u,v,d,h,g,ep.symm ▸ r,eq.symm ▸ s⟩
  rintro ⟨u,v,d,h,g,r,s⟩
  exact ⟨u,v,p,q,d,h,g,r,s,Nat.le_refl _⟩

end UHM.MotionPair

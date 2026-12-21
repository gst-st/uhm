import ActicaSingleContact
import ActicaMotionPair
set_option autoImplicit false

/-! Recover the contacts from singleton preparations. Only the trials
are given. No graph or conservation axiom is an input. -/
namespace UHM.MotionLaw
open BondTree SingleContact MoveFlow FlowSchedule

variable {V A : Type} (F : A → Field V → Field V)

/-- Words specify actual trials, including any idle calls. -/
def play (x : Field V) : List A → Field V
  | [] => x
  | a :: w => play (F a x) w

def Trial (x y : Field V) (n : Nat) := ∃ w, play F x w = y ∧ w.length ≤ n

variable [DecidableEq V]

def Link (i j : V) := i ≠ j ∧ ∃ a, F a (atom i) j = true

private theorem swap (i j : V) : exchange (i,j) = exchange (j,i) := by
  funext x v
  by_cases u : i = j
  · subst i; rfl
  by_cases t : v = i
  · subst v; simp [exchange,u]
  by_cases h : v = j
  · subst v; simp [exchange,Ne.symm u]
  simp [exchange,t,h]

variable {F} {vs : List V} (all : ∀ i, i ∈ vs) (h : ∀ a, Laws (F a))
include all h

theorem identify (i j : V) : Link F i j ↔ i ≠ j ∧ ∃ a, F a = exchange (i,j) := by
  constructor
  · rintro ⟨ne,a,p⟩
    refine ⟨ne,a,?_⟩
    rcases (SingleContact.criterion _ all _).mp (h a) with e|⟨u,v,d,e⟩
    · simp [e,atom,Ne.symm ne] at p
    rw [e] at p ⊢
    by_cases eq : j = u
    · subst u
      have eqv : v = i := by simpa [exchange,atom] using p
      subst v
      exact swap _ _
    by_cases eq' : j = v
    · subst v
      have equ : u = i := by simpa [exchange,atom,eq] using p
      subst u; rfl
    simp [exchange,eq,eq',atom,Ne.symm ne] at p
  rintro ⟨ne,a,e⟩
  exact ⟨ne,a,by rw [e,exchange_right (i,j)]; simp [atom]⟩

theorem reciprocal {i j : V} (r : Link F i j) : Link F j i := by
  obtain ⟨ne,a,e⟩ := (identify all h i j).mp r
  exact (identify all h j i).mpr ⟨Ne.symm ne,a,e.trans (swap i j)⟩

theorem realize {x y : Field V} {n : Nat} (w : Walk (Link F) x y n) :
    ∃ u, play F x u = y ∧ u.length = n := by
  induction w with
  | stay => exact ⟨[],rfl,rfl⟩
  | @step x y a b n r _ _ _ ih =>
    obtain ⟨_,c,e⟩ := (identify all h a b).mp r
    obtain ⟨u,s,t⟩ := ih
    exact ⟨c::u,by rw [play,e,s],by simp [t]⟩

theorem project (x : Field V) (w : List A) :
    ∃ n, Walk (Link F) x (play F x w) n ∧ n ≤ w.length := by
  induction w generalizing x with
  | nil => exact ⟨0,.stay _,Nat.le_refl _⟩
  | cons c w ih =>
    rw [play,List.length_cons]
    have skip (e : F c x = x) :
        ∃ n, Walk (Link F) x (play F (F c x) w) n ∧ n ≤ w.length+1 := by
      rw [e]
      obtain ⟨n,r,l⟩ := ih x
      exact ⟨n,r,by omega⟩
    rcases (SingleContact.criterion _ all _).mp (h c) with e|⟨a,b,d,e⟩
    · apply skip; rw [e]; rfl
    by_cases eq : x a = x b
    · exact skip (by rw [e]; exact exchange_fixed (e:=(a,b)) eq)
    obtain ⟨n,r,l⟩ := ih (F c x)
    have ab := (identify all h a b).mpr ⟨d,c,e⟩
    refine ⟨n+1,?_,by omega⟩
    have r' : Walk (Link F) (exchange (a,b) x) (play F (F c x) w) n :=
      (congrArg (fun f => Walk (Link F) (f x) (play F (F c x) w) n) e).mp r
    cases u : x a <;> cases v : x b <;> simp [u,v] at eq
    · rw [swap] at r'
      exact .step (reciprocal all h ab) v u r'
    exact .step ab u v r'

theorem exact_budget (x y : Field V) (n : Nat) :
    Trial F x y n ↔ ∃ k, Walk (Link F) x y k ∧ k ≤ n := by
  constructor
  · rintro ⟨w,rfl,l⟩
    obtain ⟨k,p,b⟩ := project all h x w
    exact ⟨_,p,Nat.le_trans b l⟩
  rintro ⟨k,r,b⟩
  obtain ⟨u,p,e⟩ := realize all h r
  exact ⟨u,p,by omega⟩

theorem joint (nd : vs.Nodup) (x : Field V) (on off : Field V) (n : Nat) :
    (∃ y, Trial F x y n ∧ DirectDemand.Meets on off y) ↔
    ∃ y es, DirectDemand.Meets on off y ∧ Links (Link F) es ∧
      Balances vs x y es ∧ es.length ≤ n := by
  constructor
  · rintro ⟨y,t,m⟩
    obtain ⟨es,r,b,l⟩ := (FlowSchedule.criterion nd all n).mp ((exact_budget all h x y n).mp t)
    exact ⟨y,es,m,r,b,l⟩
  rintro ⟨y,es,m,r,b,l⟩
  exact ⟨y,(exact_budget all h x y n).mpr
    ((FlowSchedule.criterion nd all n).mpr ⟨es,r,b,l⟩),m⟩

end UHM.MotionLaw

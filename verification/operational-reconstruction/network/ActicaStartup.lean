import ActicaTape
set_option autoImplicit false

/-! A single autonomous step first records passive local histories.
The first clear prefix commits the order and hands the original
physical contents to the address and control constructor. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy Wire SingleRun.Inquiry SingleRun.Inquiry.Engine
variable {P K A B X R : Type}

inductive Genesis (P A B X R : Type) where
  | watch (s : X × Tape (Line P A) R) (z : Site → A)
  | usingKeys (r : Keys P A) (s : Stage A B)

variable [DecidableEq R] [DecidableEq P] [DecidableEq K] [DecidableEq A] [DecidableEq B]
    (O : Opening (Line P A) X R) (U : Bus P K) (H : Arena A) (f : A → B)

def rootState (x : X) (z : Site → A) : Genesis P A B X R := .watch (x,[]) z

def hand (r : Keys P A) (z : Site → A) : Stage A B :=
  .grow (fun i => z (role r.site i)) (fun _ => 0) 0

def evolve : Genesis P A B X R → Genesis P A B X R
  | .watch s z =>
    let r := grades s.2
    if r.check U H then .usingKeys r (hand r z) else .watch (O.collect s) z
  | .usingKeys r s => .usingKeys r ((r.bus U).next (r.cell H) f s)

def walk (x : X) (z : Site → A) (n : Nat) :=
  run (evolve O U H f) n (rootState x z)

def verdict : Genesis P A B X R → Prop
  | .usingKeys _ (.active ..) => True
  | _ => False

variable (x : X) (z : Site → A)
local notation "W" => walk O U H f x z

theorem onward (r : Keys P A) (s : Stage A B) (j : Nat) (atTime : W j = .usingKeys r s) (l : Nat) :
    W (j+l) = .usingKeys r (run ((r.bus U).next (r.cell H) f) l s) := by
  unfold walk at *
  rw [append,atTime]
  clear atTime
  induction l generalizing s with
  | zero => rfl
  | succ l ih => exact ih _

def Acquired (j : Nat) := (grades (O.sample x j).2).Clear ∧ W (j+1) = .usingKeys (grades (O.sample x j).2) (hand (grades (O.sample x j).2) z)

theorem splitTime (n : Nat) :
    (W n = .watch (O.sample x n) z) ∨
    ∃ j l, n = j+1+l ∧ Acquired O U H f x z j := by
  induction n with
  | zero => exact .inl rfl
  | succ n ih =>
    rcases ih with e|⟨j,l,eq,hit⟩
    · have move : W (n+1) = evolve O U H f (W n) := append _ n 1 _
      have sample : O.sample x (n+1) = O.collect (O.sample x n) := append _ n 1 _
      rw [move,e,evolve]
      cases good : (grades (O.sample x n).2).check U H with
      | false => exact .inl (by rw [sample]; rfl)
      | true =>
        right
        refine ⟨n,0,rfl,((grades (O.sample x n).2).checkIff U H).mp good,?_⟩
        rw [move,e,evolve]
        simp only [good,↓reduceIte]
    exact .inr ⟨j,l+1,congrArg Nat.succ eq,hit⟩

theorem getKeys (n : Nat) (clear : (grades (O.sample x n).2).Clear) : ∃ j ≤ n, Acquired O U H f x z j := by
  rcases splitTime O U H f x z (n+1) with still|⟨j,l,atN,yes⟩
  · rcases splitTime O U H f x z n with before|⟨j,l,atN,yes⟩
    · have move : W (n+1) = evolve O U H f (W n) := append _ n 1 _
      have test := ((grades (O.sample x n).2).checkIff U H).mpr clear
      rw [move,before,evolve] at still
      simp only [test,↓reduceIte] at still
      contradiction
    exact ⟨j,by omega,yes⟩
  exact ⟨j,by omega,yes⟩

def Feasible := U.independent H ∧ Won H f (demands H f)

theorem entryIff (h : Contrast f) :
    (∃ n, verdict (W n)) ↔ (∃ n, (grades (O.sample x n).2).Clear) ∧ Feasible U H f := by
  constructor
  · rintro ⟨n,yes⟩
    rcases splitTime O U H f x z n with still|⟨j,l,atN,good,link⟩
    · rw [still] at yes; exact False.elim yes
    refine ⟨⟨j,good⟩,(viable (grades (O.sample x j).2) U H f h).mp ?_⟩
    rw [atN,onward O U H f x z _ _ _ link] at yes
    let r := grades (O.sample x j).2
    apply ((r.bus U).enterIff (r.cell H) f h
      (fun i => z (role r.site i)) (fun _ => 0) 0).mp
    cases e : run ((r.bus U).next (r.cell H) f) l (hand r z) with
    | grow =>
      change verdict (Genesis.usingKeys (X := X) (R := R) r
        (run ((r.bus U).next (r.cell H) f) l (hand r z))) at yes
      rw [e] at yes
      exact False.elim yes
    | active d p => exact ⟨l,d,p,e⟩
  rintro ⟨⟨n,ok⟩,target⟩
  obtain ⟨j,_,_,link⟩ := getKeys O U H f x z n ok
  let r := grades (O.sample x j).2
  obtain ⟨l,d,s,hit⟩ := ((r.bus U).enterIff (r.cell H) f h
    (fun i => z (role r.site i)) (fun _ => 0) 0).mpr ((viable r U H f h).mpr target)
  refine ⟨j+1+l,?_⟩
  rw [onward O U H f x z _ _ _ link]
  change verdict (Genesis.usingKeys (X := X) (R := R) r (run ((r.bus U).next (r.cell H) f) l
    (.grow (fun i => z (role r.site i)) (fun _ => 0) 0)))
  rw [hit]; exact True.intro

theorem launch [DecidableEq X] (states : List X) (full : ∀ y, y ∈ states) (h : Contrast f) :
    (∃ n, verdict (W n)) ↔ Ordered O x ∧ Feasible U H f := by
  rw [entryIff O U H f x z h,clearIff O x states full]

#print axioms launch
end OperationalNetwork.Actica.Temporal

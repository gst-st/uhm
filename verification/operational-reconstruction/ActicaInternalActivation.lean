import ActicaSelfDevelopment
import ActicaHeight
set_option autoImplicit false

namespace UHM.Development
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry Iteration
open ActicaSupport ActicaProduction

section Compile
variable {X O V : Type} {P : System X X O V} {R : X → X → Prop}
  {c : Nat → X}

/-- The compiler may change with n. The only comparison involving a
self-step is at the initial state. No cofinality of self-steps assumed. -/
theorem internal (L : OrderLaw P R) (chain : Cofinal.Chain R c)
    (first : ¬ R (c 0) (c 1))
    (compare : R (c 0) (P.step (c 0) (c 0)) ∨ R (P.step (c 0) (c 0)) (c 0))
    (make : ∀ n, Made P (c n) (c (n+1))) :
    R (P.step (c 0) (c 0)) (c 0) ∧ ¬ Trap P R (c 0) := by
  have gen (n) : Generated P (c n) (c (n+1)) := by
    obtain ⟨_,_,b,s,eq⟩ := make n
    rw [← eq]
    exact .join b s
  have up := compare.resolve_left fun stop =>
    first (confines L (L.refl _) stop (gen 0))
  refine ⟨up,?_⟩
  rintro ⟨z,h,base,stop⟩
  have lower (n) : R (c n) (name P.step (c 0) n) := by
    induction n with
    | zero => exact L.refl _
    | succ n ih => exact pushes L ih (rising L up n) (make n)
  have bound (n) : R z (c n) := by
    induction n with
    | zero => exact base
    | succ n ih => exact confines L ih stop (gen n)
  obtain ⟨k,hk⟩ := ceiling L up h
  apply chain.nonprincipal
  refine ⟨z,fun x => ⟨?_,fun hx => ⟨k,L.trans (lower k) (L.trans hk hx)⟩⟩⟩
  rintro ⟨i,hi⟩
  exact L.trans (bound i) hi

variable {S : Actica13Sig} {A : S.EndCat.Obj} {e : S.C.Obj}
local notation "u" => stages S A e
local notation "B" => Arrow S

theorem actica {Q : System S.C.Obj S.C.Obj O V} (same : Q.step = S.act)
    (realize : SatA4 S) (address : ∀ a b, B a b → ∀ x, B (S.act a x) (S.act b x))
    (h : Cofinal.Chain B u)
    (compare : B (u 0) (S.act (u 0) (u 0)) ∨ B (S.act (u 0) (u 0)) (u 0))
    (make : ∀ n, Made Q (u n) (u (n+1))) :
    ∀ i j, B (name S.act (u 0) i) (name S.act (u 0) j) ↔ j ≤ i := by
  have L : OrderLaw Q B := by
    refine ⟨h.refl,h.trans,?_⟩
    intro a b x y ha hx
    rw [same]
    exact h.trans (address a b ha x) (ActicaHeight.monotone realize b hx)
  rw [← same] at compare ⊢
  obtain ⟨up,clear⟩ := internal L h (no_reverse h (Nat.zero_lt_succ _)) compare make
  exact (criterion L up).mp clear
end Compile

section Commands
variable {X O V : Type} {P : System X X O V} {R : X → X → Prop}
  {a b y : X}

inductive Old (P : System X X O V) (R : X → X → Prop) (b : X) : X → Prop
  | seed {x} : R b x → Old P R b x
  | call {k x} : R b k → Old P R b x → Old P R b (P.step k x)

def repeatAt (P : System X X O V) (b : X) : Nat → X
  | 0 => b
  | n+1 => P.step b (repeatAt P b n)

variable (L : OrderLaw P R)
include L

/-- All finite adaptive words collapse to an exact reachability test
against the strongest frozen address. No bound on word length. -/
theorem vocabulary : (∃ x, Old P R b x ∧ R x y) ↔ ∃ r, R (repeatAt P b r) y := by
  constructor
  · rintro ⟨x,h,hx⟩
    have upper : ∃ r, R (repeatAt P b r) x := by
      clear hx
      induction h with
      | seed base => exact ⟨0,base⟩
      | call hk _ ih =>
        obtain ⟨r,hr⟩ := ih
        exact ⟨r+1,L.both hk hr⟩
    obtain ⟨r,hr⟩ := upper
    exact ⟨r,L.trans hr hx⟩
  rintro ⟨r,hr⟩
  refine ⟨_,?_,hr⟩
  clear hr
  induction r with
  | zero => exact .seed (L.refl _)
  | succ r ih => exact .call (L.refl _) ih

local notation "d" => name P.step a
theorem upgrade (up : R (P.step a a) a) (clear : ¬ Trap P R a) (i r : Nat)
    (stop : R (repeatAt P (d i) r) (repeatAt P (d i) (r+1))) :
    ¬ ∃ x, Old P R (d i) x ∧ R x (d (i+r+1)) := by
  let f := repeatAt P (d i)
  have lower (n) : R (f n) (d i) := by
    induction n with
    | zero => exact L.refl _
    | succ n ih => exact L.trans (L.both (L.refl _) ih) (rising L up i)
  have upper (n) : R (d (i+n)) (f n) := by
    induction n with
    | zero => exact L.refl _
    | succ n ih => exact L.both (later L up (Nat.le_add_right i n)) ih
  have cap (n) : R (f r) (f n) := by
    induction n with
    | zero => exact lower r
    | succ n ih => exact L.trans stop (L.both (L.refl _) ih)
  intro h
  obtain ⟨n,reach⟩ := (vocabulary L).mp h
  exact Nat.not_succ_le_self (i+r) (((criterion L up).mp clear _ _).mp
    (L.trans (upper r) (L.trans (cap n) reach)))

end Commands
end UHM.Development

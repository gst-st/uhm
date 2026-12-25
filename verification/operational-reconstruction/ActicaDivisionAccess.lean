import ActicaStockScale
import ActicaFreeLaw
set_option autoImplicit false

/-! Two parts of one stock. A move must exhibit an exact remainder
at its paying end. The direction is a physical restriction on the
allowed contacts, independent of the arithmetic of the scale. -/
namespace UHM.DivisionAccess
open StockScale

variable {Q : Type} [Zero Q] [Add Q] (G : Q → Prop) (back : Bool) (B : Q)

/-- In each step the final equality supplies the witness for Fits. -/
inductive Reach : Q → Q → Prop
  | start : Reach B 0
  | send {x y u r} : Reach x y → G u → x = u+r → Reach r (u+y)
  | take {x y u r} : Reach x y → back = true → G u → y = u+r → Reach (u+x) r

def Saturated := ∀ x y, x+y = B → Reach G back B x y

def Generated (y : Q) := ∃ w : List Q, (∀ u ∈ w, G u) ∧ w.sum = y

variable (s : Scale Q)
include s

theorem conserved {x y : Q} (h : Reach G back B x y) : x+y = B := by
  induction h with
  | start => exact s.rightEmpty _
  | @send x y u r _ _ e ih => rw [← s.assoc,s.comm r,← e,ih]
  | @take x y u r _ _ _ e ih => rw [s.comm u,s.assoc,← e,ih]

/-- Execute the tail first. The unused part then contains the next
request plus the desired final remainder. No subtraction oracle is used. -/
theorem realize {x y : Q} (total : x+y = B) (gen : Generated G y) :
    Reach G back B x y := by
  obtain ⟨w,menu,rfl⟩ := gen
  induction w generalizing x with
  | nil =>
    rw [List.sum_nil,s.rightEmpty] at total
    subst x
    exact .start
  | cons u w ih =>
    rw [List.sum_cons] at total ⊢
    have prev : (u+x)+w.sum = B := by rw [s.comm u,s.assoc,total]
    exact .send (ih (fun _ h => menu _ (.tail _ h)) prev) (menu u (.head _)) rfl

theorem oneWay (x y : Q) :
    Reach G false B x y ↔ x+y = B ∧ Generated G y := by
  refine ⟨fun h => ⟨conserved G false B s h,?_⟩,fun h => realize G false B s h.1 h.2⟩
  induction h with
  | start => exact ⟨[],fun _ h => by contradiction,rfl⟩
  | @send x y u r _ g _ ih =>
    obtain ⟨w,menu,e⟩ := ih
    refine ⟨u::w,?_,by rw [List.sum_cons,e]⟩
    intro a m
    rcases List.mem_cons.mp m with rfl|h
    · exact g
    exact menu a h
  | take _ no => contradiction

theorem criterion :
    Saturated G false B ↔ ∀ y, Fits y B → Generated G y := by
  constructor
  · rintro all y ⟨x,e⟩
    exact ((oneWay G B s x y).mp (all x y ((s.comm x y).trans e.symm))).2
  intro gen x y total
  exact realize G false B s total (gen y ⟨x,total.symm.trans (s.comm x y)⟩)

omit s in
theorem forward {x y : Q} (h : Reach G false B x y) : Reach G true B x y := by
  induction h with
  | start => exact .start
  | send _ g e ih => exact .send ih g e
  | take _ no => contradiction

section Example
omit s

def twoThree (u : Nat) := u = 2 ∨ u = 3

private theorem large (n x : Nat) : Reach twoThree false (x+(n+2)) x (n+2) := by
  induction n using Nat.strongRecOn generalizing x with
  | ind n ih =>
    match n with
    | 0 => exact .send (u := 2) .start (.inl rfl) (by omega)
    | 1 => exact .send (u := 3) .start (.inr rfl) (by omega)
    | k+2 =>
      have h := ih k (by omega) (2+x)
      rw [show k+2+2 = 2+(k+2) by omega]
      rw [show 2+x+(k+2) = x+(2+(k+2)) by omega] at h
      exact .send h (.inl rfl) rfl

/-- On a one-way channel even one unit in the receiving part is
impossible. With reversal, pay three and return two to obtain one.
The smaller nonzero stocks cannot perform that detour. -/
theorem direction (b : Nat) :
    (Saturated twoThree false b ↔ b = 0) ∧
    (Saturated twoThree true b ↔ b = 0 ∨ 3 ≤ b) := by
  have zero (t : Bool) : Saturated twoThree t 0 := by
    intro x y e
    rw [show x = 0 by omega,show y = 0 by omega]
    exact .start
  have gap (t : Bool) (p : 0 < b) (small : t = true → b < 3) :
      ¬ Saturated twoThree t b := by
    have inv (x y : Nat) (h : Reach twoThree t b x y) : x+y = b ∧ y ≠ 1 := by
      induction h with
      | start => exact ⟨rfl, Nat.zero_ne_one⟩
      | send _ g _ ih =>
        unfold twoThree at g
        constructor <;> omega
      | take _ e g _ ih =>
        have bound := small e
        unfold twoThree at g
        constructor <;> omega
    exact fun sat => (inv _ 1 (sat (b-1) 1 (by omega))).2 rfl
  refine ⟨⟨fun h => ?_,by rintro rfl; exact zero _⟩,⟨fun h => ?_,?_⟩⟩
  · by_cases p : b = 0
    · exact p
    exact False.elim (gap false (by omega) (by intro e; contradiction) h)
  · by_cases p : b = 0 ∨ 3 ≤ b
    · exact p
    exact False.elim (gap true (by omega) (by intro _; omega) h)
  rintro (rfl|bound) x y total
  · exact zero _ _ _ total
  match y with
  | 0 =>
    rw [Nat.add_zero] at total
    subst x
    exact .start
  | 1 =>
    have h : Reach twoThree true b (b-3) 3 :=
      .send (u := 3) .start (.inr rfl) (by omega)
    rw [show x = 2+(b-3) by omega]
    exact .take h rfl (.inl rfl) rfl
  | k+2 =>
    subst b
    exact forward _ _ (large k x)

end Example

section Action
omit s
open FreeLaw
variable [DecidableEq Q]

/-- A command proposes a direction, a portion and the payer's
remainder. The operator checks the equation before transferring.
On the state side the bit denotes rejection and stays set forever.
Decidable equality is needed only here, for execution. -/
def act (a z : Bool × Q × Q) : Bool × Q × Q :=
  if z.1 then z else
  if a.1 then
    if z.2.2 = a.2.1 + a.2.2 then (false,a.2.1+z.2.1,a.2.2) else (true,z.2)
  else
    if z.2.1 = a.2.1 + a.2.2 then (false,a.2.2,a.2.1+z.2.2) else (true,z.2)

def execute (w : List (Bool × Q × Q)) (z : Bool × Q × Q) :=
  w.foldl (fun t a => (lift act).act (embed a) t) (embed z)

def Allowed (w : List (Bool × Q × Q)) :=
  ∀ a ∈ w, G a.2.1 ∧ (a.1 = true → back = true)

omit [Zero Q] in
private theorem rejected (w : List (Bool × Q × Q)) (x y : Q) :
    execute w (true,x,y) = embed (true,x,y) := by
  induction w with
  | nil => rfl
  | cons _ _ ih => exact ih

/-- Successful executions of the lifted binary action are exactly
the funded paths. There is no choice function for remainders. -/
theorem embedded : Joint (lift (act (Q := Q))) ∧ ∀ x y, Reach G back B x y ↔
    ∃ w, Allowed G back w ∧ execute w (false,B,0) = embed (false,x,y) := by
  have last (w : List (Bool × Q × Q)) (x y : Q)
      (h : execute w (false,B,0) = embed (false,x,y)) (a : Bool × Q × Q) :
      execute (w++[a]) (false,B,0) = embed (act a (false,x,y)) := by
    unfold execute at h ⊢
    rw [List.foldl_append,h]
    rfl
  have add (w : List (Bool × Q × Q)) (h : Allowed G back w) (a : Bool × Q × Q)
      (g : G a.2.1) (d : a.1 = true → back = true) : Allowed G back (w++[a]) := by
    intro b m
    rcases List.mem_append.mp m with inW|single
    · exact h b inW
    rw [List.mem_singleton.mp single]
    exact ⟨g,d⟩
  refine ⟨liftJoint _,fun x y => ⟨?_,?_⟩⟩
  · intro path
    induction path with
    | start => exact ⟨[],fun _ h => by contradiction,rfl⟩
    | @send x y u r _ g e ih =>
      obtain ⟨w,h,run⟩ := ih
      refine ⟨_,add w h (false,u,r) g (by intro bad; contradiction),?_⟩
      rw [last w x y run]
      simp [act,e]
    | @take x y u r _ d g e ih =>
      obtain ⟨w,h,run⟩ := ih
      refine ⟨_,add w h (true,u,r) g (fun _ => d),?_⟩
      rw [last w x y run]
      simp [act,e]
  rintro ⟨w,menu,h⟩
  have sound (p q : Q) (reach : Reach G back B p q) (ok : Allowed G back w)
      (final : execute w (false,p,q) = embed (false,x,y)) : Reach G back B x y := by
    clear h menu
    induction w generalizing p q with
    | nil =>
      have eq : (p,q) = (x,y) := congrArg Prod.snd (Option.some.inj (congrArg Prod.snd final))
      cases eq
      exact reach
    | cons a w ih =>
      obtain ⟨g,d⟩ := ok a (.head _)
      have rest : Allowed G back w := fun _ m => ok _ (.tail _ m)
      change execute w (act a (false,p,q)) = _ at final
      rcases a with ⟨t,u,r⟩
      cases t
      · by_cases e : p = u+r
        · simp [act,e] at final
          exact ih _ _ (.send reach g e) rest final
        simp [act,e,rejected,embed] at final
      · by_cases e : q = u+r
        · simp [act,e] at final
          exact ih _ _ (.take reach (d rfl) g e) rest final
        simp [act,e,rejected,embed] at final
  exact sound B 0 .start menu h

end Action

open Lean Elab Command in
run_cmd
  for decl in [``conserved, ``realize, ``oneWay, ``criterion, ``forward, ``direction,
      ``embedded] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.DivisionAccess

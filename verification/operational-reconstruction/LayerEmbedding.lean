import FreeLayer
set_option autoImplicit false

/-! The extension by a fresh point is determined up to the unique
embedding over the old table carrying the new point to that point.
Even diagrams duplicating the unknown have the same equality theory. -/
namespace UHM.LayerEmbedding
open UHM.FreeLayer UHM.FreeLayer.Layer UHM.EndogenousActions UHM.GeneratedClosure

variable {X Y : Type} {m : X → X → X} {q : Y → Y → Y} {e : X → Y}

structure Embeds (m : X → X → X) (q : Y → Y → Y) (e : X → Y) : Prop where
  inj : ∀ a b, e a = e b → a = b
  op : ∀ a b, e (m a b) = q (e a) (e b)

def interpret (e : X → Y) (q : Y → Y → Y) (z : Y) : Layer X → Y
  | old a => e a
  | tip => z
  | shift a => q z (e a)

def Extra (e : X → Y) (z : Y) := ∀ x, z ≠ e x

theorem here : Embeds m m id := ⟨fun _ _ h => h,fun _ _ => rfl⟩

variable [DecidableEq X]

theorem original (m : X → X → X) : Embeds m (mul m) old :=
  ⟨fun _ _ h => old.inj h,fun _ _ => rfl⟩

theorem unique (z : Y) (g : Layer X → Y) (pres : Embeds (mul m) q g)
    (base : ∀ x, g (old x) = e x) (point : g tip = z) : g = interpret e q z := by
  funext t
  cases t with
  | old a => exact base a
  | tip => exact point
  | shift a =>
    change g (mul m tip (old a)) = _
    rw [pres.op,point,base]
    rfl

variable [DecidableEq Y] (c : Census Y) (law : Laws q)
    (emb : Embeds m q e) {z : Y} (out : Extra e z)

include c law emb out

omit [DecidableEq X] in
theorem external (a : X) : Extra e (q z (e a)) := by
  intro b eq
  apply out (m a b)
  rw [emb.op,← eq,commute c law z,reflect c law]

omit [DecidableEq X] in
theorem injective (x y : Layer X) :
    interpret e q z x = interpret e q z y → x = y := by
  have move (a : X) : q z (e a) ≠ z := by
    rw [commute c law]
    exact UHM.InformationLaws.selfSuccess law.faithful law.self (Ne.symm (out _))
  intro eq
  cases x <;> cases y <;> simp only [interpret] at eq
  case old.old => exact congrArg old (emb.inj _ _ eq)
  case old.tip => exact False.elim (out _ eq.symm)
  case old.shift => exact False.elim (external c law emb out _ _ eq.symm)
  case tip.old => exact False.elim (out _ eq)
  case tip.tip => rfl
  case tip.shift => exact False.elim (move _ eq.symm)
  case shift.old => exact False.elim (external c law emb out _ _ eq)
  case shift.tip => exact False.elim (move _ eq)
  case shift.shift =>
    have same := congrArg (q z) eq
    rw [reflect c law,reflect c law] at same
    exact congrArg shift (emb.inj _ _ same)

omit [DecidableEq X] in
theorem mixed {a b : X} (ne : a ≠ b) :
    q (e a) (q z (e b)) = q z (e (m a b)) := by
  obtain ⟨d,h,live⟩ := derive c law
  have stay : z ≠ act c q (e a) (e b) := by
    rw [raw c d h law.self,← emb.op]
    exact out _
  have t := interchange c d h live (out b) stay (fun eq => ne (emb.inj a b eq))
  rwa [raw c d h law.self,← emb.op] at t

theorem universal : Embeds (mul m) q (interpret e q z) := by
  refine ⟨injective c law emb out,?_⟩
  intro x y
  cases x <;> cases y
  case old.old a b => exact emb.op a b
  case old.tip a => exact commute c law z (e a)
  case old.shift a b =>
    by_cases ne : a = b
    · subst b
      rw [mul,ite_eq_left rfl]
      exact ((congrArg (q (e a)) (commute c law z (e a))).trans (reflect c law _ _)).symm
    rw [mul,ite_eq_right ne]
    exact (mixed c law emb out ne).symm
  case tip.old => rfl
  case tip.tip => exact (law.self z).symm
  case tip.shift => exact (reflect c law _ _).symm
  case shift.old a b =>
    rw [commute c law (interpret e q z (shift a))]
    by_cases ne : b = a
    · subst b
      rw [mul,ite_eq_left rfl]
      exact ((congrArg (q (e a)) (commute c law z (e a))).trans (reflect c law _ _)).symm
    rw [mul,ite_eq_right ne]
    exact (mixed c law emb out ne).symm
  case shift.tip a =>
    exact ((commute c law (q z (e a)) z).trans (reflect c law _ _)).symm
  case shift.shift a b =>
    by_cases ne : a = b
    · subst b
      rw [mul,ite_eq_left rfl]
      exact (law.self _).symm
    rw [mul,ite_eq_right ne]
    obtain ⟨d,h,live⟩ := derive c law
    have t := parallel c d h live (out a) (out b) (fun eq => ne (emb.inj a b eq))
    rw [raw c d h law.self] at t
    exact (emb.op a b).trans t.symm

open Lean Elab Command in
run_cmd
  for decl in [``original, ``unique, ``external, ``injective, ``mixed, ``universal] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms original
#print axioms unique
#print axioms external
#print axioms injective
#print axioms mixed
#print axioms universal
end UHM.LayerEmbedding

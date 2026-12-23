import ActicaContactContrast
set_option autoImplicit false

/-! One preparation value cannot bootstrap a split. The obstruction
is at the level of the post-contact probe, not the detector report.
No idempotence of contact is required. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a b : X}
    {x y : X} {xs : List X}

inductive Span (L : X → X → X) (a b : X) : X → Prop where
  | first : Span L a b a
  | other : Span L a b b
  | contact {z w} : Span L a b z → Span L a b w → Span L a b (L z w)

variable (h : Bench L lamp a)
include h

theorem untwist (x : X) : L (L x x) (L x x) = x := by
  change L (D L x) (L x x) = x
  rw [h.law.stable x,h.mirror x]

theorem unmask (same : forward L a x a = forward L a y a) : L x a = L y a := by
  unfold forward at same
  rw [← h.law.moves x a a,← h.law.moves y a a] at same
  exact (untwist h _).symm.trans ((congrArg (fun z => L z z) same).trans (untwist h _))

theorem exchange (fx : L x a = b) (fy : L y a = b) {z : X} (m : Span L a b z) :
    Span L a b (L x z) ∧ L x z = L y z := by
  induction m with
  | first => exact ⟨fx.symm ▸ Span.other,fx.trans fy.symm⟩
  | other =>
    have ex : L x b = a := by rw [← fx,h.mirror x]
    have ey : L y b = a := by rw [← fy,h.mirror y]
    exact ⟨by rw [ex];exact Span.first,ex.trans ey.symm⟩
  | contact _ _ i j =>
    rw [← h.law.moves x,← h.law.moves y]
    exact ⟨.contact i.1 j.1,by rw [i.2,j.2]⟩

theorem confined (one : ∀ u ∈ xs, L u a = b) {z : X}
    (access : Accessible L a (bank L a xs) z) : Span L a b z := by
  obtain ⟨w,ok,rfl⟩ := access
  induction w with
  | nil => exact .first
  | cons p w ih =>
    have prev := ih (fun q m => ok q (List.mem_cons_of_mem _ m))
    change Span L a b (effect L p (point L a w))
    rcases List.mem_append.mp (ok p List.mem_cons_self) with pos|neg
    · obtain ⟨u,mu,rfl⟩ := List.mem_map.mp pos
      have e : effect L (capture L a (a,a) u) (point L a w) = L u (L a (point L a w)) :=
        firstRead h _ _ _ 0
      rw [e]
      exact (exchange h (one _ mu) (one _ mu) (.contact .first prev)).1
    obtain ⟨q,mq,rfl⟩ := List.mem_map.mp neg
    obtain ⟨u,mu,rfl⟩ := List.mem_map.mp mq
    rw [reverseRead h]
    exact .contact .first (exchange h (one _ mu) (one _ mu) prev).1

theorem noBootstrap (mx : x ∈ xs) (my : y ∈ xs)
    (one : ∀ u ∈ xs, forward L a u a = forward L a x a)
    (t : Term xs) {z : X} (access : Accessible L a (bank L a xs) z) :
    forward L a (eval L a xs x t) z = forward L a (eval L a xs y t) z := by
  have bound : ∀ u ∈ xs, L u a = L x a := fun u m => unmask h (one u m)
  refine ((nested h (inputs h mx ?_) t).1 z access).2
  intro w hit
  exact (exchange h rfl (bound y my) (.contact .first (confined h bound hit))).2

/-- In particular, if the two initial probe values are identical,
even their entire contact algebra on its own cannot split them. -/
theorem two (same : forward L a x a = forward L a y a)
    (t : Term [x,y]) {z : X} (access : Accessible L a (bank L a [x,y]) z) :
    forward L a (eval L a [x,y] x t) z = forward L a (eval L a [x,y] y t) z := by
  refine noBootstrap h List.mem_cons_self (List.mem_cons_of_mem _ List.mem_cons_self) ?_ t access
  intro u m
  rcases List.mem_cons.mp m with rfl|e
  · rfl
  obtain rfl := List.mem_singleton.mp e
  exact same.symm

end UHM.ContactTrace.Panel.Echo

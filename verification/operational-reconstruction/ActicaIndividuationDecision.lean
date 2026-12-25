import ActicaIndividuationOutcome
import ActicaIndividuationCoincidence
set_option autoImplicit false

namespace UHM.IndividuationWorld
open IndividuationLinear IndividuationBus IndividuationScale NecessityBirth FreeLaw

/-- Up to the first rest observation, both controllers keep requesting
one emission. The pair follows two open-loop runs for that prefix. -/
private theorem untilStop (m n x h : Nat) (l : x < m) (r : x < n) :
    ∃ t ≤ h, iterate (regulate (tune m n) (0,0)) (x,x) t =
      ((x+n*t)%m,(x+m*t)%n) ∧
      (t = h ∨ (x+n*t)%m = 0 ∨ (x+m*t)%n = 0) := by
  induction h with
  | zero =>
    refine ⟨0,Nat.le_refl _,?_,.inl rfl⟩
    exact Prod.ext (Nat.mod_eq_of_lt l).symm (Nat.mod_eq_of_lt r).symm
  | succ k ih =>
    obtain ⟨t,le,eq,stop⟩ := ih
    by_cases a : (x+n*t)%m = 0
    · exact ⟨t,Nat.le_succ_of_le le,eq,.inr (.inl a)⟩
    by_cases b : (x+m*t)%n = 0
    · exact ⟨t,Nat.le_succ_of_le le,eq,.inr (.inr b)⟩
    have same := stop.resolve_right (fun z => z.elim a b)
    subst t
    refine ⟨k+1,Nat.le_refl _,?_,.inl rfl⟩
    rw [iterate,eq]
    change cycle (tune m n) (request 0) (request 0) _ = _
    rw [cycle,privateTune]
    simp only [residual,response,hear,request,ite_eq_right a,ite_eq_right b,
      Nat.mul_zero,Nat.zero_add,Nat.mod_add_mod,Nat.mul_succ,Nat.add_assoc]

def differ (v : Phases) := request 0 v.1 ≠ request 0 v.2

private theorem unit (d : Nat) (pd : 0 < d) (good : d%3 ≠ 1) :
    ∃ t < 2*d+1, differ (reading d 1 t) := by
  have ⟨pl,pr⟩ := active d 1 pd Nat.zero_lt_one
  have g := (coprime d 1 pd Nat.zero_lt_one).mpr ⟨rfl,good⟩
  have cut : divisor ⟨younger d 1,older d 1⟩ = 1 :=
    (Nat.gcd_comm (younger d 1) (older d 1)).trans g
  obtain ⟨h,time,stop⟩ := (possible ⟨younger d 1,older d 1⟩ (Nat.zero_lt_of_lt pr)
    (Nat.zero_lt_of_lt pl) 1 0 pr (Nat.zero_lt_of_lt pr)).mpr (by rw [cut])
  obtain ⟨t,le,eq,reason⟩ := untilStop _ _ 1 h pl pr
  have early : t < 2*d+1 := by
    have k : t < younger d 1 := Nat.lt_of_le_of_lt le time
    rwa [(expanded d 1).2,Nat.mul_one] at k
  have one : (1+younger d 1*t) % older d 1 = 0 ∨
      (1+older d 1*t) % younger d 1 = 0 :=
    reason.elim (fun a => .inr (a.symm ▸ stop)) id
  have gt : 1 < d := Nat.lt_of_le_of_ne pd (fun e => good (by rw [← e]))
  have apart := noCoincidence d 1 t gt Nat.zero_lt_one early
  refine ⟨t,early,?_⟩
  rw [reading,pairAt,eq]
  rcases one with l|r
  · have b := fun r => apart (Nat.dvd_of_mod_eq_zero l) (Nat.dvd_of_mod_eq_zero r)
    simp only [differ,request,ite_eq_left l,ite_eq_right b]
    exact Nat.zero_ne_one
  have a := fun l => apart (Nat.dvd_of_mod_eq_zero l) (Nat.dvd_of_mod_eq_zero r)
  simp only [differ,request,ite_eq_right a,ite_eq_left r]
  exact Nat.one_ne_zero

/-- Same starting phase and same policy. No external prompts.
This is divergence of actual choices on the generated trajectory. -/
private theorem propagate (d x t : Nat) (px : 0 < x) (v : differ (reading d 1 t)) :
    differ (reading d x t) := by
  rw [scaling d x t px]
  have e (a : Nat) : request 0 (x*a) = request 0 a := requestScale x px 0 a
  exact fun k => v ((e _).symm.trans (k.trans (e _)))

theorem decisions (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    (∃ t, differ (reading d x t)) ↔ d%3 ≠ 1 := by
  constructor
  · rintro ⟨t,h⟩ bad
    have k := blocked d x t px bad
    exact h ((ite_eq_right k.1).trans (ite_eq_right k.2).symm)
  intro good
  obtain ⟨t,_,v⟩ := unit d pd good
  exact ⟨t,propagate d x t px v⟩

theorem observed (d x : Nat) (pd : 0 < d) (px : 0 < x) (good : d%3 ≠ 1) :
    ∃ t < 2*d+1, ∃ v, generate (act d) (.seed (initial x) 2) (t+1) =
      embed (.running (filled x) (pairAt d x) v) ∧ differ v := by
  obtain ⟨t,b,v⟩ := unit d pd good
  exact ⟨t,b,_,realized d x t,propagate d x t px v⟩

end UHM.IndividuationWorld

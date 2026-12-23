import ActicaContactExchange
set_option autoImplicit false

/-! The carrier seen by the controller need not be faithful in general.
On a spanning drive the raw input itself can be recovered up to equality.
This also rules out even periods in the spanning two-reference case. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} {L : X → X → X} {a b : X} {n : Nat} {P : X → X}

theorem Tour.short (h : Tour P a n) (i : Nat) (pos : 0 < i) (lt : i < n+n)
    (eq : Nat.repeat P i a = a) : i = n := by
  by_cases early : i < n
  · exact False.elim (h.first _ pos early eq)
  by_cases same : i = n
  · exact same
  apply False.elim (h.first (i-n) (by omega) (by omega) _)
  have e := join P (i-n) n a
  rw [h.home,Nat.sub_add_cancel (by omega : n ≤ i)] at e
  exact e.trans eq

variable (law : Law L) (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
include law ha hb

theorem orbitRow (i : Nat) (x : X) :
    let p := L b ∘ L a
    L (Nat.repeat p i a) x = Nat.repeat p (2*i) (L a x) := by
  let p := L b ∘ L a
  have along (u v : X) : L (p u) (p v) = p (L u v) := by
    unfold p
    simp only [Function.comp_apply,law.moves]
  have flip (v : X) : p (L a (p v)) = L a v := by
    unfold p
    simp only [Function.comp_apply,ha,hb]
  change L (Nat.repeat p i a) x = Nat.repeat p (2*i) (L a x)
  induction i generalizing x with
  | zero => rfl
  | succ i ih =>
    have onto : Function.Surjective p := Function.Surjective.comp (law.onto b) (law.onto a)
    obtain ⟨v,rfl⟩ := onto x
    rw [Nat.repeat,along,ih,Nat.mul_succ]
    have e : Nat.repeat p (2*i+2) (L a (p v)) =
        Nat.repeat p (2*i+1) (p (L a (p v))) :=
      (join p (2*i+1) 1 _).symm
    rw [e,flip]
    rfl

variable (h : Tour (L b ∘ L a) a n)
include h

theorem placement (i : Nat) (lt : i < n) (found : Nat.repeat (L b ∘ L a) i a = b) :
    (n = 1 ∧ i = 0) ∨ 2*i = n+1 := by
  let p := L b ∘ L a
  have e : p a = Nat.repeat p (2*i) a := by
    have step := orbitRow law ha hb i (L a a)
    dsimp only at step
    rw [found,ha] at step
    exact step
  by_cases z : i = 0
  · subst i
    have one : Nat.repeat p 1 a = a := e
    exact .inl ⟨(h.short 1 (by decide) (by omega) one).symm,rfl⟩
  have inj : Function.Injective p := (law.cancel b).comp (law.cancel a)
  have w : Nat.repeat p (2*i-1) a = a := by
    apply inj
    change Nat.repeat p ((2*i-1)+1) a = p a
    rw [show 2*i-1+1=2*i by omega,← e]
  have := h.short (2*i-1) (by omega) (by omega) w
  exact .inr (by omega)

theorem odd (second : b ∈ walk (L b ∘ L a) a n) : ∃ m, n=2*m+1 := by
  obtain ⟨i,mi,e⟩ := List.mem_map.mp second
  rcases placement law ha hb h i (List.mem_range.mp mi) e with ⟨u,_⟩|u
  · exact ⟨0,u⟩
  · exact ⟨i-1,by omega⟩

theorem raw (span : Spans (L b ∘ L a) a n) :
    Function.Injective (fun x => L x (L a a)) := by
  obtain ⟨m,parity⟩ := odd law ha hb h (span b)
  let p := L b ∘ L a
  have inj : Function.Injective p := (law.cancel b).comp (law.cancel a)
  have back (i j : Nat) (lt : i < j) (small : j < n)
      (eq : Nat.repeat p (2*i) a = Nat.repeat p (2*j) a) : False := by
    have w : Nat.repeat p (2*(j-i)) a = a := by
      apply cancelSteps inj (2*i)
      rw [join,show 2*i+2*(j-i)=2*j by omega,eq]
    have := h.short (2*(j-i)) (by omega) (by omega) w
    omega
  intro x y eq
  obtain ⟨i,mi,rfl⟩ := List.mem_map.mp (span x)
  obtain ⟨j,mj,rfl⟩ := List.mem_map.mp (span y)
  dsimp only at eq
  rw [orbitRow law ha hb i,orbitRow law ha hb j,ha] at eq
  have same := Nat.le_antisymm (Nat.le_of_not_gt (fun g => back j i g (List.mem_range.mp mi) eq.symm))
    (Nat.le_of_not_gt (fun g => back i j g (List.mem_range.mp mj) eq))
  rw [same]

theorem rawReading {lamp : X → Bool} (single : Single lamp) (on : lamp a = true)
    (span : Spans (L b ∘ L a) a n) (s : Device X) (ts : List (Device X × Pause))
    (budget : n/2 ≤ ts.length) :
    Function.Injective (fun x => report L lamp (prepare L lamp a b s false ts) (L x (L a a))) :=
  ((optimum law single on ha hb h span s ts).1.mpr budget).comp (raw law ha hb h span)

end UHM.ContactTrace.Panel

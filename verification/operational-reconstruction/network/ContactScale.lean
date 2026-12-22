import OrbitSeparation
set_option autoImplicit false

/-! A completed contact has a response on all probes. Whether its order
relative to a second contact can be forgotten is a separate question. -/
namespace UHM.ContactScale
open ContactTransport Recipe OrbitImage
variable {X : Type} {L : X → X → X} {a b : X}

/-- Closure of the repertoire of responses. The actual carriers may
include arbitrarily many copies of a response. -/
def Origin (L : X → X → X) (a b : X) :=
  ∀ x, ∃ t : Recipe Bool, L x = L (t.make L (pair a b))

def Swap (L : X → X → X) (p q : X × X) :=
  ∀ x, effect L p (effect L q x) = effect L q (effect L p x)

def Erasable (L : X → X → X) := ∀ p q, Swap L p q

def Uniform (L : X → X → X) (a : X) :=
  ∀ s x, L s (L s x) = L a (L a x)

theorem onRows (origin : Origin L a b)
    (Q : (X → X) → Prop) (qa : Q (L a)) (qb : Q (L b))
    (join : ∀ x y, Q (L x) → Q (L y) → Q (L (L x y))) (s : X) : Q (L s) := by
  obtain ⟨t,e⟩ := origin s
  rw [e]
  exact least (pair a b) (fun x => Q (L x)) (by intro i; cases i; exact qa; exact qb)
    join _ ⟨t,rfl⟩

theorem central (law : Law L) (origin : Origin L a b) (test : Swap L (a,a) (a,b))
    (s x : X) : L a (L a (L s x)) = L s (L a (L a x)) := by
  let Q := fun f : X → X => ∀ z, L a (L a (f z)) = f (L a (L a z))
  have base : Q (L b) := by
    intro z
    obtain ⟨u,rfl⟩ := law.onto a z
    exact test u
  suffices Q (L s) from this x
  apply onRows origin Q (fun _ => rfl) base
  intro y z p q t
  obtain ⟨v,rfl⟩ := law.onto y t
  rw [law.moves,p,q,p,law.moves]

theorem uniform (law : Law L) (mov : Active L) (origin : Origin L a b)
    (test : Swap L (a,a) (a,b)) : Uniform L a := by
  intro s
  induction mov a s with
  | start => exact fun _ => rfl
  | @act t y _ ih =>
    intro x
    obtain ⟨u,rfl⟩ := law.onto t x
    rw [law.moves,law.moves,ih,central law origin test]

/-- A probe undergoing two equal stimuli advances by the same map,
even when that map has no fixed point. -/
theorem drift (law : Law L) (un : Uniform L a) (x : X) :
    D L (D L x) = L a (L a x) := by
  unfold D
  rw [show L (L x x) = L x from law.stable x,un]

theorem centralOfUniform (un : Uniform L a) (s x : X) :
    L a (L a (L s x)) = L s (L a (L a x)) := by
  rw [← un s,← un s x]

/-- Compare arbitrary blocks by inserting the same reference pulse.
Cancellation uses surjectivity and does not remove a physical step. -/
private theorem combine (law : Law L) (un : Uniform L a) (f : X → X)
    (base : ∀ x, f (L a (L a x)) = L a (L a (f x))) {s t : X}
    (p : ∀ x, f (L s (L a x)) = L s (L a (f x)))
    (q : ∀ x, f (L a (L t x)) = L a (L t (f x))) (x : X) :
    f (L s (L t x)) = L s (L t (f x)) := by
  obtain ⟨y,rfl⟩ := law.onto a x
  obtain ⟨z,rfl⟩ := law.onto a y
  rw [base,← centralOfUniform un t,← centralOfUniform un t,p,q]

private theorem extend (law : Law L) (origin : Origin L a b) (un : Uniform L a)
    (f : X → X) (base : ∀ x, f (L a (L a x)) = L a (L a (f x)))
    (ab : ∀ x, f (L b (L a x)) = L b (L a (f x)))
    (ba : ∀ x, f (L a (L b x)) = L a (L b (f x))) (s t x : X) :
    f (L s (L t x)) = L s (L t (f x)) := by
  let Q := fun g : X → X =>
    (∀ y, f (g (L a y)) = g (L a (f y))) ∧ (∀ y, f (L a (g y)) = L a (g (f y)))
  have all (z : X) : Q (L z) := by
    apply onRows origin Q ⟨base,base⟩ ⟨ab,ba⟩
    intro u v p q
    constructor
    · intro y
      obtain ⟨w,rfl⟩ := law.onto a y
      obtain ⟨z,rfl⟩ := law.onto a w
      rw [base,← un u (L a z),← un u (L a (f z)),law.moves,law.moves,
        combine law un f base p.1 q.2,p.1]
    · intro y
      obtain ⟨w,rfl⟩ := law.onto u y
      obtain ⟨v',rfl⟩ := law.onto a w
      rw [p.1,law.moves,law.moves,p.2,q.1]
  exact combine law un f base (all s).1 (all t).2 x

/-- One comparison of the original contacts controls the entire
repertoire, including contacts with participants produced much later. -/
theorem allOrders (law : Law L) (mov : Active L) (origin : Origin L a b) :
    Swap L (a,a) (a,b) ↔ Erasable L := by
  refine ⟨fun test => ?_,fun h => h _ _⟩
  have un := uniform law mov origin test
  have slide := centralOfUniform un
  have cross (x : X) : L b (L a (L a (L b x))) = L a (L b (L b (L a x))) := by
    rw [slide b,un b,un b]
  have ab := extend law origin un (L b ∘ L a) (fun x => (test x).symm)
    (fun _ => rfl) cross
  have ba := extend law origin un (L a ∘ L b)
    (fun x => congrArg (L a) (slide b x).symm) (fun x => (cross x).symm) (fun _ => rfl)
  rintro ⟨t,s⟩ ⟨v,u⟩ x
  exact extend law origin un (L s ∘ L t)
    (fun y => by simp only [Function.comp_apply]; rw [slide s,slide t])
    (fun y => (ab s t y).symm) (fun y => (ba s t y).symm) u v x

end UHM.ContactScale

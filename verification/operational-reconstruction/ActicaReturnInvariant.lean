import ActicaReturnControls
set_option autoImplicit false

/-! Within one reachable transport table all pairs that generate the
response repertoire have the same return times. No bound on the size
of the table or on the duration of an experiment is needed. -/
namespace UHM.ActicaReturnInvariant
open OperationalNetwork.Actica.Autonomy
open ContactTransport ContactScale OrbitImage ActicaReturnControls

variable {X : Type} {L : X → X → X} {a b c d : X} {m n : Nat}

private theorem selfComm (f : X → X) (k : Nat) : Comm (run f k) f := by
  intro x
  change run f (k+1) x = _
  rw [append]
  rfl

/-- Returning the response of b requires a commutation on all probes.
The carrier of b need not return. -/
theorem returnIff (law : Law L) (k : Nat) :
    L (run (L a) k b) = L b ↔ Comm (run (L a) k) (L b) := by
  have move (x : X) :
      L (run (L a) k b) (run (L a) k x) = run (L a) k (L b x) := by
    induction k generalizing b x with
    | zero => rfl
    | succ k ih => rw [run,run,ih,law.moves,run]
  constructor
  · intro back x
    exact (move x).symm.trans (congrFun back _)
  · intro slide
    have onto (j : Nat) : Function.Surjective (run (L a) j) := by
      induction j with
      | zero => exact fun x => ⟨x,rfl⟩
      | succ j ih => exact ih.comp (law.onto a)
    funext x
    obtain ⟨y,rfl⟩ := onto k x
    exact (move y).trans (slide y)

private def Detects (L : X → X → X) (a b : X) :=
  ∀ f, Comm f (L a) → Comm f (L b) → ∀ s, Comm f (L s)

private theorem detects (law : Law L) (origin : Origin L a b) : Detects L a b := by
  intro f left right s
  apply onRows origin (Comm f) left right
  intro u v p q x
  obtain ⟨y,rfl⟩ := law.onto u x
  rw [law.moves,p,q,p,law.moves]

/-- Production extends commutation from the two seeds to every row. -/
theorem centralPower (law : Law L) (origin : Origin L a b)
    (back : L (run (L a) n b) = L b) (s : X) : Comm (run (L a) n) (L s) :=
  detects law origin _ (selfComm _ _) ((returnIff law n).mp back) s

private theorem powers (law : Law L) (mov : Active L) (test : Detects L a b) (k : Nat) :
    L (run (L a) k b) = L b ↔ ∀ s t, run (L s) k = run (L t) k := by
  constructor
  · intro back
    have slide := test _ (selfComm _ _) ((returnIff law k).mp back)
    have shift (t y x : X) (j : Nat) : run (L (L t y)) j (L t x) = L t (run (L y) j x) := by
      induction j generalizing x with
      | zero => rfl
      | succ j ih => rw [run,law.moves,ih,run]
    have each (s : X) : run (L s) k = run (L a) k := by
      induction mov a s with
      | start => rfl
      | @act t y _ ih =>
        funext x
        obtain ⟨u,rfl⟩ := law.onto t x
        rw [shift,ih,slide t]
    exact fun s t => (each s).trans (each t).symm
  · intro same
    apply (returnIff law k).mpr
    rw [same a b]
    exact selfComm _ _

/-- A return at one generating pair is equivalent to equality of the
corresponding powers as maps. Their common value may move the probe. -/
theorem commonPower (law : Law L) (mov : Active L) (origin : Origin L a b) (k : Nat) :
    L (run (L a) k b) = L b ↔ ∀ s t, run (L s) k = run (L t) k :=
  powers law mov (detects law origin) k

theorem sameReturns (law : Law L) (mov : Active L)
    (p : Origin L a b) (q : Origin L c d) (k : Nat) :
    L (run (L a) k b) = L b ↔ L (run (L c) k d) = L d :=
  (commonPower law mov p k).trans (commonPower law mov q k).symm

theorem sameFirst (law : Law L) (mov : Active L)
    (p : Origin L a b) (q : Origin L c d) (k : Nat) :
    First L a b k ↔ First L c d k := by
  simp only [First,ne_eq,sameReturns law mov p q]

/-- A competing period cannot be obtained by changing the generating pair. -/
theorem unique (law : Law L) (mov : Active L)
    (p : Origin L a b) (q : Origin L c d) (u : First L a b m) (v : First L c d n) :
    m = n := by
  have w := (sameFirst law mov p q m).mp u
  exact Nat.le_antisymm
    (Nat.le_of_not_gt (fun h => w.2.2 n v.1 h v.2.1))
    (Nat.le_of_not_gt (fun h => v.2.2 m w.1 h w.2.1))

open MathFoundations.Autogeny.Autopoiema ActicaContactFormation

/-- A map commuting with both new responses also commutes with the old
ones. This needs no recipe that implements an inverse action. -/
private theorem renewed (law : Law L) (test : Detects L a b) : Detects L b (L b a) := by
  intro f left right
  apply test f _ left
  intro x
  apply law.cancel b
  rw [← left,← law.moves,right,left,law.moves]

/-- After any number t of certified renewals, freeze the first actor
of the resulting pair and test the second. Its first response return
still takes exactly the original number of exposures. -/
theorem afterRenewals (cert : SelfReproCert (plant L)) (rev : Rows L)
    (mov : Active L) (origin : Origin L a b) (t k : Nat) :
    let pair := (Nat.repeat (SelfTrace.update cert) t ⟨(a,b),trivial⟩).val
    First L pair.1 pair.2 k ↔ First L a b k := by
  have law := certified cert rev
  have test : Detects L (line L a b t).1 (line L a b t).2 := by
    induction t with
    | zero => exact detects law origin
    | succ t ih => exact renewed law ih
  dsimp only
  rw [trajectory L cert]
  simp only [First,ne_eq,powers law mov test,commonPower law mov origin]

end UHM.ActicaReturnInvariant

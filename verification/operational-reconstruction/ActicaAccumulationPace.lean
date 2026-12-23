import ActicaAccumulationSweep
set_option autoImplicit false

/-! One finite survey per base step. Every proposed intervention
starts on the same response. The certified return wire restores it.
No fairness hypothesis about selecting a particular record is used. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X} {d r : X × X} {t : X} {lamp : X → Bool}

def panel (L : X → X → X) (lamp : X → Bool) (t : X)
    (ps : Path X) (n : Nat) (y : X) :=
  (layer L lamp t ps n).map (fun w => (play L w y,back L t w (play L w y)))

theorem offered (bench : Bench L lamp t) (h : Flat L)
    (all : ∀ x, Visits L d x) {ps : Path X} {n : Nat}
    (ready : closed L lamp t ps (layer L lamp t ps n) = true) (y v z : X) :
    (v,z) ∈ panel L lamp t ps n y ↔ Accessible L y ps v ∧ z = y := by
  rw [panel,List.mem_map]
  constructor
  · rintro ⟨w,m,eq⟩
    obtain ⟨rfl,hz⟩ := Prod.mk.inj eq
    exact ⟨⟨w,(actual m).1,rfl⟩,hz.symm.trans (restore bench w y)⟩
  rintro ⟨⟨w,ok,rfl⟩,rfl⟩
  obtain ⟨u,m,same⟩ := final bench ready ok
  have eq := (oneWitness h (all t) u w).mp same
  exact ⟨u,m,Prod.ext (congrFun eq _) (restore bench _ _)⟩

def survey (L : X → X → X) (lamp : X → Bool) (t : X)
    (banks : Nat → Path X) (depth : Nat → Nat) (d r : X × X) (x y : X) (n : Nat) :=
  (run L d x n,panel L lamp t (banks n) (depth n) (run L r y n))

theorem persist {banks : Nat → Path X} (kept : ∀ i, Simulates L (banks i) (banks (i+1)))
    (i k : Nat) {x y : X} (ok : Accessible L x (banks i) y) :
    Accessible L x (banks (i+k)) y := by
  induction k with
  | zero => exact ok
  | succ k ih => exact (kept _).mono ih

theorem later (d : X × X) (x : X) (n k : Nat) :
    run L d x (n+k) = run L d (run L d x n) k := by
  induction k with
  | zero => rfl
  | succ k ih => exact congrArg (effect L d) ih

/-- Every previously reachable joint test occurs again after any
specified delay, even during an infinite sequence of insertions.
The index counts completed rounds. It is not a wall-time bound. -/
theorem revisit {banks : Nat → Path X} {depth : Nat → Nat} {F : X → X}
    (bench : Bench L lamp t) (h : Flat L) (all : ∀ x, Visits L d x)
    (agree : Sends F (effect L d) (effect L r))
    (kept : ∀ i, Simulates L (banks i) (banks (i+1)))
    (ready : ∀ i, closed L lamp t (banks i) (layer L lamp t (banks i) (depth i)) = true)
    (x : X) (i delay : Nat) (u v : X) (ok : Joint L d r (banks i) x (F x) u v) :
    ∃ n, i+delay ≤ n ∧
      let stage := survey L lamp t banks depth d r x (F x) n
      stage.1 = u ∧ (v,F u) ∈ stage.2 := by
  obtain ⟨k,hit⟩ := all (run L d x (i+delay)) u
  have atTime : run L d x (i+delay+k) = u := (later d x _ _).trans hit
  refine ⟨_,Nat.le_add_right (i+delay) k,atTime,?_⟩
  change (v,F u) ∈ panel L lamp t _ _ (run L r (F x) (i+delay+k))
  rw [← agree.path,atTime,offered bench h all (ready _),Nat.add_assoc]
  exact ⟨persist kept i (delay+k) ((fiber h (all x) agree).mp ok),rfl⟩

end UHM.Accumulation

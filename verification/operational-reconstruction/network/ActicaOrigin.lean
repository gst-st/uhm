import ActicaPointers
import ActicaSelfClock
set_option autoImplicit false

/-! Distinguish the law of the sector from the law that couples
its operations into a self-acting experimental apparatus. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Engine
variable {A B : Type} [DecidableEq B] (D : Circuit A B)

theorem projects (s : Cell A B) :
    (tick D s).phase = (issue D s.phase (sense D s)).1 := by
  unfold tick
  cases issue D s.phase (sense D s) with
  | mk p o => cases o <;> rfl

theorem causal : Autonomy.Local (tick D) Cell.phase (sense D) := by
  intro x y i r
  rw [projects,projects,i,r]

omit [DecidableEq B] in
private theorem down {n : Nat} {c : B → Option A} {k : B → Program A B}
    (h : Within n (.query c k)) (b : B) : k b ≠ .query c k := by
  intro loop
  induction n with
  | zero => contradiction
  | succ n ih =>
    have m := h b
    rw [loop] at m
    exact ih m

theorem moves {n : Nat} (ok : Correct D n) {s : Cell A B} (h : Legal D s.phase) :
    (tick D s).phase ≠ s.phase := by
  obtain d := sized D ok h
  rw [projects]
  generalize sense D s = b
  generalize s.phase = i at *
  cases i with
  | clean w =>
    cases w with
    | nil => intro bad; contradiction
    | cons a w =>
      intro bad
      have e : w = a :: w := Phase.clean.inj bad
      have l := congrArg List.length e
      rw [List.length_cons] at l
      omega
  | ask p =>
    cases p with
    | done => intro bad; contradiction
    | query c k => exact fun e => down (n := n) (k := k) (c := c) d b (Phase.ask.inj e)
  | inspect p =>
    cases p with
    | done => intro bad; contradiction
    | query c k => exact fun e => down (n := n) (k := k) (c := c) d b (Phase.inspect.inj e)

/-- The square control is synthesized by the general procedure.
The explicit comparison witnesses existence at depth two only. -/
theorem squareCompiles : ∃ c,
    compile SquareMotion.G Prod.snd 2 = some c ∧ Correct c 3 := by
  have yes : (compile SquareMotion.G Prod.snd 2).isSome := by
    apply compilationIff.mpr
    constructor
    · refine ⟨[none,none],?_⟩
      rintro ⟨b,i⟩
      revert b i
      decide
    refine ⟨Fin 4 × Fin 4,two (fun j => (false,1-j)),fun _ _ => trivial,?_⟩
    intro x y pair eq
    have e := squarePlan eq
    subst y
    exact requested.mp pair ((Feedback.equivalence Trial.eqv).refl _)
  obtain ⟨c,hit⟩ := Option.isSome_iff_exists.mp yes
  exact ⟨c,hit,(compiled c hit).2.2⟩

/-- A hidden distinction is recovered, not just a copy of the initial bit. -/
theorem hidden {c : Circuit SquareMotion.State (Fin 4)}
    (hit : compile SquareMotion.G Prod.snd 2 = some c) :
    ∃ x y, c.read x = c.read y ∧ answer c.G c.read c.plan x ≠ answer c.G c.read c.plan y := by
  obtain ⟨arena,sensor,ok⟩ := compiled _ hit
  refine ⟨(false,0),(true,0),by rw [sensor],?_⟩
  intro eq
  have h := (ok.exactReport _ _).mp eq
  rw [arena,sensor] at h
  have bad := squarePlan (unobservable _ h)
  contradiction

#print axioms causal
#print axioms moves
#print axioms squareCompiles
#print axioms hidden
end OperationalNetwork.Actica.SingleRun.Inquiry.Engine

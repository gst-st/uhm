import ActicaWireEngine
set_option autoImplicit false

/-! Safety survives arbitrary changes between validation rounds.
Progress needs enough time with adequate routes. No flag for the end of
a transient, start command, or prepared candidate address is supplied. -/
namespace OperationalNetwork.Actica.Wire.Bus
open SingleRun.Inquiry.Engine Autonomy
variable {K P A B : Type} [DecidableEq K] [DecidableEq A] [DecidableEq B]
  (U : Bus P K) (D : Circuit A B) (h : Contrast D.read)

def possible := Covers U.G U.port U.width

omit [DecidableEq K] in
theorem necessary {c : Book} (link : U.ready c) : U.possible :=
  fun i => ⟨_,wordLength U.letters U.width _,link i⟩

include h

/-- Soundness does not use a successful calibration hypothesis. -/
theorem safe (s : Panel A B) :
    ((U.event D s).1 = none ∧ view (U.advance D s) = view s) ∨
    ((U.event D s).1 = output D (view s) ∧ view (U.advance D s) = tick D (view s)) := by
  cases t : agrees (U.search D s.payload s.book) s.book with
  | false =>
    have no := mt (U.testIff D h _ _).mpr (show agrees _ _ ≠ true by rw [t]; decide)
    have stop := U.hold D h s no
    exact .inl ⟨stop.1,by rw [stop.2]; rfl⟩
  | true =>
    have yes := U.deliver D h s ((U.testIff D h _ _).mp t)
    exact .inr ⟨yes.1,yes.2.1⟩

theorem follows (s : Panel A B) (link : U.ready s.book) (j : Nat) :
    let t := run (U.advance D) j s
    t.book = s.book ∧ view t = run (tick D) j (view s) ∧ (U.event D t).1 = output D (view t) := by
  induction j with
  | zero => exact ⟨rfl,rfl,(U.deliver D h s link).1⟩
  | succ j ih =>
    dsimp only at *
    let z := run (U.advance D) j s
    have ok : U.ready z.book := by unfold z; rw [ih.1]; exact link
    obtain ⟨_,did,b⟩ := U.deliver D h z ok
    rw [append,append]
    have eq : (U.advance D z).book = s.book := b.trans ih.1
    have after := U.deliver D h (U.advance D z) (by rw [eq]; exact link)
    exact ⟨eq,did.trans (congrArg (tick D) ih.2.1),after.1⟩

/-- Until the first validation, all three physical values, control
position and role assignment are exactly the initial ones. -/
theorem before (s : Panel A B) (n : Nat) :
    (∃ j ≤ n, let z := run (U.advance D) j s; U.ready z.book ∧ view z = view s) ∨
    run (U.advance D) n s = {s with book := run (U.search D s.payload) n s.book} := by
  induction n with
  | zero => exact .inr rfl
  | succ n ih =>
    rcases ih with ⟨j,l,ok⟩|eq
    · exact .inl ⟨j,Nat.le_succ_of_le l,ok⟩
    let b := run (U.search D s.payload) n s.book
    cases t : agrees (U.search D s.payload b) b with
    | true =>
      left
      refine ⟨n,Nat.le_succ _,?_⟩
      rw [eq]
      exact ⟨(U.testIff D h _ _).mp t,rfl⟩
    | false =>
      right
      have bad : ¬ U.ready b := fun k => Bool.noConfusion (t.symm.trans ((U.testIff D h b s.payload).mpr k))
      rw [append,eq,append]
      exact (U.hold D h _ bad).2

theorem first (ok : U.possible) (s : Panel A B) :
    ∃ j ≤ U.widthTime, let z := run (U.advance D) j s; U.ready z.book ∧ view z = view s := by
  rcases U.before D h s U.widthTime with hit|eq
  · exact hit
  refine ⟨U.widthTime,Nat.le_refl _,?_⟩
  rw [eq]
  exact ⟨settles U.letters U.G U.port D.G D.read slots U.width U.full List.mem_finRange
    h s.payload s.book ok,rfl⟩

theorem formationIff (s : Panel A B) :
    (∃ j, U.ready (run (U.advance D) j s).book) ↔ U.possible := by
  constructor
  · rintro ⟨j,k⟩
    exact U.necessary k
  intro ok
  obtain ⟨j,_,k,_⟩ := U.first D h ok s
  exact ⟨j,k⟩

theorem blocked (bad : ¬ U.possible) (s : Panel A B) (j : Nat) :
    let z := run (U.advance D) j s
    (U.event D z).1 = none ∧ view z = view s := by
  have stop (z : Panel A B) := U.hold D h z (fun k => bad (U.necessary k))
  refine ⟨(stop _).1,?_⟩
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [append]
    change view (U.advance D _) = _
    rw [(stop _).2]
    exact ih

variable {n : Nat}

def SteadyWire (n : Nat) (s : Panel A B) (x : A) :=
  U.ready s.book ∧ SingleRun.Inquiry.Same D.G D.read (view s).bank x ∧
  (∀ v, (U.event D s).1 = some v → v = SingleRun.answer D.G D.read D.plan x) ∧
  ∃ d < limit D n, let y := run (U.advance D) d s
    (U.event D y).1 = some (SingleRun.answer D.G D.read D.plan x) ∧
    SingleRun.Inquiry.Same D.G D.read (view y).subject x

theorem transfer {s : Panel A B} {x : A} (link : U.ready s.book)
    (ok : Steady D n (view s) x) : U.SteadyWire D n s x := by
  obtain ⟨held,correct,d,lt,report,back⟩ := ok
  refine ⟨link,held,fun v e => correct _ ((U.deliver D h s link).1.symm.trans e),d,lt,?_⟩
  obtain ⟨_,eq,live⟩ := U.follows D h s link d
  dsimp only at *
  rw [live,eq]
  exact ⟨report,back⟩

theorem selfOrganize (cover : U.possible) (ok : Correct D n) (s : Panel A B)
    (legal : Legal D s.phase) :
    ∃ x k, k ≤ U.widthTime + limit D n ∧ (view (run (U.advance D) k s)).subject = x ∧
      ∀ l ≥ U.widthTime + 2 * limit D n, U.SteadyWire D n (run (U.advance D) l s) x := by
  obtain ⟨j,bound,link,same⟩ := U.first D h cover s
  let z := run (U.advance D) j s
  obtain ⟨k,t,x,_,firstBound,_,secondBound,start,late⟩ :=
    selfStart D ok (view s) (sized D ok legal)
  refine ⟨x,j+k,by omega,?_,?_⟩
  · rw [append,(U.follows D h z link k).2.1,same,start]
  intro l wait
  have ge : j ≤ l := by omega
  rw [← Nat.add_sub_of_le ge,append]
  obtain ⟨keep,did,_⟩ := U.follows D h z link (l-j)
  apply U.transfer D h
  · rw [keep]
    exact link
  rw [did,same]
  exact late _ (by omega)

#print axioms safe
#print axioms formationIff
#print axioms blocked
#print axioms selfOrganize
end OperationalNetwork.Actica.Wire.Bus

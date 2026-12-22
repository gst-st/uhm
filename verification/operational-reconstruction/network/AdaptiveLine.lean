import ReportCode

/-! An optimal adaptive protocol can repeat a line even when both
outcomes of that repetition are necessary. Faults act at reading times.
A second query of the same line need not reproduce an earlier error. -/
set_option autoImplicit false
namespace UHM.AdaptiveLine

open SignRigidity ReportCode ReportBound

abbrev Prefix := Bool × Bool × Bool × Bool × Bool × Bool

def initial (y : Report) : Prefix :=
  let (a,b,c,d,e,f,_) := y
  (a,b,c,d,e,f)

def complete (p : Prefix) (g : Bool) : Report :=
  let (a,b,c,d,e,f) := p
  (a,b,c,d,e,f,g)

def trigger : Prefix := (true,false,false,false,false,false)

def first (f : Table) : Bool := (read f).1
def seventh (f : Table) : Bool := (read f).2.2.2.2.2.2

def lastQuestion (p : Prefix) : Table → Bool :=
  if p = trigger then first else seventh

def adaptive : Tree Table 7 :=
  .ask first fun a =>
  .ask (fun f => (read f).2.1) fun b =>
  .ask (fun f => (read f).2.2.1) fun c =>
  .ask (fun f => (read f).2.2.2.1) fun d =>
  .ask (fun f => (read f).2.2.2.2.1) fun e =>
  .ask (fun f => (read f).2.2.2.2.2.1) fun z =>
  .ask (lastQuestion (a,b,c,d,e,z)) fun _ =>
  .done

def low : Table := encode (false,false,false,false)
def high : Table := encode (false,false,true,false)

theorem witnesses :
    Valid low ∧ Valid high ∧
    read low = (false,false,false,false,false,false,false) ∧
    read high = (true,false,false,false,false,true,true) ∧ low ≠ high := by
  refine ⟨encode_valid _, encode_valid _, rfl, rfl, ?_⟩
  intro eq
  have impossible : false = true := congrArg first eq
  contradiction

/-- Complete the six observations in both ways and use unique
reconstruction. The only possibilities have spent the fault at the
first or sixth reading, respectively. -/
theorem candidates (f : Table) (j : Fault) :
    (Valid f ∧ initial (perturb (read f) j) = trigger) ↔
    (f = low ∧ j = (true,false,false)) ∨ (f = high ∧ j = (false,true,true)) := by
  constructor
  · rintro ⟨hf,hp⟩
    have extend : ∀ y : Report, initial y = trigger → ∃ g, y = complete trigger g := by
      rintro ⟨a,b,c,d,e,z,g⟩ eq
      rw [← eq]
      exact ⟨g,rfl⟩
    obtain ⟨g,hg⟩ := extend _ hp
    have unique := (reconstruction _ f j).mp ⟨hf,hg⟩
    cases g
    · exact Or.inl unique
    · exact Or.inr unique
  · rintro (⟨rfl,rfl⟩ | ⟨rfl,rfl⟩)
    · exact ⟨encode_valid _, rfl⟩
    · exact ⟨encode_valid _, rfl⟩

/-- For either candidate the repeated bit is exactly the bit the
original seventh line would have supplied. -/
theorem substitute (f : Table) (hf : Valid f) (j : Fault) :
    lastQuestion (initial (perturb (read f) j)) f = seventh f := by
  unfold lastQuestion
  split
  · next hp =>
      rcases (candidates f j).mp ⟨hf,hp⟩ with ⟨rfl,_⟩ | ⟨rfl,_⟩
      · rfl
      · rfl
  · rfl

/-- Attach the answer to the chosen final question. A fault at time
seven flips this answer, independently of the line chosen. -/
private def finish (f : Table) (j : Fault) (answer : Bool) : List Bool :=
  let (a,b,c,d,e,z) := initial (perturb (read f) j)
  [a,b,c,d,e,z, if j = (true,true,true) then !answer else answer]

/-- The entire transcript agrees with the original nonadaptive
protocol. The run index counts down, while Fault labels count up. -/
theorem same_reports (f : Table) (hf : Valid f) (e : Nat) (he : e ≤ 7) :
    run adaptive f e = run protocol f e := by
  have eq (j : Fault) := congrArg (finish f j) (substitute f hf j)
  have cases_e : e = 0 ∨ e = 1 ∨ e = 2 ∨ e = 3 ∨ e = 4 ∨ e = 5 ∨ e = 6 ∨ e = 7 := by omega
  rcases cases_e with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact eq (false,false,false)
  · exact eq (true,true,true)
  · exact eq (false,true,true)
  · exact eq (true,false,true)
  · exact eq (false,false,true)
  · exact eq (true,true,false)
  · exact eq (false,true,false)
  · exact eq (true,false,false)

theorem recovers (f : Table) (hf : Valid f) : Recovers adaptive identify f := by
  intro e he
  rw [same_reports f hf e he]
  exact achieved f hf e he

theorem optimal :
    (∀ f, Valid f → Recovers adaptive identify f) ∧
    ∀ {n : Nat} (t : Tree Table n) (decoder : List Bool → Table),
      (∀ f, Valid f → Recovers t decoder f) → 7 ≤ n :=
  ⟨recovers, fun t decoder h => minimal t decoder h⟩

/-- Follow the reported answers through the tree and record the
questions actually asked, without accessing the hidden table. -/
def questions : {n : Nat} → Tree Table n → List Bool → List (Table → Bool)
  | _, .done, _ => []
  | _, .ask _ _, [] => []
  | _, .ask q next, b :: bs => q :: questions (next b) bs

def branch (answer : Bool) : List Bool :=
  [true,false,false,false,false,false,answer]

theorem repeated (answer : Bool) :
    questions adaptive (branch answer) =
      [first, fun f => (read f).2.1, fun f => (read f).2.2.1,
       fun f => (read f).2.2.2.1, fun f => (read f).2.2.2.2.1,
       fun f => (read f).2.2.2.2.2.1, first] := rfl

/-- Both leaves occur under a single substitution. The low table's
first report was flipped, and the repeated reading corrects it. -/
theorem reached :
    run adaptive low 7 = branch false ∧ run adaptive high 2 = branch true := by
  exact ⟨rfl,rfl⟩

/-- Characterize the two leaves directly in the operational model,
including the time of the fault. -/
theorem on_branch (f : Table) (hf : Valid f) (e : Nat) (he : e ≤ 7) (answer : Bool) :
    run adaptive f e = branch answer ↔
    (f = if answer then high else low) ∧ (e = if answer then 2 else 7) := by
  constructor
  · intro eq
    have got := recovers f hf e he
    rw [eq] at got
    cases answer
    · change low = f at got
      subst f
      exact ⟨rfl, distinct adaptive low he (by decide : 7 ≤ 7) (eq.trans reached.1.symm)⟩
    · change high = f at got
      subst f
      exact ⟨rfl, distinct adaptive high he (by decide : 2 ≤ 7) (eq.trans reached.2.symm)⟩
  · rintro ⟨rfl,rfl⟩
    cases answer
    · exact reached.1
    · exact reached.2

/-- No correct decoder can ignore the answer to this repeated query.
The two inputs below coincide on their first six reports. -/
theorem informative (decoder : List Bool → Table)
    (h : ∀ f, Valid f → Recovers adaptive decoder f) :
    decoder (branch false) ≠ decoder (branch true) := by
  have a := h low witnesses.1 7 (by decide)
  have b := h high witnesses.2.1 2 (by decide)
  rw [reached.1] at a
  rw [reached.2] at b
  rw [a,b]
  exact witnesses.2.2.2.2

end UHM.AdaptiveLine

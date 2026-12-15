import VariationLimits
set_option autoImplicit false
/-! Countermodel to identifying two notions of closure. One may take
the current position itself as the next command. The refusal address
of that command can be a different position. -/
namespace UHM.RawDiagonal
open OperationalNetwork.Refusal (Count)
open UHM.EndogenousActions UHM.EndogenousExamples UHM.ActicaSelection
open UHM.ActionAtoms
open UHM.ContrastSelection (Resolves)
open UHM.ActicaRealization (table)
open UHM.ActicaCountermodels (source)
open MathFoundations.Metatheory.DualActica13

variable {X : Type} {m : X → X → X} {f : X → X}

def change (m : X → X → X) (f : X → X) (p x : X) := m (f p) x

theorem access (d : Direct m) (onto : ∀ x, ∃ p, f p = x) : Direct (change m f) := by
  intro x y ne
  obtain ⟨p,e⟩ := d x y ne
  obtain ⟨q,rfl⟩ := onto p
  exact ⟨q,e⟩

theorem circuits (h : Checks m) (inj : Function.Injective f) : Checks (change m f) := by
  have lift {i x y} (e : Edge (change m f) i x y) : Edge m (f i) x y := ⟨e.to,e.moves⟩
  exact ⟨fun a b => inj (h.two (lift a) (lift b)),
    fun a b r t => inj (h.four (lift a) (lift b) (lift r) (lift t))⟩

theorem invariance (onto : ∀ x, ∃ p, f p = x) (V : X → Prop) :
    Closed (change m f) V ↔ Closed m V := by
  constructor
  · intro cl p
    obtain ⟨q,rfl⟩ := onto p
    exact cl q
  · exact fun cl p => cl (f p)

abbrev P := Point 4
/-- Multiply by t in the binary polynomial quotient by t^4 + t + 1.
The cycle and injectivity checks below need no structural field axioms. -/
def shift (v : BitVec 4) := (v <<< 1) ^^^ (if v.msb then 3#4 else 0#4)

private theorem shiftNZ : ∀ x : P, shift (code x) ≠ 0#4 := by decide
private theorem addrNZ : ∀ x : P, code x ^^^ shift (code x) ≠ 0#4 := by decide

def advance (x : P) := decode (shift (code x)) (shiftNZ x)
def address (x : P) := decode (code x ^^^ shift (code x)) (addrNZ x)

theorem inj : Function.Injective address := by
  intro x y
  exact (show ∀ x y, address x = address y → x = y by decide) x y

theorem onto (x : P) : ∃ p, address p = x :=
  EndogenousActions.onto (census 4) address (fun _ _ e => inj e) x

def act := change (@step 4) address

theorem diagonal (x : P) : act x x = advance x := by
  have addr : code (address x) = code x ^^^ shift (code x) := encode _ _
  have ne : address x ≠ x := by
    intro e
    rw [e] at addr
    exact shiftNZ x ((BitVec.xor_right_inj (code x)).mp (addr.symm.trans BitVec.xor_zero.symm))
  apply EndogenousExamples.injective
  change code (step (address x) x) = code (decode _ _)
  rw [success ne,addr,BitVec.xor_comm (code x), BitVec.xor_assoc, BitVec.xor_self,
    BitVec.xor_zero, encode]

def orbit (x : P) : Nat → P
  | 0 => x
  | n+1 => advance (orbit x n)

theorem cycle : ∀ x y : P, ∃ n : Fin 15, orbit x n.val = y := by decide +kernel

theorem period : ∀ x : P, orbit x 15 = x ∧
    ∀ n : Fin 15, orbit x n.val = x → n.val = 0 := by decide +kernel

theorem generates (W : P → Prop) (seed : P) (member : W seed)
    (self : ∀ x, W x → W (act x x)) : ∀ x, W x := by
  have closed (n) : W (orbit seed n) := by
    induction n with
    | zero => exact member
    | succ n h => rw [orbit,← diagonal]; exact self _ h
  intro x
  obtain ⟨n,eq⟩ := cycle seed x
  exact eq ▸ closed n.val

theorem distinct (x y : P) (ne : x ≠ y) :
    ∃ p, ¬ (act p x = x ↔ act p y = y) := by
  obtain ⟨a,r⟩ := separated x y ne
  obtain ⟨p,rfl⟩ := onto a
  exact ⟨p,r⟩

abbrev Q := embed act distinct

theorem counterexample :
    SatAll13Act (source (table act)) ∧ Accessible Q ∧ Requests Q ∧ Resolves Q.op ∧
    (∀ p q, p ≠ q → (∃ x, Disagree Q p q x) ∧ ∃ y, ¬ Disagree Q p q y) ∧
    (∀ W : P → Prop, (∃ x, W x) → (∀ x, W x → W (Q.op x x)) → ∀ x, W x) ∧
    (∀ p x, Q.op p x = x ↔ address p = x) ∧
    (∀ V, Closed Q.op V ↔ Closed (@step 4) V) ∧
    ¬ Atom Q.op ∧ ¬ Overlap Q ∧ Count P 15 ∧ ¬ Count P 7 := by
  have sat := (ActicaRealization.realized act).1
  have d : Direct act := access (EndogenousExamples.direct 4) onto
  have con : Accessible Q := accessibleOfDirect act distinct d
  have req : Requests Q := admitted act distinct d
  have h : Checks act := circuits (checks 4) inj
  have live : Active act := fun p => EndogenousExamples.active (by decide : 2 ≤ 4) (address p)
  have sep := (ContrastSelection.complete (census 4) d live).mpr h
  have ct : Count P 15 := (size 4 15).mpr rfl
  have no : ¬ Count P 7 := fun t => (by decide : ¬ 2^4 - 1 = 7) ((size 4 7).mp t)
  have all (p q : P) (ne : p ≠ q) :
      (∃ x, Disagree Q p q x) ∧ ∃ y, ¬ Disagree Q p q y := by
    simp only [orderTest]
    exact (VariationLimits.variation (census 4) d h live ct ne).mpr (by decide)
  exact ⟨sat,con,req,sep,all,fun W seed => by
      obtain ⟨x,hx⟩ := seed
      exact generates W x hx,
    fun p x => refusal (address p) x,invariance (m := @step 4) onto,
    fun a => no ((minimal (census 4) d h).mp a),
    fun o => no ((ContrastSelection.branch Q sat (census 4) con req sep).mp o),ct,no⟩

/-- Every witnessed seven-class part loses closure under raw self-action.
By contrast internal commands preserve this part by definition, and all
transitions between its positions are still present. -/
theorem escape {p q x y : P} (bad : Disagree Q p q x) (ok : ¬ Disagree Q p q y) :
    ∃ W, OrderWitness.Keeps act p q x y W ∧ Count (Subtype W) 7 ∧
      (∃ z, W z ∧ ¬ W (act z z)) := by
  obtain ⟨sat,con,req,sep,_⟩ := counterexample
  obtain ⟨W,kept,_,ct,_⟩ := OrderWitness.least (census 4) Q sat con req sep bad ok
  refine ⟨W,kept,ct,?_⟩
  obtain ⟨l,_,len,all⟩ := ct
  let V (z : P) := l.any (fun u => decide (u.val.val = z.val)) = true
  have status (z : P) : V z ↔ W z := by
    constructor
    · intro ok
      obtain ⟨u,_,e⟩ := List.any_eq_true.mp ok
      have eq : u.val = z := Fin.ext (of_decide_eq_true e)
      exact eq ▸ u.property
    · intro wz
      exact List.any_eq_true.mpr ⟨⟨z,wz⟩,all _,decide_eq_true rfl⟩
  have exit : (census 4).states.any (fun z => decide (V z ∧ ¬ V (act z z))) = true := by
    apply Decidable.byContradiction
    intro none
    have self (z) (vz : V z) : V (act z z) := by
      apply Decidable.byContradiction
      intro miss
      exact none (List.any_eq_true.mpr ⟨z,(census 4).all z,decide_eq_true ⟨vz,miss⟩⟩)
    have full := generates V x ((status x).mpr kept.2.2.2.1) self
    have bound := OperationalNetwork.ChangeSpectrum.Gap.subsetLength (census 4).once
      (show (census 4).states ⊆ l.map Subtype.val from
        fun {u} _ => List.mem_map_of_mem (all ⟨u,(status u).mp (full u)⟩))
    rw [List.length_map,len] at bound
    exact (by decide : ¬ (census 4).states.length ≤ 7) bound
  obtain ⟨z,_,e⟩ := List.any_eq_true.mp exit
  have f := of_decide_eq_true e
  exact ⟨z,(status z).mp f.1,fun hz => f.2 ((status _).mpr hz)⟩

open Lean Elab Command in
run_cmd
  for decl in [``access, ``circuits, ``invariance, ``inj, ``onto, ``diagonal,
      ``cycle, ``period, ``generates, ``distinct, ``counterexample, ``escape] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms counterexample
#print axioms escape
end UHM.RawDiagonal

import ActicaReturnGate
import ActicaReturnPace
set_option autoImplicit false

/-! A causal cut before handoff. Nodes are events, not hardware locations.
Feedback can revisit the same location at later events. Tests, private
branching and internal delays have no bound. Only actions on the receiver
and the decision to stop are visible in the issued stream. -/
namespace UHM.ActicaControlCut

variable {I V X : Type}

/-- I indexes possible histories at fixed public settings. All direct
sources of variation, including timing and random inputs, must be marked.
In each history the actual parents must suffice to determine the event:
a change of routing must itself be caused by a recorded input. -/
structure Circuit (I V X : Type) where
  Signal : V → Type
  marked : V → Prop
  parent : I → V → V → Prop
  earlier : ∀ i, WellFounded (parent i)
  value : I → (v : V) → Signal v
  step : ∀ i j v, ¬marked v →
    (∀ u, parent i u v → value i u = value j u) → value i v = value j v
  port : Nat → V
  issue : (k : Nat) → Signal (port k) → Option X

variable (C : Circuit I V X)

/-- A finite path, possibly of length zero, from any marked event. -/
inductive Reached (i : I) : V → Prop where
  | root {v} : C.marked v → Reached i v
  | link {u v} : Reached i u → C.parent i u v → Reached i v

theorem isolated (i j : I) (v : V) :
    ¬ Reached C i v → C.value i v = C.value j v := by
  induction v using (C.earlier i).induction with
  | h v ih =>
    intro cut
    apply C.step i j v (fun m => cut (.root m))
    exact fun u edge => ih u edge (fun path => cut (.link path edge))

def output (i : I) (k : Nat) := C.issue k (C.value i (C.port k))

/-- None is a physical handoff. Later port values are irrelevant. -/
def Emits (i : I) (w : List X) := ∀ k ≤ w.length, output C i k = w[k]?

def Cut (i : I) (w : List X) := ∀ k ≤ w.length, ¬ Reached C i (C.port k)

theorem common {i : I} {w : List X} (sent : Emits C i w)
    (cut : Cut C i w) (j : I) : Emits C j w := by
  intro k le
  unfold output
  rw [← isolated C i j _ (cut k le)]
  exact sent k le

theorem unique {i : I} {w u : List X} (h : Emits C i w) (g : Emits C i u) : w = u := by
  have bound {s t : List X} (a : Emits C i s) (b : Emits C i t) : s.length ≤ t.length := by
    apply Nat.le_of_not_gt
    intro lt
    have e := (a _ (Nat.le_of_lt lt)).symm.trans (b _ (Nat.le_refl _))
    rw [List.getElem?_eq_getElem lt,List.getElem?_eq_none (Nat.le_refl _)] at e
    contradiction
  apply List.ext_getElem (Nat.le_antisymm (bound h g) (bound g h))
  intro k l r
  have e := (h k (Nat.le_of_lt l)).symm.trans (g k (Nat.le_of_lt r))
  rw [List.getElem?_eq_getElem l,List.getElem?_eq_getElem r] at e
  exact Option.some.inj e

/-- Even a single isolated run suffices, including its first stop. -/
theorem sameWord {i j : I} {w u : List X} (sent : Emits C i w)
    (cut : Cut C i w) (other : Emits C j u) : w = u :=
  unique C (common C sent cut j) other

/-- A finite word is realizable by local gates with no inputs. -/
def writer (I : Type) (w : List X) : Circuit I Nat X where
  Signal _ := Option X
  marked _ := False
  parent _ _ _ := False
  earlier _ := emptyWf.wf
  value _ k := w[k]?
  step _ _ _ _ _ := rfl
  port k := k
  issue _ x := x

theorem written (w : List X) (i : I) :
    Emits (writer I w) i w ∧ Cut (writer I w) i w := by
  refine ⟨fun _ _ => rfl,?_⟩
  intro k _ path
  cases path with
  | root m => exact m
  | link _ e => exact e

open MathFoundations.Autogeny.Autopoiema OperationalNetwork.Actica.Autonomy
open ContactTransport ActicaContactFormation ActicaReturnControls
open ActicaReturnGate ActicaReturnRepair SelfTrace OperationalNetwork.Inquiry.Carry

variable {L : X → X → X} {a b : X} {p : Nat}

/-- The organization of a pair after genuine certified renewals. -/
def joint (cert : SelfReproCert (plant L)) (x c : X) (n : Nat) : X → X :=
  org (orbit (update cert) ⟨(x,c),trivial⟩ n)

/-- An injective continuation shared by the candidate and the reference
reflects equality, even when the two pairs are tested at different ages. -/
theorem reflectJoint (cert : SelfReproCert (plant L)) {x c : X}
    (inj : Function.Injective (L c)) (n m : Nat) :
    joint cert x c n = joint cert b c m ↔ L x = L b := by
  unfold joint
  rw [holds,holds]
  change L c ∘ L x = L c ∘ L b ↔ _
  exact ⟨fun e => funext fun z => inj (congrFun e z),fun e => by rw [e]⟩

/-- Every changed phase occurs in some history. Whether the environment
permits these interruptions is separate from the controller wiring. -/
def Covers (L : X → X → X) (a b : X) (phase : I → Nat) :=
  ∀ k, L (run (L a) k b) ≠ L b → ∃ i, L (run (L a) (phase i) b) = L (run (L a) k b)

/-- A completed handoff must be substitutable in the downstream pair.
The partner and the two census ages can vary with the hidden history. -/
def Fits (cert : SelfReproCert (plant L)) (a b : X) (phase : I → Nat)
    (partner : I → X) (n m : I → Nat) :=
  ∀ i, L (run (L a) (phase i) b) ≠ L b →
    ∃ w, Emits C i w ∧
      joint cert (play L w (run (L a) (phase i) b)) (partner i) (n i) =
      joint cert b (partner i) (m i)

variable {phase n m : I → Nat} {partner : I → X} {cert : SelfReproCert (plant L)}

private theorem move (law : Law L) (w : List X) {x y : X} (eq : L x = L y) :
    L (play L w x) = L (play L w y) := by
  induction w generalizing x y with
  | nil => exact eq
  | cons u w ih =>
    apply ih (x := L u x) (y := L u y)
    apply (law.unique u y _).mp
    intro z
    rw [law.moves,eq]

theorem blind {i : I} {w : List X} (sent : Emits C i w) (cut : Cut C i w)
    (cover : Covers L a b phase) (law : Law L)
    (ok : Fits C cert a b phase partner n m) : Blind L a b := by
  refine ⟨w,fun k changed => ?_⟩
  obtain ⟨j,equal⟩ := cover k changed
  obtain ⟨u,g,e⟩ := ok j (fun h => changed (equal.symm.trans h))
  rw [sameWord C sent cut g]
  exact (move law u equal.symm).trans ((reflectJoint cert (law.cancel _) _ _).mp e)

/-- Existence within the class of all well-founded local circuits,
with no limit on tests or instruction count. -/
def Possible (cert : SelfReproCert (plant L)) (a b : X) (phase : I → Nat)
    (partner : I → X) (n m : I → Nat) :=
  ∃ (V : Type) (D : Circuit I V X) (i : I) (w : List X),
    Emits D i w ∧ Cut D i w ∧ Fits D cert a b phase partner n m

theorem possibleIff (i : I) (cover : Covers L a b phase)
    (law : Law L) :
    Possible cert a b phase partner n m ↔ Blind L a b := by
  constructor
  · rintro ⟨_,D,r,w,sent,cut,ok⟩
    exact blind D sent cut cover law ok
  · rintro ⟨w,restores⟩
    refine ⟨Nat,writer I w,i,w,(written w i).1,(written w i).2,fun j changed =>
      ⟨w,(written w j).1,?_⟩⟩
    exact (reflectJoint cert (law.cancel (partner j)) _ _).mpr (restores _ changed)

theorem selection [DecidableEq X] (i : I) (cover : Covers L a b phase)
    (rows : ∀ x, OpenContact.Permutes (L x)) (order : OrbitImage.OrderEffect L)
    (origin : ContactScale.Origin L a b) (first : First L a b p) :
    Possible cert a b phase partner n m ↔ p = 2 := by
  have law := certified cert rows
  rw [possibleIff i cover law,
    blindIff law (ActicaContactScale.firstChange law origin order)]
  constructor
  · intro back
    exact Nat.le_antisymm
      (Nat.le_of_not_gt (fun lt => first.2.2 2 (by decide) lt back))
      (minimum law order origin first)
  · rintro rfl
    exact first.2.1

open ActicaReturnLineage OperationalNetwork.Inquiry
variable [DecidableEq X] {xs : List X}

/-- A contrasting circuit. Feed back a single equality bit only at the
stop port. Every nonterminal command is the same actor. At port k+1 the
signal is computed from the receiver after k+1 further pulses. -/
def feedback (xs : List X) (L : X → X → X) (a b : X) : Circuit X Nat X where
  Signal _ := Bool
  marked k := 0 < k
  parent _ _ _ := False
  earlier _ := emptyWf.wf
  value x
    | 0 => false
    | k+1 => xs.all (fun z => decide (L (run (L a) (k+1) x) z = L b z))
  step _ _ v h _ := by
    cases v with
    | zero => rfl
    | succ k => exact False.elim (h (Nat.succ_pos k))
  port k := k
  issue _ done := if done then none else some a

/-- No marked event reaches the first command. It may reach its stop. -/
theorem stopPort (xs : List X) (L : X → X → X) (a b : X) (x : X) :
    ¬ Reached (feedback xs L a b) x 0 ∧ Reached (feedback xs L a b) x 1 := by
  refine ⟨?_,.root (Nat.succ_pos _)⟩
  intro path
  cases path with
  | root m => exact Nat.lt_irrefl _ m
  | link _ e => exact e

private theorem stepRead (full : ∀ x, x ∈ xs) (L : X → X → X) (a b x : X) (k : Nat) :
    (feedback xs L a b).value x (k+1) = true ↔ L (run (L a) (k+1) x) = L b := by
  change (xs.all _) = true ↔ _
  simp only [List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun h => funext (fun z => h z (full z)),fun e z _ => congrFun e z⟩

/-- If a match is attainable, the controller always stops at the first
positive match. Neither the time nor the phase is an input. -/
theorem closes (full : ∀ x, x ∈ xs) {x : X} {n : Nat}
    (hit : L (run (L a) (n+1) x) = L b) :
    ∃ k ≤ n, Emits (feedback xs L a b) x (List.replicate (k+1) a) ∧
      L (play L (List.replicate (k+1) a) x) = L b := by
  let test : Nat → Bool := fun i => (feedback xs L a b).value x (i+1)
  have offered : test n = true := (stepRead full _ _ _ _ n).mpr hit
  obtain ⟨h,got,minimal⟩ := earliest offered
  refine ⟨first test n,h,?_,?_⟩
  · intro j hj
    rw [List.length_replicate] at hj
    rw [List.getElem?_replicate]
    cases j with
    | zero => rfl
    | succ j =>
      change (if test j then none else some a) = _
      by_cases eq : j = first test n
      · subst j
        rw [got,ite_eq_left rfl,ite_eq_right (Nat.lt_irrefl _)]
      · have miss : test j ≠ true := fun e => by
          have := minimal j (by omega) e
          omega
        rw [ite_eq_right miss,ite_eq_left (by omega)]
  · rw [repeatActor]
    exact (stepRead full _ _ _ _ _).mp got

/-- For every changed handoff the bit alone suffices in at most p−1
comparisons. The bound is derived after the run. The program does
not use p, the interruption index, nor any phase encoder. -/
theorem feedbackWorks (full : ∀ x, x ∈ xs) (law : Law L) (fst : First L a b p)
    (i : Nat) (changed : L (run (L a) i b) ≠ L b) :
    let x := run (L a) i b
    ∃ k, k+1 < p ∧ Emits (feedback xs L a b) x (List.replicate (k+1) a) ∧
      L (play L (List.replicate (k+1) a) x) = L b := by
  have pos : 0 < i%p := by
    have eq := ActicaReturnPace.shifted law fst (i/p) (i%p)
    rw [Nat.div_add_mod] at eq
    apply Nat.pos_of_ne_zero
    exact fun e => changed (by rw [eq,e]; rfl)
  have lo := Nat.mod_lt i fst.1
  let t := p - i%p - 1
  have hit : L (run (L a) (t+1) (run (L a) i b)) = L b := by
    rw [← append,show i+(t+1) = p*(i/p)+p by
      have := Nat.div_add_mod i p
      unfold t
      omega, ActicaReturnPace.shifted law fst]
    exact fst.2.1
  obtain ⟨k,le,sent,ok⟩ := closes full hit
  exact ⟨k,by unfold t at le; omega,sent,ok⟩

/-- The last changed phase needs just one command. Its command port
is isolated, but its stop is not. Omitting the stop from the cut
would therefore give a false period bound for every p > 2. -/
theorem lastPhase (full : ∀ x, x ∈ xs) (fst : First L a b p) (later : 2 < p) :
    let x := run (L a) (p-1) b
    let D := feedback xs L a b
    L x ≠ L b ∧ Emits D x [a] ∧ (∀ k < [a].length, ¬ Reached D x (D.port k)) ∧
    ¬ Cut D x [a] := by
  let x := run (L a) (p-1) b
  have hit : L (run (L a) (0+1) x) = L b := by
    unfold x
    rw [← append,show p-1+(0+1) = p by omega]
    exact fst.2.1
  obtain ⟨k,le,sent,_⟩ := closes full hit
  have kt : k = 0 := Nat.eq_zero_of_le_zero le
  subst k
  obtain ⟨before,final⟩ := stopPort xs L a b x
  refine ⟨fst.2.2 (p-1) (by omega) (by omega),sent,?_,fun cut => cut 1 (Nat.le_refl _) final⟩
  intro j hj
  change j < 1 at hj
  rw [show j = 0 by omega]
  exact before

end UHM.ActicaControlCut
